{ pkgs
, lib
, config
, domain
, dataDir
, inputs
, unstable
, ...
}:
let
  # Container configuration
  containerSubnet = "10.23.0";
  containerConfig = lib.mapAttrs
    (_name: service: service // {
      localAddress = "${containerSubnet}.${toString service.lastOctet}";
      hostAddress = "${containerSubnet}.1";
    })
    {
      ollama = {
        addr = "chat.${domain}";
        port = 11444;
        private = true;
        lastOctet = 18;
        uid = 10009;
      };
      radicale = {
        addr = "dav.${domain}";
        port = 5232;
        private = true;
        lastOctet = 17;
        uid = 10008;
      };
      transmission = {
        addr = "torrent.${domain}";
        port = 9091;
        private = true;
        lastOctet = 12;
        uid = 10003;
      };
      vaultwarden = {
        addr = "vault.${domain}";
        port = 8222;
        private = true;
        lastOctet = 11;
        uid = 10002;
      };
      plex = {
        addr = "plex.${domain}";
        port = 32400;
        private = true;
        lastOctet = 14;
        uid = 10005;
      };
      molesk = {
        addr = "blog.${domain}";
        port = 54783;
        private = false;
        lastOctet = 15;
        uid = 10006;
      };
      kavita = {
        addr = "lib.${domain}";
        port = 37600;
        private = true;
        lastOctet = 10;
        uid = 10001;
      };
      searx = {
        addr = "search.${domain}";
        port = 7777;
        private = true;
        lastOctet = 13;
        uid = 10004;
      };
      ntfy = {
        addr = "ntfy.${domain}";
        port = 44912;
        private = true;
        lastOctet = 19;
        uid = 10010;
      };
      matrix = rec {
        addr = "matrix.${domain}";
        livekitServiceUrl = "https://${addr}/livekit/jwt";
        port = 6167;
        private = false;
        lastOctet = 20;
        uid = 10011;
      };
      kaloriina = {
        addr = "health.${domain}";
        port = 46667;
        private = true;
        lastOctet = 21;
        uid = 10012;
      };
      atuin = {
        addr = "atuin.${domain}";
        port = 8888;
        private = true;
        lastOctet = 22;
        uid = 10013;
      };
    };

  # Service configuration
  serviceConfig = {
    home-assistant = {
      addr = "home.${domain}";
      port = 8123;
      private = true;
    };
  };

  # Filter for public and private services
  publicServices = lib.filterAttrs (_: service: !service.private) containerConfig;
  privateServices = lib.filterAttrs (_: service: service.private) containerConfig;

  # Filter host services by public/private
  privateHostServices = lib.filterAttrs (_: service: service.private) serviceConfig;

  # CA + server cert hierarchy for private services
  caCertPem = ./certs/ca-cert.pem;
  serverCertPem = ./certs/server-cert.pem;
  serverCertKey = config.age.secrets.server-key.path;

  # Generate DER format of CA cert for Android
  caCertDer = pkgs.runCommand "ca-cert-der"
    {
      buildInputs = [ pkgs.openssl ];
    } ''
    openssl x509 -in ${caCertPem} -outform DER -out $out
  '';

  # Generate index page
  indexPage = import ./index.nix { inherit pkgs lib domain containerConfig serviceConfig; };

  # Matrix .well-known delegation payloads
  wellKnownServer = builtins.toJSON { "m.server" = "matrix.${domain}:443"; };
  wellKnownClient = builtins.toJSON {
    "m.homeserver".base_url = "https://matrix.${domain}";
    "org.matrix.msc4143.rtc_foci" = [{ type = "livekit"; livekit_service_url = containerConfig.matrix.livekitServiceUrl; }];
  };

  jwtPort = 7882;
  rtc = { tcp_port = 7881; port_range_start = 50100; port_range_end = 50200; };
  # Shared by the two services only, so each boot makes a new one
  livekitKey = "/run/livekit-key/key";

  # Element web pre-configured for our homeserver
  elementWeb = pkgs.element-web.override {
    conf = {
      default_server_config."m.homeserver" = {
        base_url = "https://matrix.${domain}";
        server_name = domain;
      };
      brand = "matrix-${domain}";
      disable_custom_urls = true;
      disable_guests = true;
    };
  };

  # WAN listener ports, only public sites bind them
  wanHttpPort = 8880;
  wanHttpsPort = 8443;

  # Public sites by hostname, bound on :443 and on the WAN listener port
  publicSiteConfig =
    lib.mapAttrs'
      (_name: service: {
        name = service.addr;
        value = ''
          reverse_proxy http://${service.localAddress}:${toString service.port}
        '';
      })
      publicServices
    // {
      "${containerConfig.matrix.addr}" = with containerConfig.matrix; ''
        handle_path /livekit/jwt/* {
          reverse_proxy 127.0.0.1:${toString jwtPort}
        }
        handle_path /livekit/sfu/* {
          reverse_proxy 127.0.0.1:${toString config.services.livekit.settings.port}
        }
        handle {
          reverse_proxy http://${localAddress}:${toString port}
        }
      '';
      # Element web client
      "element.${domain}" = ''
        root * ${elementWeb}
        file_server
      '';
      # Bare-domain Matrix .well-known delegation
      "${domain}" = ''
        handle /.well-known/matrix/server {
          header Content-Type application/json
          respond `${wellKnownServer}` 200
        }
        handle /.well-known/matrix/client {
          header Content-Type application/json
          header Access-Control-Allow-Origin *
          respond `${wellKnownClient}` 200
        }
        handle {
          redir https://index.${domain}{uri} permanent
        }
      '';
    };

  publicVirtualHosts = lib.concatMapAttrs
    (host: extraConfig: {
      "${host}" = { useACMEHost = host; inherit extraConfig; };
      "${host}:${toString wanHttpsPort}" = { useACMEHost = host; inherit extraConfig; };
    })
    publicSiteConfig;
in
{
  imports = [
    (import ./containers { inherit pkgs lib config domain dataDir containerConfig containerSubnet inputs unstable; })
    (import ./home-assistant { inherit dataDir; haConfig = serviceConfig.home-assistant; })
    (import ./harmonia.nix { inherit config; })
    ./music.nix
  ];

  services.monitoring = {
    enable = true;
    server = {
      enable = true;
      grafana.enable = false;
      extraExporters.kaakkuri = "10.42.0.25:9100";
    };
  };

  # Reverse proxy
  services.caddy = {
    enable = true;
    virtualHosts =
      # Public services with ACME certs
      publicVirtualHosts
      # Private services with self-signed certs, :443 only
      // lib.mapAttrs'
        (_name: service: {
          name = service.addr;
          value = {
            extraConfig = ''
              tls ${serverCertPem} ${serverCertKey}
              reverse_proxy http://${service.localAddress}:${toString service.port}
            '';
          };
        })
        privateServices
      # Private host services with self-signed certs
      // lib.mapAttrs'
        (_name: service: {
          name = service.addr;
          value = {
            extraConfig = ''
              tls ${serverCertPem} ${serverCertKey}
              reverse_proxy http://127.0.0.1:${toString service.port}
            '';
          };
        })
        privateHostServices
      // {
        "index.${domain}" = {
          extraConfig = ''
            tls ${serverCertPem} ${serverCertKey}
            root * ${indexPage}
            file_server
          '';
        };
        # Serve the self-signed cert for easy download on any device
        "cert.${domain}" = {
          extraConfig = ''
            tls ${serverCertPem} ${serverCertKey}
            rewrite * /${domain}.cer
            root * ${pkgs.linkFarm "cert-download" [{ name = "${domain}.cer"; path = caCertDer; }]}
            header Content-Disposition "attachment; filename=${domain}.cer"
            file_server
          '';
        };
        # WAN plain-HTTP listener, host-agnostic so private names stay hidden
        "http://:${toString wanHttpPort}" = {
          extraConfig = ''
            redir https://{host}{uri} permanent
          '';
        };
        # WAN HTTPS catch-all, unknown hosts get nothing instead of an empty 200
        "https://:${toString wanHttpsPort}" = {
          extraConfig = ''
            tls ${serverCertPem} ${serverCertKey}
            abort
          '';
        };
      };
  };
  users.users.caddy.extraGroups = [ "acme" ];

  services.livekit = {
    enable = true;
    keyFile = livekitKey;
    # Reached from the home network and the VPN only, at the host's own
    # address; the containers' bridges are no route for a phone
    settings.rtc = rtc // { node_ip = "10.42.0.8"; interfaces.includes = [ "enp4s0" ]; };
  };
  services.lk-jwt-service = {
    enable = true;
    package = unstable.lk-jwt-service;
    keyFile = livekitKey;
    port = jwtPort;
    livekitUrl = "wss://${containerConfig.matrix.addr}/livekit/sfu";
  };
  systemd.services = {
    # Users of other homeservers may join a call but not start one
    lk-jwt-service.environment.LIVEKIT_FULL_ACCESS_HOMESERVERS = domain;
    livekit-key = {
      description = "Key shared by LiveKit and lk-jwt-service";
      requiredBy = [ "livekit.service" "lk-jwt-service.service" ];
      before = [ "livekit.service" "lk-jwt-service.service" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        RuntimeDirectory = "livekit-key";
        RuntimeDirectoryMode = "0700";
        UMask = "0077";
      };
      script = ''
        echo "lk-jwt-service: $(od -An -tx1 -N32 /dev/urandom | tr -d ' \n')" > ${livekitKey}
      '';
    };
  };

  # TLS/SSL certificates
  security.acme = {
    acceptTerms = true;
    defaults = {
      email = "jesse@ponkila.com";
      dnsProvider = "cloudflare";
      credentialFiles = {
        CF_DNS_API_TOKEN_FILE = config.age.secrets.acme-cf-dns-token.path;
      };
      reloadServices = [ "caddy.service" ];
    };
    certs =
      # ACME certs from Let's Encrypt
      lib.mapAttrs'
        (_name: service: {
          name = service.addr;
          value = { };
        })
        publicServices
      // {
        # Matrix web + bare-domain delegation
        "element.${domain}" = { };
        "${domain}" = { };
      };
  };

  # Ensure proper ACME certificate permissions
  systemd.tmpfiles.rules = [
    "Z /var/lib/acme 0755 acme acme - -"
  ];

  # Firewall
  networking.firewall = {
    enable = true;
    allowedTCPPorts =
      lib.mapAttrsToList (_name: service: service.port) publicServices
      ++ [
        80
        443
        wanHttpPort # WAN HTTP
        wanHttpsPort # WAN HTTPS
        rtc.tcp_port # LiveKit media
      ];
    allowedUDPPortRanges = [{ from = rtc.port_range_start; to = rtc.port_range_end; }];
  };

  # Secrets
  age.secrets = {
    # Owner, not group: caddy is in the acme group to read issued certs
    "acme-cf-dns-token" = {
      rekeyFile = ../secrets/acme-cf-dns-token.age;
      owner = "acme";
      mode = "400";
    };
    "server-key" = {
      rekeyFile = ../secrets/server-key.age;
      owner = "caddy";
      mode = "400";
    };
  };
}
