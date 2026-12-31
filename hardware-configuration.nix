{ config, lib, ... }:

{
  boot.initrd.availableKernelModules = [
    "ahci"
    "ehci_pci"
    "uhci_hcd"
    "usbhid"
    "usb_storage"
    "sd_mod"
  ];
  boot.kernelModules = [ "kvm-intel" ];

  hardware.cpu.intel.updateMicrocode =
    lib.mkDefault config.hardware.enableRedistributableFirmware;
}
