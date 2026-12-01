{
  Services = [
    # Self-Hosted
    { name = "Netboot"; url = "http://10.42.0.1:52080/"; }
    { name = "Home Assistant"; url = "https://home.coditon.com/nixos-lovelace/0"; }
    { name = "Radicale"; url = "https://dav.coditon.com/"; }
    { name = "Plex"; url = "https://plex.coditon.com"; }
    { name = "Torrent"; url = "https://torrent.coditon.com"; }
    { name = "Ollama"; url = "https://chat.coditon.com/"; }
    { name = "Blog"; url = "https://blog.coditon.com"; }
    { name = "Index"; url = "https://index.coditon.com"; }
    { name = "Vaultwarden"; url = "https://vault.coditon.com"; }
    { name = "Kavita"; url = "https://lib.coditon.com"; }
    { name = "Health"; url = "https://health.coditon.com"; }
    { name = "Search"; url = "https://search.coditon.com"; }
    { name = "ntfy"; url = "https://ntfy.coditon.com"; }
    { name = "Cert"; url = "https://cert.coditon.com"; }

    # Email
    { name = "Outlook"; url = "https://outlook.live.com/mail"; }
    { name = "Protonmail"; url = "https://account.proton.me/mail"; }
    { name = "Gmail"; url = "https://mail.google.com/"; }

    # Communication
    { name = "WhatsApp"; url = "https://web.whatsapp.com/"; }
    { name = "Discord"; url = "https://discord.com/app"; }
    { name = "Telegram"; url = "https://web.telegram.org/"; }
    { name = "Element"; url = "https://element.coditon.com/"; }
    { name = "Slack"; url = "https://app.slack.com/"; }

    # Social
    { name = "X"; url = "https://x.com/"; }
    { name = "Instagram"; url = "https://www.instagram.com/"; }

    # Cloud & Infrastructure
    { name = "Cloudflare"; url = "https://dash.cloudflare.com/"; }
    { name = "Hetzner"; url = "https://console.hetzner.cloud"; }
    { name = "Hostinger"; url = "https://www.hostinger.com/"; }
    { name = "Spaceship"; url = "https://www.spaceship.com/"; }
    { name = "Domaincompare"; url = "https://www.domaincompare.io/"; }
    { name = "GoDaddy"; url = "https://www.godaddy.com/"; }
    { name = "Stripe"; url = "https://dashboard.stripe.com/"; }

    # Google
    { name = "Drive"; url = "https://drive.google.com/"; }
    { name = "Calendar"; url = "https://calendar.google.com/"; }
    { name = "Cloud Console"; url = "https://console.cloud.google.com/"; }
    { name = "Admin"; url = "https://admin.google.com/"; }
    { name = "Gemini"; url = "https://gemini.google.com/"; }
    { name = "Maps"; url = "https://www.google.com/maps"; }
  ];

  Development = [
    # Git
    { name = "GitHub"; url = "https://github.com/"; }
    { name = "GitLab"; url = "https://gitlab.com/"; }

    # Nix
    { name = "Nix Built-in Functions"; url = "https://nixos.org/manual/nix/unstable/language/builtins.html"; }
    { name = "Nix Data Types"; url = "https://nixos.org/manual/nix/unstable/language/types"; }
    { name = "Nix Operators"; url = "https://nixos.org/manual/nix/unstable/language/operators.html"; }
    { name = "lib.attrsets"; url = "https://nixos.org/manual/nixpkgs/unstable/#sec-functions-library-attrsets"; }
    { name = "NixOS Search Options"; url = "https://search.nixos.org/options?"; }
    { name = "NixOS Search Packages"; url = "https://search.nixos.org/packages?"; }
    { name = "Nixpkgs Issues"; url = "https://github.com/NixOS/nixpkgs/issues"; }
    { name = "Home Manager Search"; url = "https://home-manager-options.extranix.com/"; }
    { name = "NixOS Wiki"; url = "https://nixos.wiki/"; }
    { name = "Flake Parts"; url = "https://flake.parts/"; }
    { name = "Nixvim docs"; url = "https://nix-community.github.io/nixvim/"; }
    { name = "Nix & Nixpkgs Functions"; url = "https://teu5us.github.io/nix-lib.html"; }
    { name = "Zero to Nix"; url = "https://zero-to-nix.com/"; }

    # Documentation
    { name = "Kernel Config Search"; url = "https://www.kernelconfig.io/index.html"; }
    { name = "Vimium"; url = "https://vimium.github.io/"; }
    { name = "Vim Cheat Sheet"; url = "https://vim.rtorr.com/"; }
    { name = "Kea DHCP"; url = "https://kea.readthedocs.io/en/kea-2.2.0/arm/dhcp4-srv.html"; }
    { name = "Hyprland"; url = "https://wiki.hyprland.org/"; }
    { name = "Waybar"; url = "https://github.com/Alexays/Waybar/wiki"; }
    { name = "iPXE"; url = "https://ipxe.org/docs"; }
    { name = "Bash Reference Manual"; url = "https://www.gnu.org/software/bash/manual/html_node/index.html#SEC_Contents"; }
    { name = "rEFInd Boot Manager"; url = "http://www.rodsbooks.com/refind/index.html"; }
    { name = "git-send-email.io"; url = "https://git-send-email.io/"; }
    { name = "lore.kernel.org"; url = "https://lore.kernel.org/"; }
    { name = "CommandLineFu"; url = "https://www.commandlinefu.com/"; }
    { name = "ExplainShell"; url = "https://explainshell.com/"; }

    # DevOps
    { name = "System Initiative"; url = "https://www.systeminit.com/"; }
    { name = "Radicle"; url = "https://radicle.xyz/"; }
    { name = "Oxide Computer"; url = "https://oxide.computer/"; }
    { name = "Netdata"; url = "https://www.netdata.cloud/"; }
    { name = "Pulumi"; url = "https://www.pulumi.com/"; }
    { name = "Doppler"; url = "https://www.doppler.com/"; }
    { name = "n8n"; url = "https://n8n.io/"; }
    { name = "RunPod"; url = "https://www.runpod.io/"; }
    { name = "Sentry"; url = "https://sentry.io/"; }
    { name = "SonarCloud"; url = "https://sonarcloud.io/"; }

    # Rust
    { name = "Crates.io"; url = "https://crates.io/"; }
    { name = "Rust Language Cheat Sheet"; url = "https://cheats.rs/"; }
    { name = "Learn Rust"; url = "https://www.rust-lang.org/learn"; }

    # Security
    { name = "Exploit-DB"; url = "https://www.exploit-db.com/"; }
    { name = "Have I Been Pwned"; url = "https://haveibeenpwned.com/"; }
  ];

  Media = [
    # Torrents
    { name = "TorrentDay"; url = "https://www.torrentday.com/t"; }
    { name = "Nyaa"; url = "https://nyaa.si/"; }
    { name = "rutracker"; url = "https://rutracker.org/forum/index.php"; }
    { name = "YIFY 1"; url = "https://yts.bz/"; }
    { name = "YIFY 2"; url = "https://yts.gg/"; }
    { name = "YIFY 3"; url = "https://yts.lt/"; }
    { name = "FitGirl Repacks"; url = "https://fitgirl-repacks.site"; }
    { name = "1337x"; url = "https://1337x.to/"; }
    { name = "NAPALM FTP Indexer"; url = "https://www.searchftps.net/"; }
    { name = "Mobilism"; url = "https://forum.mobilism.org/"; }
    { name = "Myrient"; url = "https://myrient.erista.me/files/"; }
    { name = "Minerva Archive"; url = "https://minerva-archive.org/"; }
    { name = "3DS Hacks Guide"; url = "https://3ds.hacks.guide/get-started.html"; }

    # Videos & Streaming
    { name = "YouTube"; url = "https://www.youtube.com/feed/subscriptions"; }
    { name = "YouTube Music"; url = "https://music.youtube.com/"; }
    { name = "TVkaista"; url = "https://www.tvkaista.org/"; }
    { name = "Twitch"; url = "https://www.twitch.tv/"; }
    { name = "Kick"; url = "https://kick.com/"; }
    { name = "Patreon"; url = "https://www.patreon.com/home"; }

    # Games
    { name = "G2A"; url = "https://www.g2a.com/"; }
    { name = "Steam"; url = "https://store.steampowered.com/"; }
    { name = "SteamDB"; url = "https://steamdb.info/sales/"; }
    { name = "Zophar"; url = "https://www.zophar.net/"; }

    # Literature
    { name = "Sci-Hub 1"; url = "https://sci-hub.ru/"; }
    { name = "Sci-Hub 2"; url = "https://sci-hub.st/"; }
    { name = "Sci-Hub 3"; url = "https://sci-hub.su/"; }
    { name = "Anna's Archive 1"; url = "https://annas-archive.gl/"; }
    { name = "Anna's Archive 2"; url = "https://annas-archive.pk/"; }
    { name = "Anna's Archive 3"; url = "https://annas-archive.gd/"; }
    { name = "Internet Archive"; url = "https://archive.org/"; }
    { name = "ResearchGate"; url = "https://www.researchgate.net/"; }
    { name = "Google Scholar"; url = "https://scholar.google.com/"; }
    { name = "Kansalliskirjasto"; url = "https://digi.kansalliskirjasto.fi/etusivu"; }

    # Anime
    { name = "MAL"; url = "https://myanimelist.net/"; }
    { name = "EverythingMoe"; url = "https://everythingmoe.com/"; }

    # Fun
    { name = "xkcd"; url = "https://xkcd.com/"; }
    { name = "Radio Garden"; url = "https://radio.garden/"; }
  ];

  Tools = [
    # Collab
    { name = "Notion"; url = "https://www.notion.com/"; }
    { name = "Miro"; url = "https://miro.com"; }
    { name = "Linear"; url = "https://linear.app/"; }
    { name = "HubSpot"; url = "https://www.hubspot.com/"; }

    # Privacy
    { name = "Mullvad"; url = "https://mullvad.net/"; }
    { name = "Temp-num"; url = "https://quackr.io/temporary-numbers"; }
    { name = "Temp-mail"; url = "https://temp-mail.org/en/"; }

    # Design & Creative
    { name = "Excalidraw"; url = "https://excalidraw.com/"; }
    { name = "FIGlet"; url = "https://patorjk.com/software/taag"; }
    { name = "Favicon.io"; url = "https://favicon.io/"; }
    { name = "Font Awesome"; url = "https://fontawesome.com/icons"; }
    { name = "Tech Icons"; url = "https://techicons.dev/"; }
    { name = "Nerdfonts Symbols"; url = "https://www.nerdfonts.com/cheat-sheet"; }

    # Music
    { name = "Metronome"; url = "https://metronom.us/en/"; }
    { name = "Guitar Scale"; url = "https://guitarscale.org/bass/index.html"; }
    { name = "Tap Tempo"; url = "https://taptempo.io/"; }
    { name = "MusMath"; url = "https://www.musmath.com/tools/scale-lookup/bass-guitar"; }
    { name = "Backing Tracks"; url = "https://www.youtube.com/@BackingTracksForBass/videos"; }
    { name = "F# Minor"; url = "https://www.youtube.com/watch?v=hLjhM-S4B3o"; }
    { name = "D Dorian"; url = "https://www.youtube.com/watch?v=z75ZVfpPaZk"; }
    { name = "63 BPM"; url = "https://www.youtube.com/watch?v=GhM_MJEB7e0"; }
    { name = "65 BPM"; url = "https://www.youtube.com/watch?v=RNvxvwc0cWQ"; }
    { name = "75 BPM"; url = "https://www.youtube.com/watch?v=r3xzzBis9RI"; }
    { name = "80 BPM"; url = "https://www.youtube.com/watch?v=2fqzbwsy4nA"; }
    { name = "85 BPM"; url = "https://www.youtube.com/watch?v=yamlK-3d-XM"; }
    { name = "95 BPM"; url = "https://www.youtube.com/watch?v=OK1bcvAad4U"; }
    { name = "105 BPM"; url = "https://www.youtube.com/watch?v=jtRSVeqbOlQ"; }
    { name = "115 BPM"; url = "https://www.youtube.com/watch?v=m4EQFgC3k_M"; }
    { name = "125 BPM"; url = "https://www.youtube.com/watch?v=qO4qlPJi8Ic"; }
    { name = "135 BPM"; url = "https://www.youtube.com/watch?v=2INSl9YzMB4"; }
    { name = "145 BPM"; url = "https://www.youtube.com/watch?v=-2ubWypOT98"; }
    { name = "155 BPM"; url = "https://www.youtube.com/watch?v=qRXkX-fEbEA"; }
    { name = "165 BPM"; url = "https://www.youtube.com/watch?v=5-nrgYle0EY"; }

    # AI
    { name = "ChatGPT"; url = "https://chat.openai.com/?model=gpt-4o"; }
    { name = "Claude"; url = "https://claude.ai/"; }
    { name = "Microsoft Copilot"; url = "https://copilot.microsoft.com/"; }
    { name = "Grok"; url = "https://grok.com/"; }
    { name = "HuggingFace"; url = "https://huggingface.co/models"; }
    { name = "Ollama"; url = "https://ollama.com/library"; }

    # Utilities
    { name = "APKCombo"; url = "https://apkcombo.com/downloader/"; }
    { name = "DocHub"; url = "https://dochub.com/"; }
    { name = "DeepL"; url = "https://www.deepl.com/translator"; }
    { name = "Google Translate"; url = "https://translate.google.com/"; }
    { name = "CroxyProxy"; url = "https://www.croxyproxy.com/"; }
    { name = "MD to PDF Converter"; url = "https://cloudconvert.com/md-to-pdf"; }
    { name = "MyTime"; url = "https://mytime.io/"; }
    { name = "Word2Markdown"; url = "https://word2md.com/"; }

    # Travel
    { name = "Skyscanner"; url = "https://www.skyscanner.fi/lennot"; }
    { name = "Google Flights"; url = "https://www.google.com/travel/flights"; }
    { name = "Momondo"; url = "https://www.momondo.fi/"; }
    { name = "Finnair"; url = "https://www.finnair.com/"; }
    { name = "Norwegian"; url = "https://www.norwegian.com/"; }
    { name = "SAS"; url = "https://www.flysas.com/"; }
    { name = "Ryanair"; url = "https://www.ryanair.com/"; }
  ];

  Finance = [
    # Banking & Money
    { name = "Wise"; url = "https://wise.com/"; }
    { name = "Danske Bank"; url = "https://danskebank.com/"; }
    { name = "OP"; url = "https://www.op.fi/"; }
    { name = "Rotki"; url = "https://rotki.com/"; }

    # Bills & Utilities
    { name = "DNA"; url = "https://www.dna.fi/"; }
    { name = "Oomi"; url = "https://oomi.fi/"; }
    { name = "Vero"; url = "https://vero.fi"; }

    # Markets
    { name = "FinViz Map"; url = "https://finviz.com/map.ashx?t=sec"; }

    # Shopping
    { name = "Amazon"; url = "https://www.amazon.de/"; }
    { name = "AliExpress"; url = "https://www.aliexpress.com/"; }
    { name = "Crucial"; url = "https://www.crucial.com/"; }
    { name = "Verkkokauppa"; url = "https://www.verkkokauppa.com/fi/etusivu"; }
    { name = "Jimms"; url = "https://www.jimms.fi/"; }
    { name = "Ebay"; url = "https://www.ebay.com/"; }
    { name = "n-o-d-e"; url = "https://n-o-d-e.shop/"; }
    { name = "Proshop"; url = "https://www.proshop.fi/"; }
    { name = "Zalando"; url = "https://www.zalando.fi/"; }
    { name = "IKEA"; url = "https://www.ikea.com/fi/fi/"; }
    { name = "Wolt"; url = "https://wolt.com/fi/discovery"; }
    { name = "Revolutionrace"; url = "https://www.revolutionrace.eu/"; }
    { name = "Cotopaxi"; url = "https://eu.cotopaxi.com/en"; }
    { name = "Disks & Storage"; url = "https://diskprices.com/?locale=de&condition=new&disk_types=internal_hdd"; }
    { name = "RAM Sticks"; url = "https://ramstickprices.com/"; }
    { name = "Superdry"; url = "https://www.superdry.fi/"; }
    { name = "Kava Europe"; url = "https://kavaeurope.eu/"; }

    # Crypto Exchanges
    { name = "Binance"; url = "https://www.binance.com/en"; }
    { name = "Coinbase"; url = "https://www.coinbase.com/home"; }
    { name = "CoinMarketCap"; url = "https://coinmarketcap.com/"; }

    # Block Explorers
    { name = "BscScan"; url = "https://bscscan.com/"; }
    { name = "BtcScan"; url = "https://btcscan.org/"; }
    { name = "EtherScan"; url = "https://etherscan.io/"; }

    # Ethereum
    { name = "Client Diversity"; url = "https://clientdiversity.org/"; }
    { name = "Prysm CLI"; url = "https://docs.prylabs.network/docs/prysm-usage/parameters"; }
    { name = "Reth CLI"; url = "https://reth.rs/cli/reth/node"; }
    { name = "Nimbus CLI"; url = "https://nimbus.guide/options.html"; }
    { name = "Teku CLI"; url = "https://docs.teku.consensys.io/reference/cli"; }
    { name = "Lighthouse CLI"; url = "https://lighthouse-book.sigmaprime.io/help_bn.html"; }
    { name = "MEV-Boost CLI"; url = "https://github.com/flashbots/mev-boost#mev-boost-cli-arguments"; }
    { name = "Besu CLI"; url = "https://besu.hyperledger.org/public-networks/reference/cli/options"; }
    { name = "Nethermind CLI"; url = "https://docs.nethermind.io/fundamentals/configuration#basic-command-line-options"; }
    { name = "Geth CLI"; url = "https://geth.ethereum.org/docs/fundamentals/command-line-options"; }
    { name = "Erigon CLI"; url = "https://github.com/erigontech/erigon#readme"; }
    { name = "SSV node"; url = "https://docs.ssv.network/run-a-node/operator-node/installation#create-configuration-file"; }
  ];

  Information = [
    # News
    { name = "Media Bias Chart"; url = "https://app.adfontesmedia.com/chart/interactive"; }
    { name = "Reuters"; url = "https://www.reuters.com/"; }
    { name = "AP"; url = "https://apnews.com/"; }
    { name = "WSJ"; url = "https://www.wsj.com/"; }
    { name = "BBC"; url = "https://www.bbc.com/"; }

    # Forums
    { name = "Hacker News"; url = "https://news.ycombinator.com/news"; }
    { name = "Lobsters"; url = "https://lobste.rs/"; }
    { name = "Ylilauta"; url = "https://ylilauta.org/"; }
    { name = "4chan"; url = "https://www.4chan.org/"; }
    { name = "2ch"; url = "https://2ch.hk/"; }

    # Reference
    { name = "Cambridge Dictionary"; url = "https://dictionary.cambridge.org/dictionary/"; }

    # Space Weather
    { name = "SpaceWeatherLive"; url = "https://www.spaceweatherlive.com/"; }
    { name = "WSA-Enlil"; url = "https://www.swpc.noaa.gov/products/wsa-enlil-solar-wind-prediction"; }
    { name = "SDO"; url = "https://sdo.gsfc.nasa.gov/data/"; }
    { name = "Downdetector"; url = "https://downdetector.com/"; }
    { name = "GitHub Status"; url = "https://www.githubstatus.com/"; }
    { name = "Claude Status"; url = "https://status.anthropic.com/"; }

    # Weather
    { name = "Foreca"; url = "https://www.foreca.fi/Finland/Oulu"; }

    # Search
    { name = "Qwant"; url = "https://www.qwant.com/"; }
  ];
}
