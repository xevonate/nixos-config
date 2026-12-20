{
  config,
  pkgs,
  lib,
  microvm,
  ...
}:
let
  user = "xevonate";
  profiles = import ./profiles.nix;
  netNames = builtins.attrNames (lib.filterAttrs (_: p: p.net) profiles);

  # every networked profile gets its own tap device and /24
  index = name: lib.lists.findFirstIndex (n: n == name) null netNames + 1;
  subnet = name: "10.200.${toString (index name)}";
  mac = name: "02:00:00:00:00:${lib.fixedWidthString 2 "0" (lib.toHexString (index name))}";
  tap = name: "vm-${name}";

  runner =
    name: p:
    (lib.nixosSystem {
      inherit (pkgs.stdenv.hostPlatform) system;
      modules = [
        microvm.nixosModules.microvm
        ({ pkgs, ... }: {
          system.stateVersion = config.system.stateVersion;
          networking.hostName = "vm-${name}";

          microvm = {
            hypervisor = "firecracker";
            inherit (p) vcpu mem;
            socket = "vm.sock"; # relative to the launcher's temporary directory
            volumes = [
              {
                image = "inbox.img"; # created by the launcher, or empty when no files were given
                label = "inbox";
                mountPoint = "/inbox";
                size = 256;
              }
            ];
            interfaces = lib.optional p.net {
              type = "tap";
              id = tap name;
              mac = mac name;
            };
          };

          services.getty.autologinUser = "root";
          environment.systemPackages = p.packages pkgs;
          # firecracker exits when the guest reboots
          environment.shellAliases.poweroff = "reboot";

          networking.useDHCP = false;
          networking.useNetworkd = p.net;
          networking.nameservers = lib.optional p.net "${subnet name}.1";
          systemd.network.networks = lib.optionalAttrs p.net {
            "10-uplink" = {
              matchConfig.MACAddress = mac name;
              address = [ "${subnet name}.2/24" ];
              gateway = [ "${subnet name}.1" ];
            };
          };
        })
      ];
    }).config.microvm.declaredRunner;

  launcher =
    name: p:
    pkgs.writeShellScriptBin "vm-${name}" ''
      # usage: vm-${name} [files...]
      set -eu
      dir=$(mktemp -d "''${TMPDIR:-/tmp}/vm-${name}.XXXXXX")
      trap 'rm -rf "$dir"' EXIT

      if [ $# -gt 0 ]; then
        mkdir "$dir/inbox"
        cp -r -- "$@" "$dir/inbox/"
        size=$(( $(du -sm "$dir/inbox" | cut -f1) + 64 ))
        truncate -s "''${size}M" "$dir/inbox.img"
        ${pkgs.e2fsprogs}/bin/mkfs.ext4 -q -L inbox -d "$dir/inbox" "$dir/inbox.img"
        rm -rf "$dir/inbox"
      fi

      cd "$dir"
      ${runner name p}/bin/microvm-run
    '';
in
{
  assertions = [
    {
      assertion = netNames == [ ] || config.services.dnscrypt-proxy.enable;
      message = "networked microVM profiles take DNS from dnscrypt-proxy (networking module)";
    }
  ];

  users.users.${user}.extraGroups = [ "kvm" ];
  environment.systemPackages = lib.mapAttrsToList launcher profiles;

  # tap devices owned by the user, so firecracker runs without root
  networking.interfaces = lib.listToAttrs (
    map (
      n:
      lib.nameValuePair (tap n) {
        virtual = true;
        virtualType = "tap";
        virtualOwner = user;
        ipv4.addresses = [
          {
            address = "${subnet n}.1";
            prefixLength = 24;
          }
        ];
      }
    ) netNames
  );
  networking.networkmanager.unmanaged = [ "interface-name:vm-*" ];
  networking.nat = {
    enable = netNames != [ ];
    internalInterfaces = map tap netNames;
  };

  # the guest may only reach DNS on the host
  networking.firewall.interfaces = lib.genAttrs (map tap netNames) (_: {
    allowedUDPPorts = [ 53 ];
    allowedTCPPorts = [ 53 ];
  });

  services.dnscrypt-proxy.settings.listen_addresses = map (n: "${subnet n}.1:53") netNames;
  systemd.services.dnscrypt-proxy = {
    wants = map (n: "network-addresses-${tap n}.service") netNames;
    after = map (n: "network-addresses-${tap n}.service") netNames;
  };
}
