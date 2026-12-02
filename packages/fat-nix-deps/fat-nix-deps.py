"""Find what makes a NixOS closure large, and what removing each part frees.

A store path "frees" the bytes that only it keeps in the closure: the paths it
dominates in the reference graph. Removing a path that frees little gains
little, however large it is, because other paths still need its dependencies.
"""

import argparse
import json
import re
import os
import subprocess
import sys

MIB = 2**20

# Generated nodes between the system and the package a configuration names
PLUMBING = re.compile(
    r"^(nixos-system-.*|etc|etc-.*|system-path|system-units|user-units"
    r"|unit-.*|X-Restart-Triggers-.*|.*\.conf|.*\.d|home-manager-.*"
    r"|.*-home-manager-.*|graphics-drivers?|firmware|.*-wrapped|.*-env)$"
)
SLIM_SUFFIXES = ["small", "minimal", "headless", "slim", "lite", "nox", "cpu"]


def name_of(path):
    return path.rsplit("/", 1)[-1].split("-", 1)[1]


def pname_of(path):
    return re.split(r"-[0-9]", name_of(path), maxsplit=1)[0]


def run(args):
    return subprocess.run(
        args, capture_output=True, text=True, check=True
    ).stdout


def closure(root):
    info = json.loads(run(["nix", "path-info", "--recursive", "--json", root]))
    if isinstance(info, list):
        info = {entry["path"]: entry for entry in info}
    refs = {
        p: [r for r in v.get("references", []) if r != p and r in info]
        for p, v in info.items()
    }
    size = {p: v["narSize"] for p, v in info.items()}
    return refs, size


def dominators(root, refs):
    """Immediate dominators (Cooper, Harvey and Kennedy), and the DFS order."""
    order, seen, stack = [], set(), [(root, iter(refs[root]))]
    seen.add(root)
    while stack:
        node, it = stack[-1]
        child = next(it, None)
        if child is None:
            order.append(node)
            stack.pop()
        elif child not in seen:
            seen.add(child)
            stack.append((child, iter(refs[child])))
    post = {p: i for i, p in enumerate(order)}
    preds = {p: [] for p in order}
    for p in order:
        for r in refs[p]:
            preds[r].append(p)
    idom = {root: root}

    def meet(a, b):
        while a != b:
            while post[a] < post[b]:
                a = idom[a]
            while post[b] < post[a]:
                b = idom[b]
        return a

    changed = True
    while changed:
        changed = False
        for p in reversed(order):
            if p == root:
                continue
            done = [q for q in preds[p] if q in idom]
            new = done[0]
            for q in done[1:]:
                new = meet(q, new)
            if idom.get(p) != new:
                idom[p] = new
                changed = True
    return idom, order


def frees(root, idom, order, size):
    total = dict.fromkeys(order, 0)
    for p in order:  # children come before their dominator in post-order
        total[p] += size[p]
        if p != root:
            total[idom[p]] += total[p]
    return total


def ancestors(path, root, idom):
    while path != root:
        path = idom[path]
        yield path


def chain(path, root, idom):
    names = [name_of(a) for a in ancestors(path, root, idom) if a != root]
    return [n for n in reversed(names) if not PLUMBING.match(n)]


def slim_variants(flake_pkgs, pnames):
    """`<pname>-<suffix>` attributes of the host's nixpkgs, by their output."""
    if not flake_pkgs or not pnames:
        return {}
    candidates = [f"{p}-{s}" for p in pnames for s in SLIM_SUFFIXES]
    expr = (
        "pkgs: builtins.listToAttrs (map (a: { name = a;"
        " value = (builtins.tryEval pkgs.${a}.outPath).value or null; })"
        " (builtins.filter (a: pkgs ? ${a}) "
        + json.dumps(candidates).replace(",", " ")
        + "))"
    )
    command = ["nix", "eval", "--impure", "--json", flake_pkgs]
    try:
        found = json.loads(run(command + ["--apply", expr]))
    except subprocess.CalledProcessError:
        return {}
    hints = {}
    for attr, out in found.items():
        if out:
            hints.setdefault(attr.rsplit("-", 1)[0], {})[attr] = out
    return hints


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    where = parser.add_mutually_exclusive_group(required=True)
    where.add_argument(
        "host",
        nargs="?",
        help="nixosConfigurations.<host> of the flake in this directory",
    )
    where.add_argument(
        "-c",
        "--current",
        action="store_true",
        help="analyze /run/current-system",
    )
    where.add_argument("-p", "--path", help="analyze this store path")
    parser.add_argument(
        "-t",
        "--threshold",
        type=float,
        default=20,
        help="smallest size to list, in MiB (default 20)",
    )
    parser.add_argument(
        "-n",
        "--top",
        type=int,
        default=60,
        help="how many entries to list (default 60)",
    )
    args = parser.parse_args()

    flake_pkgs = None
    if args.current:
        root = os.path.realpath("/run/current-system")
    elif args.path:
        root = args.path
    else:
        attr = f".#nixosConfigurations.{args.host}"
        print(f"building {attr} ...", file=sys.stderr)
        root = run(
            [
                "nix",
                "build",
                "--impure",
                "--no-link",
                "--print-out-paths",
                f"{attr}.config.system.build.toplevel",
            ]
        ).strip()
        flake_pkgs = f"{attr}.pkgs"

    refs, size = closure(root)
    idom, order = dominators(root, refs)
    total = frees(root, idom, order, size)

    entries = [
        (total[p], p)
        for p in order
        if p != root
        and total[p] >= args.threshold * MIB
        and not PLUMBING.match(name_of(p))
    ]
    entries.sort(reverse=True)
    # A wrapper and what it wraps free about the same: list the outermost
    # of such a chain only
    listed = {p for _, p in entries}
    entries = [
        (freed, p)
        for freed, p in entries
        if not any(
            a in listed and total[a] < 1.1 * freed
            for a in ancestors(p, root, idom)
        )
    ][: args.top]
    hints = slim_variants(
        flake_pkgs, sorted({pname_of(p) for _, p in entries})
    )

    print(
        f"{name_of(root)}: {sum(size.values()) / 2**30:.2f} GiB"
        f" in {len(size)} paths"
    )
    print(
        "FREES = what removing the path frees;"
        " VIA = what keeps it in the closure\n"
    )
    print(f"{'FREES':>10}  {'OWN':>9}  PATH")
    for freed, p in entries:
        line = (
            f"{freed / MIB:7.0f} MiB  {size[p] / MIB:5.0f} MiB  {name_of(p)}"
        )
        via = chain(p, root, idom)
        if via:
            line += f"\n{'':22}via {' > '.join(via)}"
        variants = hints.get(pname_of(p), {})
        if variants and p not in variants.values():
            line += f"\n{'':22}slim: {', '.join(variants)}"
        print(line)


if __name__ == "__main__":
    main()
