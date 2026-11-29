# TonimBoot Nightfall

Nightfall is a dark, mountain-inspired theme for OpenCore's OpenCanopy boot picker. It uses original artwork and neutral icons. It is a theme overlay, not an EFI distribution, bootloader, or macOS installer.

![Nightfall concept preview with two operating system tiles and a mountain skyline](assets/preview.png)

*Illustration. OpenCanopy determines the actual menu layout, available entries and labels.*

## Try it from USB first

1. Start from **your own working OpenCore EFI** and make a full backup. Keep a separate known-good boot option. Use a spare USB test copy rather than modifying your only bootable EFI.
2. Use **OpenCanopy.efi from the same OpenCore release** as your config. If your current picker already works in External mode, reuse its driver, fonts, and labels. Otherwise get the base Resources from [Acidanthera OcBinaryData](https://github.com/acidanthera/OcBinaryData). Keep your existing firmware and graphics quirks.
3. In the USB copy, duplicate **Resources/Image/Acidanthera/GoldenGate** to a new directory named **Resources/Image/Nightfall** under **EFI/OC**, then copy the contents of this repo's **theme/** over that new directory. Do not replace the rest of Resources.
4. In **Misc → Boot**, set **PickerMode** to **External** and **PickerVariant** to **Nightfall**. Set the icon flavour bit in **PickerAttributes** (bit 7, decimal 128), preserving other bits you use. A simple starting value is **144** for pointer control and themed icons; add 1 only if you want per-volume icons to take precedence. Ensure OpenCanopy is enabled under **UEFI → Drivers**.
5. For the behavior shown here, set **ShowPicker = true**, **Timeout = 0**, and **HideAuxiliary = true**. Mark any existing maintenance tools you want behind **Space** as **Auxiliary = true** without disabling them. Stock OpenCanopy reveals auxiliary entries for the current boot only; pressing Space again is not a toggle. The theme cannot control which operating systems OpenCore discovers.
6. For a separate USB test copy, use **LauncherOption = Disabled** to avoid registering it as your default. Validate your edited config with the **ocvalidate** from its matching release. Boot the USB once from your firmware menu. Verify the picker, manual selection, each intended operating system, and access to auxiliary entries before touching the internal EFI. Never reuse someone else's machine-specific config.

## Roll back

Boot from your known-good entry or recovery USB. Restore your backed-up config, or revert the picker variant and other fields you changed. Remove the added **Nightfall** resource directory only after the old picker is working. The overlay does not require changing firmware boot order, Windows Boot Manager, or NVRAM.

## Build or verify the assets

- **macOS build:** Run **bash scripts/build.sh** with Xcode Command Line Tools and Python 3 installed.
- **Any OS:** Run **python3 scripts/package.py** to verify the bundled icons and preview without touching an EFI.

The public variant has original icons in place of platform logos. OpenCore, OpenCanopy, their base resources, drivers, and OS installers are not included. See the [OpenCore documentation and releases](https://github.com/acidanthera/OpenCorePkg).
