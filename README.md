# ASUS ExpertBook B1402CBA — Alder Lake-U Hackintosh (macOS Tahoe 26.7.4)

OpenCore EFI and custom driver patches for **ASUS ExpertBook B1402CBA** (Intel Core i5-1235U, Intel UHD Graphics `8086:4628`) running **macOS Tahoe 26.7.4 (`25G429`)** with native **Metal 2** iGPU acceleration, **S0i3.0 Deep Idle** sleep/wake (clean HDMI, audio, mic, keyboard, touchpad), **native HDMI video & audio**, **Realtek ALC256 speakers & headphones (`IOAudioHDA`)**, **built-in Intel SST DMIC microphone array (`TGLDmic-Enhanced`)**, **permanent MacBook-style Fn/brightness/keyboard remapping**, **native GPIO Precision Touchpad**, **Touch ID (`FocalTech FT9349 ESS`)**, and **Intel Wi-Fi + AirDrop / Instant Hotspot**.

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
| **Audio Output** | Realtek ALC256 (`10EC:0256` on Intel PCH HDA `8086:51C8`) + Intel Display Audio (`8086:281C`) |
| **Built-in Microphone** | Intel Smart Sound Technology (SST) PDM/DMIC array (`8086:AE20`, 2ch, 48 kHz, 32-bit `S32_LE`) |
| **Wi-Fi / Bluetooth** | Intel CNVi AX201/AX211 (`8086:51F0`) |
| **Ethernet** | Intel I219 (`8086:1A1F`) |
| **Touchpad** | ASUS `ASUF1300` I2C4 Precision Touchpad (`8086:51C5`, `INTC1055`, `gpioPin = 175`) |
| **Fingerprint Sensor** | FocalTech `FT9349` ESS (`2808:A959`, USB Match-on-Chip, 10 hardware slots) |
| **Bootloader** | OpenCore `1.0.9` ([lzhoang2801 fork](https://github.com/lzhoang2801/OpenCorePkg), `REL-109-2026-11-10` with hybrid CPU AMP fix) |
| **SMBIOS** | `MacBookPro16,2` |
| **macOS** | macOS Tahoe `26.7.4` (`25G429`) |

---

## Status Overview

### Working
- **Intel UHD Graphics (`8086:4628`)**: Full Metal 2 acceleration, brightness control, hardware HEVC decode (`TGLVA`) via patched [WhateverXe 0.9.0](https://github.com/kohakutiger/WhateverXe/tree/fix/4628-s0ix-sleep-0.9.0) + WhateverXe Graphics `0.4.6` (signed & trusted via `AMFIAnchor` — AMFI stays enabled).
- **External HDMI Video & Audio**: Fixed pinkish/purple HDMI color tint via Display 13 HDMI EDID 8-bit RGB ≤340 MHz sanitizer (`xtadg/WhateverXe@aa9ddc2`), clean post-sleep HDMI display (removed `-wex-d13-dc9-pwroff`), and working native HDMI audio over Intel Display Audio (`8086:281C`) via patched `IOAudioHDA 2.0.0` (including after sleep/wake).
- **Internal Audio (Speakers + Headphones)**: Realtek ALC256 via patched **`IOAudioHDA 2.0.0`** (replaced `AppleALC + SimpleHDA`; 24-bit analog PCM, native macOS volume control and jack detection, survives sleep/wake cleanly).
- **Built-in Microphone Array (Intel SST DMIC `8086:AE20`)**: Working native macOS `Internal Microphone` (48 kHz stereo) via patched **`TGLDmic-Enhanced`** (`TGLDmic.kext` + `PostInstall/TGLDmic.driver` CoreAudio HAL) with on-demand SOF DSP boot/power-down, concurrent playback with `IOAudioHDA` speakers, and full sleep/wake recovery.
- **S0i3.0 Deep Idle Sleep & Wake**: Clean wake across **HDMI video, speakers, HDMI audio, built-in mic, keyboard, touchpad, and brightness keys** (`S0ixStandby v0.10.14`, `DeepIdleInputWake v1.1.1`, `SSDT-DEEPIDLE.aml`, Ice Lake `Cpuid1Data`, `ps2rst=1 ps2kbdonly=1`, Display 13 audio wake pulse in `IOAudioHDA`, persistent `<4GB` DMA buffers in `TGLDmic`).
- **Permanent MacBook-Style Keyboard, Fn Keys & Brightness**: Zero third-party utilities required — `Alt`/`Win` swapped to `⌘`/`⌥`, working `F4`/`F5` brightness (`SSDT-BRTN.aml`), `F6` Touchpad toggle, `F7` Play/Pause, `F8` Video Mirror, `F9` Dictation/Siri, `F11` Area Screenshot (`⌘⇧4`), `F12` Mission Control, `Prt Sc` Spotlight (`⌘ Space`) / `Shift+Prt Sc` Screenshot HUD (`⌘⇧5`), and `Delete` (`⌦`) in Finder via `NSUserKeyEquivalents`.
- **Precision Touchpad (`ASUF1300`)**: Native GPIO interrupt mode (`gpioPin = 175`, `gpioIRQ = 8`, no `-vi2c-force-polling`) with full macOS multi-touch gestures via `VoodooI2C` (`3e30404d` + `0x51c58086` PCI ID).
- **Touch ID (`FocalTech FT9349 ESS`, `2808:A959`)**: Native macOS Touch ID enrollment in System Settings, Terminal `sudo` Touch ID, System Settings authorization, Passwords/Passkeys, and LocalAuthentication app prompts via `NativeTouchID.kext 1.0.0` + custom [`focaltech_moc`](https://github.com/kohakutiger/NativeTouchID/tree/feat/focaltech-moc) Match-on-Chip daemon driver (dual-boot safe; manages on-chip slots without mass-erase).
- **Wi-Fi, Bluetooth, AirDrop & Instant Hotspot**: `ForbiddenItlwm 0.8.0-alpha.1` + `BTLEAdvFixup 0.9.14` + `IntelBluetoothFirmware 2.5.4` + `BlueToolFixup 2.7.3`.
- **Ethernet**: Intel I219 via `IntelMausiEthernet`.
- **USB Ports & Battery**: Mapped via `UTBMap.kext` and `SMCBatteryManager`.

### Known Limitations / Notes
- **Touch ID on Lock Screen (`⌃⌘Q`)**: Currently does **not** unlock the macOS Lock Screen (use your login password on Lock Screen; Touch ID works everywhere else such as `sudo`, System Settings, Passwords, and Passkeys).
  - **Root cause verified in system logs:** On Lock Screen, the `focaltech_moc` sensor matches (`match hit`, `credAdded=1 acmRet=0x0`), `coreauthd` accepts `MechanismTouchId` (`unlocked:1, credential:1`), and line 1 of `/etc/pam.d/screensaver_la` (`pam_localauthentication.so`, including `LAVerifySEP`) **passes (`returned 0`)**. However, line 2 (`pam_aks.so` → `/System/Library/Frameworks/LocalAuthentication.framework/Support/lastatus 501`) checks `MKBGetDeviceLockState(501)` and fails with `PAM_AUTH_ERR (9)` (`Screensaver authorization failed: -60005`, `ERROR: TouchID matched, but authentication failed.`) because `AppleKeyStore` user keybag `handle -501` remains in state `2` (`locking`) / `1` (`locked`). On a real T2 / Apple Silicon Mac, the hardware SEP unlocks `AppleKeyStore` during the biometric match itself, whereas `NativeTouchID 1.0.0` only patches `AppleCredentialManager` and `EOS` without unlocking `AppleKeyStore`.
  - Commenting out `pam_aks.so` in `/etc/pam.d/screensaver_la` and `/etc/pam.d/screensaver_new_la` was also tested and did not work for Lock Screen unlock (reverted to stock PAM config).
- **HDCP DRM over HDMI**: Not supported on Hackintosh iGPU (Safari Apple TV+ / Netflix DRM over external HDMI).
- **Occasional upstream `WhateverXe` BCS/CoreImage GPU hangs**: Known upstream issue (`b00t0x/WhateverXe#234`, `#267`) on heavy Quick Look / Preview HEIC zoom; disabling `mediaanalysisd` and `photoanalysisd` (see Post-Install) avoids background hang storms.
- **macOS System Updates**: Temporarily remove `-btleadv -btleadvnodupfilter -btleadvlocalkeys -btleadvirklist` from `boot-args` for the update boot (per `ForbiddenItlwm` release notes).

---

## Key Custom Fixes (Commit History)

Each major fix is tracked in this repository and exported under [`Patches/`](Patches/):

1. **Audio Output (`IOAudioHDA 2.0.0` with Gen12/13-scoped Alder Lake patch, replacing `AppleALC + SimpleHDA`)** — [`Patches/IOAudioHDA-B1402CBA-ADL-HDMI-Wake.patch`](Patches/IOAudioHDA-B1402CBA-ADL-HDMI-Wake.patch) ([upstream PR #4](https://github.com/chris1111/IOAudioHDA/pull/4)):
   - Disabled `AppleALC.kext` and `SimpleHDA.kext` and switched to patched [`chris1111/IOAudioHDA`](https://github.com/chris1111/IOAudioHDA) (`v2.0.0`, `iahda-lang=en`, 24-bit analog PCM, matches Alder Lake-P HDA `8086:51C8` class `0x040100` + Realtek ALC256 + Intel Display Audio `8086:281C`, includes `quietOutputs()` anti-pop on sleep/restart).
   - **Full S0i3 sleep/wake recovery for both Speakers & HDMI:**
     - Registers `PMRootDomain` sleep/wake interest alongside `performPowerStateChange`.
     - Clears Intel `VS_D0I3C` (`0x104A` bit 2) and `CGCTL` `MISCBDCGE` (`PCI 0x48` bit 6) around HDA `CRST` reset and codec setup on wake.
     - Pulses Display 13 `AUDIO_PIN_BUF_CTL` (`0x48414` bit 31) and `HSW_AUD_CHICKENBIT` (`0x65F10` bit 15, matching Linux `i915`'s `intel_audio_codec_wake_override`) around wake reset so Intel HDMI Codec 2 answers `STATESTS`, with automatic retry on `kIOMessageSystemHasPoweredOn` if display wells wake late.
     - Guards `sendCommand()` with `liveCodecMask` so sending a verb to an absent codec can never wedge `ICIS.ICB = 1` and break Realtek speakers.
2. **Built-in Intel SST Microphone Array (`TGLDmic-Enhanced`)** — [`Patches/TGLDmic-Enhanced-B1402CBA-Wake-DEVC.patch`](Patches/TGLDmic-Enhanced-B1402CBA-Wake-DEVC.patch) ([upstream PR #3](https://github.com/rodrigosalesf/TGLDmic-Enhanced/pull/3)):
   - Verified via ACPI `NHLT` (`nhlt.aml`) that the B1402CBA internal mic array is wired to Intel SST PDM/DMIC (`8086:AE20`, 2ch, 48 kHz, 32-bit `S32_LE`, `ch_mask=0x3`), not Realtek ALC256 Pin `0x12`.
   - Patched [`rodrigosalesf/TGLDmic-Enhanced`](https://github.com/rodrigosalesf/TGLDmic-Enhanced) (`-tgldmicadlsvc`) with pinned Intel-signed `sof-adl.ri`:
     - Allowlisted ASUS B1402CBA subsystem ID (`0x15c31043`).
     - Pre-allocated and retained the 512 KB + 4 KB `<4GB` contiguous firmware DMA buffers at boot so post-sleep SOF firmware reloads never fail due to fragmented physical memory.
     - Restored `PCI DEVC` No-Snoop (`0x2000`) immediately after `FW_READY` (~15 ms firmware load) instead of leaving `0x2800` set while streaming, allowing `IOAudioHDA` snooped speaker DMA and `TGLDmic` mic capture to run simultaneously.
   - Companion CoreAudio HAL plugin included at [`PostInstall/TGLDmic.driver`](PostInstall/TGLDmic.driver).
3. **Permanent MacBook-Style Keyboard, Fn Keys & Brightness (`AsusSMC` + `VoodooPS2Keyboard` + `SSDT-BRTN`)**:
   - **Brightness (`F4` / `F5`)** — [`Patches/SSDT-BRTN.dsl`](Patches/SSDT-BRTN.dsl) + `BRTN → XRTN` ACPI rename: Stock B1402CBA DSDT `Method (BRTN)` gates `Notify (GFX0.DD1F, Arg0)` behind `(DIDX & 0x0F0F) == 0x0400`, which macOS never sets. `SSDT-BRTN.aml` directly notifies `DD1F` on `_OSI("Darwin")` while preserving `\XRTN` for Windows/Linux.
   - **WMI Hotkeys (`AsusSMC.kext`)** — [`Patches/AsusSMC-B1402CBA-Keymap.patch`](Patches/AsusSMC-B1402CBA-Keymap.patch): Upgraded `VirtualAppleKeyboard` Consumer HID Report ID 2 to 16-bit (`0x0000`–`0x03FF`) and mapped B1402CBA WMI codes: `F6` (`0x6B`) → Touchpad toggle, `F7` (`0xC7`) → Play/Pause (`0x00CD`), `F9` (`0x7C`) → Dictation/Siri (`0x00CF`), `F12` (`0x86`) → Mission Control (`0x029F`).
   - **PS/2 Modifiers & Special Keys (`VoodooPS2Keyboard.kext`)** — [`Patches/VoodooPS2Keyboard-B1402CBA-Keymap.patch`](Patches/VoodooPS2Keyboard-B1402CBA-Keymap.patch): `Swap command and option = true` (`Alt` = `⌘`, `Win` = `⌥`), `F8` (`Win+P`) → Video Mirror, `F11` (`Win+Shift+S`) → `⌘⇧4` Area Screenshot, `Prt Sc` → `⌘ Space` (Spotlight), `Shift+Prt Sc` → `⌘⇧5` (Screenshot HUD).
4. **Post-Sleep HDMI & Keyboard Fixes**:
   - Removed `-wex-d13-dc9-pwroff` from `boot-args` (prevented Display 13 power-well teardown from restoring only eDP and leaving vertical stripes on external HDMI after wake).
   - Added `ps2rst=1 ps2kbdonly=1` to `boot-args` so `VoodooPS2Controller` skips the 8042 wake self-test reset (`0xAA`/`0xAB`/`0xA9`) and PS/2 AUX/Mux probing on S0i3 wake (keeping the built-in keyboard alive after sleep).
5. **S0i3.0 Deep Idle Sleep**: `S0ixStandby v0.10.14`, `DeepIdleInputWake v1.1.1`, `SSDT-DEEPIDLE.aml`, Ice Lake `Cpuid1Data`, and `-wex-s0-csb-resync`.
6. **AMFIAnchor Migration**: Replaced `AMFIPass.kext` (disabled) with `AMFIAnchor 0.1.2` + `AMFIAnchorInjector 1.0.0` so macOS AMFI remains enforced while trusting the WhateverXe Graphics signing CA.
7. **ASUS `ASUF1300` I2C4 Native GPIO Touchpad** *(requires fixing broken `0x51c58086&0xFFFCFFFF` bitmask)* — [`Patches/VoodooI2C-ADL-I2C4-0x51c58086.patch`](Patches/VoodooI2C-ADL-I2C4-0x51c58086.patch) ([upstream PR #603](https://github.com/VoodooI2C/VoodooI2C/pull/603)):
   - Stock upstream `VoodooI2C` had a broken `IOPCIMatch` bitmask (`0x51c58086&0xFFFCFFFF`, which mathematically evaluates to false for every PCI ID since `0xFFFC` clears bit 0 while `0x51c5` has bit 0 set), preventing `VoodooI2CPCIController` from matching Alder Lake-P I2C4 (`8086:51C5`).
   - Added `0x51c58086` to `VoodooI2CPCIAlderLakeController → IOPCIMatch` in `VoodooI2C.kext/Contents/Info.plist` (`3e30404d`) and removed `-vi2c-force-polling` so it runs in native GPIO interrupt mode (`INTC1055`, `gpioPin = 175`, `gpioIRQ = 8`).
   - > [!NOTE]
     > If you ever update `VoodooI2C.kext`, remember to re-add `0x51c58086` to `VoodooI2CPCIAlderLakeController → IOPCIMatch` or the `ASUF1300` touchpad will not attach.
8. **Patched `WhateverXe 0.9.0`** ([`kohakutiger/WhateverXe@fix/4628-s0ix-sleep-0.9.0`](https://github.com/kohakutiger/WhateverXe/tree/fix/4628-s0ix-sleep-0.9.0)):
   - Display 13 S0ix wake-gate & `-wex-s0-csb-resync`, HDMI EDID 8-bit RGB ≤340 MHz sanitizer (`xtadg/WhateverXe@aa9ddc2`), and `-wex-hdmi-audio` / `-wex-audio-wake` / `-wex-audio-pinbuf`.
9. **Wi-Fi & Bluetooth**: `ForbiddenItlwm 0.8.0-alpha.1` + `BTLEAdvFixup 0.9.14` + `IntelBluetoothFirmware 2.5.4` + `BlueToolFixup 2.7.3` + `DevirtualiseMmio = False`.
10. **Touch ID (`NativeTouchID 1.0.0` + `focaltech_moc` Match-on-Chip Driver)** ([`kohakutiger/NativeTouchID@feat/focaltech-moc`](https://github.com/kohakutiger/NativeTouchID/tree/feat/focaltech-moc), [upstream PR #1](https://github.com/lzhoang2801/NativeTouchID/pull/1)):
    - Dual-boot-safe Match-on-Chip driver for FocalTech FT9349 ESS (`2808:a959`) with per-slot management (`sudo ntidctl slots` / `delete-slot`).
11. **Clean Apple Logo Boot**: Removed `-v`, set `Misc → Debug → Target = 0`, `PickerAttributes = 145`, `PollAppleHotKeys = True` (hold `⌘V` for one-off verbose boot), `IgnoreTextInGraphics = True`, and `SanitiseClearScreen = True`.

---

## Post-Install Steps

### 1. Generate Your Own SMBIOS
Run [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS), pick `MacBookPro16,2`, and fill `SystemSerialNumber`, `MLB`, `SystemUUID`, and `ROM` (your NIC MAC) in `EFI/OC/config.plist`.

### 2. Install the Built-in Microphone CoreAudio Driver (`TGLDmic.driver`)
```bash
sudo cp -R PostInstall/TGLDmic.driver /Library/Audio/Plug-Ins/HAL/
sudo chown -R root:wheel /Library/Audio/Plug-Ins/HAL/TGLDmic.driver
sudo killall coreaudiod
```
`Internal Microphone` will immediately appear in **System Settings → Sound → Input** (note: closing System Settings → Sound automatically powers down the SOF DSP when idle).

### 3. Map the `Delete` (`⌦`) Key to Move to Trash in Finder
```bash
defaults write com.apple.finder NSUserKeyEquivalents -dict-add "Move to Trash" "\uf728"
killall Finder
```
(`Backspace` still edits filenames normally when renaming, and `Delete` still forward-deletes in text editors.)

### 4. Configure `pmset` for S0i3.0 Deep Idle Sleep
```bash
sudo pmset -a disablesleep 0 hibernatemode 0 standby 0 autopoweroff 0 powernap 0 proximitywake 0 tcpkeepalive 0 womp 0
sudo pmset -b displaysleep 5 sleep 10
sudo pmset -c displaysleep 10 sleep 20
```
Verify sleep status after a short sleep/wake cycle using [`Tools/s0ix-status.sh`](Tools/s0ix-status.sh).

### 5. Fix `Unknown Display` Name on Built-in Panel (`N140HGA-EA1`)
Copy the included native display override plist (works with SIP enabled):
```bash
sudo mkdir -p /Library/Displays/Contents/Resources/Overrides/DisplayVendorID-dae
sudo cp PostInstall/DisplayVendorID-dae/DisplayProductID-14e5 /Library/Displays/Contents/Resources/Overrides/DisplayVendorID-dae/
```
Recommended Color Profile in **System Settings → Displays**: **`sRGB IEC61966-2.1`** (or the default EDID profile; avoid Display P3 on this 66% sRGB panel).

### 6. Prevent Background GPU Hang Storms (`mediaanalysisd` / `photoanalysisd`)
```bash
launchctl disable gui/$(id -u)/com.apple.mediaanalysisd
launchctl disable gui/$(id -u)/com.apple.photoanalysisd
```

### 7. Set Up Touch ID Daemon (`FocalTech FT9349 ESS`, `2808:A959`)
1. Build and install `ntidd` + `ntidctl` from [`kohakutiger/NativeTouchID@feat/focaltech-moc`](https://github.com/kohakutiger/NativeTouchID/tree/feat/focaltech-moc) using `./install_daemon.sh`.
2. Enroll fingerprints in **System Settings → Touch ID & Password**.
3. Enable Touch ID for Terminal `sudo`:
   ```bash
   sed "s/^#auth/auth/" /etc/pam.d/sudo_local.template | sudo tee /etc/pam.d/sudo_local
   ```
4. *(If previously enrolled on Windows/Linux)* Inspect hardware slots with `sudo ntidctl slots`. If older non-macOS slots shadow your macOS prints on the chip, remove only the stale slots with `sudo ntidctl delete-slot keep:<mac_uid_prefix1>,<mac_uid_prefix2>`.

---

## Credits
- [Acidanthera](https://github.com/acidanthera) — OpenCore, Lilu, VirtualSMC, IntelMausi, RestrictEvents, NVMeFix, VoodooPS2, BrcmPatchRAM
- [chris1111](https://github.com/chris1111/IOAudioHDA) — IOAudioHDA
- [rodrigosalesf](https://github.com/rodrigosalesf/TGLDmic-Enhanced) — TGLDmic-Enhanced (Intel SST DMIC driver & CoreAudio HAL)
- [lzhoang2801](https://github.com/lzhoang2801/OpenCorePkg) — OpenCore hybrid CPU AMP fix, OpCore-Simplify, and [NativeTouchID](https://github.com/lzhoang2801/NativeTouchID)
- [libfprint](https://gitlab.freedesktop.org/libfprint/libfprint) — `focaltech_moc` Match-on-Chip protocol reference
- [b00t0x](https://github.com/b00t0x/WhateverXe) — WhateverXe, WhateverXe Graphics, AMFIAnchor
- [Inward-dev](https://github.com/Inward-dev/WhateverXe), [xtadg](https://github.com/xtadg/WhateverXe), [jkbuha](https://github.com/jkbuha/WhateverXe) — Display 13 S0ix, HDMI EDID RGB8 sanitizer, and `-wex-hdmi-audio`
- [labrouss / S0ixStandby](https://github.com/b00t0x) — S0ixStandby & DeepIdleInputWake
- [retropineaple](https://github.com/retropineaple/ForbiddenItlwm) — ForbiddenItlwm & BTLEAdvFixup
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) — VoodooI2C & VoodooI2CHID
- [hieplpvip](https://github.com/hieplpvip/AsusSMC) — AsusSMC
- [jigyanshu-codes](https://github.com/jigyanshu-codes/ASUS-X1504ZA-AlderLake-Hackintosh) — README template inspiration
- **Gemini 4 Neon (Google Antigravity)** — assisted with diagnosing, patching, building, and verifying the hardware fixes in this repository (S0i3.0 Deep Idle sleep, `IOAudioHDA` + Display 13 HDMI/speaker wake recovery, `TGLDmic-Enhanced` built-in Intel SST mic + sleep/wake DMA & DEVC fixes, `SSDT-BRTN` brightness keys, permanent `AsusSMC` + `VoodooPS2Keyboard` MacBook keymap, `ps2rst=1 ps2kbdonly=1` wake keyboard fix, native GPIO `ASUF1300` touchpad, Display 13 HDMI RGB8 EDID fix, and the `NativeTouchID` `focaltech_moc` driver & Lock Screen investigation)
