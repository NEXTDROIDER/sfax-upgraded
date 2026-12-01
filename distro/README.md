# NextDroid Linux

Debian Live (amd64) image with NetworkManager, Wi-Fi firmware, `dialog`, and the `wifi-menu` helper.

## Build

Push to GitHub or run **Actions → Build NextDroid Linux → Run workflow**. The workflow builds a bootable hybrid ISO and publishes it as the `nextdroid-linux-iso` artifact.

## Wi-Fi

Boot the live system, open a terminal, and run:

```sh
wifi-menu
```

The menu scans for visible SSIDs, asks for the network security mode (WPA3-Personal, WPA2-Personal, or open), then asks for a password when required and creates a NetworkManager connection profile.

The selected security mode must match the access point. WPA3 requires adapter/driver support for SAE. Open networks do not use a password. The helper is for networks you own or are authorized to use.

## Notes

- This first image is a text-mode Debian Live system, not a full desktop environment.
- The live system needs a supported Wi-Fi adapter and firmware. The included firmware packages cover many common adapters, but not every device.
- GitHub Actions builds the ISO; it does not host a permanent Linux computer.
