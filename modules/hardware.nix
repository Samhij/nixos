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

    # Keep the Corsair 2.4 GHz receivers and the USB hubs they sit behind
    # from autosuspending. A suspended hub drops the wireless link until
    # the dongle is unplugged.
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="1b1c", TEST=="power/control", ATTR{power/control}="on"
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="05e3", ATTR{idProduct}=="0608", TEST=="power/control", ATTR{power/control}="on"
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="1a40", ATTR{idProduct}=="0101", TEST=="power/control", ATTR{power/control}="on"

    # The K65 PLUS receiver exposes a phantom joystick node. Keep games and
    # Steam from treating the keyboard dongle as a controller.
    SUBSYSTEM=="input", ATTRS{idVendor}=="1b1c", ATTRS{idProduct}=="2b07", ENV{ID_INPUT_JOYSTICK}=="?*", ENV{ID_INPUT_JOYSTICK}=""
  '';

  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "corsair-k65-reset";
      runtimeInputs = [pkgs.systemd];
      text = ''
        # Polkit allows user sam to start this unit. Do not call sudo here:
        # GUI launchers such as Waybar resolve the non-setuid store binary.
        systemctl start corsair-k65-reset.service
      '';
    })
  ];

  # Software replug of the K65 PLUS receiver. The wireless link can die while
  # the dongle stays enumerated; USB reauthorization recovers it.
  systemd.services.corsair-k65-reset = {
    description = "Reset the Corsair K65 PLUS wireless receiver";
    serviceConfig = {
      Type = "oneshot";
    };
    script = ''
      shopt -s nullglob
      found=0
      for vendor_file in /sys/bus/usb/devices/*/idVendor; do
        devdir="''${vendor_file%/idVendor}"
        vendor="$(cat "$vendor_file")"
        product="$(cat "$devdir/idProduct" 2>/dev/null || true)"
        if [ "$vendor" = "1b1c" ] && [ "$product" = "2b07" ]; then
          echo 0 > "$devdir/authorized"
          sleep 1
          echo 1 > "$devdir/authorized"
          found=1
        fi
      done
      if [ "$found" -eq 0 ]; then
        echo "K65 PLUS receiver not found" >&2
        exit 1
      fi
    '';
  };

  security.sudo.extraRules = [
    {
      users = ["sam"];
      commands = [
        {
          command = "/run/current-system/sw/bin/systemctl start corsair-k65-reset.service";
          options = ["NOPASSWD"];
        }
      ];
    }
  ];

  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.freedesktop.systemd1.manage-units" &&
          action.lookup("unit") == "corsair-k65-reset.service" &&
          subject.user == "sam") {
        return polkit.Result.YES;
      }
    });
  '';

  # udev ADD rules do not rewrite devices that are already plugged in, so
  # force the receivers and their hubs awake after boot and after rebuilds.
  systemd.services.corsair-usb-awake = {
    description = "Keep Corsair wireless receivers and USB hubs awake";
    wantedBy = ["multi-user.target"];
    after = ["systemd-udev-settle.service"];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      shopt -s nullglob
      for vendor_file in /sys/bus/usb/devices/*/idVendor; do
        devdir="''${vendor_file%/idVendor}"
        vendor="$(cat "$vendor_file")"
        product="$(cat "$devdir/idProduct" 2>/dev/null || true)"
        control="$devdir/power/control"
        [ -f "$control" ] || continue
        if [ "$vendor" = "1b1c" ] || { [ "$vendor" = "05e3" ] && [ "$product" = "0608" ]; } || { [ "$vendor" = "1a40" ] && [ "$product" = "0101" ]; }; then
          echo on > "$control"
        fi
      done
    '';
  };
}
