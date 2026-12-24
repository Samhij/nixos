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

  # Waybar reads Corsair Slipstream battery from the vendor HID command
  # interface (USB interface 1). Match ENV properties from usb_id: udev
  # parent keys such as KERNELS and ATTRS must come from one parent.
  services.udev.extraRules = ''
    SUBSYSTEM=="hidraw", ENV{ID_VENDOR_ID}=="1b1c", ENV{ID_MODEL_ID}=="1bdc", ENV{ID_USB_INTERFACE_NUM}=="01", GROUP="users", MODE="0660", TAG+="uaccess"
    SUBSYSTEM=="hidraw", ENV{ID_VENDOR_ID}=="1b1c", ENV{ID_MODEL_ID}=="2b07", ENV{ID_USB_INTERFACE_NUM}=="01", GROUP="users", MODE="0660", TAG+="uaccess"
  '';
}
