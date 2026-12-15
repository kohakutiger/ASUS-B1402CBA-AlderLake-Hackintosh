# ASUS ExpertBook B1402CBA — Alder Lake-U Hackintosh (macOS Tahoe 26.7.3)

OpenCore EFI and custom driver patches for **ASUS ExpertBook B1402CBA** (Intel Core i5-1235U, Intel UHD Graphics `8086:4628`) running **macOS Tahoe 26.7.3 (`25G342`)** with native **Metal 2** iGPU acceleration, true **S0i3.0 Deep Idle** sleep, **native HDMI video & audio**, **native GPIO Precision Touchpad**, **Touch ID (`FocalTech FT9349 ESS`)**, **Realtek ALC256** audio, and **Intel Wi-Fi + AirDrop / Instant Hotspot**.

> [!IMPORTANT]
> **SMBIOS credentials are blanked** (`SystemSerialNumber`, `MLB`, `SystemUUID`, and `ROM`). Generate your own `MacBookPro16,2` values with [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) before booting or signing in to Apple services.

---

## System Specifications

| Component | Hardware |
| --- | --- |
| **Model** | ASUS ExpertBook B1402CBA (`1043:15C3`) |
| **CPU** | Intel Core i5-1235U (Alder Lake-U, 2P + 8E, 12 Threads) |
| **iGPU** | Intel UHD Graphics (`8086:4628`, rev `0x0C`, Display 13, 1536 MB VRAM, Metal 2) |
| **Internal Display** | 14.0" 1920×1080 60 Hz eDP (Innolux `N140HGA-EA1`, 8-bit) |
| **RAM** | 8 GB DDR4-3200 |
| **NVMe SSD** | 512 GB Micron 2400 NVMe (`1344:5413`) |
| **Audio** | Realtek ALC256 (`10EC:0256` on Intel PCH HDA `8086:51C8`) + Intel Display Audio (`8086:281C`) |
| **Wi-Fi / Bluetooth** | Intel CNVi AX201/AX211 (`8086:51F0`) |
| **Ethernet** | Intel I219 (`8086:1A1F`) |
| **Touchpad** | ASUS `ASUF1300` I2C4 Precision Touchpad (`8086:51C5`, `INTC1055`, `gpioPin = 175`) |
| **Fingerprint Sensor** | FocalTech `FT9349` ESS (`2808:A959`, USB Match-on-Chip, 10 hardware slots) |
| **Bootloader** | OpenCore `1.0.9` ([lzhoang2801 fork](https://github.com/lzhoang2801/OpenCorePkg), `REL-109-2026-11-10` with hybrid CPU AMP fix) |
| **SMBIOS** | `MacBookPro16,2` |
| **macOS** | macOS Tahoe `26.7.3` (`25G342`) |

---

## Status Overview

### Working
- **Intel UHD Graphics (`8086:4628`)**: Full Metal 2 acceleration, brightness control, hardware HEVC decode (`TGLVA`) via patched [WhateverXe 0.9.0](https://github.com/kohakutiger/WhateverXe/tree/fix/4628-s0ix-sleep-0.9.0) + WhateverXe Graphics `0.4.6` (signed & trusted via `AMFIAnchor` — AMFI stays enabled).
- **External HDMI Video & Audio**: Fixed pinkish/purple HDMI color tint via Display 13 HDMI EDID 8-bit RGB ≤340 MHz sanitizer (`xtadg/WhateverXe@aa9ddc2`), and working native HDMI audio over Combo PHY 1 / DDI B (pin `0x06`) alongside internal Realtek ALC256.
- **True S0i3.0 Deep Idle Sleep**: Verified `PC10 ≈ 96%`, `SLP_S0 ≈ 92.4%`, `S0i3.0` deep idle residency with 0 dark wakes (`S0ixStandby v0.6.17`, `DeepIdleInputWake v1.1.1`, `SSDT-DEEPIDLE.aml`, Ice Lake `Cpuid1Data`, Display 13 `-wex-d13-dc9-pwroff` + `-wex-s0-csb-resync`).
- **Internal Audio (Speakers + Mic)**: Realtek ALC256 via `AppleALC 1.9.9` + `SimpleHDA 1.0.3` (`layout-id = 77`) + custom 16 KB `Lilu 1.7.3`; survives sleep/wake cleanly (`WakeVerbReinit`).
- **Precision Touchpad (`ASUF1300`)**: Native GPIO interrupt mode (`gpioPin = 175`, `gpioIRQ = 8`, no `-vi2c-force-polling`) with full macOS multi-touch gestures via `VoodooI2C` (`3e30404d` + `0x51c58086` PCI ID).
- **Touch ID (`FocalTech FT9349 ESS`, `2808:A959`)**: Native macOS Touch ID enrollment in System Settings, Terminal `sudo` Touch ID, System Settings authorization, Passwords/Passkeys, and LocalAuthentication app prompts via `NativeTouchID.kext 1.0.0` + custom [`focaltech_moc`](https://github.com/kohakutiger/NativeTouchID/tree/feat/focaltech-moc) Match-on-Chip daemon driver (dual-boot safe; manages on-chip slots without mass-erase).
- **Wi-Fi, Bluetooth, AirDrop & Instant Hotspot**: `ForbiddenItlwm 0.7.0-beta.4` + `BTLEAdvFixup 0.9.13` + `IntelBluetoothFirmware 2.5.4` + `BlueToolFixup 2.7.3`.
- **Ethernet**: Intel I219 via `IntelMausiEthernet`.
- **USB Ports, Battery, Function Keys & Brightness Keys**: Mapped via `UTBMap.kext`, `SMCBatteryManager`, `AsusSMC`, `BrightnessKeys`.

### Known Limitations / Notes
- **Touch ID on Lock Screen (`⌃⌘Q`)**: Currently does **not** unlock the macOS Lock Screen (use your login password on Lock Screen; Touch ID works everywhere else such as `sudo`, System Settings, Passwords, and Passkeys).
  - **Root cause verified in system logs:** On Lock Screen, the `focaltech_moc` sensor matches (`match hit`, `credAdded=1 acmRet=0x0`), `coreauthd` accepts `MechanismTouchId` (`unlocked:1, credential:1`), and line 1 of `/etc/pam.d/screensaver_la` (`pam_localauthentication.so`, including `LAVerifySEP`) **passes (`returned 0`)**. However, line 2 (`pam_aks.so` → `/System/Library/Frameworks/LocalAuthentication.framework/Support/lastatus 501`) checks `MKBGetDeviceLockState(501)` and fails with `PAM_AUTH_ERR (9)` (`Screensaver authorization failed: -60005`, `ERROR: TouchID matched, but authentication failed.`) because `AppleKeyStore` user keybag `handle -501` remains in state `2` (`locking`) / `1` (`locked`). On a real T2 / Apple Silicon Mac, the hardware SEP unlocks `AppleKeyStore` during the biometric match itself, whereas `NativeTouchID 1.0.0` only patches `AppleCredentialManager` and `EOS` without unlocking `AppleKeyStore`.
  - Commenting out `pam_aks.so` in `/etc/pam.d/screensaver_la` and `/etc/pam.d/screensaver_new_la` was also tested and did not work for Lock Screen unlock (reverted to stock PAM config).
- **HDMI volume control**: Greyed out natively on macOS (same as real Macs). Use [MonitorControl](https://github.com/MonitorControl/MonitorControl) (DDC/CI) for monitors or [eqMac](https://eqmac.app/) for TVs.
- **HDCP DRM over HDMI**: Not supported on Hackintosh iGPU (Safari Apple TV+ / Netflix DRM over external HDMI).
- **Occasional upstream `WhateverXe` BCS/CoreImage GPU hangs**: Known upstream issue (`b00t0x/WhateverXe#234`, `#267`) on heavy Quick Look / Preview HEIC zoom; disabling `mediaanalysisd` and `photoanalysisd` (see Post-Install) avoids background hang storms.
- **macOS System Updates**: Temporarily remove `-btleadv -btleadvnodupfilter -btleadvlocalkeys -btleadvirklist` from `boot-args` for the update boot (per `ForbiddenItlwm` release notes).

---

## Key Custom Fixes (Commit History)

Each major fix is tracked as its own commit in this repository:

1. **S0i3.0 Deep Idle Sleep** (`S0ixStandby v0.6.17`, `DeepIdleInputWake v1.1.1`, `SSDT-DEEPIDLE.aml`, Ice Lake `Cpuid1Data`, S0ix & Display 13 DC9/CSB boot-args).
2. **Late-Boot Audio Fix (16 KB Lilu + ALC256 `layout-id = 77`)**: Stock `Lilu 1.7.3` has a 4,096-byte `TempExecutableMemorySize` pool that runs out before `SimpleHDA` loads `AppleHDA` late in boot. Rebuilt official `Lilu 1.7.3` with `TempExecutableMemorySize = 16384` (see [`Patches/Lilu-16KB-TempExecutableMemorySize.patch`](Patches/Lilu-16KB-TempExecutableMemorySize.patch)) and switched ALC256 to `layout-id = 77`.
3. **AMFIAnchor Migration**: Replaced `AMFIPass.kext` (disabled) with `AMFIAnchor 0.1.2` + `AMFIAnchorInjector 1.0.0` so macOS AMFI remains enforced while trusting the WhateverXe Graphics signing CA.
4. **ASUS `ASUF1300` I2C4 Native GPIO Touchpad** *(requires custom PCI ID `0x51c58086`)*:
   - Stock upstream `VoodooI2C` only matches Alder Lake-P I2C0–I2C3 (`0x51e8`–`0x51eb` via `0x51e88086&0xFFFCFFFF`) and **does not match I2C4 (`8086:51C5`)**, where the ASUS `ASUF1300` touchpad sits on the B1402CBA.
   - **What we changed to make it work:**
     1. Updated `VoodooI2C.kext` (+ `VoodooGPIO`, `VoodooI2CServices`, `VoodooInput`) and `VoodooI2CHID.kext` to upstream master CI `3e30404d` (includes PR `#595` level-low GPIO stall fix and Alder Lake GPIO updates).
     2. Added **`0x51c58086`** to `IOKitPersonalities → VoodooI2CPCIAlderLakeController → IOPCIMatch` in [`EFI/OC/Kexts/VoodooI2C.kext/Contents/Info.plist`](EFI/OC/Kexts/VoodooI2C.kext/Contents/Info.plist#L580-L600) (exact diff in [`Patches/VoodooI2C-ADL-I2C4-0x51c58086.patch`](Patches/VoodooI2C-ADL-I2C4-0x51c58086.patch)):
        ```xml
        <key>IOPCIMatch</key>
        <string>0x51e88086&amp;0xFFFCFFFF 0x51c58086 0x7acc8086&amp;0xFFFCFFFF 0x54e88086&amp;0xFFFCFFFF</string>
        ```
     3. Removed `-vi2c-force-polling` from `boot-args` so it runs in native GPIO interrupt mode (`INTC1055`, `gpioPin = 175`, `gpioIRQ = 8`).
   - > [!NOTE]
     > If you ever update `VoodooI2C.kext` in the future, remember to re-add `0x51c58086` to `VoodooI2CPCIAlderLakeController → IOPCIMatch` or the `ASUF1300` touchpad will not attach.
5. **Patched `WhateverXe 0.9.0`** ([`kohakutiger/WhateverXe@fix/4628-s0ix-sleep-0.9.0`](https://github.com/kohakutiger/WhateverXe/tree/fix/4628-s0ix-sleep-0.9.0)):
   - Rebased onto upstream `0.9.0` (Display 13 failed buffer allocation reporting, lid-open free pipe fix, USB-C DP Alt Mode boot support).
   - Display 13 S0ix wake-gate, `-wex-s0-csb-resync`, and `-wex-d13-dc9-pwroff`.
   - Native HDMI EDID sanitizer (`xtadg/WhateverXe@aa9ddc2`, fixes pinkish HDMI tint by clamping to 8-bit RGB ≤340 MHz while keeping Basic Audio).
   - Native HDMI audio (`-wex-hdmi-audio`, adapted from `jkbuha/WhateverXe` for Combo PHY 1 / DDI B pin `0x06`, CEA-861 HDMI Audio InfoFrame, D0 pin wake, and Intel `0x8086` codec filtering so Realtek ALC256 at `cad = 0` is untouched).
6. **Wi-Fi & Bluetooth**: Updated to `ForbiddenItlwm 0.7.0-beta.4` + `BTLEAdvFixup 0.9.13` + `IntelBluetoothFirmware 2.5.4` (USB idle suspend, `bluetoothd` toggle fix, BT mouse/keyboard `-btleadvirklist` reconnect fix, 80 MHz SGI AirDrop, Tahoe `26.7.4` verified).
7. **OpCore-Simplify 12th Gen+ Laptop Quirk**: Set `Booter → Quirks → DevirtualiseMmio = False` per `lzhoang2801/OpCore-Simplify@662067b`.
8. **Touch ID (`NativeTouchID 1.0.0` + `focaltech_moc` Match-on-Chip Driver)** ([`kohakutiger/NativeTouchID@feat/focaltech-moc`](https://github.com/kohakutiger/NativeTouchID/tree/feat/focaltech-moc)):
   - Added official sensor-agnostic `NativeTouchID.kext 1.0.0` right after `Lilu` / `AMFIAnchor` in `Kernel → Add`.
   - Implemented a new Match-on-Chip `focaltech_moc` daemon driver for the laptop's **FocalTech FT9349 ESS (`2808:a959`)** USB fingerprint sensor (12 enroll stages, 10 hardware slots, plain bulk USB protocol `0x02`/`0x81`, S0ix sleep/wake USB recovery, finger-settle + per-attempt chip reset).
   - Dual-boot safe: never issues mass-erase (`0xAC`) and never overwrites `libfprint` metadata (`0xAF`); deletes only individual UIDs via `0xA8` and adds `sudo ntidctl slots` / `sudo ntidctl delete-slot <prefix>[,...] | keep:<prefix>[,...]` to clean up stale pre-macOS chip slots that otherwise shadow macOS templates during on-chip 1:N identify.
   - Verified working in System Settings, Terminal `sudo`, and LocalAuthentication prompts; Lock Screen remains password-only due to `AppleKeyStore` / `pam_aks.so` (see Known Limitations above).

---

## Post-Install Steps

### 1. Generate Your Own SMBIOS
Run [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS), pick `MacBookPro16,2`, and fill `SystemSerialNumber`, `MLB`, `SystemUUID`, and `ROM` (your NIC MAC) in `EFI/OC/config.plist`.

### 2. Configure `pmset` for S0i3.0 Deep Idle Sleep
```bash
sudo pmset -a disablesleep 0 hibernatemode 0 standby 0 autopoweroff 0 powernap 0 proximitywake 0 tcpkeepalive 0 womp 0
sudo pmset -b displaysleep 5 sleep 10
sudo pmset -c displaysleep 10 sleep 20
```
Verify sleep residency after a short sleep/wake cycle using [`Tools/s0ix-status.sh`](Tools/s0ix-status.sh).

### 3. Fix `Unknown Display` Name on Built-in Panel (`N140HGA-EA1`)
Copy the included native display override plist (works with SIP enabled):
```bash
sudo mkdir -p /Library/Displays/Contents/Resources/Overrides/DisplayVendorID-dae
sudo cp PostInstall/DisplayVendorID-dae/DisplayProductID-14e5 /Library/Displays/Contents/Resources/Overrides/DisplayVendorID-dae/
```
Recommended Color Profile in **System Settings → Displays**: **`sRGB IEC61966-2.1`** (or the default EDID profile; avoid Display P3 on this 66% sRGB panel).

### 4. Prevent Background GPU Hang Storms (`mediaanalysisd` / `photoanalysisd`)
```bash
launchctl disable gui/$(id -u)/com.apple.mediaanalysisd
launchctl disable gui/$(id -u)/com.apple.photoanalysisd
```

### 5. Set Up Touch ID Daemon (`FocalTech FT9349 ESS`, `2808:a959`)
1. Build and install `ntidd` + `ntidctl` from [`kohakutiger/NativeTouchID@feat/focaltech-moc`](https://github.com/kohakutiger/NativeTouchID/tree/feat/focaltech-moc) using `./install_daemon.sh`.
2. Enroll fingerprints in **System Settings → Touch ID & Password**.
3. Enable Touch ID for Terminal `sudo`:
   ```bash
   sed "s/^#auth/auth/" /etc/pam.d/sudo_local.template | sudo tee /etc/pam.d/sudo_local
   ```
4. *(If previously enrolled on Windows/Linux)* Inspect hardware slots with `sudo ntidctl slots`. If older non-macOS slots shadow your macOS prints on the chip, remove only the stale slots with `sudo ntidctl delete-slot keep:<mac_uid_prefix1>,<mac_uid_prefix2>`.

---

## Credits
- [Acidanthera](https://github.com/acidanthera) — OpenCore, Lilu, VirtualSMC, AppleALC, IntelMausi, RestrictEvents, NVMeFix, VoodooPS2, BrcmPatchRAM
- [lzhoang2801](https://github.com/lzhoang2801/OpenCorePkg) — OpenCore hybrid CPU AMP fix, OpCore-Simplify, and [NativeTouchID](https://github.com/lzhoang2801/NativeTouchID)
- [libfprint](https://gitlab.freedesktop.org/libfprint/libfprint) — `focaltech_moc` Match-on-Chip protocol reference
- [b00t0x](https://github.com/b00t0x/WhateverXe) — WhateverXe, WhateverXe Graphics, AMFIAnchor
- [Inward-dev](https://github.com/Inward-dev/WhateverXe), [xtadg](https://github.com/xtadg/WhateverXe), [jkbuha](https://github.com/jkbuha/WhateverXe) — Display 13 S0ix, HDMI EDID RGB8 sanitizer, and `-wex-hdmi-audio`
- [labrouss / S0ixStandby](https://github.com/b00t0x) — S0ixStandby & DeepIdleInputWake
- [laobamac](https://github.com/laobamac/SimpleHDA) — SimpleHDA for macOS Tahoe
- [retropineaple](https://github.com/retropineaple/ForbiddenItlwm) — ForbiddenItlwm & BTLEAdvFixup
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) — VoodooI2C & VoodooI2CHID
- [hieplpvip](https://github.com/hieplpvip/AsusSMC) — AsusSMC
- [jigyanshu-codes](https://github.com/jigyanshu-codes/ASUS-X1504ZA-AlderLake-Hackintosh) — README template inspiration
- **Gemini 4 Neon (Google Antigravity)** — assisted with diagnosing, patching, building, and verifying the hardware fixes in this repository (S0i3.0 Deep Idle sleep, 16 KB Lilu + ALC256 audio, AMFIAnchor migration, native GPIO `ASUF1300` touchpad, Display 13 HDMI RGB8 EDID fix, native HDMI audio, and the `NativeTouchID` `focaltech_moc` Touch ID driver & Lock Screen `pam_aks` investigation)
