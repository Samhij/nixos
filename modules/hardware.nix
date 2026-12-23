{pkgs, ...}: {
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 15;

  boot.loader.limine = {
    enable = true;
    maxGenerations = 10;
  };

  boot.initrd.luks.devices."cryptroot" = {
    device = "/dev/disk/by-uuid/adb3d07d-2b4f-47ea-aa9f-74c3a65954b4";
    allowDiscards = true;
  };

  fileSystems."/".options = ["subvol=@" "compress=zstd" "noatime"];
  fileSystems."/home".options = ["subvol=@home" "compress=zstd" "noatime"];
  fileSystems."/nix".options = ["subvol=@nix" "compress=zstd" "noatime"];
  fileSystems."/var/log".options = ["subvol=@log" "compress=zstd" "noatime"];

  boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.plymouth = {
    enable = true;
    theme = "bgrt";
  };
}
