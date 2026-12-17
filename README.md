# RealManual

[![Discord](https://img.shields.io/badge/Discord_Server-5865F2?style=for-the-badge&logo=discord&logoColor=white)](https://discord.gg/yvVVM8VQu8)
[![YouTube](https://img.shields.io/badge/YouTube_Channel-FF0000?style=for-the-badge&logo=youtube&logoColor=white)](https://www.youtube.com/@RealManualMod)

**RealManual** is an AutoHotkey v2 transmission and controller-input bridge for **Need for Speed: Most Wanted (2005)**. Together with [MW2005-HShifter](https://github.com/Eradinelle/MW2005-HShifter), it adds direct H-pattern and sequential shifting, paddle shifting, clutch simulation, optional realistic reverse-pedal routing, simulated engine stalling and ignition, handbrake/parking-brake behavior, gear synchronization, statistics, a stopwatch, and configurable utilities.

**Version:** 1.4.1  
**Target game:** NFSMW 2005 v1.3 Black Edition, using the maintained MW2005-HShifter v1.2 ASI build.  
**Supported RealManual profiles:** **SimRig** (H-pattern or sequential) and **Gamepad** (sequential only).

RealManual reads the original controller inputs through Windows joystick APIs. All RealManual-managed gear changes use the **fixed direct-gear protocol** instead of NFSMW's native sequential shift commands. Steering, ordinary driving inputs and other game actions (NOS, Speedbreaker, menus, camera, etc.) still need to reach the game through its own keyboard/controller mappings.

RealManual uses **Joystick Gremlin, vJoy and HidHide as required components of the supported setup for both controller profiles**. Gremlin and the included Python modules route the driving axes to vJoy, while HidHide keeps physical source devices visible to RealManual and Gremlin but hidden from NFSMW. This provides consistent pedal routing for conventional reverse, accelerator-controlled reverse and simulated engine-off inhibition. RealManual itself does not create a virtual controller, read game RPM/gear memory, or provide force feedback.

The included mappings are based on a Logitech G29 with separate pedals, an optional Arduino Leonardo USB handbrake, and a DualShock 4-style Gamepad. Other hardware must be mapped and calibrated individually. Both supplied profiles use vJoy for the game-facing driving device.

For the complete release history, see [CHANGELOG.md](CHANGELOG.md).

Video demo - https://www.youtube.com/watch?v=2iydaTHMdtE

---

## Requirements and software setup

### Required software (both SimRig and Gamepad)

| Software | Purpose |
| --- | --- |
| Windows 10 or 11 and [AutoHotkey v2](https://www.autohotkey.com/) | Run RealManual and its AHK utilities; use the 64-bit interpreter for `RealManual_SetHandbrake.ahk`. |
| **Need for Speed: Most Wanted (2005), v1.3 Black Edition**, with a functioning ASI loader | Target game and native mod loading. |
| [MW2005-HShifter v1.2 — maintained fork](https://github.com/Eradinelle/MW2005-HShifter/releases/tag/HShifter-v1.2) | Direct gear commands. The RealManual v1.4.1 release ZIP includes the compatible v1.2 ASI; only source checkouts or GitHub-generated source archives require a separate download. H-Shifter has an independent release cycle. |
| [Joystick Gremlin R16.2](https://github.com/WhiteMagic/JoystickGremlin/releases/tag/Release_16) | Runs the XML profile and Python pedal-routing module; feeds the game-facing virtual device. |
| [vJoy](https://github.com/jshafer817/vJoy/releases) | Provides the virtual driving controller; Recommended version: 2.1.9.1. |
| [HidHide](https://github.com/nefarius/HidHide) | Prevents NFSMW from reading the physical source devices and bypassing the scripted pedal gate. |
| Appropriate physical controller driver | Provides axes and buttons readable by both AutoHotkey and Gremlin. |

The supported installation uses all three middleware components, even if `ReversePedalMode=0` or `EnableStalling=0`. Direct/native-only controller setups are not covered by this release's setup procedure. RealManual cannot itself prevent directly bound analog axes from reaching NFSMW, and the F21 engine-off gate is necessary for full analog inhibition in **either reverse mode**.

Use a compatible official Gremlin R16.2 build and vJoy driver. The supplied modules target the R16.2 `gremlin.user_script`, DILL, calibration and mode APIs; newer versions or different Gremlin forks are not automatically guaranteed compatible. They also use `win32api` from the Gremlin runtime. Do not run the modules through a standalone Python interpreter or install an unrelated package named `dill` to replace Gremlin's native backend. For driver/runtime installation issues, consult the [Gremlin installation guide](https://whitemagic.github.io/JoystickGremlin/introduction/installation.html).

The physical controller is hardware-specific: use the appropriate wheel driver (LGS in the G29 example) or a compatible Gamepad driver. A clutch, external handbrake and physical H-shifter remain optional hardware, subject to the selected features. The installed H-Shifter ASI must support the `0`, `N`, `1`–`7` protocol for seventh-gear operation; the AHK script cannot add seventh gear to an incompatible ASI or unsupported car.

### 1. Configure the physical controller

**SimRig (G29 example)**

1. Install the appropriate wheel driver, such as Logitech Gaming Software (LGS) for the G29 example.
2. In the profile used by NFSMW, disable **Combined Pedals** for independent pedals and make that profile persistent if LGS changes profiles automatically.
3. Open `Win + R` → `joy.cpl` → controller **Properties → Test** and check that steering and pedals respond independently. In the example setup, all three physical G29 pedals move from 100 released toward 0 fully pressed in AutoHotkey's scale.
4. Keep the clutch, shifter, paddles and optional USB handbrake readable by RealManual. These are physical inputs, not vJoy driving mappings.

The scripted combined-pedal configuration remains available: enable Combined Pedals in the wheel driver and verify the axis rests near 50, with throttle and brake on opposite sides. Match `UseCombinedPedals`, `CombinedPedalAxis` and brake polarity in the INI, and configure the SimRig Python module for combined pedals as described below. **Accelerator-controlled reverse requires separate pedals for SimRig.**

**Gamepad (DualShock 4 example)**

1. Connect the controller and verify that its axes/buttons are readable in Windows and Gremlin. Use the actual input device you intend RealManual and Gremlin to read, not the game-facing vJoy device.
2. The included INI uses R2 for throttle, L2 for clutch, right-stick down for brake, right-stick up for ignition, R1/L1 for shifting and Square for handbrake. Verify these controls on your own controller.
3. Use the physical Gamepad directly as the source of the scripted profile. Confirm independent triggers and use the same source device in the INI and Gremlin.
4. Use suitable stick/trigger deadzones. Do not change driver remapping after calibration without checking both RealManual and Gremlin again.

### 2. Install and configure vJoy

Install [vJoy](https://github.com/jshafer817/vJoy/releases) (the tested version was **2.1.9.1**). Retaining the Configuration, Monitor and Device Listing utilities is useful for initial setup.

Open **Configure vJoy**, enable vJoy, and configure **Device 1** as follows:

| Option | Configuration |
| --- | --- |
| Axes | **X, Y, Z** |
| Other axes | Not required by the included scripts |
| Buttons | **32** (must include Button 30) |
| POV hats | 1 continuous if using the supplied Gamepad hat mapping |
| Force-feedback effects | Disabled |

Apply the configuration and verify **vJoy Device** appears in `joy.cpl`. The configuration window can be closed; the driver remains installed. Virtual steering does not preserve the game's native G29 force feedback. LGS's independent centering-spring option may help with recentering but is not the same as game-driven force feedback.

### 3. Install HidHide and isolate the game-visible controller

[HidHide](https://github.com/nefarius/HidHide) is a device-visibility filter, not an input mapper. Its purpose is to prevent NFSMW from selecting the physical wheel, Gamepad, USB handbrake or another unwanted device instead of the intended driving controller.

For both supported controller profiles:

- **Applications tab:** allowlist the actual AutoHotkey executable running RealManual and its diagnostic utilities (e.g. `AutoHotkey64.exe`), Joystick Gremlin's executable, and any hardware software that must read hidden devices. A compiled executable needs its own entry.
- **Devices tab:** hide the physical G29, optional USB handbrake and physical Gamepad. Hide competing game-visible devices as needed. **Leave the intended vJoy Device 1 visible.**
- Enable device hiding. Keep **Inverse application cloak** off for this allowlist arrangement. Do not allowlist `speed.exe`.
- Confirm an ordinary, non-allowlisted Windows application sees only the intended game-visible driving device. The allowlisted Input Detector and Gremlin should still see their physical source inputs. Different visibility between these applications is expected.

HidHide and vJoy do not require their configuration windows to remain open. **Gremlin must remain running with the selected profile active** to feed vJoy.

### 4. Install Joystick Gremlin

Install [Joystick Gremlin](https://whitemagic.github.io/JoystickGremlin/) in a compatible version (R16.2 was used for development). Use its **Input Viewer** to confirm your physical device's axes and buttons and the virtual vJoy outputs. The included XML profiles are hardware-mapping templates with **no Python module attached**. **Copy the supplied XML files from `scripts/Gremlin/Profiles/` into the same directory as the Joystick Gremlin installation** (beside its executable). Open the appropriate template, verify or reassign its physical devices, then attach and configure the matching Python module from your local `scripts/Gremlin/` folder as described below. No manual XML path editing is required for the supplied templates.

Do not run two Gremlin profiles/feeders that write to the same vJoy device. The active Python module must be the **only** writer to its vJoy Y axis, Z axis and Button 30. Ordinary Gremlin mappings may own X and other buttons/hats; do not add a second response-curve/remap action to the scripted driving axes.

---

## Installation and included files

1. Install all required software listed above, including HidHide, vJoy and Joystick Gremlin.
2. Install a compatible ASI loader. Download `RealManual-v1.4.1.zip` from the [RealManual v1.4.1 release](https://github.com/Eradinelle/RealManual/releases/tag/v1.4.1), not GitHub's automatically generated source archives. The release ZIP includes the tested-compatible MW2005-HShifter v1.2 ASI. With the game closed, merge the ZIP's `scripts/` directory into the NFSMW installation directory, preserving its contents. Replace an older copy of `MW2005-HShifter.asi` if present and ensure the ASI loads exactly once. Keep the included README, changelog and license notices with the distribution. If installing from source instead, obtain the ASI from the [maintained fork's v1.2 release](https://github.com/Eradinelle/MW2005-HShifter/releases/tag/HShifter-v1.2) and place it directly in the game's `scripts/` directory.
3. Confirm that `RealManual.ahk`, `RealManual.ini` and `MW2005-HShifter.asi` are inside NFSMW's `scripts/` directory, and preserve the `Gremlin/`, `Gremlin/Profiles/` and `Utility/` subdirectories. If installing from the GitHub source repository instead of a packaged release, copy the RealManual files and subdirectories from the repository's `scripts/` directory into the game's `scripts/` directory, retaining the same internal structure. Copy the two XML templates from `scripts/Gremlin/Profiles/` into the Joystick Gremlin installation directory, leaving the original templates in place. After opening the appropriate template in Gremlin, attach its matching Python module from `scripts/Gremlin/`. Example layout:

   ```text
   Need for Speed Most Wanted/
   └── scripts/
       ├── MW2005-HShifter.asi
       ├── RealManual.ahk
       ├── RealManual.ini
       ├── Gremlin/
       │   ├── RealManual_Gremlin_Gamepad.py
       │   ├── RealManual_Gremlin_SimRig.py
       │   ├── RealManual_GremlinSignalSetup.ahk
       │   └── Profiles/
       │       ├── NFSMW Gamepad.xml
       │       └── NFSMW SimRig.xml
       └── Utility/
           ├── RealManual_DeviceIdentityProbe.ahk
           ├── RealManual_InputDetector.ahk
           └── RealManual_SetHandbrake.ahk

   Joystick Gremlin installation/
   ├── Joystick Gremlin executable
   ├── NFSMW Gamepad.xml
   └── NFSMW SimRig.xml
   ```

   This layout matches the release ZIP. The RealManual script, INI and supporting subdirectories can also be kept together in a dedicated `RealManual/` folder inside or outside the game installation, provided the ASI remains in the game's ASI-loading directory. Paths in this guide assume the packaged layout; adjust them if using a different location. The supplied XML templates contain no attached Python modules. During setup, select the matching Python file from your actual `Gremlin/` directory in Gremlin, configure its variables, and save the configured profile locally.
4. Use the diagnostic utilities to determine your physical bindings, configure the selected Gremlin profile, and edit `RealManual.ini`.
5. Start the active Gremlin profile, RealManual and NFSMW in the order described under [NFSMW setup](#nfsmw-setup). RealManual monitors the `speed.exe` process and handles gameplay while the game is focused.

`startup_log.txt` (if enabled) and `stats.txt` (when a statistics save is needed) are written beside RealManual. These are generated files, not installation requirements.

---

## Included utility scripts

The device identity probe, input detector and vJoy handbrake binding helper are located in `scripts/Utility/`. The Gremlin signal setup helper is located in `scripts/Gremlin/`. All paths below refer to the packaged installation layout.

### RealManual_DeviceIdentityProbe.ahk — identify devices and joystick slots

This read-only AutoHotkey v2 utility identifies the controller behind each currently responding **AHK joystick slot 1–16**. It uses WinMM and DirectInput, including DirectInput's joystick-ID property, rather than assuming the order of the DirectInput list equals the AHK slot order.

1. Connect the intended source devices and start any software supplying a virtual source. If HidHide is enabled, run the probe using the allowlisted AutoHotkey interpreter.
2. Launch `RealManual_DeviceIdentityProbe.ahk`. Click **Refresh** after changing connections. Use **Copy full report** when troubleshooting.
3. Find the relevant `--- AHK SLOT N ---` blocks and verify `IDENTITY: DIRECTINPUT SLOT-MATCHED`. Read the **DirectInput VID/PID** and **OEM registry identifier** fields. Do not infer identity from a generic `AHK JoyName` such as `Microsoft PC-joystick driver`.
4. Copy the matching `VID_XXXX&PID_XXXX` into `WheelHardwareId`, `GamepadHardwareId` or `HandbrakeHardwareId`. In manual enumeration mode, use the verified slot number instead. Unresolved or ambiguous identities must be investigated rather than guessed.

Example hardware IDs from the supplied configuration:

| Device | Example ID |
| --- | --- |
| G29 | `VID_046D&PID_C24F` |
| Arduino Leonardo USB handbrake | `VID_2341&PID_8036` |
| DS4 revision used by the supplied Gamepad INI | `VID_054C&PID_09CC` |

These are **examples, not universal IDs**. Other physical controllers and hardware revisions may use different IDs. Select the physical device both RealManual and Gremlin read. VID/PID identifies a model, not a serial number; two identical models cannot be uniquely distinguished by this automatic matching method.

### RealManual_InputDetector.ahk — identify axes, buttons and polarity

This read-only utility displays the live AHK axis values and pressed buttons. It refreshes approximately every 75 ms, scans slots **1–8** by default, and displays the available X/Y/Z/R/U/V axes and POV plus buttons 1–32. It is independent of the identity probe, which scans 1–16.

1. Launch `RealManual_InputDetector.ahk` with the intended hardware connected. Move a single control at a time.
2. Record the joystick input name (e.g. `1JoyY`), its released/pressed raw axis endpoints, or the button number. For POV, note the direction value; centered normally reports `-1`.
3. Use the identity probe to associate the numbered slot with the correct controller. Prefer the equivalent role alias (`Wheel:JoyY`, `Gamepad:JoyU`, `Handbrake:JoyR`) in the INI so bindings survive slot reordering.
4. Press **F9** to reload the detector and **Esc** to exit. If a controller occupies slot 9–16, temporarily increase `maxDevices := 8` in the detector to `16` or use another input diagnostic. The main RealManual script itself supports 1–16.

Exit the detector before playing so its global diagnostic shortcuts do not conflict with RealManual.

### RealManual_GremlinSignalSetup.ahk — capture the Gremlin signal keys

This helper emits **F23, F22, F21**, in that order, starting three seconds after launch and at three-second intervals. Each key is held for 100 ms and released; the utility exits automatically. It makes the extended function keys available to Gremlin's keyboard input recorder even if your keyboard lacks those keys.

With the game closed, stop RealManual and deactivate the Gremlin profile. In the script instance's variable configuration, prepare the keyboard capture controls. Launch the helper and record the appropriate key during its timed sequence. Repeat the helper if necessary, recording one variable at a time. Confirm that Reverse signal captures F23, Reverse clutch signal F22 and Engine off signal F21. Do not accidentally record a key intended for the next variable.

The helper's key array is hard-coded to the default signals. If you customize the INI signals, update the helper's `signalKeys` array or capture the corresponding custom keys manually. All three bindings must agree in both places. The utility is used only for setup; it does not remain running during gameplay.

### RealManual_SetHandbrake.ahk — bind vJoy Button 30 inside NFSMW

The Python pedal module uses vJoy Button 30 as the reverse-specific handbrake. NFSMW needs to learn that button as a controller handbrake binding even though no dedicated physical button produces it in the normal driving mode.

1. Configure vJoy Device 1 with at least 30 buttons. Open NFSMW's controller settings and choose vJoy as the controller.
2. Deactivate Joystick Gremlin (and any other feeder) so the utility can acquire exclusive vJoy access. Keep the vJoy driver enabled. Close/pause RealManual for setup.
3. Run `RealManual_SetHandbrake.ahk` using 64-bit AutoHotkey. It loads `%ProgramFiles%\vJoy\x64\vJoyInterface.dll`, acquires Device 1, waits **5 seconds**, presses Button 30 for **500 ms**, releases it, and relinquishes vJoy ownership before exiting.
4. During the five-second delay, select the game's controller handbrake assignment and wait for Button 30 to register. Save the binding and verify the keyboard `HandbrakeKey` is still mapped separately.
5. Reactivate the correct Gremlin profile before playing. If the utility cannot acquire the device, deactivate competing feeders. If it cannot load the DLL, check vJoy installation/path and use a matching 64-bit interpreter. The script assumes the stated path, device and button; change them only if all related bindings agree.

This is a one-time binding utility, not a gameplay script. Never run it while the active Gremlin feeder owns vJoy.

---

## Included controller profiles and Gremlin setup

Two kinds of profile are involved:

- **RealManual profiles** (`SimRig`, `Gamepad`) live in `RealManual.ini` and define which physical controller and transmission logic RealManual uses.
- **Joystick Gremlin profiles** (the XML files) define the physical device inputs and native mappings feeding vJoy. The supplied templates do not contain a Python module instance; you attach and configure the matching module during setup. RealManual's profile toggle does not load or activate a Gremlin profile.

### Included Gremlin profile templates

| Gremlin profile template | Python module to attach | Intended controller |
| --- | --- | --- |
| `NFSMW SimRig.xml` | `RealManual_Gremlin_SimRig.py` | G29-style independent pedals |
| `NFSMW Gamepad.xml` | `RealManual_Gremlin_Gamepad.py` | DS4-style Gamepad |

**Profile placement:** copy both XML files from `scripts/Gremlin/Profiles/` into the same folder as the Joystick Gremlin installation, beside its executable. Open the desired XML from there and retain the original templates. Keep the Python modules inside `scripts/Gremlin/`; they do not need to be copied into Gremlin's installation directory.

The supplied XML files contain physical-device mappings but **no attached Python script or saved Python script path**. This allows the template to be opened without first editing a machine-specific Python path. Even identical controller models on another PC can have different DirectInput instance GUIDs, so reassign devices to your own controllers if needed. Attach `RealManual_Gremlin_SimRig.py` for SimRig or `RealManual_Gremlin_Gamepad.py` for Gamepad and configure all nine script variables. Save a local copy of each configured profile.

Once saved with a Python module attached, your configured profile references that local script file. Keep the RealManual files and their supporting directories in a stable location. If you move it or transfer the configured XML to another computer, the saved path may no longer resolve. If the profile still opens, reselect the module through Gremlin; otherwise, reopen the supplied unattached template and configure it again. Retain the original templates for this purpose.

The supplied Gamepad template is intended to contain only Gamepad input mappings. If you add or reuse wheel mappings in a customized Gamepad profile, remove or disable them when using the Gamepad, especially if the wheel remains connected: otherwise two devices may write to the same vJoy X axis and buttons. Keep only the intended controller's mappings active. A new profile created from scratch with the same Python instance and mappings is equally valid.

### Load and configure the Python instance

1. Open the appropriate XML in Gremlin, with the profile inactive. If the supplied device GUIDs cannot be resolved, reassign the physical device and verify every input mapping in Input Viewer, or build a new local profile with mode **Default**.
2. Open the profile's user-script/module configuration and add the matching local `.py` file from your `scripts/Gremlin/` folder (`RealManual_Gremlin_SimRig.py` or `RealManual_Gremlin_Gamepad.py`). Create a single instance of that module. The supplied template has no script attached, so there is no existing Python path to replace. These modules are Gremlin user scripts, not standalone programs.
3. Set **Operating mode** to `Default` for the supplied single-mode profile. Select the physical accelerator and brake variables using their actual axis events. Select the vJoy output variables and keyboard signals using the table below. If Gremlin asks for unconfigured variables, complete them before activation.
4. Set the signal-key variables using `RealManual_GremlinSignalSetup.ahk` if necessary. The configured signal keys must match `[ReversePedalSignals]` in the INI. Save the profile as a local configured copy (for example, `NFSMW SimRig Local.xml` or `NFSMW Gamepad Local.xml`), keeping the supplied unattached template unchanged. Use the configured copy for subsequent gameplay; you do not need to attach the module again each time.
5. Keep direct Gremlin steering and button/hat mappings only for ordinary game controls. Remove any actions that independently write to Y, Z or Button 30. The XML can contain unused actions in its library; what matters is the actions attached to active inputs and active script instances.

| Python variable | SimRig source | Gamepad source |
| --- | --- | --- |
| Operating mode | Default | Default |
| Accelerator | `G29 accelerator`: physical G29 Y Axis (Gremlin axis 2) | `Gamepad R2`: physical R2 trigger (example axis 5) |
| Brake | `G29 brake`: physical G29 Z Rotation (Gremlin axis 6) | `Gamepad brake`: physical right-stick vertical axis (example axis 6) |
| Reverse signal (F23) | F23 | F23 |
| Reverse clutch signal (F22) | F22 | F22 |
| Engine off signal (F21) | F21 | F21 |
| vJoy throttle | Device 1 / Y Axis | Device 1 / Y Axis |
| vJoy brake/reverse | Device 1 / Z Axis | Device 1 / Z Axis |
| vJoy reverse handbrake | Device 1 / Button 30 | Device 1 / Button 30 |

If the chosen Gamepad source does not match the example raw polarity, edit the calibration constants in `RealManual_Gremlin_Gamepad.py` (`ACCEL_RELEASED`, `ACCEL_PRESSED`, `BRAKE_RELEASED`, `BRAKE_PRESSED`) to match Gremlin's **signed -1 to +1 values**, and independently calibrate its INI settings using AutoHotkey's 0–100 scale. Changing one does not automatically change the other. The independent SimRig module defaults to +1 released and -1 pressed for both pedals, with the same four endpoint constants available for other hardware. Both modules apply Gremlin’s saved physical-axis calibration before normalizing these endpoints; calibrate the physical inputs in Gremlin, then verify the signed values in Input Viewer.

### SimRig physical input versus game output

| Physical control | AHK binding in supplied INI | Gremlin physical input | Game-facing output |
| --- | --- | --- | --- |
| Steering | Not needed | X Axis (1) | vJoy X Axis, full centered range |
| Accelerator | `Wheel:JoyZ` | Y Axis (2), +1 → -1 | Script owns vJoy Y/Z according to routing state |
| Brake | `Wheel:JoyR` | Z Rotation (6), +1 → -1 | Script owns vJoy Z/Button 30 according to routing state |
| Clutch | `Wheel:JoyY` | Slider (7), +1 → -1 | RealManual only |
| H-shifter | `Wheel:Joy13`–`Joy19` | Physical buttons | RealManual only |
| Paddles | `Wheel:Joy5`, `Wheel:Joy6` | Physical buttons | RealManual-managed gear commands |
| Ignition | `Wheel:Joy24` | Physical button | RealManual only |
| External handbrake | `Handbrake:JoyR` | Separate USB lever | RealManual `HandbrakeKey` |

The Gremlin axis labels and AHK axis names are not interchangeable. Verify them with the correct tool. The supplied SimRig XML forwards steering and a selection of ordinary wheel buttons. It also includes some buttons used by RealManual; do not bind those virtual buttons to duplicate game actions. Remove unused virtual mappings if desired.

For combined pedals with scripted conventional reverse/engine-off inhibition, set `USE_COMBINED_PEDALS = True` in the SimRig Python module, select the same centered physical axis in both accelerator and brake variables, and set `COMBINED_BRAKE_INCREASES` to match the INI's `BrakeAxisIncreasesWhenPressed`. Set `UseCombinedPedals=1` and `ReversePedalMode=0` in the SimRig INI. The supplied independent-pedals XML and Python defaults do not do this automatically; validate both half-axes before enabling simulation.

### Gamepad physical input versus game output

| Physical control | AHK binding in supplied INI | Destination |
| --- | --- | --- |
| Left stick X | Not needed | vJoy X Axis, full centered range |
| R2 accelerator | `Gamepad:JoyU` | Script owns vJoy Y/Z according to routing state |
| Right stick down | `Gamepad:JoyR` | Script owns vJoy Z/Button 30 according to routing state |
| L2 clutch | `Gamepad:JoyV` | RealManual only |
| R1 / L1 | `Gamepad:Joy6` / `Gamepad:Joy5` | RealManual sequential shifting |
| Right stick up | `Gamepad:JoyR` | RealManual ignition |
| Square | `Gamepad:Joy1` | RealManual `HandbrakeKey` |

The brake and ignition intentionally share one stick axis in opposite directions. The INI uses independent endpoints for each action, and the Python brake normalization clamps motion in the ignition direction to zero braking. The Gamepad XML maps left-stick steering, selected face/auxiliary buttons and a hat to vJoy; adjust these to match your desired native game controls. Do not simultaneously use the forwarded Square button as a native handbrake while RealManual owns it.

### Verify pedal routing before launching the game

Activate only the intended profile and view vJoy Device 1 in Gremlin Input Viewer. Exercise the actual physical inputs from rest through full travel, including simultaneous throttle/brake. With both pedals released, both virtual driving axes should be centered (signed `0`, equivalent to AHK `50`). Steering should still operate normally.

| Routing state | vJoy Y (accelerate) | vJoy Z (brake/reverse) | vJoy Button 30 |
| --- | --- | --- | --- |
| Default (no signals) | `-gas` | `+brake` | Released |
| F23 held — Reverse | Center | `+gas` | Pressed at approximately 20% physical brake travel |
| F22 held — Reverse clutch-neutral | `-gas` | Center | Pressed at approximately 20% physical brake travel |
| F21 held — Engine off | Center | Center | Released |

Here `gas` and `brake` denote normalized 0–1 actuation; the vJoy values use -1 to +1. F21 has priority over both reverse signals; F22 has priority if both reverse signals briefly overlap. The Python modules sample both configured physical axes through Gremlin R16.2’s DILL backend, apply Gremlin’s axis calibration, and resample all three Windows signal-key levels on input/signal events and approximately every 20 ms. An engine-off press requests immediate inhibition. There are no persistent pedal-value or reverse-signal latches in the scripts. Detectable input or output failures trigger a best-effort release of both driving axes and Button 30, with deduplicated diagnostics in Gremlin’s User log. This improves recovery after missed events or reactivation but does not guarantee that a disconnected driver reports every failure, nor can it reset vJoy while Gremlin is inactive or unable to write. The reverse brake is **digital handbrake braking**, not an analog service brake. Its threshold is in the Python module, not `BrakeActivePercent` or the INI's ordinary handbrake threshold.

For setup testing, the helper can pulse the three default signals while you inspect virtual outputs, with RealManual stopped and the game closed. Test F21 held across activation and released afterward, F22/F23 overlap and release, and pedals held across activation and then released. Check that no stale throttle, reverse or handbrake value persists. Disconnect/reconnect tests should be performed with the game closed; a detectable missing device should center both driving axes and release Button 30. If an output write fails, check vJoy ownership and the Gremlin User log before proceeding. For the final check, start RealManual and exercise the actual gear/clutch/ignition behaviors. Verify that each signal releases when the corresponding state ends. If F21 fails to center both axes, do not enable engine simulation; if the reverse signals do not route correctly, do not enable `ReversePedalMode`.

---

## RealManual.ini configuration

Edit the supplied `RealManual.ini` to match your hardware and preferred settings. Values are AutoHotkey input names, numbers or `0`/`1` booleans. Inline `//` and `;` comments are supported when separated from the value by whitespace. Blank optional bindings disable their feature. Reload RealManual after editing the file (default `Ctrl+F3` or **Reload Config** from the tray menu). The startup report shows effective settings and warnings; these may differ from the requested INI values if an optional feature is unavailable.

### Profiles, automatic enumeration and manual slots

```ini
[Profiles]
ActiveProfile = 1
ToggleProfileButton = ^F12

[JoystickDevices]
AutoEnumerateDevices = 1
GamepadHardwareId = VID_054C&PID_09CC
WheelHardwareId = VID_046D&PID_C24F
HandbrakeHardwareId = VID_2341&PID_8036
```

`ActiveProfile=0` selects Gamepad; `1` selects SimRig. In automatic mode, the setting is a preference. The sole resolved primary controller wins when only one is detected; if both are resolved, the configured preference is used. Neither primary controller, an invalid primary hardware ID or an ambiguous match causes startup to fail rather than guess. The handbrake alone does not qualify as a primary controller. An unavailable optional handbrake does not invalidate an otherwise usable primary device.

For fixed manual slots, set `AutoEnumerateDevices=0` and assign `GamepadSlot`, `WheelSlot` and `HandbrakeSlot` from the probe (1–16; blank means unassigned). Manual mode uses the configured profile. Slot assignments can change after a reboot or reconnect; in auto mode they are ignored.

| Example binding | Meaning |
| --- | --- |
| `Wheel:JoyY` | Y axis on the currently resolved wheel |
| `Gamepad:Joy6` | Button 6 on the currently resolved Gamepad |
| `Handbrake:JoyR` | R axis on the optional handbrake |
| `3JoyR` | R axis on fixed joystick slot 3 |
| `Joy13` | Button 13 on the default joystick slot |
| `F4`, `Space`, `^F12` | Keyboard key or configured hotkey |

Role-based aliases are preferred for automatic enumeration. Direct numbered bindings intentionally bypass alias resolution. Match each setting's input type: an axis field cannot be populated with a button, and a SimRig shift-position input needs a button or keyboard key. Gamepad action fields also accept analog axes and POV directions. Hotkey syntax is distinct from a sampled physical key.

### Shared sections

| Section | Settings and purpose |
| --- | --- |
| `[General]` | `WriteStartupLog`, `EnableToolTips`, `ToolTipDurationMs` (100–30000 ms), `ExitWhenNFSCloses` (exit after the tracked game closes; supplied INI = 1, script fallback = 0). |
| `[Profiles]` | `ActiveProfile`, `ToggleProfileButton`. |
| `[JoystickDevices]` | `AutoEnumerateDevices`, per-role `Slot` and `HardwareId` fields. |
| `[Hotkeys]` | Configurable shortcuts for controls, overlays and capture (see table below). Blank disables a shortcut. |
| `[GameKeys]` | `ForwardKey`, `ReverseKey`, `HandbrakeKey`: ordinary NFSMW keyboard accelerator, brake/reverse and handbrake. These must match the game. |
| `[ReversePedalSignals]` | `ReverseSignalKey`, `ReverseClutchSignalKey`, `EngineOffSignalKey`. Three distinct unused F1–F24 keys; defaults F23/F22/F21. Match the Gremlin instance. |
| `[Timing]` | `KeyHoldMs` (1–250 ms, default 18); `ScanIntervalMs` (1–100 ms, default 5) for focused gameplay. These are requested intervals, not guaranteed real-time precision. |
| `[Stopwatch]` | `StopwatchRefreshMs` (20–1000 ms, default 50); `StopwatchMaxLines` (1–50, default 10, including current lap). |
| `[Statistics]` | `TrackShifts`, `TrackStalls`, `TrackRaceRestarts`, `ClearAllTimeOnStartup`. The tracking flags are enabled in the supplied INI but default off if omitted. |

```ini
[GameKeys]
ForwardKey = w
ReverseKey = s
HandbrakeKey = Space

[ReversePedalSignals]
ReverseSignalKey = F23
ReverseClutchSignalKey = F22
EngineOffSignalKey = F21
```

The driving-key outputs are used for simulation effects and conventional reverse assistance. They must be valid keyboard driving keys, distinct from the handbrake key; avoid reusing them or the signal keys for other purposes. The fixed direct-gear protocol is not configurable under `[GameKeys]`.

### SimRig sections

| Section | Settings and purpose |
| --- | --- |
| `[Profile.SimRig.Hotkeys]` | `IgnitionButton`: optional physical ignition shortcut, independent of `EnableStalling`. Without a usable ignition binding, manual ignition is unavailable and automatic stalling is disabled. |
| `[Profile.SimRig.Transmission]` | `StartInSequentialMode` (0 H-pattern, 1 sequential); `MaxForwardGear` (5–7, default 6). |
| `[Profile.SimRig.Clutch]` | `RequireClutch`, `ClutchActsAsNeutral`, optional `ClutchAxis`, `ClutchAxisIncreasesWhenPressed`, `ClutchThreshold` (1–99, default 40). |
| `[Profile.SimRig.Pedals]` | `UseCombinedPedals`, `CombinedPedalAxis`, `ThrottleAxis`, `BrakeAxis`, `ThrottleAxisIncreasesWhenPressed`, `BrakeAxisIncreasesWhenPressed`, `BrakeActivePercent` (0–100, default 10), `ReversePedalMode`. |
| `[Profile.SimRig.HPattern]` | `Gear1Button` through `Gear6Button`, `ReverseButton`: all seven positions must be readable and distinct for H-pattern use. Leave blank when no H-shifter is available. |
| `[Profile.SimRig.Sequential]` | `InvertSequentialShifter`, `SequentialUpshiftButton`, `SequentialDownshiftButton`, `PaddleUpshiftButton`, `PaddleDownshiftButton`, plus brake-hold recovery settings below. |
| `[Profile.SimRig.Handbrake]` | Optional `HandbrakeAxis`, `HandbrakeAxisIncreasesWhenPulled`, `HandbrakeThreshold` (1–99, default 20), `EnableShifterHandbrake`, `ShifterHandbrakeButton`. |
| `[Profile.SimRig.Stalling]` | Automatic stalling and ignition threshold settings below. |
| `[Profile.SimRig.ReverseAssist]` | `EnableReverseAssist`, `EngageBrakePercent` (0–100, default 20). Conventional reverse only, with usable clutch telemetry. |

Example independent-pedal mapping (matches the supplied INI's example hardware):

```ini
[Profile.SimRig.Clutch]
RequireClutch = 1
ClutchActsAsNeutral = 1
ClutchAxis = Wheel:JoyY
ClutchAxisIncreasesWhenPressed = 0
ClutchThreshold = 40

[Profile.SimRig.Pedals]
UseCombinedPedals = 0
CombinedPedalAxis =
ThrottleAxis = Wheel:JoyZ
BrakeAxis = Wheel:JoyR
ThrottleAxisIncreasesWhenPressed = 0
BrakeAxisIncreasesWhenPressed = 0
BrakeActivePercent = 10
ReversePedalMode = 1

[Profile.SimRig.Handbrake]
HandbrakeAxis = Handbrake:JoyR
HandbrakeAxisIncreasesWhenPulled = 1
HandbrakeThreshold = 20
EnableShifterHandbrake = 0
ShifterHandbrakeButton = Wheel:Joy14
```

The G29 brake and the separate handbrake both use `JoyR` in this example, but belong to **different physical devices**. `Wheel:JoyR` is not interchangeable with `Handbrake:JoyR`.

For combined pedals, select `UseCombinedPedals=1`, assign `CombinedPedalAxis`, and set `BrakeAxisIncreasesWhenPressed` to match the raw brake direction. Separate throttle/brake bindings are ignored in this mode; the combined axis is split around a fixed center of 50. Set `ReversePedalMode=0`. For separate pedals, use two distinct readable axes and their own polarity flags.

The supplied H-pattern mapping is six forward positions plus reverse. The seventh gear is available through sequential/paddle/manual direct-gear control when supported by the ASI and car; there is no `Gear7Button` setting. For sequential mode, a complete, distinct lever pair **or** paddle pair is sufficient. If both are configured, either may shift. Inversion applies to the sequential lever, not paddles.

### Gamepad sections

| Section | Settings and purpose |
| --- | --- |
| `[Profile.Gamepad.Transmission]` | `MaxForwardGear` (5–7); Gamepad is always sequential. |
| `[Profile.Gamepad.Clutch]` | `RequireClutch`, `ClutchActsAsNeutral`, `ClutchThreshold`. |
| `[Profile.Gamepad.Pedals]` | `ReversePedalMode` (0 conventional, 1 accelerator-controlled via Gremlin). |
| `[Profile.Gamepad.Inputs]` | `ClutchSource`, `ThrottleSource`, `BrakeSource`, `HandbrakeSource`, `UpshiftSource`, `DownshiftSource`, `IgnitionSource`; optional `<Action>POVDirection` fields. |
| `[Profile.Gamepad.AxisCalibration]` | `<Action>Released` and `<Action>Pressed` for each analog source (0–100, distinct endpoints). |
| `[Profile.Gamepad.Activation]` | `AnalogActivationPercent`, `AnalogReleasePercent`, `AnalogHandbrakeActivationPercent`, `AnalogHandbrakeReleasePercent` (0–100; activation must exceed release). |
| `[Profile.Gamepad.Sequential]` | Brake-hold recovery settings below. |
| `[Profile.Gamepad.Stalling]` | Automatic stalling and ignition settings below; `BrakeActivePercent` (0–100, default 10) also lives here for Gamepad. |

Example Gamepad action bindings and axis calibration:

```ini
[Profile.Gamepad.Inputs]
ClutchSource = Gamepad:JoyV
ThrottleSource = Gamepad:JoyU
BrakeSource = Gamepad:JoyR
HandbrakeSource = Gamepad:Joy1
UpshiftSource = Gamepad:Joy6
DownshiftSource = Gamepad:Joy5
IgnitionSource = Gamepad:JoyR

[Profile.Gamepad.AxisCalibration]
ClutchReleased = 0
ClutchPressed = 100
ThrottleReleased = 0
ThrottlePressed = 100
BrakeReleased = 50
BrakePressed = 100
IgnitionReleased = 50
IgnitionPressed = 0

[Profile.Gamepad.Activation]
AnalogActivationPercent = 60
AnalogReleasePercent = 40
AnalogHandbrakeActivationPercent = 20
AnalogHandbrakeReleasePercent = 15
```

Input type is inferred from the source: axis, button, keyboard key or POV. Calibration is used only for analog sources; other action calibration pairs in the supplied INI may remain unchanged unless you bind those actions to axes. The examples above intentionally use a centered stick for brake/ignition in opposite directions. For a POV source, set its corresponding direction in `[Profile.Gamepad.Inputs]`, e.g. `UpshiftSource=Gamepad:JoyPOV` and `UpshiftPOVDirection=0` for up. Valid directions are `0`, `4500`, `9000`, `13500`, `18000`, `22500`, `27000`, `31500` (45° increments). Use distinct shift sources; the candidate validator rejects identical upshift/downshift source bindings, even if different POV directions are supplied.

Axis calibration describes **raw physical positions**. RealManual converts these into normalized 0–100% actuation. For clutch logic only, it then uses **clutch-release percentage** (0 fully pressed, 100 released). Hysteresis prevents analog digital actions repeatedly triggering near one threshold: they activate at/above the activation setting and release at/below the release setting. Buttons and keyboard/POV actions are binary.

### Shared profile thresholds

The following settings are independently configurable in both profiles' corresponding sections.

| Section / setting | Meaning | Range / fallback |
| --- | --- | --- |
| Sequential / `EnableBrakeHoldGearReset` | Sustained braking selects first in sequential mode; ignored in reverse-pedal mode | 0/1; SimRig 1, Gamepad 0 |
| Sequential / `BrakeHoldResetMs` | Required duration above hard-braking threshold | 100–10000 ms / 2000 |
| Sequential / `BrakeResetPercent` | Normalized brake actuation must exceed this threshold | 0–100 / 40 |
| Stalling / `EnableStalling` | Enables eligible automatic stalls only; manual ignition is independent | 0/1 / 0 |
| Stalling / `ClutchReleaseThreshold` | Minimum clutch-release percentage for stall evaluation | 1–99 / 60 |
| Stalling / `ThrottleThreshold` | Minimum driving actuation to avoid first/reverse stalling | 0–100 / 15 |
| Stalling / `RestartClutchThreshold` | Maximum clutch-release percentage for ignition restart when either clutch feature is enabled | 0–99 / 15 |
| Stalling / `ThrottleBlipMs` | Duration of ignition/stall effects | 1–2000 ms / 500 |
| Stalling / `NoInputStallDelayMs` | Delay after qualified low-driving-input condition | 0–1500 ms / 700 |
| Stalling / `BrakeResetStallGraceMs` | Stall protection after brake release following brake-hold recovery | 0–1000 ms / 100 |

For predictable thresholds, keep `RestartClutchThreshold` at or below `ClutchThreshold` when ignition and either clutch feature are available, `ClutchReleaseThreshold` above `ClutchThreshold` when automatic stalling is used, and conventional `BrakeResetPercent` / `EngageBrakePercent` above `BrakeActivePercent`.

The supplied INI enables both `ReversePedalMode` and `EnableStalling`; it is intended for the scripted setup. If you choose conventional reverse, set `ReversePedalMode=0` for that profile. The F21 pedal gate must work for both manual shutdown and automatic stalls, regardless of reverse mode. If inhibition cannot be verified, stop gameplay and correct the middleware configuration; disabling `EnableStalling` alone does not disable manual ignition. To disable engine simulation entirely, leave the active profile’s ignition binding blank and set `EnableStalling=0`. `EnableBrakeHoldGearReset` and SimRig `EnableReverseAssist` may be configured as 1 but are effectively disabled in accelerator-controlled reverse.

### Optional hardware and effective capabilities

RealManual disables unusable optional bindings and reports the effective configuration. It does not automatically assume an unavailable control has been safely released during a live shift.

| Hardware or binding unavailable | Effective behavior |
| --- | --- |
| Clutch | Both clutch features and conventional reverse assist disabled; automatic clutch-related stalling unavailable. Manual ignition remains available with a usable ignition binding and does not require clutch actuation for restart. |
| External handbrake / Gamepad handbrake | Optional manual handbrake input disabled. Engine-off forced braking still uses `HandbrakeKey`. |
| Incomplete H-pattern | H-pattern disabled; falls back to sequential if a valid pair exists. |
| Incomplete lever or paddle pair | That pair is disabled; the other valid pair may still support sequential mode. |
| Shifter handbrake conflict | Disabled if it would suppress the only shift pair. |
| Ignition | Manual ignition unavailable; automatic stalling disabled to avoid an unrecoverable off-state. |
| Required primary controller / driving inputs / all shift paths | Profile rejected if necessary inputs are unavailable. |

A driver may advertise a shifter/accessory button even when that accessory is not physically attached. A reported capability is not a substitute for pressing each control during setup. Leave unused bindings blank. For a clutchless rig, explicitly configure `RequireClutch=0` and `ClutchActsAsNeutral=0`.

---

## NFSMW setup

### 1. Confirm the fixed MW2005-HShifter protocol

| Keyboard key | Direct gear |
| --- | --- |
| `0` | Reverse |
| `N` | Neutral |
| `1`–`7` | Forward gears 1–7 |

The protocol keys are reserved and are also RealManual's manual synchronization shortcuts while NFSMW is focused. Do not assign ordinary game controls or configurable RealManual hotkeys to them. Actual available gears depend on the car and compatible ASI; configure the appropriate `MaxForwardGear`.

### 2. Bind the keyboard and controller inputs

Activate the selected Gremlin profile, then launch NFSMW with **vJoy Device** as the only intended game-visible controller. In **Options → Controls**, configure the following keyboard and controller inputs. Menu labels may differ with game mods.

| Game action | Keyboard | Scripted vJoy controller |
| --- | --- | --- |
| Accelerate | `ForwardKey` (W in the supplied INI) | Y Axis |
| Brake / Reverse | `ReverseKey` (S) | Z Axis |
| Steer left/right | Your preferred keys | X Axis |
| Handbrake | `HandbrakeKey` (Space) | Button 30 for reverse-pedal braking (use `RealManual_SetHandbrake.ahk`) |
| Shift up/down | Do not use native shifts during RealManual operation | Leave unassigned for all RealManual-managed inputs |
| NOS, Speedbreaker, camera, menus, etc. | Your preferred keys | Your selected unused virtual buttons/hat |

Use the game's keyboard and controller binding slots so the handbrake keyboard key and Button 30 can both work. Button 30 is separate from the regular physical handbrake input, which RealManual translates to the keyboard key. Bind it with the utility while Gremlin is inactive, then reactivate Gremlin. Do not map the regular physical clutch, gear positions or ignition as independent game actions.

Verify steering, forward throttle and brake from rest; confirm the game does not accelerate or scroll menus with the pedals released. Check the direct protocol, clutch and shift behavior before turning on other simulation options. NFSMW may require bindings to be re-entered after changing devices; save via the game's normal exit flow.

### 3. Normal startup sequence

1. Connect the intended physical controller and start its required driver/middleware (e.g. LGS for the G29).
2. Load and activate the matching Gremlin profile. Check that the game-visible vJoy inputs are released/centered and only the correct input devices are mapped. Confirm HidHide's allowlist and visibility.
3. Start `RealManual.ahk` with the configured INI. Confirm the startup report identifies the correct profile, hardware roles, transmission, clutch and reverse/engine capabilities. Open `startup_log.txt` or the tray **Open Validation Log** item if needed.
4. Launch NFSMW. The script also supports being started after the game. Test the gear controls, braking and ignition in a safe stationary/free-roam situation before racing.

If you reload RealManual or reactivate Gremlin for ordinary gameplay, release physical controls first and verify pedal routing agrees with the current signal levels; following a RealManual reset, routing should return to Default. Avoid changing Gremlin profiles while a reverse/engine-off signal is held; reload/reset RealManual and verify the signals and output axes before continuing.

### Important: RealManual profile selection is not NFSMW controller selection

NFSMW was observed to select one external controller per launch and may favor the wheel or even an external handbrake when several game-visible devices are present. RealManual's hardware enumeration and `Ctrl+F12` select the source profile, not the device used by the game. The game sees the same vJoy Device 1 when using the two supplied scripted profiles, but Gremlin's active feeder and RealManual's source must still agree. Do not assume a live RealManual profile change switches Gremlin or NFSMW's native input configuration.

**Recommended controller-change workflow:**

1. Exit NFSMW completely, release inputs, and deactivate the old Gremlin profile. Stop/disconnect or isolate unwanted source devices and other game-visible controllers. vJoy may remain enumerated even when its feeder is stopped.
2. Activate the new Gremlin profile. Ensure only the intended source owns the virtual axes/buttons and vJoy remains the only game-visible driving controller.
3. Check `ActiveProfile` if both primary sources remain readable to RealManual; automatic enumeration chooses the sole primary source otherwise. Start/reload RealManual if it exited, or allow its new-game PID refresh if `ExitWhenNFSCloses=0`.
4. Relaunch NFSMW and verify/rebind the game controls. `Ctrl+F12` is useful for supported live profile switching but is not a replacement for the game/controller handoff procedure.

---

## Features and runtime behavior

### Configurable shortcuts

These are the bindings shipped in the supplied INI. Hotkeys support AutoHotkey modifiers: `^` = Ctrl, `+` = Shift, `!` = Alt, `#` = Win. Leave optional shortcuts blank to disable them. Shared shortcuts resolve at startup; SimRig-specific bindings are refreshed with profile activation.

| Default | INI setting | Function |
| --- | --- | --- |
| F1 | `HelpButton` | Show live help and active settings |
| F2 | `ResetButton` | Reset simulated engine/transmission state and synchronize first gear |
| F3 | `PauseButton` | Pause/resume gameplay processing |
| Ctrl+F3 | `ReloadButton` | Reload configuration/script |
| Ctrl+F12 | `ToggleProfileButton` (Profiles) | Switch RealManual controller profile, subject to guards |
| F4 | `ToggleTransmissionModeButton` | SimRig H-pattern ↔ sequential |
| Shift+F4 | `ToggleSequentialShifterInvertButton` | Invert SimRig sequential lever |
| Ctrl+F4 | `ToggleMaxForwardGearButton` | Cycle 5 → 6 → 7 → 5 |
| F5 | `ToggleClutchRequiredButton` | Toggle clutch requirement |
| Shift+F5 | `ToggleClutchNeutralButton` | Toggle clutch-to-neutral |
| F6 | `ToggleShifterHandbrakeButton` | Toggle optional SimRig sequential shifter handbrake |
| F7 | `ToggleStallingButton` | Toggle automatic stalling only; ignition and the current engine state are unaffected |
| Wheel button 24 (example) | SimRig `IgnitionButton` | Engine shutoff/restart |
| Right stick up (example) | Gamepad `IgnitionSource` | Engine shutoff/restart |
| F8 | `StopwatchButton` | Start/pause stopwatch |
| Shift+F8 | `StopwatchLapButton` | Record lap and begin next lap |
| Ctrl+F8 | `StopwatchClearButton` | Clear stopwatch/laps |
| F9 | `StatsShiftsButton` | Toggle shift statistics |
| Shift+F9 | `StatsStallsButton` | Toggle stall statistics |
| Ctrl+F9 | `StatsRaceRestartsButton` | Toggle race-restart statistics |
| F10 | `RaceRestartButton` | Manually record a race restart |
| F11 | `PerformanceDisplayButton` | Toggle RealManual performance overlay |
| Blank | `SaveInstantReplayButton` | NVIDIA Overlay Alt+F10 |
| Blank | `CaptureScreenshotButton` | NVIDIA Overlay Alt+F1 |
| 0, N, 1–7 | Fixed protocol | Direct-gear synchronization |

The tray menu provides reload, pause/resume, validation log and exit. Gameplay actions are focus-guarded where appropriate. The direct gear keys and manual reset are for synchronization; RealManual cannot read the actual game gear to confirm that another mod or native shift did not change it. In particular, F2 is not a race restart: it resets RealManual's gear/engine state, not NFSMW's race session or statistics.

### H-pattern, sequential and paddle shifting

Both transmission modes use the direct gear protocol for completed gear output. The **SimRig** profile supports H-pattern and sequential modes when their physical inputs are available. **Gamepad** is sequential only.

- H-pattern uses a complete physical selector map. An unreadable or ambiguous selection is not interpreted as neutral. Moving the shifter to a new position restores its authority over the transmission; stationary positions do not continuously overwrite valid manual/paddle overrides.
- Sequential uses one gear step per accepted lever, paddle or Gamepad action. Release the control before requesting another shift. Simultaneous conflicting shift directions are not accepted. Forward selection respects the configured maximum; reverse is one step below neutral while the engine is running.
- Paddles are genuine shift inputs in both SimRig modes. In sequential they share the lever's gear selection logic. In H-pattern they may establish a temporary forward/neutral override while the lever stays stationary; physical reverse/selector movement constrains that authority. A complete paddle pair can also replace an unavailable sequential lever.
- Manual direct gear commands update RealManual's tracked gear and may establish an H-pattern override. Manual and recovery synchronization are not ordinary driver-shift statistics.

Live mode, clutch and gearbox-limit changes reconcile the tracked transmission state instead of carrying old deferred transactions into the new settings. Entering H-pattern requires the physical selector to be available and neutral. Pending clutch transactions and unavailable hardware can block changes. Use F1/status notifications to see the result.

### Clutch simulation

`RequireClutch` and `ClutchActsAsNeutral` are independent. The former controls whether normal shifting requires the clutch; the latter temporarily commands neutral while it is held. Clutch state uses normalized release percentage, not raw axis direction.

| Require clutch | Clutch acts as neutral | Sequential behavior | H-pattern behavior |
| --- | --- | --- | --- |
| 0 | 0 | Immediate shift on a new accepted edge | Physical forward selection engages directly; moving to neutral commands neutral |
| 1 | 0 | Select while clutch held; engage final destination on release | Forward engagement waits for clutch release; physical neutral has its own path |
| 0 | 1 | Hold clutch to command neutral; select a destination while held or shift directly while released | Hold clutch to command neutral; release engages target; released-clutch forward changes may engage directly |
| 1 | 1 | Clutch required; hold commands neutral, release engages selected destination | Clutch required; hold commands neutral, release engages selected destination |

For example, in second gear with `RequireClutch=1` and `ClutchActsAsNeutral=0`, hold the clutch and request two upshifts. RealManual selects fourth internally, retains the original engaged gear, and commands fourth once on clutch release. If the selected gear returns to the original, no redundant gear pulse is needed. Deferred accepted selections may count as shifts even when only the final gear is sent to the game.

### Reverse pedal modes

**Conventional reverse (`ReversePedalMode=0`):** NFSMW uses its normal brake/reverse control to drive backwards. RealManual maintains sequential reverse when the game would otherwise fall back to first. SimRig's optional Reverse Assist can send the configured digital `ReverseKey` during eligible reverse braking; its engagement/release thresholds are `EngageBrakePercent` and `BrakeActivePercent`. It is not available in Gamepad and requires usable clutch telemetry.

**Accelerator-controlled reverse (`ReversePedalMode=1`):** With the scripted Gremlin profile active, the accelerator drives the game's reverse axis when reverse is selected, and physical brake actuation controls the separate vJoy digital handbrake. With clutch-to-neutral active and reverse selected, F22 returns the accelerator to forward-throttle routing while suppressing the reverse axis; the brake still controls the reverse-specific handbrake. Returning to normal driving releases the reverse signals. SimRig must use separate pedals in this mode.

The active reverse-driving threshold is `BrakeActivePercent` applied to the relevant normalized driving input (throttle in accelerator-controlled reverse, brake in conventional reverse). Conventional Reverse Assist and sequential brake-hold reset are disabled when realistic reverse is enabled. In sequential mode, shift down from first to neutral and again to reverse; up from reverse returns to neutral. H-pattern uses its physical reverse position or a valid manual reverse override.

NFSMW can leave reverse when the driving input is released; RealManual uses tracked reverse selection and edge-latched gear commands to re-establish reverse as needed. This is a protocol-based simulation, not a native drivetrain rewrite.

### Sequential brake-hold recovery

In conventional reverse mode, enable `EnableBrakeHoldGearReset` to select first after holding the brake above `BrakeResetPercent` for `BrakeHoldResetMs`. It does not reset a selected reverse gear. The behavior avoids forcing forward engagement while clutch-to-neutral intentionally holds neutral, disarms the lever until released, clears queued shift state, and provides stall immunity during the qualifying braking period and configured grace after release. It is not a vehicle-speed-based downshift system.

### Stalling and engine-off simulation

`EnableStalling=1` enables automatic clutch-related stalling when a usable ignition input and at least one active clutch feature are available. Manual ignition shutoff/restart is independent of this setting and is available whenever the active profile has a usable ignition binding. F7 toggles automatic stalling only; an engine that is already off remains off, with pedal inhibition and engine-off braking intact. RealManual uses first/reverse engagement, clutch-release percentage and normalized driving input for stall detection. It does not read vehicle speed, RPM, engine torque or actual gearbox memory.

- A completed clutch cycle in first or reverse can trigger an immediate stall when the clutch is released without sufficient driving input. With clutch required but clutch-neutral disabled, the script can recognize a clutch cycle without sending neutral.
- Delayed stalling requires a qualified engagement and adequate prior driving input before the low-input timer starts. It is not an unconditional timer that starts at every neutral or first-gear selection. Startup and brake-reset protection suppress inappropriate stalls.
- In conventional reverse, the stall driving threshold uses the brake; in realistic reverse it uses the accelerator. A simulated automatic stall attempts a directional jerk and is counted after committed shutdown. Manual ignition shutoff is not counted as an automatic stall.
- Shutdown retains the completed engaged gear instead of automatically forcing neutral. F21 requests inhibition of both virtual driving axes, and the script blocks the configured keyboard driving keys during active engine-off gameplay. The **Engine off** tooltip appears when the driver attempts to use the pedals/keyboard driving keys, if tooltips are enabled.
- The transmission and clutch remain usable while off, allowing neutral and forward gear selection with the configured clutch rules. New reverse selection is blocked. Reverse assist, automatic stall evaluation and brake-hold recovery are suspended while off.

The F21 gate is retained across focus loss/pause while the engine is off, but ordinary held handbrake/reverse-assist outputs are released while gameplay is inactive. Forced braking is reapplied by active gameplay handling. RealManual cannot receive a Gremlin acknowledgement; confirm inhibition works on the actual virtual outputs. Do not rely on it as a game-physics or safety interlock. Exiting/reloading RealManual releases signals and resets its simulated engine state.

### Handbrake and parking brake

RealManual always handles its configured regular physical handbrake source(s) by sending `[GameKeys] HandbrakeKey`. The external analog lever and optional SimRig sequential shifter handbrake may coexist. The Gamepad handbrake can be a button, key, POV or calibrated analog source. The shifter handbrake requires sequential mode; if it overlaps a lever shift, a usable paddle pair is needed so the only shift path is not suppressed.

| Simulated engine | Completed gear | Handbrake behavior |
| --- | --- | --- |
| Running | Any | Normal momentary physical input |
| Off | Neutral | Released unless manual parking brake is latched |
| Off | Non-neutral | Forced handbrake to simulate an engaged drivetrain |
| Off | Gear-output/pedal-gate uncertainty | Forced handbrake while the relevant state is uncertain |

While the engine is off, a fresh pull of either configured regular handbrake input toggles the parking-brake latch; release to rearm before toggling again. The latch remains independent of the forced in-gear brake, so moving to neutral releases forced braking but does not clear a manually latched parking brake. A successful ignition restart clears the latch and requires a held handbrake input to be released before it can apply normal braking again. F2 reset also clears engine-off parking state. Toggling automatic stalling does not clear the parking-brake latch or restart the engine. The reverse-specific Gremlin Button 30 is separate and is released while F21 is active.

### Ignition and restart

Press the configured ignition control (`IgnitionButton` for SimRig or `IgnitionSource` for Gamepad) to shut the simulated engine off, or restart it if already off. Manual shutdown does not require clutch actuation or physical neutral, and ignition works with `EnableStalling=0` or `1`. Restart requires the correct state and valid input:

| Condition | H-pattern | Sequential (SimRig or Gamepad) |
| --- | --- | --- |
| Physical shifter neutral | Required and rechecked after ignition effect | Not required |
| Prior selected gear neutral | Not sufficient without physical neutral | Not required |
| Clutch fully pressed according to `RestartClutchThreshold` | Required if `RequireClutch=1` or `ClutchActsAsNeutral=1` | Required if `RequireClutch=1` or `ClutchActsAsNeutral=1` |
| Physical driving pedals released | Not required | Not required |
| Final gear | Neutral | Neutral |

When both clutch features are disabled, restart does not require clutch actuation. This applies to both controller profiles and either stalling setting.

RealManual first establishes neutral, attempts the simulated ignition throttle blip, restores Default reverse routing, and releases F21 before committing the engine-running state. If the required steps fail, the engine remains off. A successful restart discards stale deferred gear destinations; release the shift controls to rearm. F2 can deliberately reset both engine and transmission to first when synchronization is necessary.

### Statistics, stopwatch, performance and capture

`stats.txt` stores session and all-time counters for shifts, stalls and race restarts. A session follows one `speed.exe` PID; when the game exits or is replaced, the session totals are transferred to all-time totals. F10 records a race restart manually (the script does not detect actual race restarts).

Counters are maintained in memory and written as a complete snapshot on lifecycle/save events. Unchanged snapshots are skipped. Graceful RealManual exit/reload saves the current session so another instance can resume it if the game PID remains the same. `ClearAllTimeOnStartup=1` resets all-time counters and is written back to 0 after a successful save. Unexpected crashes, forced termination or power loss can lose unsaved events. Keep a backup if the counters matter to you.

The stopwatch supports start/pause, laps and clear. Stopwatch, statistics and the performance panel share an activation-ordered screen layout. **F11** toggles the performance overlay, reporting RealManual's own CPU total utilization, one-logical-core-equivalent utilization, working-set memory (MiB) and process I/O read/write rates (KiB/s). It samples at approximately one second when enabled, using Win32 APIs. I/O transfer rates are not physical SSD write measurements. Missing counters are shown as unavailable; rate baselines are reset after focus loss. The overlay is not an NFSMW FPS meter.

Optional NVIDIA capture hotkeys send Alt+F10 (Instant Replay) and Alt+F1 (screenshot); configure them only if the NVIDIA overlay uses those shortcuts. These are blank in the supplied INI.

### Application lifecycle and architecture

RealManual follows the focused `speed.exe` window and process identity. With default timing, focused polling requests 5 ms; unfocused polling slows to 100 ms; pausing suspends ordinary gameplay scans. A separate process monitor refreshes profile/input state for a new game instance. The supplied `ExitWhenNFSCloses=1` makes RealManual exit gracefully after the tracked game closes; set 0 to leave it waiting for another launch.

The AHK implementation is arranged into 31 numbered sections with a top-of-file lookup. Configuration readers, device discovery and profile validation are grouped near startup, followed by validation/status reports and utility overlays, gameplay transaction/timed-output helpers, transmission controllers, reverse routing, handbrake and engine simulation, profile switching/lifecycle, and the main loop. The input snapshot cache gives one scan a consistent view of sampled physical controls. The scheduler owns one timed output pulse at a time; gear and engine state commits follow successful output completion, with generation/PID/focus guards and recovery after cancellation. A very short shift press and release entirely within an active pulse may not be sampled; there is no general output FIFO. This avoids blocking chains of native shift commands. It does not guarantee that the game actually consumed a key event or that Gremlin acted on a signal.

---

## Troubleshooting

### RealManual starts with the wrong profile or reports missing hardware

- Check `ActiveProfile`, `AutoEnumerateDevices` and the real hardware IDs/slots with the identity probe. Auto mode selects the sole resolved primary device regardless of the preference; if both are present, it uses the preference.
- Distinguish the physical Gamepad from the game-facing vJoy device. RealManual must read the source device with the clutch and shifter inputs, not vJoy's synthesized driving axes.
- Confirm the actual AutoHotkey executable is allowlisted in HidHide. An ordinary `joy.cpl` may intentionally show different devices from the allowlisted tools.
- Check the startup report and validation log for missing/ambiguous IDs, missing required inputs, invalid threshold relationships, disabled optional features and hotkey conflicts. An absent inactive primary controller is informational; ambiguous hardware matches and actual binding failures still require attention. Keyboard shortcuts (including modifier combinations such as Ctrl+F3) are checked in Hotkey Validation, while Hardware Detection checks joystick capabilities and individually polled physical inputs. The profile report lists stalling and ignition availability separately. Blank unused bindings rather than assigning nonexistent controls.
- If the game is running but profile switching fails, release the outgoing clutch and complete pending shifts; switch with the game closed if needed. A relocated or unreadable controller is not treated as released. An off engine can be carried across a profile switch only if the destination has a usable ignition binding, regardless of its automatic stalling setting. Otherwise, restart before switching.

### Gremlin cannot load the included XML or Python script

Copy the XML from `scripts/Gremlin/Profiles/` to the directory beside the Joystick Gremlin executable and open the supplied unattached template. There should be no saved Python path to repair in that template. Reassign physical devices if necessary, attach the matching local Python module from `scripts/Gremlin/` and configure its nine variables as described under [Included Gremlin profile templates](#included-gremlin-profile-templates). Select Default mode and use the compatible R16.2 environment with its bundled DILL, calibration, mode, `gremlin.user_script` and `win32api` APIs. If a previously configured local copy no longer opens after moving the Python files, reopen the unattached template and configure a new local copy. If an imported template cannot resolve your controller, recreate it using the mapping tables rather than blindly editing GUIDs.

### NFSMW selects the wrong device or scrolls/accelerates at rest

- Check vJoy is the intended game-visible driving device, and hide competing wheel, Arduino handbrake or controller sources via HidHide. Do not hide the game-facing vJoy device. Restart the game after visibility changes.
- Confirm the wheel driver uses the expected independent/combined pedal mode and has not switched profiles. For G29/LGS independent pedals, use a persistent separate-pedals profile.
- In Gremlin, both virtual driving axes must rest at signed 0, with throttle moving negative and normal brake moving positive. Verify that no other active mapping or second Python instance writes to Y/Z/Button 30.
- On Gamepad, ensure no wheel mappings are active in the selected Gamepad profile. Verify independent triggers, the correct physical Gamepad source and that only vJoy is visible to the game.
- Match AHK raw polarity/calibration separately from Gremlin's signed calibration. Do not enter vJoy output axis names as physical RealManual bindings.

### Gears, paddle shifts or handbrake behave incorrectly

Check that the compatible MW2005-HShifter ASI loads exactly once and that protocol `0`, `N`, `1`–`7` is free of conflicting game/hotkey assignments. Test each shift input with the Input Detector; release the lever/paddle after an unreadable or conflicting input. Remove native up/downshift mappings for all RealManual-managed controls. Verify the car and ASI actually support the selected maximum gear. Use manual synchronization or F2 after external game/mod gear changes.

Check the game keyboard handbrake mapping against `HandbrakeKey`, then verify the physical handbrake/threshold. Do not bind a second native handbrake to the same regular physical control. For reverse-specific braking verify vJoy Button 30 is bound, is available on Device 1 and has no competing writer. If `RealManual_SetHandbrake.ahk` cannot acquire vJoy, deactivate Gremlin and other feeders first.

### Reverse uses the wrong pedal or engine-off does not block driving

Check that `ReversePedalMode` matches your intended routing, the active Python module corresponds to the active RealManual profile, and F23/F22/F21 match the three configured Gremlin keyboard variables. Confirm normal, reverse, reverse-clutch and off output states in Input Viewer. F21 must center both virtual driving axes and release Button 30. The keyboard driving keys must also match `[GameKeys]`. A directly bound physical pedal can bypass the gate if NFSMW sees that device instead of vJoy. Stop gameplay and correct the required middleware before continuing. Inspect Gremlin’s User log for invalid axis, signal or output errors. The scripts resample current input and signal levels instead of replaying old callback values; after feeder reactivation, confirm F21 still inhibits both axes if held and that releasing F21 restores the correct routing. Test with NFSMW closed, using Input Viewer. For ordinary controller changes/restarts, release inputs and reset or reload RealManual before returning to gameplay.

### Stalling or ignition is unexpectedly unavailable

Automatic stalling requires `EnableStalling=1`, a participating clutch feature and a usable ignition input. Manual ignition requires a usable `IgnitionButton` or `IgnitionSource`, not automatic stalling. Check the separate Stalling and Ignition entries in the startup log. If the engine is off, F7 does not restart it. Restart requires clutch actuation if either clutch feature is active; neither feature active means no clutch requirement. Check normalized clutch release (0 fully depressed, 100 released), `ClutchThreshold`, `ClutchReleaseThreshold`, `RestartClutchThreshold` and the relevant driving threshold. Delayed low-input stalls require qualified driving input first. Brake-hold recovery grants temporary stall immunity. Sequential restart can begin from any gear; H-pattern restart requires the real shifter to be neutral, not merely a tracked neutral. If the script remains off after an interrupted restart, release controls, return to neutral where required and retry; use F2 as a deliberate reset if needed.

### Statistics or overlays are missing

Enable the relevant tracking flags and use F9/Shift+F9/Ctrl+F9 to display counters. Race restarts require F10. The counters are saved on lifecycle/save events; close/reload RealManual gracefully before reading the saved file. If saving fails, preserve `stats.txt` and inspect any `stats.txt.tmp`; check directory write permission. F11 measures RealManual's resource usage, not the game's FPS or physical disk traffic. Enable tooltips for the performance overlay and status messages, and check the configurable hotkeys/validation report if an overlay fails to toggle.

### `joy.cpl` works but RealManual does not

Check that `RealManual.ini` is beside the script, `speed.exe` is focused, RealManual is not paused, and the correct AutoHotkey interpreter is allowlisted. If NFSMW runs elevated, the script needs compatible permissions for input output. Use the correct physical controller in both INI and Gremlin; a valid raw zero or released button should not be mistaken for a missing input. The Input Detector scans only the first eight slots by default; the identity probe scans all 16.

### NFSMW crashes and will not relaunch

The game and its installed mods can have independent crash causes. If launch attempts fail after a crash, try `Win + Ctrl + Shift + B` (graphics-driver reset). This is a troubleshooting step, not a proven fix for every crash. Check ASI compatibility, competing mods, input drivers and game configuration before assuming RealManual is the cause.

### Older/newer controllers and other driver suites

Other Logitech drivers, Thrustmaster, Fanatec, MOZA or other DirectInput-accessible devices may work if Windows, AutoHotkey and Gremlin can read them. Rediscover physical bindings, raw endpoints, device IDs and adjust the virtual mapping. Force-feedback support and device visibility vary; the example mappings are not a blanket guarantee for other hardware.

### Logitech Gaming Software no longer detects the G29 (confirmed fix)

On the tested **G29 with LGS 9.04.49**, Windows still recognized the wheel (`VID_046D&PID_C24F`), `joy.cpl` and Joystick Gremlin received its inputs, and LGS showed G29 firmware information in Settings—but the wheel was missing from LGS's main device selector, so its operating range could not be adjusted. Restarting Windows, reconnecting the wheel, disabling HidHide and resetting LGS's `settings.json` did not resolve it. **Reinstalling the two wheel driver INF files bundled with LGS restored detection on this system.**

1. Fully close **LGS** (`LCore.exe`), NFSMW, RealManual and Joystick Gremlin.
2. Disconnect the **G29 USB cable**.
3. Open the LGS driver directory (adjust the path if LGS is installed elsewhere):

   ```text
   C:\Program Files\Logitech Gaming Software\Drivers\LGJoyHid\
   ```

4. Right-click **`LGJoyHid.inf`** → **Show more options → Install** (on Windows 11).
5. Open the **`WinUSB`** subfolder and right-click **`LGJoyWinUsb.inf`** → **Install**.
6. Reconnect the G29, allow its calibration rotation to finish, then launch LGS. Confirm that the G29 appears in the device selector and that its **wheel operating-range** controls are available again.

This previously tested procedure repairs the existing driver registration without first uninstalling the wheel or LGS. Both INF files were installed in the successful test; it wasn't established which individual installation resolved the issue. This is a **confirmed fix for the tested configuration**, not a guarantee for every Logitech installation.

### Windows joystick registry/enumeration issues (advanced)

If a controller appears in `joy.cpl` but its Test tab is blank, or only one Windows user account can read it, investigate Windows' per-user joystick/OEM/DirectInput registry records. **Back up relevant keys first**, target only the affected VID/PID, and prefer reinstalling/re-enumerating the vendor driver before deleting unrelated HID records. The legacy settings may reside under `HKCU\System\CurrentControlSet\Control\MediaProperties\PrivateProperties\Joystick\OEM`, `...\DirectInput`, and `HKCU\System\CurrentControlSet\Control\MediaResources\Joystick\DINPUT.DLL\CurrentJoystickSettings`. Never broadly delete HID/controller keys.

---

## Known limitations

- RealManual relies on the compatible MW2005-HShifter ASI and synthetic keyboard protocol. It does not read the actual transmission or engine state from memory, and simulation does not reproduce true drivetrain/engine physics.
- Seventh-gear commands require a compatible ASI and car; the physical H-pattern map has six forward positions plus reverse.
- NFSMW's native controller selection is independent of RealManual. A game relaunch/rebinding may be required. Gremlin profiles must be switched separately and their device GUIDs/paths must be adapted to each machine.
- Accelerator-controlled reverse uses a **digital** brake-to-handbrake mapping in reverse, not analog brake pressure. Full engine-off analog inhibition requires the active, correctly configured Gremlin pedal gate. RealManual cannot verify that the external feeder received a signal.
- Gamepad is sequential-only. H-pattern, shifter-slot handbrake and conventional Reverse Assist are SimRig-only.
- VID/PID matching cannot uniquely distinguish two identical models. The provided configuration is hardware-specific and must be checked on each installation.
- Native wheel force feedback is not supplied by RealManual and is not passed through the tested vJoy arrangement. LGS centering-spring behavior is separate.
- Statistics are saved at lifecycle events; abrupt termination can lose unsaved counters. Race-restart tracking is manual. NVIDIA capture shortcuts depend on the installed overlay.
- The pedal modules resample DILL axis readings and Windows signal levels instead of storing their own input latches. This recovery is subject to the native driver’s reported state, Windows key-state visibility, Gremlin’s active callbacks and vJoy ownership. It cannot guarantee neutral outputs after the feeder is stopped or loses write access. Release controls and close NFSMW before changing profiles; verify output state after reactivation. Verify recovery behavior on your Windows/Gremlin installation.
- Requested polling/key-hold periods are subject to Windows timer scheduling and the game's input processing. RealManual's successful command completion does not guarantee that NFSMW accepted the command.

---

## Credits, third-party software and license

- **MW2005-HShifter:** originally by **x0reaxeax**; [RealManual-maintained fork](https://github.com/Eradinelle/MW2005-HShifter). The release ZIP includes the maintained v1.2 ASI, which incorporates MinHook and Hacker Disassembler Engine components; consult [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and the included license files.
- [AutoHotkey](https://www.autohotkey.com/) — scripting runtime.
- [Joystick Gremlin](https://whitemagic.github.io/JoystickGremlin/) and [vJoy](https://github.com/jshafer817/vJoy) — virtual joystick mapping and scripted pedal routing for SimRig and Gamepad.
- [HidHide](https://github.com/nefarius/HidHide) — required HID visibility filter for the supported controller architecture.
- **Logitech Gaming Software** — wheel driver and configuration utility for the G29 example.

Apart from the bundled MW2005-HShifter v1.2 ASI and its incorporated components, these external applications/drivers are separately maintained and licensed; RealManual does **not** bundle or replace them. The supplied XML profiles and Python scripts configure/interoperate with Gremlin and vJoy; they do not install the drivers or the Gremlin runtime.

RealManual is distributed under the **MIT License**; see [LICENSE](LICENSE) for the current repository license and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for dependency attribution. RealManual is an unofficial community project and is not affiliated with, authorized by, or endorsed by Electronic Arts.
