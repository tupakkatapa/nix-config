{ pkgs
, lib
, config
, inputs
, unstable
, outputs
, ...
}:
let
  domain = "coditon.com";
  user = "kari";
  dataDir = "/mnt/wd-red";

  # Inherit global stuff for imports
  extendedArgs = { inherit pkgs lib config domain dataDir inputs unstable; };
in
{
  # openrgb 1.0rc2+ (26.05, still broken in 1.0rc3.1) regressed the client
  # `-z`/`--size` CLI parser (any `-z` -> "Invalid option"), so the Corsair zone
  # sizes can't be set and its LEDs stay dark. Pin openrgb to 25.11's 0.9
  # (server + client), built with this nixpkgs, until fixed.
  nixpkgs.overlays = [
    (_: prev: { openrgb = prev.callPackage "${inputs.nixpkgs-2511}/pkgs/by-name/op/openrgb/package.nix" { }; })
  ];

  age.rekey = {
    hostPubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINEJktZ00i+OxH4Azi1tLkwoYrJ0qo2RIZ5huzzK+g2w root@vladof";
    agePlugins = [ pkgs.age-plugin-fido2-hmac ];
    localStorageDir = ./secrets/rekeyed;
    storageMode = "local";
  };

  # Bluetooth pairing keys; re-pairing a device needs a re-export
  age.secrets.bt-galaxy-buds4-pro = {
    rekeyFile = ./secrets/bt-galaxy-buds4-pro.age;
    path = "/var/lib/bluetooth/BC:09:1B:26:19:8D/78:C1:1D:EA:46:EF/info";
    symlink = false;
  };
  age.secrets.bt-mx-master-2s = {
    rekeyFile = ./secrets/bt-mx-master-2s.age;
    path = "/var/lib/bluetooth/BC:09:1B:26:19:8D/CC:47:F4:B7:4B:AF/info";
    symlink = false;
  };
  age.secrets.bt-xbox-turquoise = {
    rekeyFile = ./secrets/bt-xbox-turquoise.age;
    path = "/var/lib/bluetooth/BC:09:1B:26:19:8D/EC:83:50:CA:1A:CA/info";
    symlink = false;
  };
  age.secrets.bt-xbox-elite-2 = {
    rekeyFile = ./secrets/bt-xbox-elite-2.age;
    path = "/var/lib/bluetooth/BC:09:1B:26:19:8D/44:16:22:07:02:10/info";
    symlink = false;
  };

  # Home Assistant long-lived token for the assistant's MCP client
  age.secrets.hass-mcp-token = {
    rekeyFile = ./secrets/hass-mcp-token.age;
    owner = "kari";
  };

  # The owner's Matrix token, which only the gate reads; the agents reach the bridged chats through `herdr-matrix chats`
  age.secrets.matrix-gate-token.rekeyFile = ./secrets/matrix-gate-token.age;

  imports = [
    (import ./services extendedArgs)
    (import ./persistence.nix extendedArgs)
    ../.config/hw/bluetooth.nix
    ../.config/hw/cpu-amd.nix
    ../.config/hw/gpu-amd.nix
    ../.config/hw/gamepad.nix
    ../.config/motd.nix
    ../.config/hw/pipewire.nix
    ../.config/hw/yubikey.nix
    ../.config/keyd.nix
    ../.config/nix-ld.nix
    ../.config/podman.nix
  ];

  services.runtimeModules = {
    enable = true;
    # Only pushed commits
    flakeUrl = "github:tupakkatapa/nix-config";
    builtinModules.enable = true;
    modules = [
      {
        name = "retroarch";
        imports = [ (import ./retroarch.nix extendedArgs) ];
      }
      {
        name = "plexamp";
        imports = [{ environment.systemPackages = [ pkgs.plexamp ]; }];
      }
    ];
  };

  # The couch session enables these without a password, any of them at once and
  # sorted. Hooks would run as root under sudo, so the session starts the apps
  # itself afterwards.
  security.sudo.extraRules = [{
    users = [ "kari" ];
    commands = map
      (modules: { command = "/run/current-system/sw/bin/runtime-modules -f enable ${lib.concatStringsSep " " modules}"; options = [ "NOPASSWD" ]; })
      (lib.remove [ ] (lib.foldr (m: subsets: subsets ++ map (s: [ m ] ++ s) subsets) [ [ ] ] (lib.sort lib.lessThan [ "retroarch" "rt.steam" "plexamp" ])));
  }];

  # Overrides the graphical-desktop default set (unifont, emoji); Japanese for
  # the videos' titles
  fonts.enableDefaultPackages = false;
  fonts.packages = [ pkgs.dejavu_fonts pkgs.liberation_ttf pkgs.noto-fonts-cjk-sans ];

  # Disk-aware garbage collection
  sys2x.gc.useDiskAware = true;

  # Remote builder for the desktops; the forced command keeps their host keys to the store protocol
  users.users.nixremote = {
    isSystemUser = true;
    group = "nixremote";
    shell = pkgs.bashInteractive;
    openssh.authorizedKeys.keys = map
      (host: ''command="${config.nix.package}/bin/nix-daemon --stdio",restrict ${outputs.nixosConfigurations.${host}.config.age.rekey.hostPubkey}'')
      [ "maliwan" ];
  };
  users.groups.nixremote = { };
  nix.settings.trusted-users = [ "nixremote" ];

  # Couch desktop on the TV: autologin into sway
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "sway";
      inherit user;
    };
  };

  # This machine's firmware only, as the full set does not fit the 4 GiB image.
  # A new device needs its files here; the kernel log names a missing one
  hardware.enableRedistributableFirmware = lib.mkForce false;
  hardware.cpu.amd.updateMicrocode = true;
  hardware.wirelessRegulatoryDatabase = true;
  hardware.firmware = [
    (pkgs.runCommand "vladof-firmware" { } ''
      cd ${pkgs.linux-firmware}/lib/firmware
      mkdir -p $out/lib/firmware
      # Radeon RX 6700, Intel AX210 Wi-Fi and Bluetooth
      cp -rL --no-preserve=mode --parents amdgpu iwlwifi-ty-a0-gf-a0* intel/ibt-0041-0041.* $out/lib/firmware
    '')
  ];

  # The couch session turns the pad into a keyboard and mouse through uinput
  hardware.uinput.enable = true;
  users.users.${user} = {
    extraGroups = [ "uinput" ];
    # herdr's server outlives a restarted couch session
    linger = true;
  };
  services.udev.extraRules = ''
    # The keyboard dongle's power-key node counts as a joypad and takes RetroArch's port 1
    SUBSYSTEM=="input", ATTRS{name}=="*Nano Transceiver*System Control", ENV{ID_INPUT_JOYSTICK}=""
    SUBSYSTEM=="input", KERNEL=="event*", ENV{ID_INPUT_JOYSTICK}=="1", ATTRS{id/vendor}=="045e", SYMLINK+="input/couch-pad-%k", TAG+="systemd", ENV{SYSTEMD_USER_WANTS}="couch-pad@%k.service"
    # Steam reads the Elite 2's hidraw node as an Xbox 360 pad and gets no input through xpadneo; without access it uses the evdev node.
    # Steam's rules tag it uaccess, and a removed tag still counts; on a seat with no session, the node gets no ACL
    KERNEL=="hidraw*", KERNELS=="*045E:0B22*", ENV{ID_SEAT}="seat-none"
  '';

  # The couch session makes the pad a mouse itself, outside the games, and
  # wants the Xbox button as it is pressed, not held for a combo
  boot.extraModprobeConfig = "options hid_xpadneo disable_mouse=1 disable_shift_mode=1";

  # Sway reads the couch pad's virtual keyboard itself
  services.keyd.keyboards.default.ids = [ "-0c0c:0001" ];

  # The TV hangs off the GPU's HDMI; the onboard S/PDIF would otherwise win
  services.pipewire.wireplumber.extraConfig."51-hdmi-default"."monitor.alsa.rules" = [{
    matches = [{ "node.name" = "~alsa_output.*hdmi.*"; }];
    actions.update-props."priority.session" = 2000;
  }];

  # Core 3 (CPUs 3 and 11) corrupts scheduler state and crashes the host
  systemd.tmpfiles.rules = [
    "w /sys/devices/system/cpu/cpu3/online - - - - 0"
    "w /sys/devices/system/cpu/cpu11/online - - - - 0"
  ];

  services.hardware.openrgb = {
    enable = true;
    motherboard = "amd";
    server.port = 6742;
  };

  # Apply colors after server is ready (client mode)
  systemd.services.openrgb-colors = {
    description = "Apply OpenRGB colors";
    after = [ "openrgb.service" ];
    requires = [ "openrgb.service" ];
    wantedBy = [ "multi-user.target" ];
    unitConfig = {
      StartLimitIntervalSec = 90;
      StartLimitBurst = 10;
    };
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      # Devices (esp. the Corsair USB HID) enumerate after the server socket is
      # up, so early runs hit "Invalid device ID"; retry until they appear.
      Restart = "on-failure";
      RestartSec = 5;
    };
    path = [ pkgs.openrgb ];
    script = ''
      # Set Corsair zone sizes (resets on power cycle)
      openrgb --client -d 1 -z 0 --mode static --size 30 --color 000000
      openrgb --client -d 1 -z 1 --mode static --size 30 --color 000000
      # Apply colors (Corsair at 50% brightness: 850255->43012B, 330066->1A0033)
      openrgb --client -d 0 --mode static --color 330066
      openrgb --client -d 1 -z 0 --mode direct --color 43012B
      openrgb --client -d 1 -z 1 --mode direct --color 1A0033
    '';
  };

  # SFTP server: chrooted sftp user under ${dataDir}/sftp
  services.openssh = {
    allowSFTP = true;
    extraConfig = ''
      Match User sftp
        AllowAgentForwarding no
        AllowTcpForwarding no
        ChrootDirectory %h
        ForceCommand internal-sftp -u 0002
        PermitTunnel no
        X11Forwarding no
      Match all
    '';
  };

  # WebP and AVIF saved by clients' Firefox; transmission's files may still be seeding
  systemd.paths.webp-convert = {
    wantedBy = [ "multi-user.target" ];
    pathConfig.PathChanged = "${dataDir}/sftp/dnld";
  };
  systemd.services.webp-convert = {
    description = "Convert downloaded WebP and AVIF images to JPEG or PNG";
    startLimitIntervalSec = 0;
    serviceConfig = {
      Type = "oneshot";
      User = "sftp";
      Group = "sftp";
    };
    script = "${pkgs.findutils}/bin/find ${dataDir}/sftp/dnld -maxdepth 1 -type f \\( -iname '*.webp' -o -iname '*.avif' \\) -user sftp -exec ${pkgs.webp-convert}/bin/webp-convert {} +";
  };

  users.users.sftp = {
    isSystemUser = true;
    useDefaultShell = false;
    group = "sftp";
    extraGroups = [ "sshd" "transmission" ];
    home = "${dataDir}/sftp";
    openssh.authorizedKeys.keys = [
      # kari@phone (preferably removed, keep until YubiKey NFC for SFTP is possible)
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPFKfmSYqFE+hXp/P1X8oqcpnUG9cx9ILzk4dqQzlEOC kari@phone"

      # kari@boox
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOliW+jvO3gMcZdwGvaSNlqcA3BWDWL+PM3omgXyWSHZ kari@boox"

      # kari@trezor
      "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIPSvwAIfx+2EYVbr9eC2imb5NJgpn36v6XAeofQjg5BEAAAABHNzaDo= kari@trezor"

      # kari@yubikey
      "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIOdsfK46X5IhxxEy81am6A8YnHo2rcF2qZ75cHOKG7ToAAAACHNzaDprYXJp ssh:kari"
      "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIOcS3prYIi5uC9LxscaKSYzyuF2Sh7f3I5V9s1sCWSc1AAAACXNzaDprYXJpMg== ssh:kari2"
    ];
  };
  users.groups.sftp = { };

  # Connectivity
  networking = {
    hostName = "vladof";
    domain = "${domain}";
    useDHCP = false;
  };
  systemd.network = {
    enable = true;
    wait-online.anyInterface = true;
    links."10-wol" = {
      matchConfig.MACAddress = "d4:5d:64:d1:12:52";
      linkConfig = {
        NamePolicy = "kernel database onboard slot path";
        WakeOnLan = "magic";
      };
    };
    networks = {
      "10-wan" = {
        linkConfig.RequiredForOnline = "routable";
        matchConfig.Name = [ "enp4s0" ];
        # SNAT source for searx container, below DHCP pool (see containers/searx.nix).
        # /32 so it adds no prefix route; host LAN traffic keeps sourcing from the lease.
        address = [ "10.42.0.28/32" ];
        networkConfig = {
          DHCP = "yes";
          IPv6AcceptRA = true;
        };
        dhcpV6Config.DUIDType = "link-layer";
      };
    };
  };

}
