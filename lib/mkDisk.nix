{ cfg, lib, ... }:
let
  d = cfg.disko;
  vg = "${cfg.name}-nixos";
in
{
  disko.devices = {
    disk.${cfg.name} = {
      type = "disk";
      # GRUB (BIOS) instaluje się na ten dysk, więc ścieżka musi być prawdziwa
      device = d.device or (throw "${cfg.name}: ustaw disko.device = \"/dev/disk/by-id/...\"");
      content = {
        type = "gpt";
        partitions = {
          # GRUB w trybie BIOS na dysku GPT potrzebuje tej partycji;
          # disko widzi EF02 i sam ustawia boot.loader.grub.devices na ten dysk
          bios = {
            size = "1M";
            type = "EF02";
          };
          ESP = {
            size = "512M";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };
          lvm = {
            size = "100%";
            content = {
              type = "lvm_pv";
              inherit vg;
            };
          };
        };
      };
    };

    lvm_vg.${vg} = {
      type = "lvm_vg";
      lvs =
        # swap tylko gdy host poda swapSize (lvcreate nie utworzy woluminu 0G)
        lib.optionalAttrs (d ? swapSize) {
          swap = {
            size = d.swapSize;
            content.type = "swap";
          };
        }
        // {
          home = {
            size = d.homeSize or "45%VG";
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/home";
            };
          };
          root = {
            size = "100%FREE";
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/";
            };
          };
        };
    };
  };
}
