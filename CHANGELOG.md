# Changelog

All notable changes to RealManual are documented in this file.

## [1.4.1] - 2026-12-17

### Fixed

- Corrected false hardware-detection warnings for registered keyboard shortcuts, including Ctrl/Shift-modified hotkeys such as `^F3` and `+F5`. Keyboard shortcut validation is handled by hotkey registration; joystick bindings retain capability checks, and individually polled keyboard inputs retain physical input-state checks.
- Classified an absent inactive primary controller as informational in the profile report instead of a configuration warning. Invalid or ambiguous hardware resolution remains diagnosable.
- Decoupled manual ignition from automatic engine stalling for both SimRig and Gamepad. A usable ignition binding permits shutdown and restart even when `EnableStalling=0`; Gamepad ignition remains polled and retains its release-to-rearm behavior.
- Corrected ignition restart eligibility to require the clutch when either `RequireClutch` or `ClutchActsAsNeutral` is enabled. Restart uses `RestartClutchThreshold`; neither clutch feature active means no clutch requirement. H-pattern still requires readable physical neutral, while sequential restart does not require a prior neutral selection.
- Corrected F7 (`ToggleStallingButton`) so it controls automatic stalling without automatically restarting an off engine or clearing its pedal inhibition and parking-brake state.
- Corrected engine-off profile-switch eligibility to depend on a usable destination ignition binding rather than the destination's automatic stalling setting, preserving the off state across eligible switches.
- Separated ignition availability from automatic stalling in the startup profile report, and applied ignition threshold validation independently of automatic stalling where relevant.

---

## [1.4.0] - 2026-12-05

### Highlights

- **Unified transmission control around the MW2005-HShifter direct-gear protocol.** SimRig H-pattern, sequential lever, paddles and Gamepad shifting now share direct gear commands instead of relying on NFSMW's native up/downshift inputs. Supports a configurable 5–7 forward gears and sequential reverse selection.
- **Added accelerator-controlled reverse for both profiles** through scripted Joystick Gremlin/vJoy pedal routing. In reverse, the accelerator drives the car backwards and the physical brake requests a separate digital handbrake.
- **Reworked engine simulation** around qualified first/reverse engagement and clutch cycles. Engine-off no longer forces permanent neutral: the transmission remains usable, driving pedals are inhibited, and handbrake resistance follows the engaged gear.
- **Added a manual parking brake while the simulated engine is off**, separate from automatic in-gear braking, and revised ignition/restart requirements for H-pattern and sequential operation.
- **Improved support for incomplete simulator rigs and optional inputs.** Missing clutch, H-pattern, lever, paddle, handbrake or ignition mappings disable the affected capabilities where possible rather than invalidating an otherwise usable profile.
- **Replaced blocking gameplay key holds with scheduled output transactions**, added scan-local input caching, and moved statistics updates into memory with batched lifecycle persistence. Added an optional F11 process performance overlay.
- **Standardized both controller profiles on Joystick Gremlin R16, vJoy and HidHide**, with two scripted Gremlin profile templates, their Python modules and setup utilities. The supported installation now uses physical controller inputs for RealManual and a single game-facing vJoy device, with documented calibration, signal routing and NFSMW bindings.

### Added

#### Direct transmission and reverse control

- Added seventh-gear protocol support (`7`) to the AHK direct-gear map, reserved-key protection and manual synchronization. `MaxForwardGear` now accepts 5–7; actual seventh-gear operation requires a compatible MW2005-HShifter build and car. The physical H-pattern configuration still has six forward positions plus reverse.
- Added sequential reverse below neutral for both SimRig and Gamepad. Maintains tracked reverse authority against the game's automatic first-gear fallback, with drive-input edge latching and clutch/deferred-shift guards.
- Added `sequentialQueueStartGear` destination tracking for clutch-required shifting without clutch-to-neutral. Multiple requests while the clutch is held select a destination; release issues a single direct command if that destination differs from the original gear.
- Added explicit H-pattern gear overrides and deferred paddle targets, allowing RealManual-controlled paddles and manual gear synchronization to retain authority while the physical selector remains stationary. A physical selector movement restores its authority.

#### Scripted reverse-pedal routing and integration

- Added `ReversePedalMode` under `[Profile.SimRig.Pedals]` and the new `[Profile.Gamepad.Pedals]` section. `0` retains conventional brake-controlled reverse; `1` requests accelerator-controlled reverse through Gremlin. SimRig realistic reverse requires independent throttle and brake axes.
- Added `[ReversePedalSignals]` and the configurable `ReverseSignalKey` (F23), `ReverseClutchSignalKey` (F22), and `EngineOffSignalKey` (F21). Signals must be distinct F1–F24 keys without conflicting configured bindings.
- Added three reverse routing states: Default, Reverse and ReverseClutch. Routing follows physical/virtual gear authority, participating clutch behavior and deferred sequential transactions.
- Added the high-priority engine-off pedal gate, independent of reverse routing. F21 requests both virtual driving axes and the reverse-specific handbrake be released; keyboard hooks suppress physical configured driving keys during active engine-off gameplay. Analog inhibition requires the external feeder; the AHK script cannot acknowledge Gremlin output.
- Added `RealManual_Gremlin_SimRig.py` and `RealManual_Gremlin_Gamepad.py` for the Gremlin R16 runtime. Each owns vJoy Device 1 throttle (Y), brake/reverse (Z) and reverse handbrake (Button 30); engine-off takes priority over reverse-clutch, then reverse, then normal driving.
- Added fresh physical-axis sampling through Gremlin's DILL backend and saved axis calibration, with configurable signed pedal endpoints in both modules. SimRig also supports splitting a centered combined-pedal axis for conventional reverse; independent pedals are required for accelerator-controlled reverse.
- Added serialized event-driven and approximately 20 ms periodic routing updates that resample physical inputs and Windows signal-key levels instead of retaining pedal or reverse-signal latches. Immediate engine-off press handling inhibits both driving axes without waiting for an axis read; subsequent refreshes recover from missed events or reactivation when the backend reports current state.
- Added operating-mode checks, validation of pedal bindings/calibration and signal assignments, best-effort independent release of all three virtual outputs after detectable input/output failures, and deduplicated fault/recovery diagnostics in Gremlin's User log.
- Added scripted Gremlin XML profile templates `NFSMW SimRig.xml` and `NFSMW Gamepad.xml`, retaining separate steering and ordinary native-button mappings. Templates have no attached Python module or saved Python path; users reassign device GUIDs as needed, attach the matching module and configure its variables locally.
- Added `RealManual_GremlinSignalSetup.ahk`, which pulses F23/F22/F21 in order for Gremlin keyboard capture, and `RealManual_SetHandbrake.ahk`, which temporarily acquires vJoy Device 1 and pulses Button 30 for NFSMW's controller handbrake binding.

#### Engine simulation and parking brake

- Added reverse to stall-eligible gears. Uses the accelerator in realistic reverse and the brake in conventional reverse to qualify driving input.
- Added a directional automatic stall jerk (forward or reverse keyboard driving key) and status notification identifying the triggering condition, normalized clutch release and driving input.
- Added a shared clutch-cycle qualification model for immediate first/reverse stalls, including a stall-only cycle when clutch requirement is enabled but clutch-to-neutral is disabled.
- Added delayed low-driving-input qualification after adequate driving input in an eligible engagement, rather than starting a low-input timer for every first/reverse selection.
- Added engine-off transmission operation: retain the completed engaged gear at shutdown and permit forward/neutral gear selection using the configured clutch rules; block new reverse selection, including manual reverse synchronization, while off.
- Added separate engine-off parking-brake latch. Forced handbrake follows a completed non-neutral gear or uncertain gear/gate output; the independent manual parking request can be toggled using either configured regular handbrake source. Simultaneous pulls toggle only once.
- Added independent handbrake input rearming, including a release requirement after successful restart. Clearing engine-off state also clears the manual parking latch.
- Added a dedicated `Engine off` cursor tooltip while physical driving input is attempted with the engine off. It clears on input release, invalid input or lifecycle cleanup and does not introduce a separate polling timer.

#### Gameplay output and input infrastructure

- Added `RunGameplayTransaction()`, generation/owner tracking, `IsGameplayOutputAuthorized()`, `AssertGameplayOutputContext()` and `CancelGameplayTransaction()` to bind gameplay operations to their originating `speed.exe` PID/window and reject stale output authority.
- Added deadline-driven key pulses through `BeginTimedPulse()`, `StartTimedPulseHold()`, `WatchGameplayPulse()` and `ReleaseTimedPulse()`. One pulse owns gameplay output; applicable handbrake/safety checks continue during the hold. Failed releases remain available for retry.
- Added scheduled direct gear commands via `ScheduleGearToMod()`, with common gear commits and operation-specific completion callbacks for H-pattern, sequential, reverse maintenance, brake reset, manual synchronization, settings changes and engine transitions.
- Added interrupted-output recovery (`RecoverInterruptedGear()` and associated completion helpers). Cancellation restores provisional selector history where applicable and reconciles uncertain gear output on a subsequent authorized scan.
- Added `NewInputSnapshot()`, `ReadSnapshotInput()`, `IsInputSnapshotCurrent()` and `InvalidateInputSnapshots()` for scan-local cached input reads and explicit context invalidation. Direct callers can still request fresh input.

#### Hardware capabilities and configuration

- Added unified `BuildProfileCandidate()` for initial activation and profile changes, plus shared commit/snapshot logic. Validates effective capabilities after saved live options are restored.
- Added optional input resolution and type-aware capability checks through `ReadOptionalProfileInput()` and `IsProfileInputAvailable()`. Missing optional clutch disables both clutch features and conventional reverse assist; missing ignition disables engine simulation; missing regular handbrake disables only that manual input.
- Added independent validation of H-pattern and sequential capability. A usable lever pair or paddle pair is sufficient for sequential mode; an incomplete H-pattern can fall back to sequential and vice versa. At least one usable shift path is required for SimRig.
- Added a shared `ParseInputBinding()` implementation for logical device aliases, numbered/default-slot joystick inputs and keyboard values. Separates syntax classification, role resolution, hardware availability, optional/required policy and diagnostic reporting.
- Added `ExitWhenNFSCloses` in `[General]`. When enabled, exits after the tracked game closes; starting RealManual before a game does not cause immediate exit. The supplied INI enables it; the script's missing-setting fallback is off.

#### Performance and diagnostics

- Added `PerformanceDisplayButton` (F11 by default) and a process-performance overlay with total CPU percentage, logical-core-equivalent CPU percentage, working-set RAM and process I/O read/write rates. Uses Win32 process counters, samples once per second when enabled, and shows unavailable counters explicitly rather than treating them as zero.
- Added complete statistics snapshot serialization/persistence (`BuildStatsSnapshot()` / `SaveStatsSnapshot()`), including changed-snapshot detection, temporary-file write and same-directory replacement. Retains the existing `stats.txt` format and active PID/session fields.
- Added expanded startup diagnostics for available transmission paths, optional-input warnings, effective reverse/engine behavior and the mandatory external engine-off pedal gate.

### Changed

#### Transmission, clutch and gear authority

- Replaced native sequential passthrough with a unified virtual destination/direct-output model in both profiles, regardless of clutch configuration. All four independent `RequireClutch` / `ClutchActsAsNeutral` combinations remain supported.
- Reworked `TrySequentialShift()` and `HandleSequentialTransmission()` to bound selections, defer participating-clutch shifts, process a single destination on release, and retain incomplete release transactions for retry. No-clutch operation shifts immediately on a valid rearmed edge.
- Changed `HandlePaddleSync()`-style observation into active `HandlePaddleShift()` processing. Paddles now honor clutch requirements, configured gear limits and authority rules, instead of observing native game shifts. Do not bind the same inputs to NFSMW native up/downshift actions.
- Reworked H-pattern forward, neutral and reverse processing around separate physical-selector history, selected gear, completed output and alternative authority. Unknown/ambiguous input preserves the existing authority; failed/cancelled ordinary transitions can be retried. Initial physical neutral observation avoids unnecessary output.
- Changed manual gear synchronization to use direct output and establish H-pattern overrides; clamps forward requests to the active gearbox limit. Manual/recovery synchronization does not count as ordinary driver shifting.
- Changed Ctrl+F4 to cycle 5 → 6 → 7 → 5. Live clutch and gearbox-limit changes reconcile the proposed transmission state before committing settings; incompatible or unavailable requests are rejected.
- Improved edge rearming for unreadable or simultaneous shift directions, physical lever/paddle conflicts, profile/mode changes, interrupted commands and engine restart.
- Changed shifter-handbrake availability to require a usable sequential configuration, and prevent suppression of the sole shift path. Entering H-pattern requires a confirmed available physical neutral position.

#### Reverse and brake-hold recovery

- Changed reverse engagement/maintenance to use the relevant driving pedal and track completion of direct reverse commands. H-pattern manual reverse authority and confirmed clutch cycles can re-engage reverse without requiring an additional pedal edge.
- Disable conventional Reverse Assist and sequential brake-hold recovery whenever `ReversePedalMode=1`; conventional mode retains these features where applicable.
- Reworked brake-hold first-gear recovery around scheduled gear output, neutral preservation during clutch holds, deferred state cleanup and post-brake stall grace. A selected reverse gear is not reset to first by the brake-hold mechanism.
- Consolidated release and cleanup for reverse routing signals and reverse assist, including cancellation, focus changes, reset, profile changes and application exit.

#### Engine state and ignition

- Replaced first-gear-only stall evaluation with first/reverse qualification based on completed gear output, clutch-cycle evidence, driver-shift qualification when the clutch is optional, and driving-input evidence. Deferred/ambiguous/uncertain gear states cannot qualify as completed engagement.
- Changed shutdown to establish the external pedal gate before the optional directional effect, retain gear/clutch state, then commit the off state and automatic stall statistic. Cancelled provisional shutdown releases inhibition when appropriate.
- Changed restart requirements to depend on **transmission mode**, not controller profile: H-pattern requires actual readable physical neutral before and after the blip; sequential may restart from any selected gear. Fully pressed clutch is required only when `RequireClutch=1`. Driving pedals need not be released; inhibition remains active through the neutral command and blip.
- Restart establishes neutral and discards deferred selections, restores Default reverse routing, releases F21, then commits engine running. Failed restart leaves the engine off; shift and parking-brake inputs rearm on release.
- Engine-off maintenance now allows transmission operation instead of periodically sending neutral. Automatic stalling, reverse assist and brake-hold reset are suspended while off. Reset and disabling simulation clear off-state braking and pedal inhibition.

#### Input, profiles, lifecycle and validation

- Changed profile activation to share candidate construction at startup/live switch/new game, including optional input disablement, hardware availability, normalized Gamepad definitions and validated runtime overrides.
- Retained automatic VID/PID enumeration and profile selection from 1.3.0, with improved optional-handbrake arbitration, missing-role reporting and typed input validation. A VID/PID still does not uniquely identify identical devices.
- Improved disconnect/relocation-aware profile switching, rollback and synthetic output cleanup. Switching is guarded against unresolved clutch/queued transactions and against abandoning an off engine for a profile without engine simulation.
- Retained Gamepad analog calibration and hysteresis, with improved missing/unreadable optional input handling and release-to-rearm behavior.
- Changed MainLoop into a transaction wrapper and `ProcessGameplayScan()`. Reuses scan-local readings and samples clutch/pedals according to active feature needs. Cancels stale gameplay output on focus/PID changes; retains adaptive polling and separate process monitoring.
- Expanded cleanup of held gear, driving, handbrake and external signal keys on graceful exit/reload. Engine-off F21 remains held across pause/focus transitions until its owning off state ends.
- Unified startup/profile validation, improved reserved protocol and signal collision checks, effective capability warnings, and dynamic hotkey registration handling. Missing optional hardware does not become an implicit released input during gameplay.

#### Statistics, overlays and source organization

- Changed shift, stall and manually recorded restart counters to in-memory updates instead of per-event writes. Deferred sequential selections may count on acceptance; immediate gear operations count on successful completion; maintenance/manual synchronization do not inflate shift counts.
- Changed statistics initialization to one file read, with legacy INI-format support. Session finalization, graceful script exit/reload and explicit all-time reset save a complete changed snapshot. If reading/saving fails, preserves the previous file rather than overwriting it; one-time reset is cleared only after successful persistence.
- Retains PID-based session/all-time ownership and reload resumption. **Trade-off:** abrupt termination can lose changes since the last successful save; per-event crash recovery is no longer provided.
- Expanded activation-ordered overlay layout to support stopwatch, statistics and the performance panel together. Performance sampling stops when disabled and resets rate baselines after focus loss.
- Reorganized the source into **31 numbered sections**, keeping startup order intact while grouping configuration/validation, utilities/overlays, output scheduling, transmission modes, reverse, handbrake, engine simulation and lifecycle logic. Updated the function/variable lookup and consolidated function globals at entry by subsystem.
- Updated the INI and documentation for the current schema, physical-versus-virtual input ownership, supplied example IDs, required external routing, utilities and Gremlin templates. The supplied Gamepad example uses the physical DualShock 4 ID `VID_054C&PID_09CC`; verify the actual source controller's VID/PID rather than treating this as a universal default.

#### Supported installation and release packaging

- Made Joystick Gremlin R16, vJoy and HidHide required components of the supported setup for both profiles, regardless of reverse mode or engine simulation settings. RealManual and Gremlin read the physical controller; NFSMW receives the game-facing vJoy device and RealManual's keyboard outputs. This is an installation requirement, not an automatic middleware-presence check in the AHK script.
- Consolidated the main script, INI and supporting scripts in a dedicated `RealManual/` folder with `Gremlin/`, `Gremlin/Profiles/` and `Utility/` subdirectories. The recommended installation is NFSMW `scripts/RealManual/`, alongside the standalone ASI; the RealManual folder can also reside outside the game directory. Standardized supporting-script filenames: `RealManual_DeviceIdentityProbe.ahk`, `RealManual_GremlinSignalSetup.ahk`, `RealManual_Gremlin_Gamepad.py`, `RealManual_Gremlin_SimRig.py`, `RealManual_InputDetector.ahk` and `RealManual_SetHandbrake.ahk`.
- Documented placing the supplied Gremlin XML templates beside the Gremlin executable, selecting local Python paths, rebinding device GUIDs, and verifying exclusive virtual-output ownership. The XML files remain templates requiring local configuration.
- Bundled the maintained MW2005-HShifter v1.2 ASI in the RealManual v1.4.0 release ZIP, alongside the `RealManual/` folder inside `scripts/`. The fork retains its independent release cycle; source checkouts and GitHub-generated source archives require a separate ASI download. The binary is not tracked in the RealManual source repository.

### Removed

- `[GameKeys] ShiftUpKey` and `ShiftDownKey`, native sequential passthrough and native keyboard/paddle shift synchronization. The fixed direct gear protocol now handles all RealManual-managed gear output.
- `QueuedShiftDelayMs` and repeated native sequential key-output chains. Deferred requests now resolve to one direct destination command on release.
- `NeutralResendMs` and periodic forced-neutral engine-off keepalive. Gear selection remains available in the off state.
- `RealManualControlsHandbrake` from both profiles. Configured regular physical handbrake inputs are owned by RealManual; leave an optional input blank to disable it. The dedicated Gremlin reverse handbrake remains separate.
- Blocking gameplay key-hold helpers and associated synchronous commit assumptions, replaced by timed pulses/completion callbacks.
- Per-event `stats.txt` writes, replaced by batched lifecycle persistence.
- Duplicated startup/profile-switch parsing and legacy binding-resolution paths superseded by shared profile/binding infrastructure.
- Obsolete README/INI instructions to bind native paddles for synchronization or enable native handbrake alongside RealManual. Removed native-controller-only installation alternatives from the supported setup; both profiles now use the required scripted middleware. F11 now toggles the performance overlay.

### Known limitations / migration notes

- Use the bundled MW2005-HShifter v1.2 ASI (or obtain it from the [maintained fork’s v1.2 release](https://github.com/Eradinelle/MW2005-HShifter/releases/tag/HShifter-v1.2) when installing from source) and leave the fixed direct gear protocol free of conflicting bindings. Seventh gear requires support in both the ASI and the vehicle. The script does not read back actual NFSMW gear, RPM, speed or torque.
- Both profiles require the configured middleware and the matching active Gremlin Python module. Full analog engine-off inhibition needs a correctly configured F21 listener even when `ReversePedalMode=0`; accelerator-controlled reverse also requires the vJoy Button 30 game binding. Reverse braking is digital handbrake braking. Stop gameplay and correct the input routing if the required middleware is unavailable.
- Place the Gremlin XML templates in the Gremlin installation directory. The supplied templates have no attached Python module; reassign controller GUIDs as needed, attach the matching local module and configure its variables. Keep competing wheel mappings out of the Gamepad profile and ensure only the intended Python module owns the virtual driving axes and Button 30. See the README for setup and path recovery.
- RealManual profile switching does not switch Gremlin profiles or NFSMW's chosen controller. Close the game, isolate the intended physical source controller and expose only the intended vJoy driving device to NFSMW, activate the matching Gremlin profile, and relaunch. With `ExitWhenNFSCloses=1`, start RealManual again before the new session.
- Pedal-routing recovery depends on the state reported by Gremlin/DILL and Windows, active Gremlin callbacks, and vJoy write access. The modules cannot guarantee neutral virtual outputs if Gremlin stops or loses access to vJoy. Verify activation/reactivation and signal recovery on the actual Windows installation; other Gremlin versions/forks are not automatically compatible.
- Automatic discovery still cannot distinguish identical VID/PID models. Virtual driving can remove native wheel force feedback. Other hardware/driver combinations require independent testing.
- Performance improvements are architectural; no specific CPU, latency or physical SSD write reduction is claimed without measurement. Statistics are intentionally batched and may be lost on abrupt termination.

---

## [1.3.0] - 2026-10-23

### Highlights

- **Added two independently configurable controller profiles**, **SimRig** and **Gamepad**, without replacing the verified G29/H-pattern workflow. This lets a single RealManual installation support either a wheel or a controller with profile-appropriate transmission and input behavior.
- **Implemented automatic controller enumeration by exact VID/PID**, plus automatic profile choice at startup and after each new `speed.exe` process. This removes the fragile assumption that Windows will always assign the G29, Gamepad, and USB handbrake the same joystick numbers.
- **Integrated Gamepad sequential shifting, analog/digital clutch input, ignition, stalling, brake-hold reset and handbrake routing** through a normalized input adapter. This gives the Gamepad the applicable simulation features without pretending it has a physical H-pattern shifter.
- **Added separate SimRig throttle/brake axis support**, with normalized pedal actuation and configurable polarity. This preserves the original combined-pedal arrangement while allowing independently sampled inputs for stalling, brake-hold and reverse logic.
- **Verified a complete independent G29 pedal setup in NFSMW** using Logitech Gaming Software, Joystick Gremlin, vJoy and HidHide. The middleware is optional and external to RealManual; it translates the wheel's physical axes into NFSMW-compatible virtual driving inputs while RealManual continues reading the physical clutch, shifter and handbrake.
- **Removed deprecated MaxVideoSettings automation**, its F11 hotkey and dependent script machinery because the old menu macro was unreliable under the current game/mod setup.
- **Refreshed source and configuration documentation**, providing consistently numbered source sections, variable/function lookup entries, accurate INI comments and current startup diagnostics.
- **Added the read-only DirectInput/WinMM Device Identity Probe to the release diagnostics** and documented how to use its verified joystick-slot and VID/PID results to configure role-based automatic enumeration, including hidden/virtual controller distinctions.
- **Documented the verified one-controller-per-launch NFSMW limitation and safe controller-change workflow**: auto enumeration selects RealManual's input profile, but a game relaunch with the intended game-visible device is required to change NFSMW's native driving controller. This prevents treating a successful Ctrl+F12 switch as a native-controller switch.

### Added

#### Profiles, capabilities and configuration

- Introduced `[Profiles]` with **`ActiveProfile=0` (Gamepad)** and **`ActiveProfile=1` (SimRig)**. The setting is a startup preference in automatic mode and an authoritative selection in manual mode. Numeric values reduce accidental profile-name typos; internal names remain descriptive.
- Added `ToggleProfileButton` (default `Ctrl+F12`) and manual profile switching with target-device validation.
- Split profile-specific options into `[Profile.SimRig.*]` and `[Profile.Gamepad.*]`, retaining common `[General]`, `[Hotkeys]`, `[GameKeys]`, `[Timing]`, `[Stopwatch]` and `[Statistics]` settings. This prevents one controller's clutch/pedal modes and mappings from silently controlling the other.
- Kept Gamepad **sequential-only by design**, with no redundant `AllowHPattern` or `AllowReverseAssist` flags. SimRig retains H-pattern/sequential mode selection, shifter handbrake and Reverse Assist.
- Preserved runtime-adjustable user options across applicable profile transitions while separating per-profile state and capabilities.

#### Automatic joystick identification and controller selection

- Added `[JoystickDevices] AutoEnumerateDevices` with two explicit modes: **`1` = live hardware-ID discovery**, **`0` = fixed manual slots**.
- Added `GamepadHardwareId`, `WheelHardwareId` and `HandbrakeHardwareId` using exact `VID_XXXX&PID_XXXX` identities; optional `GamepadSlot`, `WheelSlot`, `HandbrakeSlot` remain for manual mode.
- Added `EnumerateJoystickDevices()`, `ResolveConfiguredJoystickRoles()` and `ResolveJoystickAlias()` to scan responding WinMM joystick slots 1–16 and resolve logical bindings like `Wheel:JoyY` or `Handbrake:JoyR` to currently assigned AutoHotkey slots.
- Rejected malformed, missing-for-the-active-profile, ambiguous or duplicate hardware matches rather than silently choosing a device by enumeration order. A VID/PID identifies a device model, not a unique serial number; identical models remain ambiguous.
- Replaced unreliable `JoyName`-only hardware matching because different connected controllers could all report `Microsoft PC-joystick driver` even while their DirectInput and WinMM hardware IDs were distinct.
- Added `SelectStartupProfile()`: use the **sole resolved primary controller** when only Wheel or Gamepad is present; honor `ActiveProfile` when both are present; refuse ambiguous/no-primary cases. The separate handbrake alone cannot select SimRig.
- Added `RefreshProfileForNewGame()` to refresh controller ownership on first observation of a **new `speed.exe` PID**. This accommodates relaunching NFSMW after changing connected hardware without manually editing/reloading the RealManual profile every time.
- Reused PID lifecycle synchronization to reset gear/input transactions for a new game session while avoiding premature direct-gear injection during game initialization.
- Extended startup reporting to show the configured preference, effective selected profile, reason for selection and actual resolved hardware roles.

#### Bundled device identification and diagnostics

- Added **`RealManual_DeviceIdentity_Probe.ahk`** as a separate, read-only diagnostic for the distribution's `scripts/` folder. It enumerates WinMM/AHK slots 1–16, queries DirectInput identities, and uses the **DirectInput joystick-ID property** to associate each named controller with the correct joystick slot rather than assuming matching enumeration order.
- The probe reports product/instance names, WinMM manufacturer/product identifiers, OEM registry identifiers, DirectInput VID/PID, instance/product GUIDs and device paths where available. Its **Refresh** and **Copy full report** controls support post-reconnection testing and troubleshooting.
- Documented copying **`DirectInput VID/PID` / `OEM registry identifier`** into `[JoystickDevices] GamepadHardwareId`, `WheelHardwareId` and `HandbrakeHardwareId`; clarified that the generic `JoyName` is not sufficient, physical and virtual DualShock devices can have different IDs, and missing/ambiguous matches must not be guessed.
- Retained `RealManual_InputDetector.ahk` for axis direction and button discovery. The identity probe identifies the *device and slot*; the Input Detector identifies the *physical controls within it*.

#### Transactional profile switching and lifecycle safety

- Added candidate preparation, complete profile snapshots, protected commit/rollback, and profile-specific dynamic hotkey ownership. This prevents partial configuration changes when a controller or mapping fails validation mid-switch.
- Preserved the **tracked gear** and **simulated engine-off state** during successful live profile changes; cleared obsolete edge/clutch/queued-shift transactions and released held synthetic outputs before the new profile takes ownership.
- Added guards for active clutch-to-neutral, a pressed clutch and pending sequential shifts; switching is refused instead of implicitly re-engaging an unknown gear.
- Added disconnect-aware handoff: an outgoing device positively confirmed disconnected can be abandoned under restricted safety conditions; an unreadable but still present device or a controller unexpectedly relocated to a different joystick slot does **not** get treated as a released clutch.
- Supported game-closed switching after hardware disconnection without requiring an unreadable old-controller clutch sample.
- Fixed a SimRig-startup failure where profile snapshot capture accessed uninitialized `gamepadInputDefinitions` / `gamepadActivationSettings` maps. Those maps now exist regardless of the startup profile.
- Kept automatic profile refresh tied to game-process changes, not arbitrary live plug/unplug events, because NFSMW's game-visible device selection and bindings are independent of RealManual's discovery.

#### Gamepad input adapter and transmission

- Added typed Gamepad action definitions for **Clutch, Throttle, Brake, Handbrake, Upshift, Downshift and Ignition**. Input kind is inferred from the configured physical source (**Axis**, **Button**, **Key** or **POV**) rather than requiring separate user-selected type strings.
- Added physical axis released/pressed endpoint calibration (`[Profile.Gamepad.AxisCalibration]`) and `NormalizeGamepadAxis()` / `ReadGamepadActionPercent()`. This permits increasing or decreasing axes and preserves valid zero values instead of confusing them with unreadable input.
- Added `ReadGamepadDigitalAction()` with per-action edge state and **analog-to-digital hysteresis**. `AnalogActivationPercent` / `AnalogReleasePercent` apply to analog shifts and ignition; a separate activation/release pair serves script-controlled analog handbrakes. Physical buttons and keyboard/POV directions use direct digital states.
- Added explicit `*POVDirection` support for 45-degree steps (`0`, `4500`, …, `31500`) when an action is bound to a POV hat.
- Routed Gamepad sequential actions through the existing validated clutch-required / clutch-neutral state machine. With clutch disabled, shifts can occur on a new physical input edge; with clutch required, shifts follow the configured clutch and queued-shift rules.
- Added Gamepad ignition from a configurable **digital or analog** source, including a tested upward right-stick input, and profile-aware engine restart behavior without a nonexistent H-pattern-neutral gate.
- Enabled Gamepad stalling, normalized throttle/brake telemetry and **sequential brake-hold first-gear reset**. These features use the same gear/engine simulation concepts as SimRig but read Gamepad-specific input definitions.
- Disabled SimRig-only H-pattern gear positions, mode inversion, shifter handbrake and Reverse Assist in the Gamepad profile rather than exposing nonfunctional toggles.
- Added a passive input diagnostic during development to verify normalized action values; the shipping configuration does not require that diagnostic for normal use.

#### SimRig pedal normalization and handbrake routing

- Added **`UseCombinedPedals=1/0`**: original shared G29 axis versus explicit `ThrottleAxis` and `BrakeAxis` assignments. Missing/identical separate axes are rejected when independent mode is enabled.
- Added separate-throttle polarity (`ThrottleAxisIncreasesWhenPressed`) and reused brake polarity (`BrakeAxisIncreasesWhenPressed`) for the selected pedal representation. The fixed center of the combined axis is internal (`50`) rather than a needless exposed tuning variable.
- Converted brake activity, sequential hard-braking and Reverse Assist engagement to **normalized 0–100% brake actuation** (`BrakeActivePercent`, `BrakeResetPercent`, `EngageBrakePercent`). These no longer mix legacy raw combined-axis values with independent-pedal percentages.
- Retained explicitly documented **clutch-release percentages** for clutch and restart thresholds (0 fully pressed, 100 released), rather than silently treating all thresholds as the same physical polarity.
- Added `ReadProfilePedalSnapshot()` and profile-aware clutch/pedal sampling so stalling, brake-hold, Reverse Assist and handbrake logic consume the correct input type without fabricating one combined gas/brake axis from two independent pedals.
- Added `RealManualControlsHandbrake` for **both** SimRig and Gamepad. Users can choose script-controlled handbrake output or NFSMW's native mapping; a script-controlled handbrake remains usable even when the physical lever is hidden from NFSMW via HidHide.

### Changed

#### Native NFSMW input and verified hardware configuration

- Confirmed **Gamepad** operation with DS4Windows virtual DualShock 4 output (independent R2 throttle and L2 clutch), right-stick-down native braking, sequential shoulder-button shifts and analog right-stick-up ignition. Using virtual Xbox 360 output had combined-trigger interference in this specific test, so DS4 output was used instead.
- Confirmed **G29 independent pedal** mapping with LGS Combined Pedals **off** and the appropriate LGS profile persistent. Physical wheel axes remain 100 released → 0 pressed for clutch, throttle and brake.
- Tested **Joystick Gremlin R16 + vJoy 2.1.9.1** to expose steering as vJoy X, throttle as **center → negative half** of vJoy Y, and brake as **center → positive half** of vJoy Z. Piecewise-linear Gremlin response curves provide the precise transforms; NFSMW uses the virtual axes while RealManual continues to read the original hardware through its allowlisted AutoHotkey process.
- Used **HidHide** to hide the G29 and Arduino Leonardo from NFSMW while preserving their access for RealManual/Gremlin. This avoided NFSMW picking the handbrake instead of the virtual driving device; after configuration, the handbrake remained physically connected during game launch.
- Kept native paddle input forwarding in the virtual-controller layer while RealManual monitors the physical G29 paddles only for tracked-gear synchronization. Avoided double synthetic shifting.
- Preserved the original combined-pedal G29 mode as a fallback and the existing SimRig-specific shifting/engine controls.

#### Source organization, validation and runtime

- Consolidated and clarified INI comments for the current two-profile schema, controller aliases, calibration, hysteresis and normalized thresholds. The configuration is a readable end-user reference, not a proposed schema.
- Updated the script function/variable lookup and renumbered sections consecutively **1–27**; removed letter-suffixed `3A` / `17A` headings and consolidated an otherwise empty section. These were documentation-only structural changes.
- Standardized descriptions of new controller/profile functions to match RealManual's established comment style, without changing the working core logic during the documentation pass.
- Kept focused/unfocused polling, output cleanup, fixed MW2005-HShifter protocol protection, statistics and stopwatch behavior from 1.2.0.

### Removed

- **MaxVideoSettings** / F11 keyboard-menu automation, including the old sequence-builder, processing timer, guard state, function helpers, hotkey registration, config field, and obsolete pause/MainLoop/profile-switch special cases. The feature targeted a deprecated graphics configuration and did not operate reliably in testing; the installed Widescreen Fix/game now handles graphics settings without RealManual attempting positional menu navigation.
- Outdated README/INI references to old combined-only pedal restrictions, unused raw thresholds, generic JoyName selection, and speculative virtual-controller support as if it were untested. The new usage guide distinguishes confirmed G29/DS4 results from untested other hardware.

### Known limitations / not changed

- **NFSMW still chooses its own driving device.** On the tested setup it generally selects only one controller per launch, often favoring the SimRig/wheel-side device when both primary controllers are connected, and may require rebinding after a change. Automatic RealManual profile selection and successful Ctrl+F12 switching do not alter that game-side selection.
- **Recommended switching workflow:** stop/relaunch NFSMW with the desired controller as the only game-visible driving input. With `AutoEnumerateDevices=1`, RealManual reselects its profile on the new PID, making manual switching usually unnecessary. `Ctrl+F12` remains useful with manual enumeration or on installations where both native devices truly work at once; it does not eliminate the game's relaunch requirement. A vJoy device can remain enumerated even after its feeder has stopped, so isolating the intended game-visible controller requires care.
- With HidHide enabled, an allowlisted diagnostic may enumerate the physical wheel, Arduino and virtual controller simultaneously; this is intended, not duplicate virtual output to the game.
- Virtual joystick routing can remove native in-game G29 force feedback. LGS centering-spring behavior is driver-dependent and was not added to RealManual.
- Hardware compatibility beyond the explicitly tested G29/LGS, USB Arduino handbrake and DS4Windows virtual DualShock 4 remains **pending testing**. Other wheels and vendor drivers may require different mappings, axes and software choices.
- The stalling model remains simulated rather than reading NFSMW engine physics from memory; race-restart counts still require manual recording.

---

## [1.2.0] - 2026-09-25

### Highlights

- Added persistent session/all-time statistics for shifts, stalls, and race restarts, with session lifetime tied to the active `speed.exe` process.
- Added Reverse Assist, keyboard-shift synchronization, NVIDIA Instant Replay/screenshot hotkeys, and cancellable maximum-video-settings menu automation.
- Added NFSMW process-lifecycle tracking and safe synchronization when the game exits, restarts, crashes, or is replaced.
- Reworked H-pattern and sequential input handling around fail-closed reads, explicit re-arming, centralized state clearing, and shared per-scan input snapshots.
- Added fixed MW2005-HShifter protocol protection for `0`, `N`, and `1`-`6` across configurable hotkeys, mappings, axes, and game-output bindings.
- Reorganized `config.ini` into subsystem-oriented sections and aligned public setting names with runtime terminology.
- Added adaptive MainLoop scheduling: the default 5 ms focused poll remains responsive, unfocused polling slows to 100 ms, and the polling timer stops completely while RealManual is paused or menu automation is active.
- Expanded startup validation from basic presence/range checks into a centralized configuration, relationship, hotkey, reserved-key, and hardware-validation report.
- Added centralized output cleanup on script exit/reload to reduce the risk of logically held synthetic keys.

### Added

#### Configuration and validation infrastructure

- Added `ConfigRuleKey()` to provide a shared `Section|Key` identity for numeric/boolean rule maps and validation.
- Added `TryParseConfigInt()` for strict non-negative integer parsing.
- Added `TryParseConfigBool()` for strict `0` / `1` boolean parsing.
- Added centralized `numericConfigRules` and `booleanConfigRules`.
- Added `AddValidationWarning()` so detailed validation and the condensed warning summary use one reporting path.
- Added relationship validation for:
  - combined-pedal center vs normal brake vs hard-brake thresholds;
  - reverse-assist brake threshold placement;
  - clutch press / restart / clutch-release threshold ordering;
  - duplicate H-pattern, sequential, and paddle mappings.
- Added reporting for duplicate configurable hotkeys, malformed hotkeys, reserved MW2005-HShifter protocol conflicts, and unavailable hardware.
- Added the top-of-file script lookup covering all major sections and functions.

#### Binding and protocol safety

- Added `GetReservedProtocolConflict()` to protect MW2005-HShifter's fixed keyboard protocol:
  - `0` = reverse;
  - `N` = neutral;
  - `1`-`6` = forward gears.
- Added `SanitizeUserConfiguredKey()` and `SanitizeUserConfiguredBindings()` to disable unsafe runtime bindings before they reach input/output logic.
- Added support for detecting reserved-key conflicts through normal names, modifier-prefixed hotkeys, custom AHK combinations, and equivalent virtual-key representations.
- Added startup construction of a validated H-pattern gear map plus `hPatternMappingValid`.
- Added precomputed configuration flags for paddle synchronization, keyboard-shift synchronization, analog handbrake availability, and shifter-handbrake/sequential overlap.
- Added `RefreshActiveSequentialBindings()` so sequential inversion resolves the active up/down pair only at startup or when inversion changes.

#### Input/output safety

- Added `SendKeyForDuration()` as the common timed-key-output primitive.
- Added `TrySetOutputKeyState()` for protected held-key press/release operations.
- Added `TryGetInputState()` to distinguish a valid released/zero input from an unreadable input.
- Added `TryGetPhysicalKeyState()` to observe physical keyboard state without reacting to RealManual's own synthetic `SendEvent` output.
- Added `ReadClutchAxis()` and `ReadCombinedPedalAxis()` for explicit per-scan axis snapshots.
- Added `ReleaseReverseAssistQuietly()`.
- Added `HandleScriptExit()` and registered it with `OnExit()` so game outputs are released on exit/reload.
- Added `ClearStatusToolTip()` to prevent an older tooltip-clear timer from removing a newer status message.

#### Statistics

- Added persistent `stats.txt` storage.
- Added session counters for:
  - shifts;
  - stalls;
  - race restarts.
- Added AllTime counters for the same categories.
- Added `ReadStatCount()` and `SaveStatCount()`.
- Added `InitializeStats()`.
- Added `StartStatsSession()`, `FinalizeStatsSession()`, and `SynchronizeStatsSession()`.
- Added `ApplyStatisticsStartupOptions()` and retained only the distinct `ClearAllTimeOnStartup` maintenance option.
- Added `RecordShift()`, `RecordStall()`, and `RecordRaceRestart()`.
- Added `IsStatsDisplayActive()`, `UpdateStatsDisplay()`, and `ToggleStatsDisplay()`.
- Added `GetOverlayX()` to coordinate stopwatch/statistics panel placement.
- Session identity now follows one NFSMW `speed.exe` PID:
  - reloading RealManual during the same game process resumes the session;
  - closing/replacing `speed.exe` finalizes the session into AllTime;
  - the next `speed.exe` starts a fresh session.
- Session counters are persisted as they change for reload/crash recovery, while AllTime is updated when the NFSMW process session is finalized.
- Added `StatsShiftsButton`, `StatsStallsButton`, `StatsRaceRestartsButton`, and `RaceRestartButton`.

#### NFSMW process lifecycle and scheduling

- Added `InitializeNFSProcessTracking()`.
- Added `MonitorNFSProcess()` with detection for:
  - first observed NFSMW process;
  - process disappearance;
  - game return after an observed exit;
  - direct PID replacement between monitor scans.
- Added `SetMainLoopTimerInterval()` to avoid repeatedly resetting an unchanged timer interval.
- Added `UpdateMainLoopSchedule()` for focused, unfocused, paused, and menu-automation states.
- Added deferred internal reset for replacement NFSMW processes so no direct H-shifter command is sent during game startup before focus is established.
- Added new-game stall suppression until RealManual accepts a legitimate driver shift.

#### Reverse Assist

- Added `[ReverseAssist]` configuration.
- Added `IsBrakePressedForReverseAssist()`.
- Added `HandleReverseAssist()`.
- Added separate reverse-assist engagement thresholding.
- Added tracked held-output state and safe release behavior.
- Sequential reverse assist now cooperates with the brake-hold first-gear reset eligibility state.
- H-pattern reverse-assist behavior uses the currently known physical shifter state.
- Engaged clutch disables assist (used to solve the problem of weak reversing on a stiff brake pedal. This function sends the brake/reverse key while reversing, giving full power)

#### Keyboard and paddle synchronization

- Added `HandleKeyboardShiftSync()` to mirror physically pressed native NFSMW shift keys into `virtualGear` without detecting RealManual's own generated shift outputs.
- Paddle synchronization now works in both H-pattern and sequential RealManual modes when configured.
- Paddle/keyboard synchronization now fails closed on unreadable inputs and requires a proven released state before re-arming.
- Paddle and keyboard native shifts participate in shift statistics only after the tracked gear actually changes.

#### Menu and capture utilities

- Added `TapMenuKey()`.
- Added `AddMenuSequenceSteps()`.
- Added `BuildMaxVideoSettingsSequence()`.
- Added `ProcessMaxVideoSettingsStep()`.
- Added `StopMaxVideoSettingsSequence()`.
- Added `ApplyMaxVideoSettings()`.
- Maximum-video-settings automation is timer-driven, cancellable between inputs, focus-guarded, and temporarily suspends MainLoop input handling.
- Made this to solve a very specific and probably unique problem. My video settings do not save. Automated maxing them. ONLY WORKS FROM MAIN MENU, HOVERING OVER "CAREER MODE" AND IF YOUR SETTINGS ARE NOT ALREADY MAXED IN BOTH "BASIC" AND "ADVANCED"
- Added `SaveNvidiaInstantReplay()` for NVIDIA Overlay `Alt+F10`.
- Added `CaptureNvidiaScreenshot()` for NVIDIA Overlay `Alt+F1`.
- Added configurable hotkeys `MaxVideoSettingsButton`, `SaveInstantReplayButton`, and `CaptureScreenshotButton`.
- So that you can bind captures to the steering wheel

#### State-reset helpers

- Added `ClearEdgeInputState()`.
- Added `ClearClutchTransactionState()`.
- Added `ClearTransmissionInputState()`.
- Added `DisarmEdgeInputs()`.
- Added `ClearStallDetectionState()`.
- Added `ClearSequentialBrakeHoldTimer()`.
- Existing brake-reset/stall clear logic is now composed from these helpers instead of duplicating state mutation across mode changes, resets, focus changes, stalls, and recovery paths.

#### Dynamic hotkey architecture

- Added `GetDynamicHotkeyDefinitions()`.
- Added `TryRegisterHotkey()`.
- Hotkey registration is now data-driven rather than a long sequence of individual `Hotkey()` calls.
- Registration results are retained for startup validation.
- Duplicate, reserved, and malformed hotkeys are rejected without aborting unrelated registrations.
- The AHK `HotIf` context is restored in a `finally` block after registration.

### Changed

#### Configuration schema

The configuration layout was reorganized around functional subsystems. The v1.2.0 script reads these sections:

- `[General]`
- `[Hotkeys]`
- `[Transmission]`
- `[Clutch]`
- `[Pedals]`
- `[GameKeys]`
- `[HPattern]`
- `[Sequential]`
- `[Handbrake]`
- `[Stalling]`
- `[ReverseAssist]`
- `[Timing]`
- `[Stopwatch]`
- `[Statistics]`

`NeutralKey` is no longer a normal user-configurable output binding; neutral belongs to the fixed MW2005-HShifter protocol. `ReverseKey` is now a normal NFSMW game-key binding used by Reverse Assist.

#### Config parsing

- `ReadBool()` now uses strict centralized `0`/`1` parsing.
- `ReadInt()` now requires a registered numeric rule and enforces that setting's configured minimum/maximum range.
- `ReadText()` remains the lightweight text-reader path.
- Ad-hoc `ReadRequiredText()`, `IsValidPercent()`, and `IsConfigured()` validation paths were removed in favor of the centralized configuration/validation system.

#### H-pattern transmission

- `ReadSelectedGear()` now evaluates the complete H-pattern state and fails closed:
  - returns unknown when the map is incomplete/invalid;
  - returns unknown when any required position is unreadable;
  - returns unknown when multiple positions appear active;
  - returns neutral only after all seven physical positions are successfully observed inactive.
- `HandleHPatternTransmission()` now receives a single physical shifter snapshot plus shared clutch/pedal snapshots from MainLoop.
- Added `lastHPatternSelectedGear` so stationary H-pattern positions do not repeatedly override legitimate native paddle changes.
- Direct gear state is committed only after the corresponding output succeeds.
- Clutch release makes the current physical H-pattern position authoritative.
- Reverse handling and reverse-exit recovery were rewritten to avoid stale clutch/gear transactions.
- H-pattern shifts now feed the statistics subsystem only for accepted driver gear changes.

#### Sequential transmission

- Sequential active bindings are cached by `RefreshActiveSequentialBindings()` rather than recomputed by getter functions every scan.
- Sequential input reads fail closed; an unreadable up/down input disarms the shifter until a valid neutral/released state is observed.
- Shifter-handbrake conflict handling is explicit and cached.
- `TrySequentialShift()` now:
  - receives the already-known clutch state;
  - validates direction and gear bounds;
  - returns success/failure;
  - changes authoritative tracked state only after successful immediate output;
  - calculates queued deltas from actual target movement;
  - records accepted shifts.
- Added `SendQueuedSequentialShifts()` to centralize release-time emission of queued sequential requests.
- `HandleSequentialTransmission()` now cleanly supports:
  - no-clutch immediate passthrough;
  - clutch-required queued passthrough;
  - clutch-to-neutral virtual-gear operation;
  - combinations where clutch requirement and clutch-neutral are independently enabled/disabled.
- Clutch-neutral gear restoration uses forced direct synchronization because native paddle/keyboard inputs may have changed the game's actual gear.
- Sequential re-arming and edge history are explicitly reset after mode changes, mapping inversion, unreadable input, and shifter-handbrake ownership changes.

#### Sequential brake reset

- `HandleSequentialBrakeHoldReset()` now consumes shared clutch/pedal snapshots.
- Brake-reset first-gear synchronization now updates tracked gear/statistics baselines without creating a false driver-shift statistic.
- Added reverse-assist eligibility state for a brake-reset sequence that began outside neutral.
- Added post-reset stall-grace coordination.
- Queued sequential shifts are cleared when the reset establishes first gear.
- The sequential lever is disarmed after a forced reset until a safe neutral return is observed.
- Clutch-to-neutral state is preserved rather than forcing a forward gear while the clutch intentionally holds neutral.

#### Clutch handling

- `IsClutchPressed()` and `ReadClutchReleasePercent()` now operate on a previously sampled clutch value instead of re-reading hardware internally.
- Clutch-required and clutch-neutral live toggles now clear queued/clutch/stall transient state so an old transaction cannot survive a mode change.
- Clutch-to-neutral and clutch-required behavior are no longer coupled to unnecessary hardware reads when both features are disabled.

#### Pedal / brake handling

- Added shared `ReadCombinedPedalAxis()` snapshotting.
- `IsBrakeAxisPastThreshold()`, `IsBrakePedalActive()`, `IsBrakePressedForSequentialReset()`, `ReadThrottlePercentForStall()`, and brake-reset stall suppression now consume the shared per-scan pedal value rather than performing independent reads.
- Combined-pedal direction and center are centralized under `[Pedals]`.

#### Handbrake

- Simplified the shifter-handbrake model to one configured `ShifterHandbrakeButton`.
- Removed independent shifter-handbrake inversion.
- Analog handbrake and shifter-slot handbrake can coexist.
- Shifter handbrake remains sequential-only.
- Enabling it from H-pattern mode performs a synchronized transition to sequential mode.
- Disabling it forces the sequential lever to return to neutral before shifting resumes when the lever may still occupy the former handbrake slot.
- Unreadable shifter-handbrake input fails closed and must be observed released before re-arming.
- Held handbrake output now uses protected press/release logic.

#### Stall / engine simulation

- Stall detection now uses shared clutch/pedal/gear snapshots from MainLoop.
- Added centralized `ClearStallDetectionState()`.
- Added new-game stall suppression until the user performs an accepted shift.
- H-pattern unknown/reverse state is explicitly excluded from first-gear stall detection.
- Brake-reset stall protection uses the shared pedal snapshot.
- `StallEngine()` now records stall statistics.
- `EnterEngineOffState()` centralizes more state cleanup and releases Reverse Assist.
- `TryRestartEngine()` uses the explicit clutch snapshot helper and centralized state clears.
- Removed obsolete pending-gear state from engine-off/restart logic.
- Stall keepalive naming/configuration was aligned around `NeutralResendMs`.

#### Reverse and synchronization

- Fixed protocol hotkeys now include:
  - `$0::SyncGear(-1)` for reverse;
  - `$n::SyncGear(0)` for neutral;
  - `$1`-`$6` for forward gears.
- `SyncGear()` now supports the complete direct-gear protocol range `-1`, `0`, and `1`-`6`.
- Manual sync clears stale transmission transactions and disarms the sequential lever before accepting new movement.
- `ResetInputs()` now accepts `syncGame` and `showStatus` arguments.
- A new NFSMW process can receive an internal-only reset (`syncGame := false`) without sending a direct protocol command during game load.
- Manual reset still performs authoritative first-gear synchronization and output reevaluation.

#### Output helpers

- `TapKey()` now delegates to `SendKeyForDuration()`.
- `TapThrottleBlip()` also delegates to the same timed-output helper.
- `SendGearToMod()` now returns a success status, validates targets, suppresses unnecessary duplicate commands, supports forced synchronization, and updates `lastSentGear` only after successful output.
- `ReleaseHeldOutputsQuietly()` now uses protected state changes and releases Reverse Assist as well as handbrake output.

#### Notifications and startup logging

- `ShowToolTipMessage()` now uses a dedicated status tooltip ID and cancels an older pending clear timer before showing a new status.
- `ShowLiveModeStatus()` reflects the renamed controls and newly added statistics controls.
- `ShowStartupInfo()` relies on the expanded validation system rather than duplicating ad-hoc configuration tests.
- `DetectInputHardware()` uses a read-success API instead of treating fallback values as successful reads.
- `WriteStartupLogFile()` is protected against file I/O failure and returns success/failure.
- `OpenValidationLog()` now handles a missing or unopenable log gracefully.

#### Stopwatch / overlays

- Stopwatch behavior remains compatible but now shares screen layout with the statistics panel.
- `UpdateStopwatchDisplay()` dynamically uses the shared overlay position.
- `ToggleStopwatch()` records activation order so the first-visible panel stays in the primary position.
- `ClearStopwatch()` releases its overlay order and immediately repositions statistics if required.
- Stopwatch refresh stops while paused and resumes only when necessary.

#### MainLoop

- Added explicit focus-transition handling.
- Added adaptive timer scheduling.
- Added new-process synchronization.
- Added feature-aware routing.
- Added one H-pattern state snapshot per applicable scan.
- Added clutch sampling only when clutch-dependent features require it.
- Added combined-pedal sampling only when reverse, sequential brake reset, Reverse Assist, or stall logic requires it.
- Reuses shared input snapshots across the transmission, reverse-assist, and stall subsystems.
- Stops handling input while RealManual is paused or menu automation owns the game.
- Keeps native paddle and keyboard synchronization independent from RealManual's direct shifter mode.
- Releases held outputs and disarms edge-sensitive inputs on focus loss.

With the default timing values, unfocused MainLoop scheduling changes from approximately `200 callbacks/s` at 5 ms to approximately `10 callbacks/s` at 100 ms. Paused/menu-automation states stop MainLoop polling entirely.

### Function-level changes

#### New functions in 1.2.0

**Configuration / validation**
- `ConfigRuleKey()` — canonical configuration rule identity.
- `TryParseConfigInt()` — strict integer parser.
- `TryParseConfigBool()` — strict boolean parser.
- `AddValidationWarning()` — shared validation-warning reporter.

**Binding / protocol safety**
- `GetReservedProtocolConflict()` — detects MW2005-HShifter protocol conflicts.
- `SanitizeUserConfiguredKey()` — sanitizes one configured runtime binding.
- `SanitizeUserConfiguredBindings()` — sanitizes all non-hotkey runtime bindings.
- `RefreshActiveSequentialBindings()` — caches inversion-aware sequential bindings.

**Output / cleanup**
- `SendKeyForDuration()` — common timed key press/release helper.
- `TrySetOutputKeyState()` — protected held-output state helper.
- `ReleaseReverseAssistQuietly()` — safe reverse-assist release.
- `HandleScriptExit()` — best-effort output cleanup on exit/reload.
- `SaveNvidiaInstantReplay()` — NVIDIA Instant Replay shortcut output.
- `CaptureNvidiaScreenshot()` — NVIDIA screenshot shortcut output.

**Input**
- `TryGetInputState()` — input read with explicit success/failure.
- `TryGetPhysicalKeyState()` — physical-only keyboard input read.
- `ReadClutchAxis()` — clutch snapshot helper.
- `ReadCombinedPedalAxis()` — shared pedal snapshot helper.
- `IsBrakePressedForReverseAssist()` — reverse-assist brake threshold helper.

**Statistics / overlay**
- `ReadStatCount()`
- `SaveStatCount()`
- `InitializeStats()`
- `ApplyStatisticsStartupOptions()`
- `StartStatsSession()`
- `FinalizeStatsSession()`
- `SynchronizeStatsSession()`
- `RecordShift()`
- `RecordStall()`
- `RecordRaceRestart()`
- `IsStatsDisplayActive()`
- `GetOverlayX()`
- `UpdateStatsDisplay()`
- `ToggleStatsDisplay()`

**Transient-state management**
- `ClearEdgeInputState()`
- `ClearClutchTransactionState()`
- `ClearTransmissionInputState()`
- `DisarmEdgeInputs()`
- `ClearStallDetectionState()`
- `ClearSequentialBrakeHoldTimer()`

**Hotkey architecture / mode control**
- `GetDynamicHotkeyDefinitions()`
- `TryRegisterHotkey()`
- `SetTransmissionMode()`
- `ToggleMaxForwardGear()` — replacement for `ToggleFiveGearMode()`.
- `ToggleSequentialShifterInvert()` — replacement for `ToggleSequentialInvert()`.

**Menu automation**
- `TapMenuKey()`
- `AddMenuSequenceSteps()`
- `BuildMaxVideoSettingsSequence()`
- `StopMaxVideoSettingsSequence()`
- `ProcessMaxVideoSettingsStep()`
- `ApplyMaxVideoSettings()`

**Auxiliary input / transmission**
- `HandleKeyboardShiftSync()`
- `HandleReverseAssist()`
- `SendQueuedSequentialShifts()`

**Process / scheduler**
- `InitializeNFSProcessTracking()`
- `MonitorNFSProcess()`
- `SetMainLoopTimerInterval()`
- `UpdateMainLoopSchedule()`

#### Existing functions with material changes

**Configuration / validation**
- `ReadBool()` — now uses strict centralized boolean parsing.
- `ReadInt()` — now enforces registered per-setting ranges.
- `BuildValidationText()` — expanded into configuration, relationship, hotkey, reserved-binding, and hardware validation.
- `DetectInputHardware()` — now distinguishes read failure from a valid released/zero value.
- `ShowStartupInfo()` — simplified around authoritative centralized validation.
- `WriteStartupLogFile()` — protected file replacement/write with success result.
- `OpenValidationLog()` — missing/open-failure handling added.
- `ShowLiveModeStatus()` — renamed controls, removed shifter-handbrake inversion, added statistics information.
- `ShowToolTipMessage()` — dedicated tooltip ID and stale-clear-timer cancellation.

**Output / input helpers**
- `TapKey()` — delegates to `SendKeyForDuration()`.
- `TapThrottleBlip()` — delegates to `SendKeyForDuration()`.
- `SendGearToMod()` — target validation, return status, duplicate suppression, forced sync, success-only cache updates.
- `ReleaseHeldOutputsQuietly()` — protected release plus Reverse Assist cleanup.
- `SafeGetKeyState()` — now wraps `TryGetInputState()`.
- `IsClutchPressed()` — consumes a pre-read clutch value.
- `ReadClutchReleasePercent()` — consumes a pre-read clutch value.
- `ReadThrottlePercentForStall()` — consumes a pre-read pedal value.
- `IsBrakeAxisPastThreshold()` — consumes a pre-read pedal value.
- `IsBrakePedalActive()` — uses shared pedal snapshot.
- `IsBrakePressedForSequentialReset()` — uses shared pedal snapshot.
- `IsClutchFullyPressedForRestart()` — consumes a pre-read clutch value.
- `ReadSelectedGear()` — complete fail-closed H-pattern validation.
- `IsAnalogHandbrakeActive()` — simplified around sanitized/precomputed configuration.
- `IsShifterHandbrakeActive()` — single-slot model, fail-closed read and re-arm.
- `IsFirstGearSelectedForStall()` — shared pedal/selected-gear context and safer reverse/unknown handling.

**Statistics-adjacent / overlays**
- `UpdateStopwatchDisplay()` — participates in shared overlay positioning.
- `ToggleStopwatch()` — manages activation ordering and coordinated overlay refresh.
- `ClearStopwatch()` — clears shared overlay order and repositions remaining stats.
- `LapStopwatch()` retains equivalent timing behavior but operates within the new shared overlay subsystem.

**Transient / mode state**
- `ClearSequentialBrakeResetState()` — now also clears Reverse Assist eligibility and composes brake-reset stall-grace cleanup.
- `ToggleTransmissionMode()` — delegates state transition to `SetTransmissionMode()`.
- `ToggleClutchRequired()` — clears queued/clutch/stall transaction state.
- `ToggleClutchNeutral()` — clears queued/clutch/stall transaction state.
- `ToggleShifterHandbrake()` — one-slot model and centralized sequential-mode transition/re-arming.
- `ToggleStalling()` — centralized stall-state clearing and safe stalled-state exit.
- `ToggleScriptPause()` — cancels menu automation, releases outputs, disarms edge inputs, clears timers, and stops/resumes MainLoop scheduling.

**Auxiliary / transmission logic**
- `HandlePaddleSync()` — both transmission modes, fail-closed re-arm, shift statistics.
- `HandleHandbrake()` — analog/shifter/stall arbitration with protected output state.
- `HandleHPatternTransmission()` — shared snapshots, physical-change tracking, safe reverse handling, output-success checks, paddle coexistence, statistics.
- `HandleSequentialBrakeHoldReset()` — shared snapshots, reverse-assist eligibility, statistics baseline, queue clearing, lever disarm, clutch-neutral preservation.
- `TrySequentialShift()` — direction/limit validation, output-success gating, correct queued deltas, statistics.
- `HandleSequentialTransmission()` — cached mappings, fail-closed reads/re-arm, conflict suppression, queued-shift helper, complete clutch-mode handling.
- `ShouldSuppressStallForBrakeReset()` — shared pedal snapshot.
- `HandleStallDetection()` — shared snapshots, centralized clear logic, new-process suppression, safer first-gear gating.
- `EnterEngineOffState()` — centralized state cleanup, Reverse Assist release, statistics baseline synchronization.
- `StallEngine()` — records stall statistic before entering engine-off state.
- `MaintainStalledState()` — aligned `NeutralResendMs` terminology.
- `TryRestartEngine()` — explicit clutch snapshot, centralized state clearing, statistics baseline.
- `SyncGear()` — full reverse/neutral/forward direct protocol support and synchronized transient-state reset.
- `ResetInputs()` — parameterized game sync/status behavior and safe new-process internal reset.
- `MainLoop()` — adaptive scheduling, process sync, focus transitions, feature-aware input sampling, shared snapshots, and new subsystem routing.

## [1.1.1] - 2026-08-08

### Highlights

- Added the first persistent in-game stopwatch system, including pause/resume, lap tracking, and reset controls.
- Added a Help hotkey for quickly displaying the current live-mode controls.
- Expanded the stall/restart model so configurations without a clutch pedal behave correctly.
- Decoupled stall/restart behavior from assumptions that `RequireClutch` and `ClutchActsAsNeutral` are always enabled together.

### Added

#### Stopwatch

- Added a persistent in-game stopwatch.
- Added a configurable stopwatch start/pause/resume hotkey.
- Added stopwatch lap support with up to 10 visible timer entries.
- Added a configurable stopwatch clear/reset hotkey.

#### Live-control help

- Added a Help hotkey for displaying the current live-mode controls.

### Changed

#### Stall / clutch behavior

- Expanded stalling behavior for configurations without a clutch pedal.
- Stall detection now respects `RequireClutch` and `ClutchActsAsNeutral` independently.
- Engine restart now requires the clutch only when `RequireClutch` is enabled.

---

## [1.0.0] - 2026-08-06

### Highlights

- Initial public RealManual release.
- Added H-pattern and sequential transmission support built around MW2005-HShifter direct gear selection.
- Added optional clutch, handbrake, stall simulation, synchronization/recovery, configuration validation, and hardware-detection systems.

### Added

#### Transmission

- Physical H-pattern transmission support for gears 1-6, reverse, and neutral.
- Configurable 5-speed / 6-speed gearbox limit.
- Sequential transmission mode using configurable shifter positions.
- Runtime switching between H-pattern and sequential transmission modes.
- Configurable sequential shifter inversion.
- Queued sequential shifts while the clutch is held.
- Virtual gear tracking for sequential mode.
- H-pattern-to-sequential gear-state synchronization.
- Native paddle-shift synchronization.
- Manual gear synchronization/recovery hotkeys.
- Sequential brake-hold gear reset/recovery.

#### Clutch and handbrake

- Optional clutch requirement for gear changes.
- Optional clutch-to-neutral behavior.
- Optional analog USB handbrake support.
- Optional shifter-slot handbrake for sequential mode.
- Independent shifter-handbrake inversion.

#### Stall / engine simulation

- Added first-gear stall simulation:
  - stall detection when the clutch is released without sufficient throttle;
  - stall detection when first gear is left engaged without clutch or throttle input;
  - forced neutral and handbrake while the simulated engine is off;
  - ignition hotkey for manual engine shutoff and restart;
  - restart requiring physical neutral and clutch position;
  - stall/restart throttle-blip effects.

#### Runtime controls and diagnostics

- Runtime feature toggles through configurable hotkeys.
- Optional status tooltips.
- Config reload from the tray menu.
- Automatic release of held output keys when the game loses focus.
- Startup configuration validation.
- Startup hardware detection.
- Troubleshooting log generation.
- Separate RealManual Input Detector utility.
- INI-based controller mappings, thresholds, timing, output keys, and feature switches.
