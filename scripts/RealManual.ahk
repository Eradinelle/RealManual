; ==========================================================================================================================================================
; REALMANUAL SCRIPT LOOKUP
; ==========================================================================================================================================================
;
; SECTION 1: SCRIPT DIRECTIVES AND APPLICATION METADATA
;   Variables:
;     appName, appVersion, configFile
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 2: TRAY MENU SETUP
;   Reload, pause/resume, validation log and exit actions.
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 3: CONFIGURATION RULES
;   Variables:
;     numericConfigRules, booleanConfigRules
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 4: STARTUP PROFILE SELECTION
;   Variables:
;     preferredStartupProfileName, resolvedInputBindings, activeProfileName, autoEnumerateDevices, joystickRoleSlots,
;     profileResolutionWarnings, startupProfileSelectionReason
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 5: SHARED SETTINGS AND HOTKEYS
;   Variables:
;     writeStartupLog, enableToolTips, exitWhenNFSCloses, toolTipDurationMs, helpButton, resetButton, pauseButton,
;     reloadButton, profileToggleButton, toggleMaxForwardGearButton, toggleClutchRequiredButton,
;     toggleClutchNeutralButton, toggleStallingButton, stopwatchButton, stopwatchLapButton, stopwatchClearButton,
;     statsShiftsButton, statsStallsButton, statsRaceRestartsButton, raceRestartButton, saveInstantReplayButton,
;     captureScreenshotButton, performanceDisplayButton, sharedResolvedInputBindings
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 6: SHARED GAME OUTPUT AND GREMLIN SIGNALS
;   Variables:
;     forwardKey, reverseKey, handbrakeKey, reverseSignalKey, reverseClutchSignalKey, engineOffSignalKey
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 7: TIMING, STOPWATCH AND STATISTICS SETTINGS
;   Variables:
;     keyHoldMs, scanIntervalMs, mainLoopIdleIntervalMs, stopwatchRefreshMs, stopwatchMaxLines, trackShifts,
;     trackStalls, trackRaceRestarts, clearAllTimeOnStartup
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 8: RUNTIME STATE VARIABLES
;   Variables:
;     scriptPaused, lastNFSFocused, mainLoopTimerIntervalMs, nfsProcessPid, nfsProcessSeen, nfsInstanceResetPending,
;     profileMutableOverrides, profileSwitchInProgress, profileRigHotkeys, dynamicHotkeyRegistrationResults,
;     inputSnapshotGeneration, gameplayGeneration, activeGameplayTransaction, activeTimedPulse,
;     gearOutputUncertain, gameplayFocusCleanupPending,
;     virtualGear, lastSentGear, lastHPatternSelectedGear, gearOverride, lastClutchPressed, clutchNeutralSent,
;     sequentialQueueStartGear, paddleTargetGear, clutchStartGear, sequentialShifterArmed, lastUpshiftPressed,
;     lastDownshiftPressed, paddleSyncArmed, lastPaddleUpshiftPressed, lastPaddleDownshiftPressed,
;     gamepadDigitalInputState,
;     gamepadDigitalInputArmed, shifterHandbrakeArmed, handbrakeHeld, parkingHandbrakeLatched,
;     parkingPhysicalArmed, parkingShifterArmed, reverseCommandLatched, reverseAssistHeld,
;     reversePedalState, engineOffSignalHeld, performanceDisplayEnabled, performanceProcessState, performanceDisplayText,
;     brakeHoldStartTime, brakeHoldResetTriggered, brakeResetStallGraceActive,
;     brakeResetReleaseTime, sequentialReverseAssistEligible, engineStalled, stallDetectionArmed,
;     stallClutchNeutralPending, stallEngagementGear, stallDriveArmed, stallDriverShiftSeen,
;     noInputStallStartTime,
;     stopwatchStarted, stopwatchRunning, stopwatchStartTime, stopwatchAccumulatedMs, stopwatchLaps,
;     sessionProcessPid, sessionShiftCount, sessionStallCount, sessionRaceRestartCount, allTimeShiftCount,
;     allTimeStallCount, allTimeRaceRestartCount, statsLastGear, statsPersistenceReady, statsSavedSnapshot,
;     showShiftStats, showStallStats, showRaceRestartStats,
;     overlayActivationCounter, stopwatchOverlayOrder, statsOverlayOrder, performanceOverlayOrder, statsFile, stopwatchToolTipId,
;     statsToolTipId, performanceToolTipId, performanceOverlayWidth, engineOffInputToolTipId, engineOffInputToolTipVisible, overlayPrimaryX, overlaySecondaryX, overlayY
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 9: FIXED PROTOCOL MAPS AND INITIAL PROFILE ACTIVATION
;   Variables:
;     hShifterProtocol, gearKeys, reservedProtocolKeys, reservedProtocolVks,
;     startupCandidate
;   Protocol key maps, output sanitation and initial profile commit.
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 10: STARTUP REGISTRATION AND TIMER INITIALIZATION
;   Variables:
;     dynamicHotkeyRegistrationResults
;   Exit callback, statistics/process initialization, shortcut registration, startup report and timers.
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 11: CONFIGURATION READERS AND RULES
;   Functions:
;     ConfigRuleKey()
;     RegisterProfileConfigRules()
;     StripConfigComment()
;     ReadConfigValue()
;     ReadText()
;     TryParseConfigBool()
;     TryParseConfigInt()
;     ReadBool()
;     ReadInt()
;     ReadProfileBoolean()
;     ReadProfileInteger()
;     StopProfileLoading()
;     ReadPreferredStartupProfile()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 12: CONTROLLER DISCOVERY AND INPUT BINDING RESOLUTION
;   Functions:
;     EnumerateJoystickDevices()
;     ResolveConfiguredJoystickRoles()
;     SelectStartupProfile()
;     ParseInputBinding()
;     ReadInputBinding()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 13: PHYSICAL INPUT SAMPLING AND NORMALIZATION
;   Functions:
;     TryGetInputState()
;     TryGetPhysicalKeyState()
;     InvalidateInputSnapshots()
;     NewInputSnapshot()
;     IsInputSnapshotCurrent()
;     ReadSnapshotInput()
;     NormalizeAxisActuation()
;     ReadGamepadActionPercent()
;     TryReadProfileClutch()
;     IsClutchPressed()
;     ReadProfilePedalSnapshot()
;     EvaluateGamepadDigitalAction()
;     ReadGamepadDigitalAction()
;     IsBrakePercentAboveThreshold()
;     IsBrakePedalActive()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 14: PROFILE CONFIGURATION AND CAPABILITY VALIDATION
;   Committed profile globals (assigned by CommitProfileConfiguration):
;     maxForwardGear, requireClutch, clutchActsAsNeutral, clutchThreshold, clutchAxis, clutchAxisIncreasesWhenPressed,
;     useCombinedPedals, reversePedalMode, combinedPedalAxis, throttleAxis, brakeAxis,
;     throttleAxisIncreasesWhenPressed, brakeAxisIncreasesWhenPressed, brakeActivePercent, gear1Button, gear2Button,
;     gear3Button, gear4Button, gear5Button, gear6Button, reverseButton, invertSequentialShifter,
;     sequentialUpshiftButton, sequentialDownshiftButton, paddleUpshiftButton, paddleDownshiftButton,
;     enableBrakeHoldGearReset, brakeHoldResetMs, brakeResetPercent, handbrakeAxis, handbrakeAxisIncreasesWhenPulled,
;     handbrakeThreshold, enableShifterHandbrake, shifterHandbrakeButton, enableStalling, enableReverseAssist,
;     engageBrakePercent, clutchReleaseThreshold, throttleThreshold, restartClutchThreshold,
;     throttleBlipMs, noInputStallDelayMs, brakeResetStallGraceMs, ignitionButton, toggleTransmissionModeButton,
;     toggleSequentialShifterInvertButton, toggleShifterHandbrakeButton, activeProfileName, transmissionIsSequential,
;     joystickRoleSlots, gamepadInputDefinitions, gamepadActivationSettings, paddleSyncConfigured,
;     shifterHandbrakeConflict, hPatternMappingValid, gearButtons, resolvedInputBindings, profileResolutionWarnings
;   Derived bindings: activeSequentialUpshiftButton, activeSequentialDownshiftButton
;   Functions:
;     GetReservedProtocolConflict()
;     SanitizeUserConfiguredKey()
;     SanitizeGameOutputBindings()
;     ReadProfileBinding()
;     IsJoystickAxisBinding()
;     ValidateReversePedalSignalKeys()
;     InferGamepadInputKind()
;     IsProfileInputAvailable()
;     RequireProfileInputAvailable()
;     ReadOptionalProfileInput()
;     HasProfileShiftPair()
;     BuildProfileCandidate()
;     RefreshActiveSequentialBindings()
;     CommitProfileConfiguration()
;     CaptureFullProfileSnapshot()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 15: VALIDATION REPORTS, STARTUP NOTIFICATIONS AND LIVE STATUS
;   Functions:
;     AddValidationWarning()
;     DetectInputHardware()
;     ModeText()
;     BoolText()
;     ClearStatusToolTip()
;     ShowToolTipMessage()
;     UpdateEngineOffInputToolTip()
;     ShowLiveModeStatus()
;     BuildActiveProfileValidationText()
;     BuildValidationText()
;     WriteStartupLogFile()
;     ShowStartupInfo()
;     OpenValidationLog()
;     ShowHotkeyHelp()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 16: OVERLAY LAYOUT AND STATISTICS
;   Functions:
;     IsStatsDisplayActive()
;     GetOverlayX()
;     ReadStatCount()
;     BuildStatsSnapshot()
;     SaveStatsSnapshot()
;     InitializeStats()
;     UpdateStatsDisplay()
;     FinalizeStatsSession()
;     StartStatsSession()
;     SynchronizeStatsSession()
;     ApplyStatisticsStartupOptions()
;     RecordShift()
;     RecordStall()
;     RecordRaceRestart()
;     ToggleStatsDisplay()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 17: STOPWATCH
;   Functions:
;     FormatStopwatchTime()
;     GetStopwatchElapsedMs()
;     UpdateStopwatchDisplay()
;     ToggleStopwatch()
;     LapStopwatch()
;     ClearStopwatch()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 18: PERFORMANCE OVERLAY AND CAPTURE UTILITIES
;   Functions:
;     ReadProcessPerformance()
;     FormatPerformanceResource()
;     RenderPerformanceDisplay()
;     RefreshPerformanceDisplay()
;     TogglePerformanceDisplay()
;     SaveNvidiaInstantReplay()
;     CaptureNvidiaScreenshot()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 19: GAMEPLAY TRANSACTIONS AND TIMED OUTPUT
;   Functions:
;     GameplayCancelled (exception class)
;     IsNFSFocused()
;     RunGameplayTransaction()
;     GameplayOutputKeyId()
;     IsGameplayOutputAuthorized()
;     TrySetOutputKeyState()
;     RestoreProvisionalSelector()
;     ReleaseHeldOutputsQuietly()
;     OutputClockMs()
;     ReleaseTimedPulse()
;     CancelGameplayTransaction()
;     AssertGameplayOutputContext()
;     StartTimedPulseHold()
;     WatchGameplayPulse()
;     BeginTimedPulse()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 20: SHARED TRANSMISSION STATE AND GEAR OUTPUT
;   Functions:
;     ClearEdgeInputState()
;     DisarmGamepadDigitalInputs()
;     DisarmEdgeInputs()
;     ClearClutchTransactionState()
;     ClearTransmissionInputState()
;     CommitGearOutput()
;     CompleteScheduledGearOutput()
;     ScheduleGearToMod()
;     CompleteInterruptedGearRecovery()
;     RecoverInterruptedGear()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 21: H-PATTERN TRANSMISSION
;   Functions:
;     ReadSelectedGear()
;     IsPhysicalShifterNeutral()
;     IsHPatternReverseSelected()
;     CompleteHPatternGearCommand()
;     ScheduleHPatternGear()
;     HandleHPatternTransmission()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 22: SEQUENTIAL TRANSMISSION AND BRAKE-HOLD RECOVERY
;   Functions:
;     IsBrakePressedForSequentialReset()
;     ClearBrakeResetStallGraceState()
;     ClearSequentialBrakeResetState()
;     ClearSequentialBrakeHoldTimer()
;     CompleteSequentialBrakeHoldReset()
;     HandleSequentialBrakeHoldReset()
;     CompleteSequentialGearCommand()
;     TrySequentialShift()
;     HandleSequentialTransmission()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 23: PADDLE SHIFTING
;   Functions:
;     TryReadPaddleShiftRequest()
;     HandlePaddleShift()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 24: REVERSE PEDAL ROUTING, ASSISTANCE AND MAINTENANCE
;   Functions:
;     IsReverseDriveActive()
;     IsBrakePressedForReverseAssist()
;     ForceReleaseReversePedalSignals()
;     ReleaseReverseAssistQuietly()
;     ResolveReversePedalState()
;     SetReversePedalState()
;     HandleReverseAssist()
;     CompleteSequentialReverseMaintenance()
;     MaintainSequentialReverse()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 25: MANUAL GEAR SYNCHRONIZATION AND LIVE TRANSMISSION SETTINGS
;   Functions:
;     CompleteSyncGear()
;     SyncGear()
;     SetTransmissionMode()
;     ToggleTransmissionMode()
;     ToggleSequentialShifterInvert()
;     CompleteLiveTransmissionSettings()
;     ApplyLiveTransmissionSettings()
;     ToggleClutchRequired()
;     ToggleClutchNeutral()
;     ToggleMaxForwardGear()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 26: HANDBRAKE AND PARKING BRAKE
;   Functions:
;     ReadHandbrakeAxis()
;     IsShifterHandbrakeActive()
;     IsAnalogHandbrakeActive()
;     UpdateHandbrakeSource()
;     HandleHandbrake()
;     ToggleShifterHandbrake()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 27: ENGINE SIMULATION, IGNITION AND STALL DETECTION
;   Functions:
;     ClearStallDetectionState()
;     OpenStallClutchCycle()
;     GetStallEligibleGear()
;     IsClutchFullyPressedForRestart()
;     SetEngineOffPedalGate()
;     IsEngineOffKeyboardBlocked()
;     RegisterEngineOffKeyboardBlock()
;     TapThrottleBlip()
;     CompleteEngineRestart()
;     CompleteRestartNeutral()
;     TryRestartEngine()
;     CompleteEngineOffState()
;     EnterEngineOffState()
;     ShutOffEngine()
;     ProcessIgnitionRequest()
;     HandleIgnitionButton()
;     HandleGamepadIgnition()
;     CompleteOffGearRecovery()
;     MaintainStalledState()
;     ShouldSuppressStallForBrakeReset()
;     StallEngine()
;     HandleStallDetection()
;     ToggleStalling()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 28: PROFILE SWITCHING AND HOTKEY REGISTRATION
;   Functions:
;     TryRegisterHotkey()
;     GetOutgoingProfileHardwareState()
;     CaptureProfileMutableOptions()
;     BuildProfileSwitchCandidate()
;     GetRigProfileHotkeys()
;     SetRigHotkeysEnabled()
;     GetDynamicHotkeyDefinitions()
;     PrepareRigHotkeys()
;     TryActivateProfile()
;     ToggleControllerProfile()
;     RegisterDynamicHotkeys()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 29: APPLICATION CONTROL, GAME PROCESS LIFECYCLE AND EXIT
;   Functions:
;     SetMainLoopTimerInterval()
;     UpdateMainLoopSchedule()
;     CompleteResetInputs()
;     ResetInputs()
;     ToggleScriptPause()
;     InitializeNFSProcessTracking()
;     RefreshProfileForNewGame()
;     MonitorNFSProcess()
;     HandleScriptExit()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 30: MAIN GAMEPLAY LOOP
;   Functions:
;     ProcessGameplayScan()
;     MainLoop()
;
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
;
; SECTION 31: FIXED H-SHIFTER HOTKEYS
;   Direct gear synchronization: 0, N, 1-7 (NFSMW focused only).
;
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; SECTION 1: SCRIPT DIRECTIVES AND APPLICATION METADATA
; ==========================================================================================================================================================

#Requires AutoHotkey v2.0
#SingleInstance Force
#UseHook true
appName := "RealManual"
appVersion := "1.4.0"
SendMode "Event"
configFile := A_ScriptDir "\RealManual.ini"
SetKeyDelay 0, 0


; ==========================================================================================================================================================
; SECTION 2: TRAY MENU SETUP
; ==========================================================================================================================================================

A_TrayMenu.Delete()
A_TrayMenu.Add("Reload Config", (*) => Reload())
A_TrayMenu.Default := "Reload Config"
A_TrayMenu.Add()
A_TrayMenu.Add("Pause RealManual", (*) => RunGameplayTransaction(ToggleScriptPause))
A_TrayMenu.Add("Open Validation Log", OpenValidationLog)
A_TrayMenu.Add()
A_TrayMenu.Add("Exit RealManual", (*) => ExitApp())


; ==========================================================================================================================================================
; SECTION 3: CONFIGURATION RULES
; ==========================================================================================================================================================

numericConfigRules := Map(
    ConfigRuleKey("General", "ToolTipDurationMs"),             [100, 30000],

    ConfigRuleKey("Transmission", "MaxForwardGear"),           [5, 7],

    ConfigRuleKey("Timing", "KeyHoldMs"),                      [1, 250],
    ConfigRuleKey("Timing", "ScanIntervalMs"),                 [1, 100],

    ConfigRuleKey("Clutch", "ClutchThreshold"),                [1, 99],
    ConfigRuleKey("Handbrake", "HandbrakeThreshold"),          [1, 99],

    ConfigRuleKey("Sequential", "BrakeHoldResetMs"),           [100, 10000],

    ConfigRuleKey("Stalling", "ClutchReleaseThreshold"),       [1, 99],
    ConfigRuleKey("Stalling", "ThrottleThreshold"),            [0, 100],
    ConfigRuleKey("Stalling", "RestartClutchThreshold"),       [0, 99],
    ConfigRuleKey("Stalling", "ThrottleBlipMs"),               [1, 2000],
    ConfigRuleKey("Stalling", "NoInputStallDelayMs"),          [0, 1500],
    ConfigRuleKey("Stalling", "BrakeResetStallGraceMs"),       [0, 1000],

    ConfigRuleKey("Stopwatch", "StopwatchRefreshMs"),          [20, 1000],
    ConfigRuleKey("Stopwatch", "StopwatchMaxLines"),           [1, 50]
)

booleanConfigRules := Map(
    ConfigRuleKey("General", "WriteStartupLog"), true,
    ConfigRuleKey("General", "EnableToolTips"), true,
    ConfigRuleKey("General", "ExitWhenNFSCloses"), true,

    ConfigRuleKey("Transmission", "StartInSequentialMode"), true,
    ConfigRuleKey("Sequential", "InvertSequentialShifter"), true,

    ConfigRuleKey("Clutch", "ClutchAxisIncreasesWhenPressed"), true,
    ConfigRuleKey("Clutch", "RequireClutch"), true,
    ConfigRuleKey("Clutch", "ClutchActsAsNeutral"), true,

    ConfigRuleKey("Handbrake", "EnableShifterHandbrake"), true,
    ConfigRuleKey("Handbrake", "HandbrakeAxisIncreasesWhenPulled"), true,

    ConfigRuleKey("Sequential", "EnableBrakeHoldGearReset"), true,
    ConfigRuleKey("Pedals", "BrakeAxisIncreasesWhenPressed"), true,

    ConfigRuleKey("Stalling", "EnableStalling"), true,
    ConfigRuleKey("ReverseAssist", "EnableReverseAssist"), true,

    ConfigRuleKey("Statistics", "TrackShifts"), false,
    ConfigRuleKey("Statistics", "TrackStalls"), false,
    ConfigRuleKey("Statistics", "TrackRaceRestarts"), false,
    ConfigRuleKey("Statistics", "ClearAllTimeOnStartup"), false
)


; ==========================================================================================================================================================
; SECTION 4: STARTUP PROFILE SELECTION
; ==========================================================================================================================================================

RegisterProfileConfigRules()

preferredStartupProfileName := ReadPreferredStartupProfile()

resolvedInputBindings := Map()

try {

    autoEnumerateDevices := ReadProfileBoolean("JoystickDevices", "AutoEnumerateDevices", false)
    joystickRoleSlots := ResolveConfiguredJoystickRoles(&profileResolutionWarnings)

} catch as err {

    StopProfileLoading(err.Message)

} ; end startup device resolution

activeProfileName := SelectStartupProfile(preferredStartupProfileName, joystickRoleSlots, profileResolutionWarnings, &startupProfileSelectionReason)


; ==========================================================================================================================================================
; SECTION 5: SHARED SETTINGS AND HOTKEYS
; ==========================================================================================================================================================

writeStartupLog := ReadBool("General", "WriteStartupLog", true)
enableToolTips := ReadBool("General", "EnableToolTips", true)
exitWhenNFSCloses := ReadBool("General", "ExitWhenNFSCloses", false)
toolTipDurationMs := ReadInt("General", "ToolTipDurationMs", 2000)

; shared application hotkeys
helpButton := ReadInputBinding("Hotkeys", "HelpButton")
resetButton := ReadInputBinding("Hotkeys", "ResetButton")
pauseButton := ReadInputBinding("Hotkeys", "PauseButton")
reloadButton := ReadInputBinding("Hotkeys", "ReloadButton")
profileToggleButton := ReadText("Profiles", "ToggleProfileButton", "^F12")

; shared transmission and engine hotkeys
toggleMaxForwardGearButton := ReadInputBinding("Hotkeys", "ToggleMaxForwardGearButton")
toggleClutchRequiredButton := ReadInputBinding("Hotkeys", "ToggleClutchRequiredButton")
toggleClutchNeutralButton := ReadInputBinding("Hotkeys", "ToggleClutchNeutralButton")
toggleStallingButton := ReadInputBinding("Hotkeys", "ToggleStallingButton")

; stopwatch hotkeys
stopwatchButton := ReadInputBinding("Hotkeys", "StopwatchButton")
stopwatchLapButton := ReadInputBinding("Hotkeys", "StopwatchLapButton")
stopwatchClearButton := ReadInputBinding("Hotkeys", "StopwatchClearButton")

; statistics hotkeys
statsShiftsButton := ReadInputBinding("Hotkeys", "StatsShiftsButton")
statsStallsButton := ReadInputBinding("Hotkeys", "StatsStallsButton")
statsRaceRestartsButton := ReadInputBinding("Hotkeys", "StatsRaceRestartsButton")
performanceDisplayButton := ReadInputBinding("Hotkeys", "PerformanceDisplayButton", "F11")
raceRestartButton := ReadInputBinding("Hotkeys", "RaceRestartButton")

; optional nvidia hotkeys
saveInstantReplayButton := ReadInputBinding("Hotkeys", "SaveInstantReplayButton")
captureScreenshotButton := ReadInputBinding("Hotkeys", "CaptureScreenshotButton")

sharedResolvedInputBindings := resolvedInputBindings.Clone()


; ==========================================================================================================================================================
; SECTION 6: SHARED GAME OUTPUT AND GREMLIN SIGNALS
; ==========================================================================================================================================================

forwardKey := ReadText("GameKeys", "ForwardKey")
reverseKey := ReadText("GameKeys", "ReverseKey")
handbrakeKey := ReadText("GameKeys", "HandbrakeKey")

reverseSignalKey := StrUpper(ReadText("ReversePedalSignals", "ReverseSignalKey", "F23"))
reverseClutchSignalKey := StrUpper(ReadText("ReversePedalSignals", "ReverseClutchSignalKey", "F22"))
engineOffSignalKey := StrUpper(ReadText("ReversePedalSignals", "EngineOffSignalKey", "F21"))


; ==========================================================================================================================================================
; SECTION 7: TIMING, STOPWATCH AND STATISTICS SETTINGS
; ==========================================================================================================================================================

keyHoldMs := ReadInt("Timing", "KeyHoldMs", 18)
scanIntervalMs := ReadInt("Timing", "ScanIntervalMs", 5)

; Internal Timing
mainLoopIdleIntervalMs := 100

; Stopwatch Configuration
stopwatchRefreshMs := ReadInt("Stopwatch", "StopwatchRefreshMs", 50)
stopwatchMaxLines := ReadInt("Stopwatch", "StopwatchMaxLines", 10)

; Statistics Configuration
trackShifts := ReadBool("Statistics", "TrackShifts", false)
trackStalls := ReadBool("Statistics", "TrackStalls", false)
trackRaceRestarts := ReadBool("Statistics", "TrackRaceRestarts", false)
clearAllTimeOnStartup := ReadBool("Statistics", "ClearAllTimeOnStartup", false)


; ==========================================================================================================================================================
; SECTION 8: RUNTIME STATE VARIABLES
; ==========================================================================================================================================================

scriptPaused := false
lastNFSFocused := false
mainLoopTimerIntervalMs := 0 ; currently scheduled main-loop interval; 0 means stopped

; NFSMW Process Lifecycle
nfsProcessPid := 0
nfsProcessSeen := false
nfsInstanceResetPending := false

; Profile Activation and Hotkey Registration
profileMutableOverrides := Map()
profileSwitchInProgress := false
profileRigHotkeys := Map()
dynamicHotkeyRegistrationResults := []

; Gameplay Input Sampling
inputSnapshotGeneration := 0 ; invalidation only; no physical samples are stored globally

; Gameplay Transaction and Timed Output Ownership
gameplayGeneration := 0
activeGameplayTransaction := 0 ; scoped callback context, restored when a nested callback returns
activeTimedPulse := 0 ; sole owner of a synthetic timed key hold
gearOutputUncertain := false ; a cancelled or failed gear pulse may have reached the game
gameplayFocusCleanupPending := false ; disarm input edges after an observed loss of output authority

; Transmission Gear Authority
virtualGear := 1
lastSentGear := 1
lastHPatternSelectedGear := -2 ; last known physical h-pattern position; -2 means unknown
gearOverride := -2 ; alternative gear authority retained until physical shifter movement; -2 means none

; Clutch and Deferred Gear Transactions
lastClutchPressed := false
clutchNeutralSent := false
sequentialQueueStartGear := -2 ; original gear of a deferred sequential transaction; -2 means none
paddleTargetGear := -1 ; deferred paddle destination; -1 means none
clutchStartGear := -1 ; engaged gear remembered before temporary clutch-neutral; -1 means none

; Sequential Shifter Input History
sequentialShifterArmed := false
lastUpshiftPressed := false
lastDownshiftPressed := false

; Paddle Input History
paddleSyncArmed := false
lastPaddleUpshiftPressed := false
lastPaddleDownshiftPressed := false

; Gamepad Input History and Hysteresis
gamepadDigitalInputState := Map()
gamepadDigitalInputArmed := Map()

; Handbrake Input and Synthetic Output
shifterHandbrakeArmed := false
handbrakeHeld := false
parkingHandbrakeLatched := false ; manual parking request, independent of forced in-gear braking
parkingPhysicalArmed := true ; off-state edge or post-restart release gate for the primary handbrake
parkingShifterArmed := true ; independent release gate for the optional shifter handbrake

; Reverse Engagement and Synthetic Output
reverseCommandLatched := false
reverseAssistHeld := false
reversePedalState := "Default"
engineOffSignalHeld := 0 ; 0 = released, 1 = held, -1 = signal state uncertain

; Optional Process Resource Overlay (disabled at startup)
performanceDisplayEnabled := false
performanceProcessState := 0 ; previous process CPU and I/O sample
performanceDisplayText := ""

; Brake-Hold Recovery and Stall Protection
brakeHoldStartTime := 0
brakeHoldResetTriggered := false
brakeResetStallGraceActive := false
brakeResetReleaseTime := 0
sequentialReverseAssistEligible := false

; Engine Simulation and Stall Detection
engineStalled := false
stallDetectionArmed := false ; one-shot clutch-release stall eligibility after engagement
stallClutchNeutralPending := false ; completed real or simulated clutch-neutral event awaiting engagement
stallEngagementGear := 0 ; first/reverse qualified by a completed real or simulated engagement
stallDriveArmed := false ; adequate driving input observed in the eligible engagement
stallDriverShiftSeen := false ; optional-clutch startup protection ends only after a successful driver gear change
noInputStallStartTime := 0

; Stopwatch State
stopwatchStarted := false
stopwatchRunning := false
stopwatchStartTime := 0
stopwatchAccumulatedMs := 0
stopwatchLaps := []

; Statistics Session and Persistent Counters
sessionProcessPid := 0
sessionShiftCount := 0
sessionStallCount := 0
sessionRaceRestartCount := 0
allTimeShiftCount := 0
allTimeStallCount := 0
allTimeRaceRestartCount := 0
statsLastGear := 1
statsPersistenceReady := false
statsSavedSnapshot := ""

; Overlay Visibility and Ordering
showShiftStats := false
showStallStats := false
showRaceRestartStats := false
overlayActivationCounter := 0
stopwatchOverlayOrder := 0 ; overlay activation order; 0 means inactive
statsOverlayOrder := 0
performanceOverlayOrder := 0

; Fixed Statistics and Overlay Settings
statsFile := A_ScriptDir "\stats.txt"
stopwatchToolTipId := 2
statsToolTipId := 3
performanceToolTipId := 5
engineOffInputToolTipId := 4
engineOffInputToolTipVisible := false ; independent level-triggered cursor notification
overlayPrimaryX := 20
overlaySecondaryX := 260
performanceOverlayWidth := 240
overlayY := 20


; ==========================================================================================================================================================
; SECTION 9: FIXED PROTOCOL MAPS AND INITIAL PROFILE ACTIVATION
; ==========================================================================================================================================================

hShifterProtocol := [
    [-1, "0", "H-Shifter Reverse Sync"],
    [ 0, "n", "H-Shifter Neutral Sync"],
    [ 1, "1", "H-Shifter Gear 1 Sync"],
    [ 2, "2", "H-Shifter Gear 2 Sync"],
    [ 3, "3", "H-Shifter Gear 3 Sync"],
    [ 4, "4", "H-Shifter Gear 4 Sync"],
    [ 5, "5", "H-Shifter Gear 5 Sync"],
    [ 6, "6", "H-Shifter Gear 6 Sync"],
    [ 7, "7", "H-Shifter Gear 7 Sync"]
]

gearKeys := Map()
reservedProtocolKeys := Map()
reservedProtocolVks := Map()

for protocolEntry in hShifterProtocol {
    logicalGear := protocolEntry[1]
    protocolKey := protocolEntry[2]
    protocolPurpose := protocolEntry[3]

    gearKeys[logicalGear] := protocolKey

    ; normal textual lookup
    reservedProtocolKeys[StrLower(protocolKey)] := protocolPurpose

    ; physical keyboard lookup
    try {
        protocolVk := GetKeyVK(protocolKey)

        if protocolVk {
            reservedProtocolVks[protocolVk] := protocolPurpose
        }
    }
}

SanitizeGameOutputBindings()

try {
    ValidateReversePedalSignalKeys()

    startupCandidate := BuildProfileCandidate(activeProfileName, joystickRoleSlots, profileResolutionWarnings)
    CommitProfileConfiguration(startupCandidate)

} catch as err {

    StopProfileLoading(err.Message)

} ; end initial profile activation

startupCandidate := ""


; ==========================================================================================================================================================
; SECTION 10: STARTUP REGISTRATION AND TIMER INITIALIZATION
; ==========================================================================================================================================================

OnExit(HandleScriptExit)

ForceReleaseReversePedalSignals()
SetEngineOffPedalGate(false, true)
InitializeStats()
InitializeNFSProcessTracking()
ApplyStatisticsStartupOptions()

dynamicHotkeyRegistrationResults := RegisterDynamicHotkeys()
try {
    RegisterEngineOffKeyboardBlock()
} catch as err {
    StopProfileLoading(err.Message)
}
if activeProfileName = "SimRig" {
    for result in dynamicHotkeyRegistrationResults {
        if result.status != "registered" {
            continue
        } ; end registration status

        if result.setting = "ToggleTransmissionModeButton"
            || result.setting = "ToggleSequentialShifterInvertButton"
            || result.setting = "ToggleShifterHandbrakeButton"
            || result.setting = "IgnitionButton" {
            profileRigHotkeys[StrLower(result.hotkey)] := result.hotkey
        } ; end rig registration selection
    } ; end result scan

    ignitionRegistered := false
    for result in dynamicHotkeyRegistrationResults {
        if result.setting = "IgnitionButton" && result.status = "registered" {
            ignitionRegistered := true
            break
        }
    }
    if ignitionButton != "" && !ignitionRegistered {
        profileResolutionWarnings.Push("ignition shortcut registration failed; engine simulation disabled")
        resolvedInputBindings[ConfigRuleKey("Profile.SimRig.Hotkeys", "IgnitionButton")] := ""
        ignitionButton := ""
        enableStalling := false
    } ; end ignition registration safety
} ; end active SimRig hotkey ledger
ShowStartupInfo()
SetTimer((*) => RunGameplayTransaction(MonitorNFSProcess), 1000)
UpdateMainLoopSchedule()


; ==========================================================================================================================================================
; SECTION 11: CONFIGURATION READERS AND RULES
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; ConfigRuleKey(section, key)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Builds the canonical Section|Key identifier used by the configuration rules and resolved binding maps.
; ==========================================================================================================================================================
ConfigRuleKey(section, key) {
    return section "|" key
} ; end configrulekey


; ==========================================================================================================================================================
; RegisterProfileConfigRules()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Mirrors shared transmission rules into both profile namespaces and registers controller slots, calibration,
; activation and pedal-specific rules. Called once during startup.
; ==========================================================================================================================================================
RegisterProfileConfigRules() {
    global numericConfigRules, booleanConfigRules

    numericBase := numericConfigRules.Clone()
    booleanBase := booleanConfigRules.Clone()
    categories := "|Transmission|Clutch|Pedals|Sequential|Handbrake|Stalling|ReverseAssist|"

    for ruleKey, limits in numericBase {
        parts := StrSplit(ruleKey, "|")
        if !InStr(categories, "|" parts[1] "|") {
            continue
        } ; end global section guard
        for profileName in ["SimRig", "Gamepad"] {
            numericConfigRules[ConfigRuleKey("Profile." profileName "." parts[1], parts[2])] := limits.Clone()
        } ; end profile iteration
    } ; end numeric iteration

    for ruleKey, marker in booleanBase {
        parts := StrSplit(ruleKey, "|")
        if !InStr(categories, "|" parts[1] "|") {
            continue
        } ; end global guard
        for profileName in ["SimRig", "Gamepad"] {
            booleanConfigRules[ConfigRuleKey("Profile." profileName "." parts[1], parts[2])] := marker
        } ; end profile loop
    } ; end boolean iteration

    for role in ["Gamepad", "Wheel", "Handbrake"] {
        numericConfigRules[ConfigRuleKey("JoystickDevices", role "Slot")] := [1, 16]
    } ; end slot registration

    for action in ["Clutch", "Throttle", "Brake", "Handbrake", "Upshift", "Downshift", "Ignition"] {
        numericConfigRules[ConfigRuleKey("Profile.Gamepad.AxisCalibration", action "Released")] := [0, 100]
        numericConfigRules[ConfigRuleKey("Profile.Gamepad.AxisCalibration", action "Pressed")] := [0, 100]
    } ; end action loop

    for field in ["AnalogActivationPercent", "AnalogReleasePercent", "AnalogHandbrakeActivationPercent", "AnalogHandbrakeReleasePercent"] {
        numericConfigRules[ConfigRuleKey("Profile.Gamepad.Activation", field)] := [0, 100]
    } ; end shared activation rules

    for sectionAndKey in [["Pedals", "BrakeActivePercent"], ["Sequential", "BrakeResetPercent"], ["ReverseAssist", "EngageBrakePercent"]] {
        numericConfigRules[ConfigRuleKey("Profile.SimRig." sectionAndKey[1], sectionAndKey[2])] := [0, 100]
    } ; end SimRig normalized thresholds

    numericConfigRules[ConfigRuleKey("Profile.Gamepad.Sequential", "BrakeResetPercent")] := [0, 100]
    numericConfigRules[ConfigRuleKey("Profile.Gamepad.Stalling", "BrakeActivePercent")] := [0, 100]
    booleanConfigRules[ConfigRuleKey("JoystickDevices", "AutoEnumerateDevices")] := true
    booleanConfigRules[ConfigRuleKey("Profile.SimRig.Pedals", "UseCombinedPedals")] := true
    booleanConfigRules[ConfigRuleKey("Profile.SimRig.Pedals", "ReversePedalMode")] := true
    booleanConfigRules[ConfigRuleKey("Profile.Gamepad.Pedals", "ReversePedalMode")] := true
    booleanConfigRules[ConfigRuleKey("Profile.SimRig.Pedals", "ThrottleAxisIncreasesWhenPressed")] := true
} ; end registerprofileconfigrules


; ==========================================================================================================================================================
; StripConfigComment(value)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Removes whitespace-prefixed // or ; comments, including comment-only empty values. A literal semicolon or slash
; binding remains valid, and delimiters within unspaced values are not interpreted as comments.
; Examples: "F1 // help" -> "F1"; "// disabled" -> ""; ";" -> ";".
; ==========================================================================================================================================================
StripConfigComment(value) {
    value := Trim(RegExReplace(Trim(value, " `t`r`n"), "[ \t]+(?://|;).*$"))
    return RegExMatch(value, "^(?://|;[ \t]+)") ? "" : value
} ; end stripconfigcomment


; ==========================================================================================================================================================
; ReadConfigValue(section, key, fallback := "")
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads an INI value and removes optional inline comments using StripConfigComment().
; Missing settings use the supplied fallback.
; ==========================================================================================================================================================
ReadConfigValue(section, key, fallback := "") {
    global configFile

    rawValue := IniRead(configFile, section, key, fallback)

    return StripConfigComment(rawValue)
} ; end readconfigvalue


; ==========================================================================================================================================================
; ReadText(section, key, fallback := "")
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads a trimmed INI string with optional inline comments removed. A missing setting uses the supplied fallback.
; ==========================================================================================================================================================
ReadText(section, key, fallback := "") {
    return ReadConfigValue(section, key, fallback)
} ; end readtext


; ==========================================================================================================================================================
; TryParseConfigBool(rawValue, &parsedValue)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Accepts only 0 or 1 after trimming whitespace. Writes the Boolean result by reference and reports whether parsing
; succeeded.
; ==========================================================================================================================================================
TryParseConfigBool(rawValue, &parsedValue) {
    rawValue := Trim(rawValue)
    parsedValue := false

    if rawValue = "1" {
        parsedValue := true
        return true
    }

    if rawValue = "0" {
        parsedValue := false
        return true
    }

    return false
} ; end tryparseconfigbool


; ==========================================================================================================================================================
; TryParseConfigInt(rawValue, &parsedValue)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Parses an unsigned decimal integer after trimming whitespace. Returns false on invalid syntax or conversion failure;
; writes the result by reference.
; ==========================================================================================================================================================
TryParseConfigInt(rawValue, &parsedValue) {
    parsedValue := 0
    rawValue := Trim(rawValue)

    if !RegExMatch(rawValue, "^[0-9]+$") {
        return false
    } ; end syntax guard

    try {
        parsedValue := Integer(rawValue)
        return true
    } catch {
        return false
    } ; end conversion guard
} ; end tryparseconfigint


; ==========================================================================================================================================================
; ReadBool(section, key, fallback)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads a shared Boolean option. Missing, blank or malformed values use the supplied fallback.
; ==========================================================================================================================================================
ReadBool(section, key, fallback) {
    rawValue := ReadConfigValue(section, key)

    if TryParseConfigBool(rawValue, &parsedValue) {
        return parsedValue
    }

    return fallback
} ; end readbool


; ==========================================================================================================================================================
; ReadInt(section, key, fallback)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads a shared integer option, applying its registered numeric range. Missing rules, invalid values and out-of-range
; values use the supplied fallback.
; ==========================================================================================================================================================
ReadInt(section, key, fallback) {
    global numericConfigRules

    ruleKey := ConfigRuleKey(section, key)

    ; explicit sanity rule
    if !numericConfigRules.Has(ruleKey) {
        return fallback
    } ; end missing numeric rule guard

    rawValue := ReadConfigValue(section, key)

    if !TryParseConfigInt(rawValue, &parsedValue) {
        return fallback
    } ; end integer syntax guard

    range := numericConfigRules[ruleKey]
    minimum := range[1]
    maximum := range[2]

    if parsedValue < minimum || parsedValue > maximum {
        return fallback
    } ; end numeric range guard

    return parsedValue
} ; end readint


; ==========================================================================================================================================================
; ReadProfileBoolean(section, key, fallback)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Strict profile Boolean reader: missing values use the supplied default; malformed values throw a configuration
; error.
; ==========================================================================================================================================================
ReadProfileBoolean(section, key, fallback) {
    raw := ReadConfigValue(section, key, fallback ? "1" : "0")

    if !TryParseConfigBool(raw, &value) {
        throw Error("[" section "] " key " must be 0 or 1")
    } ; end boolean check

    return value
} ; end readprofileboolean


; ==========================================================================================================================================================
; ReadProfileInteger(section, key, fallback)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Strict profile integer reader: applies the registered numeric rule, uses the supplied default for missing values and
; throws for invalid syntax/range.
; ==========================================================================================================================================================
ReadProfileInteger(section, key, fallback) {
    global numericConfigRules

    ruleKey := ConfigRuleKey(section, key)

    if !numericConfigRules.Has(ruleKey) {
        throw Error("missing numeric validation rule: [" section "] " key)
    } ; end registered bounds guard

    raw := ReadConfigValue(section, key, fallback "")

    if !TryParseConfigInt(raw, &value) {
        throw Error("[" section "] " key " must be an integer")
    } ; end syntax check

    bounds := numericConfigRules[ruleKey]

    if value < bounds[1] || value > bounds[2] {
        throw Error("[" section "] " key " must be " bounds[1] ".." bounds[2])
    } ; end range check

    return value
} ; end readprofileinteger


; ==========================================================================================================================================================
; StopProfileLoading(reason)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Displays a fatal configuration error and exits RealManual during startup.
; ==========================================================================================================================================================
StopProfileLoading(reason) {
    MsgBox("RealManual profile configuration error:`n`n" reason)
    ExitApp()
} ; end stopprofileloading


; ==========================================================================================================================================================
; ReadPreferredStartupProfile()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads the configured preference: 0 or Gamepad selects Gamepad; 1 or SimRig selects SimRig. Rejects other values.
; ==========================================================================================================================================================
ReadPreferredStartupProfile() {
    configuredValue := Trim(ReadText("Profiles", "ActiveProfile", ""))

    if configuredValue = "0" || configuredValue = "Gamepad" {
        return "Gamepad"
    } ; end gamepad preference

    if configuredValue = "1" || configuredValue = "SimRig" {
        return "SimRig"
    } ; end simrig preference

    StopProfileLoading("[Profiles] ActiveProfile must be 0 (Gamepad) or 1 (SimRig)")
} ; end readpreferredstartupprofile


; ==========================================================================================================================================================
; SECTION 12: CONTROLLER DISCOVERY AND INPUT BINDING RESOLUTION
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; EnumerateJoystickDevices()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Enumerates responding legacy joystick slots and their WinMM vendor/product IDs. Returns an array of live device
; identities.
; ==========================================================================================================================================================
EnumerateJoystickDevices() {
    devices := []

    Loop 16 {
        slot := A_Index
        joyId := slot - 1
        name := ""

        try {
            name := Trim(GetKeyState(slot "JoyName"))
        } catch {
            name := ""
        } ; end legacy-name read

        caps := Buffer(728, 0)

        try {
            status := DllCall("winmm\joyGetDevCapsW", "UPtr", joyId, "Ptr", caps.Ptr, "UInt", caps.Size, "UInt")
        } catch {
            status := -1
        } ; end capability read

        if status != 0 {
            if name != "" {
                devices.Push({slot: slot, name: name, hardwareId: ""})
            } ; end readable manual slot
            continue
        } ; end missing capabilities

        state := Buffer(52, 0)
        NumPut("UInt", 52, state, 0)
        NumPut("UInt", 0xFF, state, 4)

        try {
            stateStatus := DllCall("winmm\joyGetPosEx", "UInt", joyId, "Ptr", state.Ptr, "UInt")
        } catch {
            stateStatus := -1
        } ; end presence check

        if stateStatus != 0 {
            continue
        } ; end disconnected slot

        maker := NumGet(caps, 0, "UShort")
        product := NumGet(caps, 2, "UShort")
        hardwareId := (maker != 0 && product != 0) ? Format("VID_{:04X}&PID_{:04X}", maker, product) : ""
        devices.Push({slot: slot, name: name, hardwareId: hardwareId})
    } ; end legacy enumeration

    return devices
} ; end enumeratejoystickdevices


; ==========================================================================================================================================================
; ResolveConfiguredJoystickRoles(&warnings)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Builds a fresh role-to-slot map using automatic VID/PID matching or configured manual slots. Excludes unavailable,
; ambiguous and colliding roles; collects diagnostics by reference.
; ==========================================================================================================================================================
ResolveConfiguredJoystickRoles(&warnings) {
    global autoEnumerateDevices

    warnings := []
    candidates := Map()
    devices := EnumerateJoystickDevices()

    for role in ["Gamepad", "Wheel", "Handbrake"] {
        roleKey := StrLower(role)

        if autoEnumerateDevices {
            expectedId := StrUpper(Trim(ReadText("JoystickDevices", role "HardwareId")))

            if expectedId = "" {
                continue
            } ; end blank hardware identity

            if !RegExMatch(expectedId, "^VID_[0-9A-F]{4}&PID_[0-9A-F]{4}$") {
                warnings.Push(role "HardwareId '" expectedId "' is invalid; expected VID_XXXX&PID_XXXX")
                continue
            } ; end hardware-id syntax validation

            matches := []

            for device in devices {
                if device.hardwareId = expectedId {
                    matches.Push(device.slot)
                } ; end hardware-id equality
            } ; end identity scan

            if matches.Length != 1 {
                warnings.Push(role "HardwareId '" expectedId "' matched " matches.Length " connected devices (exactly one required)")
                continue
            } ; end exact-unique match check

            candidates[roleKey] := matches[1]
        } else {
            rawSlot := ReadText("JoystickDevices", role "Slot")

            if rawSlot = "" {
                continue
            } ; end blank-slot guard

            if !TryParseConfigInt(rawSlot, &slot) || slot < 1 || slot > 16 {
                warnings.Push("[JoystickDevices] " role "Slot must be 1..16 or blank")
                continue
            } ; end manual-range check

            present := false

            for device in devices {
                if device.slot = slot {
                    present := true
                    break
                } ; end presence check
            } ; end slot presence scan

            if !present {
                warnings.Push(role "Slot " slot " is not currently readable")
                continue
            } ; end missing manual slot

            candidates[roleKey] := slot
        } ; end backend selection
    } ; end configured roles

    ; a conflicting optional handbrake must not invalidate a primary controller
    if candidates.Has("handbrake") {
        for primary in ["wheel", "gamepad"] {
            if candidates.Has(primary) && candidates[primary] = candidates["handbrake"] {
                warnings.Push("optional handbrake shares joystick " candidates[primary] " with " primary "; handbrake disabled")
                candidates.Delete("handbrake")
                break
            }
        }
    }

    roles := Map()

    for role, slot in candidates {
        collision := ""
        for otherRole, otherSlot in candidates {
            if otherRole != role && otherSlot = slot {
                collision := otherRole
                break
            } ; end duplicate slot test
        } ; end claim arbitration

        if collision != "" {
            warnings.Push(role " and " collision " both claim joystick " slot)
            continue
        } ; end collision guard

        roles[role] := slot
    } ; end arbitration loop

    return roles
} ; end resolveconfiguredjoystickroles


; ==========================================================================================================================================================
; SelectStartupProfile(preferredProfile, roles, warnings, &selectionReason)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Chooses the effective startup profile from the resolved primary controllers. Manual mode follows the preference;
; auto mode selects the sole primary controller or uses the preference when both are present. Rejects invalid or
; ambiguous primary identities.
; ==========================================================================================================================================================
SelectStartupProfile(preferredProfile, roles, warnings, &selectionReason) {
    global autoEnumerateDevices

    selectionReason := "configured preference"

    if !autoEnumerateDevices {
        return preferredProfile
    } ; end manual mode

    for _, warning in warnings {
        if RegExMatch(warning, "i)^(?:Gamepad|Wheel)HardwareId .* is invalid") {
            StopProfileLoading("Automatic startup has an invalid primary hardware identity:`n- " warning)
        } ; end invalid identifier guard

        if RegExMatch(warning, "i)^(?:Gamepad|Wheel)HardwareId .* matched ([0-9]+) connected devices", &ambiguous) {
            if ambiguous[1] > 1 {
                StopProfileLoading("Automatic startup found an ambiguous primary controller:`n- " warning)
            } ; end duplicate controller guard
        } ; end ambiguous identity check
    } ; end identity warning check

    hasGamepad := roles.Has("gamepad")
    hasWheel := roles.Has("wheel")

    if hasGamepad && hasWheel {
        selectionReason := "both primary controllers connected; using configured preference"
        return preferredProfile
    } ; end both connected

    if hasGamepad {
        selectionReason := "only Gamepad detected; selected automatically"
        return "Gamepad"
    } ; end gamepad-only selection

    if hasWheel {
        selectionReason := "only SimRig detected; selected automatically"
        return "SimRig"
    } ; end wheel-only selection

    detail := ""
    for _, warning in warnings {
        detail .= "`n- " warning
    } ; end warning collection

    StopProfileLoading("Automatic profile selection requires a uniquely identified Gamepad or Wheel; neither was resolved." detail)
} ; end selectstartupprofile


; ==========================================================================================================================================================
; ParseInputBinding(rawBinding, roles := 0)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Pure binding parser: takes a comment-stripped INI value or resolved input and classifies joystick bindings.
; Resolves role aliases only against the supplied role map.
; Returns status, binding, reason, role metadata, input kind, slot and control without reading hardware or globals.
; Keyboard syntax, optional/required policy, protocol conflicts and diagnostics remain the caller's responsibility.
; ==========================================================================================================================================================
ParseInputBinding(rawBinding, roles := 0) {
    binding := rawBinding
    result := {status: "ok", binding: binding, reason: "", role: "", roleName: "", alias: false,
        kind: "Key", slot: 0, control: "", explicitSlot: false}

    if binding = "" {
        result.status := "blank"
        result.kind := ""
        return result
    } ; end blank guard

    controlPattern := "[1-9]|[12][0-9]|3[0-2]|X|Y|Z|R|U|V|POV"
    if RegExMatch(binding, "i)^(Gamepad|Wheel|Handbrake):Joy(" controlPattern ")$", &matched) {
        result.alias := true
        result.roleName := matched[1]
        result.role := StrLower(matched[1])
        if !IsObject(roles) || !roles.Has(result.role) {
            result.status := "error"
            result.reason := "missing-role"
            result.kind := ""
            return result
        } ; end unresolved role guard
        binding := roles[result.role] "Joy" matched[2]
        result.binding := binding
    } else if InStr(binding, ":") {
        result.status := "error"
        result.reason := InStr(binding, ":Joy") ? "malformed-alias" : "unsupported-colon"
        result.kind := ""
        return result
    } ; end alias resolution

    if RegExMatch(binding, "i)^([1-9]|1[0-6])?Joy(" controlPattern ")$", &matched) {
        result.explicitSlot := matched[1] != ""
        result.slot := result.explicitSlot ? Integer(matched[1]) : 1
        result.control := StrUpper(matched[2])
        result.kind := IsNumber(result.control) ? "Button" : (result.control = "POV" ? "POV" : "Axis")
    } else if RegExMatch(binding, "i)^\d+Joy") {
        result.status := "error"
        result.reason := "invalid-numbered"
        result.kind := ""
    } ; end direct joystick classification

    return result
} ; end parseinputbinding


; ==========================================================================================================================================================
; ReadInputBinding(section, key, fallback := "")
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads and resolves a shared application binding and records its resolved value in the diagnostic map.
; ==========================================================================================================================================================
ReadInputBinding(section, key, fallback := "") {
    global joystickRoleSlots, profileResolutionWarnings, resolvedInputBindings

    rawBinding := Trim(ReadText(section, key, fallback))
    parsed := ParseInputBinding(rawBinding, joystickRoleSlots)
    effectiveBinding := parsed.binding
    label := "[" section "] " key

    ; shared shortcuts retain their existing permissive direct-binding registration policy
    if parsed.status = "error" && parsed.reason != "invalid-numbered" {
        switch parsed.reason {
            case "missing-role":
                profileResolutionWarnings.Push(label " requires missing role '" parsed.role "'")
            case "malformed-alias":
                profileResolutionWarnings.Push(label " has invalid joystick alias '" rawBinding "'")
            default:
                profileResolutionWarnings.Push(label " has unsupported binding '" rawBinding "'")
        } ; end shared diagnostic policy
        effectiveBinding := ""
    } ; end failed alias guard

    resolvedInputBindings[ConfigRuleKey(section, key)] := effectiveBinding
    return effectiveBinding
} ; end readinputbinding


; ==========================================================================================================================================================
; SECTION 13: PHYSICAL INPUT SAMPLING AND NORMALIZATION
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; TryGetInputState(inputName, &value)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads a configured keyboard or joystick input into a by-reference value. Returns false for blank, empty-result or
; failed reads.
; ==========================================================================================================================================================
TryGetInputState(inputName, &value) {
    value := ""

    if inputName = "" {
        return false
    } ; end blank input guard

    try {
        readValue := GetKeyState(inputName)

        if readValue = "" {
            return false
        } ; end empty result guard

        value := readValue
        return true
    } catch {
        return false
    } ; end protected read
} ; end trygetinputstate


; ==========================================================================================================================================================
; TryGetPhysicalKeyState(keyName, &pressed)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Queries keyboard state in physical mode to avoid treating RealManual's synthetic output as driver input. Returns
; success and writes the pressed state by reference.
; ==========================================================================================================================================================
TryGetPhysicalKeyState(keyName, &pressed) {
    pressed := false

    if keyName = "" {
        return false
    } ; end blank key guard

    try {
        pressed := GetKeyState(
            keyName,
            "P"
        )

        return true
    } catch {
        return false
    } ; end protected physical read
} ; end trygetphysicalkeystate


; ==========================================================================================================================================================
; InvalidateInputSnapshots()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Advances the sampling generation when lifecycle, bindings or digital input state changes. Existing scan-local
; cache objects become unusable; this does not cancel gear transactions or synthetic key holds.
; ==========================================================================================================================================================
InvalidateInputSnapshots() {
    global inputSnapshotGeneration

    inputSnapshotGeneration++
} ; end invalidateinputsnapshots


; ==========================================================================================================================================================
; NewInputSnapshot(focusedWindow)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Creates a lazy sampling epoch owned by one MainLoop invocation. focusedWindow is the observed NFSMW HWND.
; One map holds raw validity/value pairs and evaluated digital actions in separate key namespaces. No physical
; reads occur until a consumer requests them; no snapshot survives in global state.
; ==========================================================================================================================================================
NewInputSnapshot(focusedWindow) {
    global inputSnapshotGeneration

    return {generation: inputSnapshotGeneration, window: focusedWindow, valid: true, samples: Map()}
} ; end newinputsnapshot


; ==========================================================================================================================================================
; IsInputSnapshotCurrent(snapshot, checkFocus := false)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Tests snapshot ownership against the current sampling generation. On reuse, optionally checks the live focused
; window; a lost/replaced focus permanently invalidates this snapshot. Invalid snapshots fall back to uncached
; reads, preserving direct-reader contracts. This is not a general interrupted-transaction guard.
; ==========================================================================================================================================================
IsInputSnapshotCurrent(snapshot, checkFocus := false) {
    global scriptPaused
    global profileSwitchInProgress
    global inputSnapshotGeneration

    if !IsObject(snapshot) || !snapshot.valid {
        return false
    } ; end absent snapshot guard

    if snapshot.generation != inputSnapshotGeneration || scriptPaused || profileSwitchInProgress
        || (checkFocus && WinActive("ahk_exe speed.exe") != snapshot.window) {
        snapshot.valid := false
        return false
    } ; end sampling invalidation

    return true
} ; end isinputsnapshotcurrent


; ==========================================================================================================================================================
; ReadSnapshotInput(inputName, &value, snapshot := 0, physical := false)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads a resolved source lazily, preserving the original raw-reader return/by-reference contracts. Cache keys
; separate logical/joystick reads from physical keyboard reads, ignore binding case and normalize implicit Joy
; slot 1. A cached failure is distinct from zero, false or POV neutral (-1). Direct callers and invalidated
; snapshots read fresh. Keyboard aliases with different spellings are not merged speculatively.
; ==========================================================================================================================================================
ReadSnapshotInput(inputName, &value, snapshot := 0, physical := false) {
    if inputName = "" || !IsInputSnapshotCurrent(snapshot) {
        return physical ? TryGetPhysicalKeyState(inputName, &value) : TryGetInputState(inputName, &value)
    } ; end uncached read guard

    normalizedBinding := StrLower(inputName)
    if SubStr(normalizedBinding, 1, 3) = "joy" {
        normalizedBinding := "1" normalizedBinding
    } ; end implicit joystick slot normalization

    cacheKey := (physical ? "physical:" : "raw:") normalizedBinding

    if snapshot.samples.Has(cacheKey) && IsInputSnapshotCurrent(snapshot, true) {
        sample := snapshot.samples[cacheKey]
        value := sample.value
        return sample.valid
    } ; end memoized raw sample

    readable := physical ? TryGetPhysicalKeyState(inputName, &value) : TryGetInputState(inputName, &value)

    if IsInputSnapshotCurrent(snapshot) {
        snapshot.samples[cacheKey] := {valid: readable, value: value}
    } ; end raw sample capture

    return readable
} ; end readsnapshotinput


; ==========================================================================================================================================================
; NormalizeAxisActuation(rawValue, releasedValue, pressedValue)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Converts raw axis position between distinct released/pressed endpoints into 0-100% actuation, clamping outside the
; calibrated range. Supports either polarity.
; ==========================================================================================================================================================
NormalizeAxisActuation(rawValue, releasedValue, pressedValue) {
    span := pressedValue - releasedValue

    if span = 0 {
        return 0
    } ; end calibration guard

    ; signed calibration span handles both increasing and decreasing axes
    actuation := (rawValue - releasedValue) / span * 100
    return Max(0, Min(100, actuation))
} ; end normalizeaxisactuation


; ==========================================================================================================================================================
; ReadGamepadActionPercent(action, &actuationPercent, snapshot := 0)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads a Gamepad action as 0-100% actuation: calibrated axis, binary button/key or exact POV direction. Keyboard
; inputs use physical state; disabled/unreadable actions return false.
; Optional snapshot is owned by the current scan; omitting it preserves fresh reads for direct callers.
; ==========================================================================================================================================================
ReadGamepadActionPercent(action, &actuationPercent, snapshot := 0) {
    global gamepadInputDefinitions

    actuationPercent := 0
    if !gamepadInputDefinitions.Has(action) {
        return false
    } ; end missing-action guard

    definition := gamepadInputDefinitions[action]
    if definition.source = "" {
        return false
    } ; end missing-source guard

    if definition.kind = "Key" {
        if !ReadSnapshotInput(definition.source, &keyDown, snapshot, true) {
            return false
        } ; end physical-key read guard

        actuationPercent := keyDown ? 100 : 0
        return true
    } ; end physical-key branch

    if !ReadSnapshotInput(definition.source, &rawValue, snapshot) {
        return false
    } ; end controller-read guard

    if definition.kind = "Axis" {
        if Type(rawValue) != "Float" && Type(rawValue) != "Integer" {
            return false
        } ; end numeric-type guard

        actuationPercent := NormalizeAxisActuation(rawValue, definition.released, definition.pressed)
        return true
    } ; end analog branch

    if definition.kind = "Button" {
        actuationPercent := rawValue ? 100 : 0
        return true
    } ; end button branch

    if definition.kind = "POV" {
        actuationPercent := rawValue = definition.povDirection ? 100 : 0
        return true
    } ; end POV branch

    return false
} ; end readgamepadactionpercent


; ==========================================================================================================================================================
; TryReadProfileClutch(&clutchReleasePercent, snapshot := 0)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads normalized clutch release percentage for either profile: 0 = fully depressed, 100 = released. Rejects
; unavailable or invalid readings and returns success separately from the percentage.
; ==========================================================================================================================================================
TryReadProfileClutch(&clutchReleasePercent, snapshot := 0) {
    global activeProfileName
    global clutchAxis, clutchAxisIncreasesWhenPressed

    clutchReleasePercent := 100

    if activeProfileName = "Gamepad" {
        if !ReadGamepadActionPercent("Clutch", &actuation, snapshot) {
            return false
        } ; end input failure guard

        clutchReleasePercent := 100 - actuation
        return true
    } ; end gamepad branch

    if !ReadSnapshotInput(clutchAxis, &rawClutch, snapshot) {
        return false
    } ; end simrig clutch read

    if !IsNumber(rawClutch) || rawClutch < 0 || rawClutch > 100 {
        return false
    } ; end numeric range validation

    clutchReleasePercent := clutchAxisIncreasesWhenPressed ? 100 - rawClutch : rawClutch

    return true
} ; end tryreadprofileclutch


; ==========================================================================================================================================================
; IsClutchPressed(clutchValue)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Compares normalized clutch release against ClutchThreshold; strictly below the threshold counts as pressed.
; ==========================================================================================================================================================
IsClutchPressed(clutchValue) {
    global clutchThreshold

    return clutchValue < clutchThreshold
} ; end isclutchpressed


; ==========================================================================================================================================================
; ReadProfilePedalSnapshot(&brakePercent, &throttlePercent, snapshot := 0)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads normalized brake and throttle actuation together for the active profile. Supports calibrated Gamepad actions,
; combined SimRig pedals, or independent SimRig axes. Returns false when required telemetry is unavailable.
; ==========================================================================================================================================================
ReadProfilePedalSnapshot(&brakePercent, &throttlePercent, snapshot := 0) {
    global activeProfileName
    global useCombinedPedals, combinedPedalAxis, throttleAxis, brakeAxis, throttleAxisIncreasesWhenPressed
    global brakeAxisIncreasesWhenPressed

    brakePercent := 0
    throttlePercent := 0
    if activeProfileName = "Gamepad" {
        if !ReadGamepadActionPercent("Brake", &brakePercent, snapshot) {
            return false
        } ; end brake read

        if !ReadGamepadActionPercent("Throttle", &throttlePercent, snapshot) {
            return false
        } ; end throttle read

        return true
    } ; end gamepad branch

    if useCombinedPedals {
        if !ReadSnapshotInput(combinedPedalAxis, &position, snapshot) {
            return false
        } ; end combined read

        if (Type(position) != "Float" && Type(position) != "Integer") {
            return false
        } ; end numeric guard

        brakeEnd := brakeAxisIncreasesWhenPressed ? 100 : 0
        throttleEnd := brakeAxisIncreasesWhenPressed ? 0 : 100
        brakePercent := NormalizeAxisActuation(position, 50, brakeEnd)
        throttlePercent := NormalizeAxisActuation(position, 50, throttleEnd)

        return true
    } ; end combined mode

    if !ReadSnapshotInput(throttleAxis, &rawThrottle, snapshot) || !ReadSnapshotInput(brakeAxis, &rawBrake, snapshot) {
        return false
    } ; end separate input check

    if (Type(rawThrottle) != "Float" && Type(rawThrottle) != "Integer") || (Type(rawBrake) != "Float" && Type(rawBrake) != "Integer") {
        return false
    } ; end numeric guard

    throttleEnd := throttleAxisIncreasesWhenPressed ? 100 : 0
    brakeEnd := brakeAxisIncreasesWhenPressed ? 100 : 0
    throttlePercent := NormalizeAxisActuation(rawThrottle, 100 - throttleEnd, throttleEnd)
    brakePercent := NormalizeAxisActuation(rawBrake, 100 - brakeEnd, brakeEnd)

    return true
} ; end readprofilepedalsnapshot


; ==========================================================================================================================================================
; EvaluateGamepadDigitalAction(action, &isPressed, snapshot := 0)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Applies analog hysteresis or digital activation to a normalized Gamepad action. Edge-triggered actions must observe
; release before arming; the handbrake is level-triggered. Unreadable input clears action state.
; ==========================================================================================================================================================
EvaluateGamepadDigitalAction(action, &isPressed, snapshot := 0) {
    global gamepadInputDefinitions, gamepadActivationSettings, gamepadDigitalInputState, gamepadDigitalInputArmed

    isPressed := false

    if !gamepadActivationSettings.Has(action) {
        return false
    } ; end missing-threshold guard

    if !ReadGamepadActionPercent(action, &percent, snapshot) {
        gamepadDigitalInputState[action] := false
        gamepadDigitalInputArmed[action] := false
        return false
    } ; end unavailable-input guard

    thresholds := gamepadActivationSettings[action]
    definition := gamepadInputDefinitions[action]

    onLevel := definition.kind = "Axis" ? thresholds.on : 100 ; analog inputs activate at their threshold; digital inputs activate immediately
    offLevel := definition.kind = "Axis" ? thresholds.off : 0

    ; only edge-triggered actions require release before arming
    ; the handbrake is a continuous held input
    if action != "Handbrake" && !gamepadDigitalInputArmed.Get(action, false) {
        if percent <= offLevel {
            gamepadDigitalInputArmed[action] := true
        } ; end release detection

        gamepadDigitalInputState[action] := false
        return true
    } ; end rearm guard

    wasPressed := gamepadDigitalInputState.Get(action, false)
    isPressed := wasPressed ? percent > offLevel : percent >= onLevel ; applies hysteresis without requiring handbrake rearming

    gamepadDigitalInputState[action] := isPressed

    return true
} ; end evaluategamepaddigitalaction


; ==========================================================================================================================================================
; ReadGamepadDigitalAction(action, &isPressed, snapshot := 0)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Evaluates each logical digital action at most once per valid epoch, independently of shared raw sources.
; Caches both success and failure after the original hysteresis/rearm logic; never shares state between actions.
; State resets invalidate the epoch. Direct calls retain the original fresh evaluation behavior.
; ==========================================================================================================================================================
ReadGamepadDigitalAction(action, &isPressed, snapshot := 0) {
    if !IsInputSnapshotCurrent(snapshot) {
        return EvaluateGamepadDigitalAction(action, &isPressed)
    } ; end uncached action guard

    cacheKey := "action:" action
    if snapshot.samples.Has(cacheKey) && IsInputSnapshotCurrent(snapshot, true) {
        sample := snapshot.samples[cacheKey]
        isPressed := sample.value
        return sample.valid
    } ; end evaluated action reuse

    readable := EvaluateGamepadDigitalAction(action, &isPressed, snapshot)

    if IsInputSnapshotCurrent(snapshot) {
        snapshot.samples[cacheKey] := {valid: readable, value: isPressed}
    } ; end action result capture

    return readable
} ; end readgamepaddigitalaction


; ==========================================================================================================================================================
; IsBrakePercentAboveThreshold(brakePercent, thresholdPercent)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Uses a strict greater-than comparison for normalized brake threshold checks.
; ==========================================================================================================================================================
IsBrakePercentAboveThreshold(brakePercent, thresholdPercent) {
    return brakePercent > thresholdPercent
} ; end isbrakepercentabovethreshold


; ==========================================================================================================================================================
; IsBrakePedalActive(brakePercent)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Tests brake actuation against the active profile's BrakeActivePercent.
; ==========================================================================================================================================================
IsBrakePedalActive(brakePercent) {
    global brakeActivePercent

    return IsBrakePercentAboveThreshold(brakePercent, brakeActivePercent)
} ; end isbrakepedalactive


; ==========================================================================================================================================================
; SECTION 14: PROFILE CONFIGURATION AND CAPABILITY VALIDATION
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; GetReservedProtocolConflict(binding)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Checks each component of a binding against the fixed H-shifter protocol by normalized key name and virtual-key code.
; Strips modifier and hook prefixes and the up suffix. Returns the conflicting purpose or an empty string.
; ==========================================================================================================================================================
GetReservedProtocolConflict(binding) {
    global reservedProtocolKeys, reservedProtocolVks

    binding := Trim(binding)

    if binding = "" {
        return ""
    } ; end blank-binding guard

    bindingParts := StrSplit(binding, "&")

    for bindingPart in bindingParts {
        normalizedKey := Trim(bindingPart)
        normalizedKey := RegExReplace(normalizedKey, "i)\s+up$")
        normalizedKey := RegExReplace(normalizedKey, "^[~*$<>!^+#]+")
        normalizedKey := Trim(normalizedKey)
        normalizedLower := StrLower(normalizedKey)

        ; direct name match
        if reservedProtocolKeys.Has(normalizedLower) {
            return reservedProtocolKeys[normalizedLower]
        } ; end direct protocol-name match

        try {
            bindingVk := GetKeyVK(normalizedKey)

            if bindingVk && reservedProtocolVks.Has(bindingVk) {
                return reservedProtocolVks[bindingVk]
            }
        }
    } ; end binding-component loop

    return ""
} ; end getreservedprotocolconflict


; ==========================================================================================================================================================
; SanitizeUserConfiguredKey(binding)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Returns the original binding unless it conflicts with the fixed H-shifter protocol, in which case it returns an
; empty string.
; ==========================================================================================================================================================
SanitizeUserConfiguredKey(binding) {
    if GetReservedProtocolConflict(binding) != "" {
        return ""
    } ; end reserved binding

    return Trim(binding)
} ; end sanitizeuserconfiguredkey


; ==========================================================================================================================================================
; SanitizeGameOutputBindings()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Sanitizes the three shared NFSMW game keys. Profile inputs are validated separately by ReadProfileBinding(); dynamic
; shortcuts are checked at registration.
; ==========================================================================================================================================================
SanitizeGameOutputBindings() {
    global forwardKey, reverseKey, handbrakeKey

    forwardKey := SanitizeUserConfiguredKey(forwardKey)
    reverseKey := SanitizeUserConfiguredKey(reverseKey)
    handbrakeKey := SanitizeUserConfiguredKey(handbrakeKey)
} ; end sanitizegameoutputbindings


; ==========================================================================================================================================================
; ReadProfileBinding(section, key, roles, bindings, optional := false, checkProtocol := true)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Resolves a candidate input using the supplied role map and records the result in the candidate diagnostic map.
; Rejects malformed logical aliases, unsupported numbered bindings and reserved protocol conflicts.
; optional permits a blank binding; checkProtocol=false defers reserved-key checks to hotkey registration.
; ==========================================================================================================================================================
ReadProfileBinding(section, key, roles, bindings, optional := false, checkProtocol := true) {
    binding := ReadText(section, key)
    ruleKey := ConfigRuleKey(section, key)
    parsed := ParseInputBinding(binding, roles)

    if parsed.status = "blank" {
        if optional {
            bindings[ruleKey] := ""
            return ""
        } ; end optional input guard

        throw Error("[" section "] " key " is missing")
    } ; end absent binding guard

    if parsed.status = "error" {
        if parsed.reason = "missing-role" {
            throw Error("[" section "] " key " requires a connected " parsed.roleName)
        } ; end missing role guard
        throw Error("[" section "] " key " has unsupported binding: " binding)
    } ; end malformed binding guard

    binding := parsed.binding
    if !parsed.alias && checkProtocol {
        reservedPurpose := GetReservedProtocolConflict(binding)
        if reservedPurpose != "" {
            throw Error("[" section "] " key " conflicts with " reservedPurpose)
        } ; end reserved protocol guard
    } ; end protocol validation

    bindings[ruleKey] := binding
    return binding
} ; end readprofilebinding


; ==========================================================================================================================================================
; IsJoystickAxisBinding(binding)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Recognizes supported AutoHotkey joystick-axis names with an optional slot prefix (1-16).
; ==========================================================================================================================================================
IsJoystickAxisBinding(binding) {
    parsed := ParseInputBinding(binding)
    return parsed.status = "ok" && parsed.kind = "Axis"
} ; end isjoystickaxisbinding


; ==========================================================================================================================================================
; ValidateReversePedalSignalKeys()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Requires three distinct F1-F24 signals and checks their virtual-key codes against configured controls in both profiles
; and the shared INI sections. Throws on conflict.
; ==========================================================================================================================================================
ValidateReversePedalSignalKeys() {
    global configFile
    global reverseSignalKey, reverseClutchSignalKey
    global engineOffSignalKey

    signals := [reverseSignalKey, reverseClutchSignalKey, engineOffSignalKey]

    for signal in signals {
        if !RegExMatch(signal, "i)^F(?:[1-9]|1[0-9]|2[0-4])$") {
            throw Error("Gremlin signal keys must be F1 through F24: " signal)
        } ; end function-key syntax validation
    } ; end signal validation

    if reverseSignalKey = reverseClutchSignalKey {
        throw Error("ReverseSignalKey and ReverseClutchSignalKey must be different")
    } ; end duplicate signal guard

    if engineOffSignalKey = reverseSignalKey || engineOffSignalKey = reverseClutchSignalKey {
        throw Error("EngineOffSignalKey must differ from both reverse signals")
    }
    signalVks := Map()
    for signal in signals {
        signalVks[GetKeyVK(signal)] := true
    }

    sections := [
        "Hotkeys",
        "Profiles",
        "GameKeys",
        "Profile.SimRig.Hotkeys",
        "Profile.SimRig.Clutch",
        "Profile.SimRig.Pedals",
        "Profile.SimRig.HPattern",
        "Profile.SimRig.Sequential",
        "Profile.SimRig.Handbrake",
        "Profile.Gamepad.Inputs"
    ] ; end binding-section definitions

    for sectionName in sections {
        try {
            sectionText := IniRead(configFile, sectionName)
        } catch {
            continue
        } ; end protected section read

        for line in StrSplit(sectionText, "`n") {
            separator := InStr(line, "=")

            if !separator {
                continue
            } ; end assignment guard

            settingName := Trim(SubStr(line, 1, separator - 1))
            if sectionName = "GameKeys" && settingName != "ForwardKey" && settingName != "ReverseKey" && settingName != "HandbrakeKey" {
                continue
            } ; end supported output-key gate

            binding := StripConfigComment(SubStr(line, separator + 1))

            for part in StrSplit(binding, "&") {
                keyName := Trim(part)
                keyName := RegExReplace(keyName, "i)\s+up$")
                keyName := RegExReplace(keyName, "^[~*$<>!^+#]+")
                keyName := Trim(keyName)

                if keyName = "" {
                    continue
                } ; end empty key guard

                try {
                    bindingVk := GetKeyVK(keyName)
                } catch {
                    bindingVk := 0
                } ; end protected virtual-key resolution

                if bindingVk && signalVks.Has(bindingVk) {
                    throw Error("Gremlin signal conflicts with [" sectionName "] " settingName ": " binding)
                } ; end signal collision
            } ; end hotkey component scan
        } ; end section-entry scan
    } ; end configuration-section scan
} ; end validatereversepedalsignalkeys


; ==========================================================================================================================================================
; InferGamepadInputKind(source)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Classifies a resolved Gamepad input as Axis, Button, POV or Key; returns an empty string for an unsupported format.
; ==========================================================================================================================================================
InferGamepadInputKind(source) {
    parsed := ParseInputBinding(source)
    if parsed.status != "ok" {
        return ""
    } ; end unsupported input guard

    return parsed.explicitSlot ? parsed.kind : "Key"
} ; end infergamepadinputkind


; ==========================================================================================================================================================
; IsProfileInputAvailable(binding, expectedKind := "")
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Tests a resolved input at configuration time or before a live feature change. Controller metadata rejects
; nonexistent axes, buttons and POVs even when a driver reports an apparently released state. Does not prove
; that a physical accessory is connected when the primary controller advertises its inputs regardless.
; expectedKind: Axis, Digital (button/key), Hotkey (button or keyboard shortcut), or blank (any supported input).
; ==========================================================================================================================================================
IsProfileInputAvailable(binding, expectedKind := "") {
    parsed := ParseInputBinding(binding)
    if parsed.status != "ok" {
        return false
    } ; end invalid input guard

    if parsed.kind != "Key" {
        slot := parsed.slot
        control := parsed.control

        try {
            if GetKeyState(slot "JoyName") = "" {
                return false
            }

            if parsed.kind = "Button" {
                if expectedKind = "Axis" || Integer(control) > GetKeyState(slot "JoyButtons") {
                    return false
                }
            } else {
                if expectedKind = "Digital" || expectedKind = "Hotkey" {
                    return false
                }

                if parsed.kind = "POV" {
                    if expectedKind = "Axis" || !InStr(GetKeyState(slot "JoyInfo"), "P") {
                        return false
                    }
                } else if control = "X" || control = "Y" {
                    if GetKeyState(slot "JoyAxes") < (control = "X" ? 1 : 2) {
                        return false
                    }
                } else if !InStr(GetKeyState(slot "JoyInfo"), control) {
                    return false
                }
            } ; end controller capability validation

            return TryGetInputState(binding, &value)
        } catch {
            return false
        }
    } ; end controller input

    if expectedKind = "Axis" || RegExMatch(binding, "i)^\d*Joy") {
        return false
    }

    ; keyboard shortcut syntax is validated by dynamic hotkey registration
    if expectedKind = "Hotkey" {
        return GetReservedProtocolConflict(binding) = ""
    }

    return TryGetPhysicalKeyState(binding, &pressed)
} ; end isprofileinputavailable


; ==========================================================================================================================================================
; RequireProfileInputAvailable(binding, label)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads a resolved candidate input or throws if it is unavailable. Returns the actual input value, which also supports
; live physical-neutral checks.
; ==========================================================================================================================================================
RequireProfileInputAvailable(binding, label) {
    if !TryGetInputState(binding, &value) {
        throw Error(label " could not be read: " binding)
    } ; end inaccessible input check

    return value
} ; end requireprofileinputavailable


; ==========================================================================================================================================================
; ReadOptionalProfileInput(s, section, key, roles, expectedKind := "")
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Resolves a nonessential input into the candidate diagnostic map. A blank, unavailable or invalid optional
; mapping becomes empty rather than aborting the entire profile. Records the reason for configured failures.
; Required feature groups are checked separately after all runtime overrides have been restored.
; ==========================================================================================================================================================
ReadOptionalProfileInput(s, section, key, roles, expectedKind := "") {
    bindings := s["resolvedInputBindings"]
    try {
        binding := ReadProfileBinding(section, key, roles, bindings, true, expectedKind != "Hotkey")
        if binding != "" && !IsProfileInputAvailable(binding, expectedKind) {
            throw Error("input unavailable or incompatible: " binding)
        }
        return binding
    } catch as err {
        bindings[ConfigRuleKey(section, key)] := ""
        s["profileResolutionWarnings"].Push("[" section "] " key " disabled: " err.Message)
        return ""
    }
} ; end readoptionalprofileinput


; ==========================================================================================================================================================
; HasProfileShiftPair(up, down)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; A shift pair requires two nonblank, distinct bindings. Availability of the individual inputs is checked
; during profile construction and rechecked before activating a previously inactive SimRig mode.
; ==========================================================================================================================================================
HasProfileShiftPair(up, down) {
    return up != "" && down != "" && StrLower(up) != StrLower(down)
} ; end hasprofileshiftpair


; ==========================================================================================================================================================
; BuildProfileCandidate(target, roles, deviceWarnings, restoreLiveOptions := false)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Constructs the complete active-profile configuration without committing it. Used at startup and by the live-switch
; wrapper.
; Resolves physical mappings, validates settings, constructs calibrated Gamepad actions or SimRig gear maps, and
; calculates derived flags. Restores runtime overrides only when requested.
; Applies effective hardware capability constraints after saved options: optional inputs may be disabled,
; and unavailable preferred SimRig modes fall back to a usable mode. Requires at least one shift path.
; Engine simulation requires ignition recovery; live gearbox/neutral guards belong to BuildProfileSwitchCandidate().
; ==========================================================================================================================================================
BuildProfileCandidate(target, roles, deviceWarnings, restoreLiveOptions := false) {
    global autoEnumerateDevices, sharedResolvedInputBindings, profileMutableOverrides

    if target != "SimRig" && target != "Gamepad" {
        throw Error("unsupported profile: " target)
    } ; end profile validation

    s := Map()
    s["activeProfileName"] := target
    s["reversePedalMode"] := false

    bindings := sharedResolvedInputBindings.Clone()
    s["resolvedInputBindings"] := bindings
    s["profileResolutionWarnings"] := deviceWarnings.Clone()

    wanted := target = "Gamepad" ? "gamepad" : "wheel"
    hardwareIdKey := target = "Gamepad" ? "GamepadHardwareId" : "WheelHardwareId"

    if !roles.Has(wanted) {
        if autoEnumerateDevices && ReadText("JoystickDevices", hardwareIdKey) = "" {
            throw Error("[JoystickDevices] " hardwareIdKey " must contain VID_XXXX&PID_XXXX from the identity detector")
        } ; end missing target id

        detail := ""

        for _, warning in deviceWarnings {
            detail .= "`n- " warning
        } ; end warning loop

        throw Error(target " requires " (autoEnumerateDevices ? "one uniquely matching hardware ID" : "a connected " wanted " slot") detail)
    } ; end missing device guard

    if target = "SimRig" && roles.Has("handbrake") && roles["handbrake"] = roles["wheel"] {
        throw Error("WheelSlot and HandbrakeSlot cannot be the same device")
    } ; end role collision

    s["joystickRoleSlots"] := roles

    ; profile configuration section names
    ts := "Profile." target ".Transmission"
    cs := "Profile." target ".Clutch"
    ps := "Profile." target ".Pedals"
    hs := "Profile." target ".Handbrake"
    ss := "Profile." target ".Sequential"
    es := "Profile." target ".Stalling"

    ; shared transmission and clutch configuration
    s["maxForwardGear"] := ReadProfileInteger(ts, "MaxForwardGear", 6)
    s["requireClutch"] := ReadProfileBoolean(cs, "RequireClutch", true)
    s["clutchActsAsNeutral"] := ReadProfileBoolean(cs, "ClutchActsAsNeutral", true)
    s["clutchThreshold"] := ReadProfileInteger(cs, "ClutchThreshold", 40)

    ; initialize profile-independent candidate properties
    s["throttleAxis"] := ""
    s["brakeAxis"] := ""
    s["combinedPedalAxis"] := ""
    s["handbrakeAxis"] := ""

    s["gearButtons"] := Map()
    s["gamepadInputDefinitions"] := Map()
    s["gamepadActivationSettings"] := Map()

    s["ignitionButton"] := ""
    s["paddleSyncConfigured"] := false
    s["shifterHandbrakeConflict"] := false
    s["hPatternMappingValid"] := false

    s["engageBrakePercent"] := 20
    s["handbrakeThreshold"] := 20
    s["handbrakeAxisIncreasesWhenPulled"] := true
    s["throttleAxisIncreasesWhenPressed"] := true
    s["brakeAxisIncreasesWhenPressed"] := true

    s["useCombinedPedals"] := false
    s["invertSequentialShifter"] := false
    s["enableShifterHandbrake"] := false
    s["shifterHandbrakeButton"] := ""
    s["enableReverseAssist"] := false

    s["toggleTransmissionModeButton"] := ""
    s["toggleSequentialShifterInvertButton"] := ""
    s["toggleShifterHandbrakeButton"] := ""

    ; SIMRIG CONFIGURATION

    if target = "SimRig" {
        ; transmission and clutch
        s["transmissionIsSequential"] := ReadProfileBoolean(ts, "StartInSequentialMode", false)
        s["clutchAxisIncreasesWhenPressed"] := ReadProfileBoolean(cs, "ClutchAxisIncreasesWhenPressed", false)

        s["clutchAxis"] := ReadOptionalProfileInput(s, cs, "ClutchAxis", roles, "Axis")

        ; pedal configuration
        s["useCombinedPedals"] := ReadProfileBoolean(ps, "UseCombinedPedals", true)
        s["reversePedalMode"] := ReadProfileBoolean(ps, "ReversePedalMode", false)

        if s["reversePedalMode"] && s["useCombinedPedals"] {
            throw Error("ReversePedalMode requires separate throttle and brake axes")
        } ; end reverse pedal candidate validation

        if s["reversePedalMode"] {
            ValidateReversePedalSignalKeys()
        } ; end candidate signal validation

        s["brakeAxisIncreasesWhenPressed"] := ReadProfileBoolean(ps, "BrakeAxisIncreasesWhenPressed", true)

        if s["useCombinedPedals"] {
            s["combinedPedalAxis"] := ReadProfileBinding(ps, "CombinedPedalAxis", roles, bindings)

            if !IsJoystickAxisBinding(s["combinedPedalAxis"]) {
                throw Error("CombinedPedalAxis must be a joystick axis")
            } ; end combined-axis validation

            RequireProfileInputAvailable(s["combinedPedalAxis"], "Combined pedals")

            s["throttleAxisIncreasesWhenPressed"] := !s["brakeAxisIncreasesWhenPressed"]
        } else {
            s["throttleAxis"] := ReadProfileBinding(ps, "ThrottleAxis", roles, bindings)
            s["brakeAxis"] := ReadProfileBinding(ps, "BrakeAxis", roles, bindings)

            if !IsJoystickAxisBinding(s["throttleAxis"]) {
                throw Error("ThrottleAxis must be a joystick axis")
            } ; end throttle-axis validation

            if !IsJoystickAxisBinding(s["brakeAxis"]) {
                throw Error("BrakeAxis must be a joystick axis")
            } ; end brake-axis validation

            if s["throttleAxis"] = s["brakeAxis"] {
                throw Error("SimRig separate throttle and brake axes must differ")
            } ; end pedal uniqueness

            s["throttleAxisIncreasesWhenPressed"] := ReadProfileBoolean(ps, "ThrottleAxisIncreasesWhenPressed", false)

            RequireProfileInputAvailable(s["throttleAxis"], "Separate throttle")
            RequireProfileInputAvailable(s["brakeAxis"], "Separate brake")
        } ; end pedal selection

        s["brakeActivePercent"] := ReadProfileInteger(ps, "BrakeActivePercent", 10)

        ; optional H-pattern mapping (all positions are needed to distinguish neutral from an unbound gear)
        hPatternSection := "Profile.SimRig.HPattern"
        seen := Map()
        hPatternValid := true

        for index in [1, 2, 3, 4, 5, 6] {
            key := "Gear" index "Button"
            source := ReadOptionalProfileInput(s, hPatternSection, key, roles, "Digital")
            s["gear" index "Button"] := source

            if source = "" || seen.Has(StrLower(source)) {
                hPatternValid := false
            } else {
                seen[StrLower(source)] := true
                s["gearButtons"][source] := index
            }
        } ; end forward gear loop

        s["reverseButton"] := ReadOptionalProfileInput(s, hPatternSection, "ReverseButton", roles, "Digital")
        hPatternValid := hPatternValid && s["reverseButton"] != "" && !seen.Has(StrLower(s["reverseButton"]))
        s["hPatternMappingValid"] := hPatternValid

        if !hPatternValid {
            s["gearButtons"].Clear()
            for index in [1, 2, 3, 4, 5, 6] {
                s["gear" index "Button"] := ""
                bindings[ConfigRuleKey(hPatternSection, "Gear" index "Button")] := ""
            }
            s["reverseButton"] := ""
            bindings[ConfigRuleKey(hPatternSection, "ReverseButton")] := ""
            s["profileResolutionWarnings"].Push("H-pattern unavailable: configure six distinct forward positions and reverse, or use sequential mode")
        } ; end incomplete H-pattern mapping

        ; optional sequential lever and paddle pairs
        s["invertSequentialShifter"] := ReadProfileBoolean(ss, "InvertSequentialShifter", false)
        for pair in [["sequentialUpshiftButton", "SequentialUpshiftButton", "sequentialDownshiftButton", "SequentialDownshiftButton"],
                     ["paddleUpshiftButton", "PaddleUpshiftButton", "paddleDownshiftButton", "PaddleDownshiftButton"]] {
            up := ReadOptionalProfileInput(s, ss, pair[2], roles, "Digital")
            down := ReadOptionalProfileInput(s, ss, pair[4], roles, "Digital")
            if !HasProfileShiftPair(up, down) {
                if up != "" || down != "" {
                    s["profileResolutionWarnings"].Push(pair[2] " / " pair[4] ": incomplete or duplicate pair disabled")
                }
                up := ""
                down := ""
                bindings[ConfigRuleKey(ss, pair[2])] := ""
                bindings[ConfigRuleKey(ss, pair[4])] := ""
            }
            s[pair[1]] := up
            s[pair[3]] := down
        } ; end optional shift pairs

        ; external USB handbrake
        s["handbrakeAxis"] := ReadOptionalProfileInput(s, hs, "HandbrakeAxis", roles, "Axis")

        s["handbrakeAxisIncreasesWhenPulled"] := ReadProfileBoolean(hs, "HandbrakeAxisIncreasesWhenPulled", true)
        s["handbrakeThreshold"] := ReadProfileInteger(hs, "HandbrakeThreshold", 20)

        ; optional sequential shifter handbrake
        s["enableShifterHandbrake"] := ReadProfileBoolean(hs, "EnableShifterHandbrake", false)
        s["shifterHandbrakeButton"] := ReadOptionalProfileInput(s, hs, "ShifterHandbrakeButton", roles, "Digital")

        ; conventional reverse assistance
        s["enableReverseAssist"] := !s["reversePedalMode"] && ReadProfileBoolean("Profile.SimRig.ReverseAssist", "EnableReverseAssist", false)
        s["engageBrakePercent"] := ReadProfileInteger("Profile.SimRig.ReverseAssist", "EngageBrakePercent", 20)

        ; ignition configuration
        s["ignitionButton"] := ReadOptionalProfileInput(s, "Profile.SimRig.Hotkeys", "IgnitionButton", roles, "Hotkey")

    ; GAMEPAD CONFIGURATION
    } else {
        s["transmissionIsSequential"] := true
        s["reversePedalMode"] := ReadProfileBoolean(ps, "ReversePedalMode", false)

        if s["reversePedalMode"] {
            ValidateReversePedalSignalKeys()
        } ; end reverse signaling validation

        s["clutchAxisIncreasesWhenPressed"] := true

        inputs := "Profile.Gamepad.Inputs"
        calibrations := "Profile.Gamepad.AxisCalibration"
        activation := "Profile.Gamepad.Activation"

        ; gamepad input definitions
        for action in ["Clutch", "Throttle", "Brake", "Handbrake", "Upshift", "Downshift", "Ignition"] {
            optional := action = "Ignition" || action = "Clutch" || action = "Handbrake"

            try {
                source := optional
                    ? ReadOptionalProfileInput(s, inputs, action "Source", roles)
                    : ReadProfileBinding(inputs, action "Source", roles, bindings)

                if source = "" {
                    s["gamepadInputDefinitions"][action] := {source: "", kind: "Disabled", released: 0, pressed: 100, povDirection: -1}

                    continue
                } ; end optional source

                kind := InferGamepadInputKind(source)

                if kind = "" {
                    throw Error("Gamepad " action "Source is unsupported: " source)
                } ; end kind check

                released := action = "Brake" ? 50 : 0
                pressed := 100

                if kind = "Axis" {
                    released := ReadProfileInteger(calibrations, action "Released", released)
                    pressed := ReadProfileInteger(calibrations, action "Pressed", pressed)

                    if released = pressed {
                        throw Error("Gamepad " action " calibration endpoints must differ")
                    } ; end endpoint check
                } ; end analog mapping

                pov := -1

                if kind = "POV" {
                    raw := ReadText(inputs, action "POVDirection")

                    if !TryParseConfigInt(raw, &pov) || pov > 31500 || Mod(pov, 4500) != 0 {
                        throw Error("Gamepad " action "POVDirection must be 0,4500,...,31500")
                    } ; end directional validation
                } ; end pov angle

                if !optional && kind != "Key" && !IsProfileInputAvailable(source) {
                    throw Error("Gamepad " action " input unavailable: " source)
                } ; end physical source check

                if !optional && kind = "Key" {
                    if !TryGetPhysicalKeyState(source, &physicalKeyPressed) {
                        throw Error("Gamepad " action " keyboard input cannot be read: " source)
                    } ; end physical key availability
                } ; end keyboard validation

                s["gamepadInputDefinitions"][action] := {source: source, kind: kind, released: released, pressed: pressed, povDirection: pov}
            } catch as err {
                if !optional {
                    throw err
                }
                bindings[ConfigRuleKey(inputs, action "Source")] := ""
                s["gamepadInputDefinitions"][action] := {source: "", kind: "Disabled", released: 0, pressed: 100, povDirection: -1}
                s["profileResolutionWarnings"].Push("Gamepad " action " disabled: " err.Message)
            } ; end optional action validation
        } ; end action loop

        if s["gamepadInputDefinitions"]["Upshift"].source = s["gamepadInputDefinitions"]["Downshift"].source {
            throw Error("Gamepad upshift and downshift inputs must be different")
        } ; end shift conflict

        ; gamepad analog-to-digital activation thresholds
        onPct := ReadProfileInteger(activation, "AnalogActivationPercent", 60)
        offPct := ReadProfileInteger(activation, "AnalogReleasePercent", 40)

        brakeOn := ReadProfileInteger(activation, "AnalogHandbrakeActivationPercent", 20)
        brakeOff := ReadProfileInteger(activation, "AnalogHandbrakeReleasePercent", 15)

        if onPct <= offPct || brakeOn <= brakeOff {
            throw Error("Gamepad analog activation percentages must exceed release percentages")
        } ; end gap validation

        for action in ["Upshift", "Downshift", "Ignition"] {
            s["gamepadActivationSettings"][action] := {on: onPct, off: offPct}
        } ; end threshold loop

        s["gamepadActivationSettings"]["Handbrake"] := {on: brakeOn, off: brakeOff}

        ; shared runtime binding properties
        s["clutchAxis"] := s["gamepadInputDefinitions"]["Clutch"].source
        s["sequentialUpshiftButton"] := s["gamepadInputDefinitions"]["Upshift"].source
        s["sequentialDownshiftButton"] := s["gamepadInputDefinitions"]["Downshift"].source

        s["paddleUpshiftButton"] := ""
        s["paddleDownshiftButton"] := ""

        s["brakeActivePercent"] := ReadProfileInteger(es, "BrakeActivePercent", 10)

        for index in [1, 2, 3, 4, 5, 6] {
            s["gear" index "Button"] := ""
        } ; end no h-pattern loop

        s["reverseButton"] := ""
    } ; end profile configuration branch

    ; SHARED PROFILE CONFIGURATION

    ; sequential brake-hold gear reset
    s["enableBrakeHoldGearReset"] := ReadProfileBoolean(ss, "EnableBrakeHoldGearReset", target = "SimRig") && !s["reversePedalMode"]
    s["brakeHoldResetMs"] := ReadProfileInteger(ss, "BrakeHoldResetMs", 2000)
    s["brakeResetPercent"] := ReadProfileInteger(ss, "BrakeResetPercent", 40)

    ; simulated engine configuration
    s["enableStalling"] := ReadProfileBoolean(es, "EnableStalling", false)

    s["clutchReleaseThreshold"] := ReadProfileInteger(es, "ClutchReleaseThreshold", 60)
    s["throttleThreshold"] := ReadProfileInteger(es, "ThrottleThreshold", 15)
    s["restartClutchThreshold"] := ReadProfileInteger(es, "RestartClutchThreshold", 15)

    s["throttleBlipMs"] := ReadProfileInteger(es, "ThrottleBlipMs", 500)
    s["noInputStallDelayMs"] := ReadProfileInteger(es, "NoInputStallDelayMs", 700)
    s["brakeResetStallGraceMs"] := ReadProfileInteger(es, "BrakeResetStallGraceMs", 100)

    ; DERIVED CONFIGURATION AND PROFILE-SPECIFIC HOTKEYS

    if target = "SimRig" {
        s["shifterHandbrakeConflict"] := s["shifterHandbrakeButton"] != ""
            && (s["shifterHandbrakeButton"] = s["sequentialUpshiftButton"] || s["shifterHandbrakeButton"] = s["sequentialDownshiftButton"])
    } ; end simrig conflict calculation

    s["paddleSyncConfigured"] := s["paddleUpshiftButton"] != "" && s["paddleDownshiftButton"] != ""

    if target = "SimRig" {
        s["toggleTransmissionModeButton"] := ReadOptionalProfileInput(s, "Hotkeys", "ToggleTransmissionModeButton", roles, "Hotkey")

        s["toggleSequentialShifterInvertButton"] := ReadOptionalProfileInput(s, "Hotkeys", "ToggleSequentialShifterInvertButton", roles, "Hotkey")

        s["toggleShifterHandbrakeButton"] := ReadOptionalProfileInput(s, "Hotkeys", "ToggleShifterHandbrakeButton", roles, "Hotkey")
    } ; end rig hotkey configuration

    ; SAVED RUNTIME OPTIONS

    if restoreLiveOptions && profileMutableOverrides.Has(target) {
        for key, value in profileMutableOverrides[target] {
            s[key] := value
        } ; end saved option loop
    } ; end override restore

    ; FINAL EFFECTIVE CAPABILITY VALIDATION (after saved options)
    if s["clutchAxis"] = "" {
        if s["requireClutch"] || s["clutchActsAsNeutral"] || s["enableReverseAssist"] {
            s["profileResolutionWarnings"].Push("clutch unavailable: clutch-required shifting, clutch-neutral and conventional reverse assist disabled")
        }
        s["requireClutch"] := false
        s["clutchActsAsNeutral"] := false
        s["enableReverseAssist"] := false
    } ; end optional clutch capability

    if target = "SimRig" {
        leverAvailable := HasProfileShiftPair(s["sequentialUpshiftButton"], s["sequentialDownshiftButton"])
        sequentialAvailable := leverAvailable || s["paddleSyncConfigured"]

        if !s["hPatternMappingValid"] && !sequentialAvailable {
            throw Error("SimRig requires a usable H-pattern mapping or a complete sequential lever/paddle pair")
        }

        if s["transmissionIsSequential"] && !sequentialAvailable {
            s["transmissionIsSequential"] := false
            s["profileResolutionWarnings"].Push("sequential unavailable: using H-pattern")
        } else if !s["transmissionIsSequential"] && !s["hPatternMappingValid"] {
            s["transmissionIsSequential"] := true
            s["profileResolutionWarnings"].Push("H-pattern unavailable: using sequential")
        } ; end preferred-mode fallback

        if s["enableShifterHandbrake"] && (!s["transmissionIsSequential"] || s["shifterHandbrakeButton"] = ""
            || (s["shifterHandbrakeConflict"] && !s["paddleSyncConfigured"])) {
            s["enableShifterHandbrake"] := false
            s["profileResolutionWarnings"].Push("shifter handbrake disabled: unavailable in this mode or would suppress the only shift pair")
        } ; end optional handbrake capability
    } ; end SimRig transmission capability

    ignitionAvailable := target = "SimRig" ? s["ignitionButton"] != "" : s["gamepadInputDefinitions"]["Ignition"].source != ""
    if s["enableStalling"] && !ignitionAvailable {
        s["enableStalling"] := false
        s["profileResolutionWarnings"].Push("engine simulation disabled: no usable ignition input for restart")
    } ; end ignition recovery capability

    return s
} ; end buildprofilecandidate


; ==========================================================================================================================================================
; RefreshActiveSequentialBindings()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Derives the active upshift/downshift bindings from configured mappings and the current inversion flag. Called after
; configuration commits and direction changes.
; ==========================================================================================================================================================
RefreshActiveSequentialBindings() {
    global invertSequentialShifter, sequentialUpshiftButton, sequentialDownshiftButton, activeSequentialUpshiftButton
    global activeSequentialDownshiftButton

    if invertSequentialShifter {
        activeSequentialUpshiftButton := sequentialDownshiftButton
        activeSequentialDownshiftButton := sequentialUpshiftButton
    } else {
        activeSequentialUpshiftButton := sequentialUpshiftButton
        activeSequentialDownshiftButton := sequentialDownshiftButton
    } ; end sequential mapping resolution
} ; end refreshactivesequentialbindings


; ==========================================================================================================================================================
; CommitProfileConfiguration(s)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Applies the complete validated profile map to the active configuration, including diagnostics, and derives effective
; sequential bindings. Does not reset gameplay transactions or register shortcuts.
; ==========================================================================================================================================================
CommitProfileConfiguration(s) {
    global activeProfileName, joystickRoleSlots, profileResolutionWarnings, resolvedInputBindings
    global toggleTransmissionModeButton, toggleSequentialShifterInvertButton, toggleShifterHandbrakeButton
    global ignitionButton
    global gamepadInputDefinitions, gamepadActivationSettings
    global transmissionIsSequential, maxForwardGear
    global hPatternMappingValid, gearButtons, gear1Button, gear2Button, gear3Button, gear4Button, gear5Button
    global gear6Button, reverseButton
    global requireClutch, clutchActsAsNeutral, clutchAxis, clutchAxisIncreasesWhenPressed, clutchThreshold
    global invertSequentialShifter, sequentialUpshiftButton, sequentialDownshiftButton
    global paddleUpshiftButton, paddleDownshiftButton, paddleSyncConfigured
    global useCombinedPedals, combinedPedalAxis, throttleAxis, brakeAxis, throttleAxisIncreasesWhenPressed
    global brakeAxisIncreasesWhenPressed, brakeActivePercent
    global reversePedalMode, enableReverseAssist, engageBrakePercent
    global enableBrakeHoldGearReset, brakeHoldResetMs, brakeResetPercent, brakeResetStallGraceMs
    global handbrakeAxis, handbrakeAxisIncreasesWhenPulled, handbrakeThreshold, enableShifterHandbrake
    global shifterHandbrakeButton, shifterHandbrakeConflict
    global enableStalling, clutchReleaseThreshold, throttleThreshold, restartClutchThreshold, throttleBlipMs
    global noInputStallDelayMs

    InvalidateInputSnapshots()

    ; transmission and clutch
    maxForwardGear := s["maxForwardGear"]
    requireClutch := s["requireClutch"]
    clutchActsAsNeutral := s["clutchActsAsNeutral"]
    clutchThreshold := s["clutchThreshold"]
    clutchAxis := s["clutchAxis"]
    clutchAxisIncreasesWhenPressed := s["clutchAxisIncreasesWhenPressed"]

    ; pedal configuration
    useCombinedPedals := s["useCombinedPedals"]
    reversePedalMode := s["reversePedalMode"]
    combinedPedalAxis := s["combinedPedalAxis"]
    throttleAxis := s["throttleAxis"]
    brakeAxis := s["brakeAxis"]
    throttleAxisIncreasesWhenPressed := s["throttleAxisIncreasesWhenPressed"]
    brakeAxisIncreasesWhenPressed := s["brakeAxisIncreasesWhenPressed"]
    brakeActivePercent := s["brakeActivePercent"]

    ; h-pattern configuration
    gear1Button := s["gear1Button"]
    gear2Button := s["gear2Button"]
    gear3Button := s["gear3Button"]
    gear4Button := s["gear4Button"]
    gear5Button := s["gear5Button"]
    gear6Button := s["gear6Button"]
    reverseButton := s["reverseButton"]

    ; sequential transmission and paddles
    invertSequentialShifter := s["invertSequentialShifter"]
    sequentialUpshiftButton := s["sequentialUpshiftButton"]
    sequentialDownshiftButton := s["sequentialDownshiftButton"]
    paddleUpshiftButton := s["paddleUpshiftButton"]
    paddleDownshiftButton := s["paddleDownshiftButton"]

    ; brake-hold gear recovery
    enableBrakeHoldGearReset := s["enableBrakeHoldGearReset"]
    brakeHoldResetMs := s["brakeHoldResetMs"]
    brakeResetPercent := s["brakeResetPercent"]

    ; handbrake configuration
    handbrakeAxis := s["handbrakeAxis"]
    handbrakeAxisIncreasesWhenPulled := s["handbrakeAxisIncreasesWhenPulled"]
    handbrakeThreshold := s["handbrakeThreshold"]
    enableShifterHandbrake := s["enableShifterHandbrake"]
    shifterHandbrakeButton := s["shifterHandbrakeButton"]

    ; engine and reverse assistance
    enableStalling := s["enableStalling"]
    enableReverseAssist := s["enableReverseAssist"]
    engageBrakePercent := s["engageBrakePercent"]
    clutchReleaseThreshold := s["clutchReleaseThreshold"]
    throttleThreshold := s["throttleThreshold"]
    restartClutchThreshold := s["restartClutchThreshold"]
    throttleBlipMs := s["throttleBlipMs"]
    noInputStallDelayMs := s["noInputStallDelayMs"]
    brakeResetStallGraceMs := s["brakeResetStallGraceMs"]

    ; profile-specific hotkeys
    ignitionButton := s["ignitionButton"]
    toggleTransmissionModeButton := s["toggleTransmissionModeButton"]
    toggleSequentialShifterInvertButton := s["toggleSequentialShifterInvertButton"]
    toggleShifterHandbrakeButton := s["toggleShifterHandbrakeButton"]

    ; active profile configuration
    activeProfileName := s["activeProfileName"]
    transmissionIsSequential := s["transmissionIsSequential"]
    joystickRoleSlots := s["joystickRoleSlots"]
    gamepadInputDefinitions := s["gamepadInputDefinitions"]
    gamepadActivationSettings := s["gamepadActivationSettings"]

    ; derived configuration
    paddleSyncConfigured := s["paddleSyncConfigured"]
    shifterHandbrakeConflict := s["shifterHandbrakeConflict"]
    hPatternMappingValid := s["hPatternMappingValid"]
    gearButtons := s["gearButtons"]

    ; configuration diagnostics
    resolvedInputBindings := s["resolvedInputBindings"]
    profileResolutionWarnings := s["profileResolutionWarnings"]

    RefreshActiveSequentialBindings()
} ; end commitprofileconfiguration


; ==========================================================================================================================================================
; CaptureFullProfileSnapshot()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Captures all committed profile configuration properties for rollback. Nested maps and arrays are retained by
; reference; the candidate builder creates replacement maps rather than modifying outgoing ones.
; ==========================================================================================================================================================
CaptureFullProfileSnapshot() {
    global activeProfileName, joystickRoleSlots, profileResolutionWarnings, resolvedInputBindings
    global toggleTransmissionModeButton, toggleSequentialShifterInvertButton, toggleShifterHandbrakeButton
    global ignitionButton
    global gamepadInputDefinitions, gamepadActivationSettings
    global transmissionIsSequential, maxForwardGear
    global hPatternMappingValid, gearButtons, gear1Button, gear2Button, gear3Button, gear4Button, gear5Button, gear6Button, reverseButton
    global requireClutch, clutchActsAsNeutral, clutchAxis, clutchAxisIncreasesWhenPressed, clutchThreshold
    global invertSequentialShifter, sequentialUpshiftButton, sequentialDownshiftButton
    global paddleUpshiftButton, paddleDownshiftButton, paddleSyncConfigured
    global useCombinedPedals, combinedPedalAxis, throttleAxis, brakeAxis, throttleAxisIncreasesWhenPressed
    global brakeAxisIncreasesWhenPressed, brakeActivePercent
    global reversePedalMode, enableReverseAssist, engageBrakePercent
    global enableBrakeHoldGearReset, brakeHoldResetMs, brakeResetPercent, brakeResetStallGraceMs
    global handbrakeAxis, handbrakeAxisIncreasesWhenPulled, handbrakeThreshold, enableShifterHandbrake
    global shifterHandbrakeButton, shifterHandbrakeConflict
    global enableStalling, clutchReleaseThreshold, throttleThreshold, restartClutchThreshold, throttleBlipMs
    global noInputStallDelayMs

    snapshot := Map()

    ; transmission and clutch
    snapshot["maxForwardGear"] := maxForwardGear
    snapshot["requireClutch"] := requireClutch
    snapshot["clutchActsAsNeutral"] := clutchActsAsNeutral
    snapshot["clutchThreshold"] := clutchThreshold
    snapshot["clutchAxis"] := clutchAxis
    snapshot["clutchAxisIncreasesWhenPressed"] := clutchAxisIncreasesWhenPressed

    ; pedal configuration
    snapshot["useCombinedPedals"] := useCombinedPedals
    snapshot["reversePedalMode"] := reversePedalMode
    snapshot["combinedPedalAxis"] := combinedPedalAxis
    snapshot["throttleAxis"] := throttleAxis
    snapshot["brakeAxis"] := brakeAxis
    snapshot["throttleAxisIncreasesWhenPressed"] := throttleAxisIncreasesWhenPressed
    snapshot["brakeAxisIncreasesWhenPressed"] := brakeAxisIncreasesWhenPressed
    snapshot["brakeActivePercent"] := brakeActivePercent

    ; h-pattern configuration
    snapshot["gear1Button"] := gear1Button
    snapshot["gear2Button"] := gear2Button
    snapshot["gear3Button"] := gear3Button
    snapshot["gear4Button"] := gear4Button
    snapshot["gear5Button"] := gear5Button
    snapshot["gear6Button"] := gear6Button
    snapshot["reverseButton"] := reverseButton

    ; sequential transmission and paddles
    snapshot["invertSequentialShifter"] := invertSequentialShifter
    snapshot["sequentialUpshiftButton"] := sequentialUpshiftButton
    snapshot["sequentialDownshiftButton"] := sequentialDownshiftButton
    snapshot["paddleUpshiftButton"] := paddleUpshiftButton
    snapshot["paddleDownshiftButton"] := paddleDownshiftButton

    ; brake-hold gear recovery
    snapshot["enableBrakeHoldGearReset"] := enableBrakeHoldGearReset
    snapshot["brakeHoldResetMs"] := brakeHoldResetMs
    snapshot["brakeResetPercent"] := brakeResetPercent

    ; handbrake configuration
    snapshot["handbrakeAxis"] := handbrakeAxis
    snapshot["handbrakeAxisIncreasesWhenPulled"] := handbrakeAxisIncreasesWhenPulled
    snapshot["handbrakeThreshold"] := handbrakeThreshold
    snapshot["enableShifterHandbrake"] := enableShifterHandbrake
    snapshot["shifterHandbrakeButton"] := shifterHandbrakeButton

    ; engine and reverse assistance
    snapshot["enableStalling"] := enableStalling
    snapshot["enableReverseAssist"] := enableReverseAssist
    snapshot["engageBrakePercent"] := engageBrakePercent
    snapshot["clutchReleaseThreshold"] := clutchReleaseThreshold
    snapshot["throttleThreshold"] := throttleThreshold
    snapshot["restartClutchThreshold"] := restartClutchThreshold
    snapshot["throttleBlipMs"] := throttleBlipMs
    snapshot["noInputStallDelayMs"] := noInputStallDelayMs
    snapshot["brakeResetStallGraceMs"] := brakeResetStallGraceMs

    ; profile-specific hotkeys
    snapshot["ignitionButton"] := ignitionButton
    snapshot["toggleTransmissionModeButton"] := toggleTransmissionModeButton
    snapshot["toggleSequentialShifterInvertButton"] := toggleSequentialShifterInvertButton
    snapshot["toggleShifterHandbrakeButton"] := toggleShifterHandbrakeButton

    ; active profile configuration
    snapshot["activeProfileName"] := activeProfileName
    snapshot["transmissionIsSequential"] := transmissionIsSequential
    snapshot["joystickRoleSlots"] := joystickRoleSlots
    snapshot["gamepadInputDefinitions"] := gamepadInputDefinitions
    snapshot["gamepadActivationSettings"] := gamepadActivationSettings

    ; derived configuration
    snapshot["paddleSyncConfigured"] := paddleSyncConfigured
    snapshot["shifterHandbrakeConflict"] := shifterHandbrakeConflict
    snapshot["hPatternMappingValid"] := hPatternMappingValid
    snapshot["gearButtons"] := gearButtons

    ; configuration diagnostics
    snapshot["resolvedInputBindings"] := resolvedInputBindings
    snapshot["profileResolutionWarnings"] := profileResolutionWarnings

    return snapshot
} ; end capturefullprofilesnapshot


; ==========================================================================================================================================================
; SECTION 15: VALIDATION REPORTS, STARTUP NOTIFICATIONS AND LIVE STATUS
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; AddValidationWarning(&text, &warningText, &warningCount, detail, summary := "")
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Appends a validation detail and increments the warning count; optionally supplies a shorter summary message.
; ==========================================================================================================================================================
AddValidationWarning(&text, &warningText, &warningCount, detail, summary := "") {
    text .= "[WARN] " detail "`n"

    if summary = "" {
        summary := detail
    } ; end default-summary branch

    warningText .= summary "`n"
    warningCount++
} ; end addvalidationwarning


; ==========================================================================================================================================================
; DetectInputHardware(inputName)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Checks whether a resolved input can currently be read.
; ==========================================================================================================================================================
DetectInputHardware(inputName) {
    return TryGetInputState(inputName, &value)
} ; end detectinputhardware


; ==========================================================================================================================================================
; ModeText()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Returns the current transmission mode as display text.
; ==========================================================================================================================================================
ModeText() {
    global transmissionIsSequential

    return transmissionIsSequential ? "Sequential" : "H-Pattern"
} ; end modetext


; ==========================================================================================================================================================
; BoolText(value)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Converts a Boolean to Enabled or Disabled for status messages.
; ==========================================================================================================================================================
BoolText(value) {
    return value ? "Enabled" : "Disabled"
} ; end booltext


; ==========================================================================================================================================================
; ClearStatusToolTip()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Clears the normal status tooltip without affecting the independent stopwatch or statistics overlays.
; ==========================================================================================================================================================
ClearStatusToolTip() {
    ToolTip(,,, 1)
} ; end clearstatustooltip


; ==========================================================================================================================================================
; ShowToolTipMessage(message)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Displays a temporary status message with an initial capital when informational tooltips are enabled and
; schedules its removal. Preserve subsequent characters, including configured keys and acronyms.
; ==========================================================================================================================================================
ShowToolTipMessage(message) {
    global enableToolTips, toolTipDurationMs

    if !enableToolTips {
        return
    } ; end enabled check

    SetTimer(ClearStatusToolTip, 0)
    ToolTip(StrUpper(SubStr(message, 1, 1)) SubStr(message, 2),,, 1)
    SetTimer(ClearStatusToolTip, -toolTipDurationMs)
} ; end showtooltipmessage


; ==========================================================================================================================================================
; UpdateEngineOffInputToolTip(snapshot := 0, clear := false)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Shows a dedicated cursor tooltip only while the engine is off and physical driving input is active.
; Uses the existing normalized pedal reader, independent of Gremlin output. Physical keyboard input is also recognized.
; No timed status expiry or new polling timer; hide on release, invalid input or lifecycle cleanup.
; ==========================================================================================================================================================
UpdateEngineOffInputToolTip(snapshot := 0, clear := false) {
    global enableToolTips, scriptPaused
    global profileSwitchInProgress
    global forwardKey, reverseKey
    global engineStalled, engineOffInputToolTipId, engineOffInputToolTipVisible

    static lastRefresh := 0
    show := false
    if !clear && enableToolTips && engineStalled && !scriptPaused && !profileSwitchInProgress
        && WinActive("ahk_exe speed.exe") {
        show := (ReadSnapshotInput(forwardKey, &forwardPressed, snapshot, true) && forwardPressed)
            || (ReadSnapshotInput(reverseKey, &reversePressed, snapshot, true) && reversePressed)
        if !show && ReadProfilePedalSnapshot(&brakePercent, &throttlePercent, snapshot) {
            show := brakePercent > 0 || throttlePercent > 0
        } ; end normalized physical input check
    } ; end active engine-off context

    if show {
        now := A_TickCount
        if !engineOffInputToolTipVisible || now < lastRefresh || now - lastRefresh >= 75 {
            MouseGetPos(&cursorX, &cursorY)
            ToolTip("Engine off", cursorX + 16, cursorY + 48, engineOffInputToolTipId) ; below the normal cursor status
            engineOffInputToolTipVisible := true
            lastRefresh := now
        } ; end bounded redraw (input still checked each scan)
    } else if engineOffInputToolTipVisible {
        ToolTip(,,, engineOffInputToolTipId)
        engineOffInputToolTipVisible := false
    } ; end independent tooltip lifecycle
} ; end updateengineoffinputtooltip


; ==========================================================================================================================================================
; ShowLiveModeStatus(changedSetting)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Displays active transmission settings and configured shortcuts for live changes and help. Blank shortcuts omit brackets.
; Includes the active ignition input and fixed gear synchronization keys. Runtime changes do not write back to the INI.
; ==========================================================================================================================================================
ShowLiveModeStatus(changedSetting) {
    global activeProfileName
    global helpButton, resetButton, pauseButton, reloadButton, profileToggleButton, toggleTransmissionModeButton
    global toggleMaxForwardGearButton, toggleClutchRequiredButton, toggleClutchNeutralButton
    global toggleSequentialShifterInvertButton, toggleShifterHandbrakeButton, toggleStallingButton, ignitionButton
    global stopwatchButton, stopwatchLapButton, stopwatchClearButton, statsShiftsButton, statsStallsButton
    global statsRaceRestartsButton, raceRestartButton, performanceDisplayButton, saveInstantReplayButton
    global captureScreenshotButton
    global gamepadInputDefinitions
    global maxForwardGear
    global requireClutch, clutchActsAsNeutral
    global invertSequentialShifter
    global enableShifterHandbrake
    global enableStalling

    ignitionBinding := ignitionButton
    if activeProfileName = "Gamepad" && gamepadInputDefinitions.Has("Ignition") {
        ignitionBinding := gamepadInputDefinitions["Ignition"].source
    } ; end active ignition binding

    rows := [
        ["Profile: " activeProfileName, profileToggleButton],
        ["Transmission: " ModeText(), toggleTransmissionModeButton],
        ["Clutch Required: " BoolText(requireClutch), toggleClutchRequiredButton],
        ["Clutch -> Neutral: " BoolText(clutchActsAsNeutral), toggleClutchNeutralButton],
        ["Sequential Shifter Invert: " BoolText(invertSequentialShifter), toggleSequentialShifterInvertButton],
        ["Max Gear: " maxForwardGear, toggleMaxForwardGearButton],
        ["Shifter Handbrake: " BoolText(enableShifterHandbrake), toggleShifterHandbrakeButton],
        ["Stalling: " BoolText(enableStalling), toggleStallingButton],
        ["Ignition:", ignitionBinding],
        ["Stopwatch Start/Pause:", stopwatchButton],
        ["Stopwatch Lap:", stopwatchLapButton],
        ["Stopwatch Clear:", stopwatchClearButton],
        ["Stats - Shifts:", statsShiftsButton],
        ["Stats - Stalls:", statsStallsButton],
        ["Stats - Race Restarts:", statsRaceRestartsButton],
        ["Performance:", performanceDisplayButton],
        ["Instant Replay:", saveInstantReplayButton],
        ["Screenshot:", captureScreenshotButton],
        ["Record Race Restart:", raceRestartButton],
        ["Sync Gear:", "0 / N / 1-7"],
        ["Reset:", resetButton],
        ["Pause:", pauseButton],
        ["Reload:", reloadButton],
        ["Help:", helpButton]
    ]

    message := changedSetting
    for row in rows {
        message .= "`n" row[1]
        if row[2] != "" {
            message .= " [" row[2] "]"
        } ; end configured shortcut suffix
    } ; end status and shortcut rows

    ShowToolTipMessage(message)
} ; end showlivemodestatus


; ==========================================================================================================================================================
; BuildActiveProfileValidationText()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reports the active profile, controller roles, resolution warnings, input definitions and effective feature settings.
; ==========================================================================================================================================================
BuildActiveProfileValidationText() {
    global preferredStartupProfileName, activeProfileName, autoEnumerateDevices, joystickRoleSlots
    global profileResolutionWarnings, startupProfileSelectionReason
    global gamepadInputDefinitions
    global transmissionIsSequential
    global hPatternMappingValid
    global requireClutch, clutchActsAsNeutral
    global sequentialUpshiftButton, sequentialDownshiftButton
    global paddleSyncConfigured
    global useCombinedPedals, brakeActivePercent
    global reversePedalMode
    global enableBrakeHoldGearReset, brakeResetPercent
    global enableStalling, engineOffSignalKey

    report := "RealManual Profile Configuration:`n`n"
    report .= "Active profile: " activeProfileName "`n"
    report .= "Configured preference: " preferredStartupProfileName "`n"
    report .= "Startup selection: " startupProfileSelectionReason "`n"
    report .= "Device resolution: " (autoEnumerateDevices ? "automatic hardware-ID match" : "manual joystick slots") "`n"

    ; Resolved controller roles and discovery diagnostics
    for role, slot in joystickRoleSlots {
        report .= role " => joystick " slot "`n"
    } ; end role listing

    for _, warning in profileResolutionWarnings {
        report .= "Configuration warning: " warning "`n"
    } ; end discovery diagnostics

    ; Active feature state
    report .= "Transmission: " ModeText() "`n"
    report .= "Require clutch: " BoolText(requireClutch) "`n"
    report .= "Clutch-neutral: " BoolText(clutchActsAsNeutral) "`n"
    if activeProfileName = "SimRig" {
        report .= "H-pattern mapping: " (hPatternMappingValid ? "available" : "unavailable") "`n"
        report .= "Sequential lever: " (HasProfileShiftPair(sequentialUpshiftButton, sequentialDownshiftButton) ? "available" : "unavailable") "`n"
        report .= "Paddles: " (paddleSyncConfigured ? "available" : "unavailable") "`n"
    }
    report .= "Brake active above: " brakeActivePercent "%`n"
    report .= "Brake reset above: " brakeResetPercent "%`n"
    report .= "Brake hold reset: " (enableBrakeHoldGearReset ? "enabled" : "disabled") "`n"
    report .= "Stalling: " (enableStalling ? "enabled" : "disabled") "`n"
    report .= "Engine-off pedal gate: mandatory (Gremlin " engineOffSignalKey ")`n"
    report .= "Reverse pedal mode: " (reversePedalMode ? "accelerator" : "standard brake") "`n"

    if activeProfileName = "SimRig" {
        report .= "Pedals: " (useCombinedPedals ? "combined" : "separate") "`n"
    } else {
        for action, definition in gamepadInputDefinitions {
            sourceText := definition.source != "" ? definition.source : "disabled"
            report .= action " => " sourceText " (" definition.kind ")`n"
        } ; end Gamepad input listing
    } ; end active profile branch

    return report
} ; end buildactiveprofilevalidationtext


; ==========================================================================================================================================================
; BuildValidationText()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Builds the shared and active-profile configuration, relationship, hotkey/protocol and hardware diagnostics. Uses
; rule maps and resolved bindings; reports problems without modifying profile configuration.
; ==========================================================================================================================================================
BuildValidationText() {
    global configFile, numericConfigRules, booleanConfigRules, activeProfileName, autoEnumerateDevices
    global joystickRoleSlots, resolvedInputBindings, dynamicHotkeyRegistrationResults
    global gamepadInputDefinitions
    global transmissionIsSequential
    global requireClutch, clutchActsAsNeutral, clutchThreshold
    global paddleSyncConfigured
    global useCombinedPedals, brakeActivePercent
    global enableReverseAssist, engageBrakePercent
    global enableBrakeHoldGearReset, brakeResetPercent
    global enableShifterHandbrake
    global enableStalling, clutchReleaseThreshold, restartClutchThreshold

    text := BuildActiveProfileValidationText() "`nConfiguration Validation:`n`n"
    warningText := ""
    warningCount := 0
    missingSentinel := "__REALMANUAL_MISSING_CONFIG_VALUE__"
    validatedInts := Map()
    configuredValues := Map()
    configChecks := []

    ; Configuration file
    configExists := FileExist(configFile) != ""
    if configExists {
        text .= "[OK] Config file found: " configFile "`n"
    } else {
        AddValidationWarning(&text, &warningText, &warningCount, "Configuration file missing: " configFile)
    } ; end file validation

    ; Shared configuration sections
    for group in [
        ["Profiles", ["ActiveProfile"], true],
        ["Profiles", ["ToggleProfileButton"], false],
        ["JoystickDevices", ["AutoEnumerateDevices"], true],
        ["General", ["WriteStartupLog", "EnableToolTips", "ToolTipDurationMs", "ExitWhenNFSCloses"], true],
        ["Hotkeys", ["HelpButton", "ResetButton", "PauseButton", "ReloadButton", "ToggleTransmissionModeButton", "ToggleSequentialShifterInvertButton",
                    "ToggleMaxForwardGearButton", "ToggleClutchRequiredButton", "ToggleClutchNeutralButton", "ToggleShifterHandbrakeButton", "ToggleStallingButton",
                    "StopwatchButton", "StopwatchLapButton", "StopwatchClearButton", "StatsShiftsButton", "StatsStallsButton", "StatsRaceRestartsButton", "PerformanceDisplayButton",
                    "RaceRestartButton", "SaveInstantReplayButton", "CaptureScreenshotButton"], false],
        ["GameKeys", ["ForwardKey", "ReverseKey", "HandbrakeKey"], true],
        ["Timing", ["KeyHoldMs", "ScanIntervalMs"], true],
        ["Stopwatch", ["StopwatchRefreshMs", "StopwatchMaxLines"], true],
        ["Statistics", ["TrackShifts", "TrackStalls", "TrackRaceRestarts", "ClearAllTimeOnStartup"], true]
    ] {
        for key in group[2] {
            configChecks.Push([group[1], key, group[3]])
        } ; end shared group settings
    } ; end shared configuration groups

    for key in ["ReverseSignalKey", "ReverseClutchSignalKey", "EngineOffSignalKey"] {
        configChecks.Push(["ReversePedalSignals", key, false])
    } ; end gremlin configuration checks

    primaryRole := activeProfileName = "SimRig" ? "Wheel" : "Gamepad"
    for role in ["Wheel", "Gamepad", "Handbrake"] {
        field := role (autoEnumerateDevices ? "HardwareId" : "Slot")
        configChecks.Push(["JoystickDevices", field, role = primaryRole])
    } ; end device configuration

    profilePrefix := "Profile." activeProfileName "."
    if activeProfileName = "SimRig" {
        for group in [
            ["Hotkeys", ["IgnitionButton"], enableStalling],
            ["Transmission", ["StartInSequentialMode", "MaxForwardGear"], true],
            ["Clutch", ["RequireClutch", "ClutchActsAsNeutral", "ClutchAxisIncreasesWhenPressed", "ClutchThreshold"], true],
            ["Clutch", ["ClutchAxis"], requireClutch || clutchActsAsNeutral || enableReverseAssist],
            ["Pedals", ["UseCombinedPedals", "BrakeAxisIncreasesWhenPressed", "BrakeActivePercent"], true],
            ["HPattern", ["Gear1Button", "Gear2Button", "Gear3Button", "Gear4Button", "Gear5Button", "Gear6Button", "ReverseButton"], !transmissionIsSequential],
            ["Sequential", ["InvertSequentialShifter", "EnableBrakeHoldGearReset", "BrakeHoldResetMs", "BrakeResetPercent"], true],
            ["Sequential", ["SequentialUpshiftButton", "SequentialDownshiftButton"], transmissionIsSequential && !paddleSyncConfigured],
            ["Sequential", ["PaddleUpshiftButton", "PaddleDownshiftButton"], false],
            ["Handbrake", ["HandbrakeAxis", "HandbrakeAxisIncreasesWhenPulled", "HandbrakeThreshold"], false],
            ["Handbrake", ["EnableShifterHandbrake"], true],
            ["Handbrake", ["ShifterHandbrakeButton"], enableShifterHandbrake],
            ["ReverseAssist", ["EnableReverseAssist"], true]
        ] {
            for key in group[2] {
                configChecks.Push([profilePrefix group[1], key, group[3]])
            } ; end SimRig section entries
        } ; end SimRig sections

        ; optional reverse-pedal configuration
        configChecks.Push([profilePrefix "Pedals", "ReversePedalMode", false])

        if useCombinedPedals {
            configChecks.Push([profilePrefix "Pedals", "CombinedPedalAxis", true])
        } else {
            for key in ["ThrottleAxis", "BrakeAxis", "ThrottleAxisIncreasesWhenPressed"] {
                configChecks.Push([profilePrefix "Pedals", key, true])
            } ; end separate pedal entries
        } ; end pedal layout

        if enableReverseAssist {
            configChecks.Push([profilePrefix "ReverseAssist", "EngageBrakePercent", true])
        } ; end reverse-assist settings
    } else {
        for group in [
            ["Transmission", ["MaxForwardGear"], true],
            ["Clutch", ["RequireClutch", "ClutchActsAsNeutral", "ClutchThreshold"], true],
            ["Inputs", ["ThrottleSource", "BrakeSource", "UpshiftSource", "DownshiftSource"], true],
            ["Inputs", ["HandbrakeSource"], false],
            ["Inputs", ["ClutchSource"], requireClutch || clutchActsAsNeutral],
            ["Inputs", ["IgnitionSource"], enableStalling],
            ["Activation", ["AnalogActivationPercent", "AnalogReleasePercent", "AnalogHandbrakeActivationPercent", "AnalogHandbrakeReleasePercent"], true],
            ["Sequential", ["EnableBrakeHoldGearReset", "BrakeHoldResetMs", "BrakeResetPercent"], true],
            ["Stalling", ["BrakeActivePercent"], true]
        ] {
            for key in group[2] {
                configChecks.Push([profilePrefix group[1], key, group[3]])
            } ; end Gamepad section entries
        } ; end Gamepad sections

        configChecks.Push([profilePrefix "Pedals", "ReversePedalMode", false])

        for action, definition in gamepadInputDefinitions {
            if definition.kind != "Axis" {
                continue
            } ; end non-axis guard

            for suffix in ["Released", "Pressed"] {
                configChecks.Push([profilePrefix "AxisCalibration", action suffix, false])
            } ; end calibration endpoints
        } ; end analog action calibration

        for action, definition in gamepadInputDefinitions {
            if definition.kind = "POV" {
                configChecks.Push([profilePrefix "Inputs", action "POVDirection", true])
            } ; end POV action
        } ; end POV direction settings
    } ; end profile-specific configuration

    stallingSection := profilePrefix "Stalling"
    configChecks.Push([stallingSection, "EnableStalling", true])

    if enableStalling {
        for key in ["ClutchReleaseThreshold", "ThrottleThreshold", "RestartClutchThreshold", "ThrottleBlipMs", "NoInputStallDelayMs", "BrakeResetStallGraceMs"] {
            configChecks.Push([stallingSection, key, true])
        } ; end stalling settings
    } ; end engine simulation

    ; Required values, valid syntax and registered numeric bounds
    if configExists {
        for check in configChecks {
            section := check[1]
            key := check[2]
            required := check[3]
            rawValue := ReadConfigValue(section, key, missingSentinel)

            if rawValue = missingSentinel || rawValue = "" {
                if required {
                    AddValidationWarning(&text, &warningText, &warningCount, "[" section "] " key " missing")
                } ; end required setting
                continue
            } ; end blank/missing setting

            ruleKey := ConfigRuleKey(section, key)
            configuredValues[ruleKey] := rawValue

            if numericConfigRules.Has(ruleKey) {
                limits := numericConfigRules[ruleKey]
                if !TryParseConfigInt(rawValue, &number) {
                    AddValidationWarning(&text, &warningText, &warningCount, "[" section "] " key " invalid integer: '" rawValue "'")
                } else if number < limits[1] || number > limits[2] {
                    AddValidationWarning(&text, &warningText, &warningCount, "[" section "] " key " = " number " outside valid range " limits[1] "-" limits[2])
                } else {
                    validatedInts[ruleKey] := number
                    text .= "[OK] [" section "] " key " = " number "`n"
                } ; end numeric validation
            } else if booleanConfigRules.Has(ruleKey) {
                if !TryParseConfigBool(rawValue, &value) {
                    AddValidationWarning(&text, &warningText, &warningCount, "[" section "] " key " must be 0 or 1; got '" rawValue "'")
                } else {
                    text .= "[OK] [" section "] " key " = " rawValue "`n"
                } ; end boolean validation
            } else {
                text .= "[OK] [" section "] " key " configured`n"
            } ; end setting type
        } ; end configuration check loop
    } ; end config presence

    ; Hardware identifier syntax and resolved primary controller
    text .= "`nController Resolution:`n`n"
    if autoEnumerateDevices {
        for role in ["Wheel", "Gamepad", "Handbrake"] {
            field := role "HardwareId"
            key := ConfigRuleKey("JoystickDevices", field)
            if !configuredValues.Has(key) {
                continue
            } ; end absent optional identity
            id := StrUpper(configuredValues[key])
            if !RegExMatch(id, "^VID_[0-9A-F]{4}&PID_[0-9A-F]{4}$") {
                AddValidationWarning(&text, &warningText, &warningCount, "[JoystickDevices] " field " must be VID_XXXX&PID_XXXX")
            } else {
                text .= "[OK] " field " = " id "`n"
            } ; end hardware identity syntax
        } ; end configured role identities
    } ; end automatic resolver

    if joystickRoleSlots.Has(StrLower(primaryRole)) {
        text .= "[OK] Active " primaryRole " resolved to joystick " joystickRoleSlots[StrLower(primaryRole)] "`n"
    } else {
        AddValidationWarning(&text, &warningText, &warningCount, "Active " primaryRole " could not be resolved")
    } ; end active primary hardware

    ; Configuration relationship checks
    text .= "`nConfiguration Relationships:`n`n"
    if enableStalling && (requireClutch || clutchActsAsNeutral) {
        if restartClutchThreshold <= clutchThreshold {
            text .= "[OK] Restart clutch threshold is within the pressed range`n"
        } else {
            AddValidationWarning(&text, &warningText, &warningCount, "RestartClutchThreshold should not exceed ClutchThreshold")
        } ; end restart threshold
        if clutchReleaseThreshold > clutchThreshold {
            text .= "[OK] Stall clutch-release threshold exceeds pressed threshold`n"
        } else {
            AddValidationWarning(&text, &warningText, &warningCount, "ClutchReleaseThreshold should exceed ClutchThreshold")
        } ; end clutch-release threshold
    } ; end active clutch/engine relationship checks

    if enableBrakeHoldGearReset {
        if brakeResetPercent > brakeActivePercent {
            text .= "[OK] Hard-brake reset threshold exceeds normal brake activation`n"
        } else {
            AddValidationWarning(&text, &warningText, &warningCount, "BrakeResetPercent should exceed BrakeActivePercent")
        } ; end brake reset thresholds
    } ; end brake-hold feature

    if activeProfileName = "SimRig" {
        if enableReverseAssist {
            if engageBrakePercent > brakeActivePercent {
                text .= "[OK] Reverse-assist engagement threshold exceeds normal brake activation`n"
            } else {
                AddValidationWarning(&text, &warningText, &warningCount, "EngageBrakePercent should exceed BrakeActivePercent")
            } ; end reverse-assist thresholds
        } ; end reverse-assist relationship

        if !useCombinedPedals {
            throttleKey := ConfigRuleKey(profilePrefix "Pedals", "ThrottleAxis")
            brakeKey := ConfigRuleKey(profilePrefix "Pedals", "BrakeAxis")
            if resolvedInputBindings.Has(throttleKey) && resolvedInputBindings.Has(brakeKey) {
                if resolvedInputBindings[throttleKey] = resolvedInputBindings[brakeKey] {
                    AddValidationWarning(&text, &warningText, &warningCount, "ThrottleAxis and BrakeAxis resolve to the same input")
                } else {
                    text .= "[OK] Separate throttle and brake axes are distinct`n"
                } ; end separate pedal relationship
            } ; end resolved pedal sources
        } ; end separate-pedals mode

        ; Uniqueness is checked within each mapping group
        mappingGroups := [
            ["H-pattern gear/reverse", "HPattern", ["Gear1Button", "Gear2Button", "Gear3Button", "Gear4Button", "Gear5Button", "Gear6Button", "ReverseButton"]],
            ["Sequential shifter", "Sequential", ["SequentialUpshiftButton", "SequentialDownshiftButton"]],
            ["Paddle synchronization", "Sequential", ["PaddleUpshiftButton", "PaddleDownshiftButton"]]
        ]

        for group in mappingGroups {
            seen := Map()
            for key in group[3] {
                inputKey := ConfigRuleKey(profilePrefix group[2], key)
                if !resolvedInputBindings.Has(inputKey) || resolvedInputBindings[inputKey] = "" {
                    continue
                } ; end inactive/missing input

                binding := resolvedInputBindings[inputKey]
                normalized := StrLower(binding)

                if seen.Has(normalized) {
                    AddValidationWarning(&text, &warningText, &warningCount, group[1] ": " seen[normalized] " and " key " share input [" binding "]")
                } else {
                    seen[normalized] := key
                } ; end duplicate mapping
            } ; end group input loop
        } ; end mapping groups
    } else {
        onKey := ConfigRuleKey(profilePrefix "Activation", "AnalogActivationPercent")
        offKey := ConfigRuleKey(profilePrefix "Activation", "AnalogReleasePercent")
        handOnKey := ConfigRuleKey(profilePrefix "Activation", "AnalogHandbrakeActivationPercent")
        handOffKey := ConfigRuleKey(profilePrefix "Activation", "AnalogHandbrakeReleasePercent")

        for pair in [[onKey, offKey], [handOnKey, handOffKey]] {
            if validatedInts.Has(pair[1]) && validatedInts.Has(pair[2]) {
                if validatedInts[pair[1]] <= validatedInts[pair[2]] {
                    AddValidationWarning(&text, &warningText, &warningCount, "Analog activation threshold must exceed its release threshold")
                } else {
                    text .= "[OK] Analog activation/release hysteresis is valid`n"
                } ; end hysteresis relationship
            } ; end validated threshold pair
        } ; end Gamepad hysteresis pairs
    } ; end profile relationships

    ; Hotkey registration and fixed MW2005-HShifter protocol conflicts
    text .= "`nHotkey Validation:`n`n"
    for result in dynamicHotkeyRegistrationResults {
        switch result.status {
            case "registered":
                text .= "[OK] " result.label " [" result.hotkey "] registered`n"
            case "reserved":
                AddValidationWarning(&text, &warningText, &warningCount, "[Hotkeys] " result.setting " [" result.hotkey "] conflicts with " result.detail "; hotkey not registered")
            case "duplicate":
                AddValidationWarning(&text, &warningText, &warningCount, "Hotkey [" result.hotkey "] assigned to both " result.detail " and " result.label)
            case "failed":
                detail := "[Hotkeys] " result.setting " could not register [" result.hotkey "]"
                if result.detail != "" {
                    detail .= ": " result.detail
                } ; end registration failure reason
                AddValidationWarning(&text, &warningText, &warningCount, detail)
        } ; end hotkey registration status
    } ; end registered hotkeys

    ; Uses only active profile bindings, including resolved role aliases
    text .= "`nProtocol Binding Validation:`n`n"
    for check in configChecks {
        section := check[1]
        key := check[2]

        if section = "Hotkeys" || section = "JoystickDevices" || !RegExMatch(key, "i)(?:Source|Axis|Button|Key)$") {
            continue
        } ; end non-binding entry

        ruleKey := ConfigRuleKey(section, key)

        if !configuredValues.Has(ruleKey) {
            continue
        } ; end unconfigured binding

        binding := resolvedInputBindings.Has(ruleKey) ? resolvedInputBindings[ruleKey] : configuredValues[ruleKey]

        if binding = "" {
            continue
        } ; end disabled binding

        reservedPurpose := GetReservedProtocolConflict(binding)

        if reservedPurpose != "" {
            AddValidationWarning(&text, &warningText, &warningCount, "[" section "] " key " [" binding "] conflicts with " reservedPurpose "; runtime binding disabled")
        } ; end reserved protocol collision
    } ; end active binding checks

    text .= "`nHardware Detection:`n`n"
    for ruleKey, inputName in resolvedInputBindings {
        if inputName = "" || GetReservedProtocolConflict(inputName) != "" {
            continue
        } ; end unused/unsafe binding

        if DetectInputHardware(inputName) {
            text .= "[OK] " ruleKey " detected: " inputName "`n"
        } else {
            AddValidationWarning(&text, &warningText, &warningCount, ruleKey " not detected: " inputName)
        } ; end hardware detection
    } ; end active resolved bindings

    if warningCount = 0 {
        text .= "`nReady."
    } else {
        text .= "`n[WARNING] " warningCount " warning(s):`n" warningText
    } ; end warning summary

    return text
} ; end buildvalidationtext


; ==========================================================================================================================================================
; WriteStartupLogFile(title, compactMessage, validationText)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Writes the timestamped startup summary and validation report beside RealManual. Returns whether file replacement
; succeeded; the caller controls whether logging is enabled.
; ==========================================================================================================================================================
WriteStartupLogFile(title, compactMessage, validationText) {
    logFile := A_ScriptDir "\startup_log.txt"

    log := ""
    log .= "==================================================`n"
    log .= "RealManual Startup Log`n"
    log .= "==================================================`n`n"
    log .= "Generated: " A_Now "`n`n"
    log .= title "`n`n"
    log .= compactMessage "`n`n"
    log .= "Validation:`n`n"
    log .= validationText "`n`n"
    log .= "==================================================`n"
    log .= "End of Log`n"
    log .= "==================================================`n"

    try {
        if FileExist(logFile) {
            FileDelete(logFile)
        }

        FileAppend(log, logFile, "UTF-8")
        return true
    } catch {
        return false
    }
} ; end writestartuplogfile


; ==========================================================================================================================================================
; ShowStartupInfo()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Displays the existing tray notification and the configured temporary status tooltip after validation.
; Builds the active-mode summary and validation report, optionally writes the startup log and displays the startup
; status.
; ==========================================================================================================================================================
ShowStartupInfo() {
    global appName, appVersion, writeStartupLog
    global activeProfileName
    global transmissionIsSequential
    global requireClutch, clutchActsAsNeutral
    global enableStalling

    modeText := transmissionIsSequential ? "Sequential" : "H-Pattern"
    clutchText := requireClutch ? "Enabled" : "Disabled"
    clutchNeutralText := clutchActsAsNeutral ? "Enabled" : "Disabled"
    stallingText := enableStalling ? "Enabled" : "Disabled"

    title := appName " " appVersion " - Config Loaded"

    compactMessage := "Profile: " activeProfileName
    compactMessage .= "`nMode: " modeText
    compactMessage .= "`nClutch Required: " clutchText
    compactMessage .= "`nClutch -> Neutral: " clutchNeutralText
    compactMessage .= "`nStalling: " stallingText

    validationText := BuildValidationText()

    if writeStartupLog {
        WriteStartupLogFile(title, compactMessage, validationText)
    } ; end startup log write

    ShowToolTipMessage(title "`n" compactMessage)
    try TrayTip compactMessage, title, 1
} ; end showstartupinfo


; ==========================================================================================================================================================
; OpenValidationLog(*)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Opens startup_log.txt from the tray menu or reports that it is unavailable.
; ==========================================================================================================================================================
OpenValidationLog(*) {
    logFile := A_ScriptDir "\startup_log.txt"

    if !FileExist(logFile) {
        MsgBox("startup_log.txt was not found.")
        return
    }

    try {
        Run(logFile)
    } catch {
        MsgBox("startup_log.txt could not be opened.")
    }
} ; end openvalidationlog


; ==========================================================================================================================================================
; ShowHotkeyHelp(*)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Displays the current shortcut help and control summary.
; ==========================================================================================================================================================
ShowHotkeyHelp(*) {
    ShowLiveModeStatus("RealManual Hotkeys")
} ; end showhotkeyhelp


; ==========================================================================================================================================================
; SECTION 16: OVERLAY LAYOUT AND STATISTICS
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; IsStatsDisplayActive()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Returns whether at least one statistics category is selected for display.
; ==========================================================================================================================================================
IsStatsDisplayActive() {
    global showShiftStats, showStallStats, showRaceRestartStats

    return showShiftStats
        || showStallStats
        || showRaceRestartStats
} ; end isstatsdisplayactive


; ==========================================================================================================================================================
; GetOverlayX(overlayName)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Determines the horizontal position of the requested overlay using active overlay ordering.
; ==========================================================================================================================================================
GetOverlayX(overlayName) {
    global statsOverlayOrder
    global stopwatchOverlayOrder
    global performanceOverlayOrder, performanceOverlayWidth
    global overlayPrimaryX, overlaySecondaryX

    switch overlayName {
        case "stopwatch":
            order := stopwatchOverlayOrder
        case "stats":
            order := statsOverlayOrder
        case "performance":
            order := performanceOverlayOrder
        default:
            return overlayPrimaryX
    } ; end overlay selection
    if !order {
        return overlayPrimaryX
    } ; end inactive overlay guard

    x := overlayPrimaryX
    slotWidth := overlaySecondaryX - overlayPrimaryX
    if stopwatchOverlayOrder && stopwatchOverlayOrder < order {
        x += slotWidth
    }
    if statsOverlayOrder && statsOverlayOrder < order {
        x += slotWidth
    }
    if performanceOverlayOrder && performanceOverlayOrder < order {
        x += performanceOverlayWidth
    } ; end activation-order placement
    return x
} ; end getoverlayx


; ==========================================================================================================================================================
; ReadStatCount(values, section, key)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads a nonnegative integer from the in-memory statistics map. Missing or invalid counters become zero.
; ==========================================================================================================================================================
ReadStatCount(values, section, key) {
    rawValue := values.Get(StrLower(section "." key), "0")
    return TryParseConfigInt(rawValue, &parsedValue) ? parsedValue : 0
} ; end readstatcount


; ==========================================================================================================================================================
; BuildStatsSnapshot()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Serializes all seven existing statistics fields into one INI-compatible text snapshot.
; The active session remains separate from finalized all-time totals to allow resuming the same PID after a reload.
; ==========================================================================================================================================================
BuildStatsSnapshot() {
    global sessionProcessPid, sessionShiftCount, sessionStallCount, sessionRaceRestartCount, allTimeShiftCount
    global allTimeStallCount, allTimeRaceRestartCount

    return "[Session]`r`n"
        . "ProcessPid=" sessionProcessPid "`r`n"
        . "Shifts=" sessionShiftCount "`r`n"
        . "Stalls=" sessionStallCount "`r`n"
        . "RaceRestarts=" sessionRaceRestartCount "`r`n`r`n"
        . "[AllTime]`r`n"
        . "Shifts=" allTimeShiftCount "`r`n"
        . "Stalls=" allTimeStallCount "`r`n"
        . "RaceRestarts=" allTimeRaceRestartCount "`r`n"
} ; end buildstatssnapshot


; ==========================================================================================================================================================
; SaveStatsSnapshot()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Writes a changed statistics snapshot once, through a temporary file beside stats.txt.
; The original file is not truncated: it is replaced only after the complete snapshot has been written and closed.
; An unchanged snapshot needs no disk I/O. A failed save leaves the previous snapshot marker unchanged for retry.
; Returns true for a successful save or an unchanged snapshot, false if persistence is unavailable or fails.
; ==========================================================================================================================================================

SaveStatsSnapshot() {
    global statsFile, statsPersistenceReady, statsSavedSnapshot

    if !statsPersistenceReady {
        return false
    } ; end unavailable persistence guard

    previousCritical := A_IsCritical
    Critical "On"

    try {
        snapshot := BuildStatsSnapshot()

        if snapshot = statsSavedSnapshot {
            return true
        } ; end unchanged snapshot guard

        temporaryFile := statsFile ".tmp"
        stream := FileOpen(temporaryFile, "w", "UTF-8-RAW")

        try {
            if stream.Write(snapshot) != StrLen(snapshot) {
                throw Error("incomplete statistics snapshot write")
            }
        } finally {
            stream.Close()
        } ; end complete temporary write

        ; replace within the same directory; 0x1 = MOVEFILE_REPLACE_EXISTING
        if !DllCall("Kernel32\MoveFileExW", "Str", temporaryFile, "Str", statsFile, "UInt", 0x1, "Int") {
            throw OSError()
        } ; end replacement guard

        statsSavedSnapshot := snapshot
        return true
    } catch as err {
        OutputDebug("RealManual: statistics save failed: " err.Message)
        ShowToolTipMessage("Statistics save failed; will retry at the next save event")
        return false
    } finally {
        Critical(previousCritical)
    } ; end protected snapshot transaction
} ; end savestatssnapshot


; ==========================================================================================================================================================
; InitializeStats()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads stats.txt once, including legacy INI-formatted files, then loads all counters into memory.
; A missing file starts with zero counters; an unreadable existing file disables saving to avoid overwriting it.
; The canonical saved snapshot allows subsequent lifecycle events to skip unchanged writes.
; ==========================================================================================================================================================
InitializeStats() {
    global statsFile, statsPersistenceReady, statsSavedSnapshot, sessionProcessPid, sessionShiftCount, sessionStallCount
    global sessionRaceRestartCount, allTimeShiftCount, allTimeStallCount, allTimeRaceRestartCount

    values := Map()

    if FileExist(statsFile) {
        try {
            contents := FileRead(statsFile, "UTF-8")
            section := ""

            for line in StrSplit(contents, "`n", "`r") {
                line := Trim(line)

                if RegExMatch(line, "^\[([^\]]+)\]$", &match) {
                    section := match[1]
                } else if section != "" && RegExMatch(line, "^([^=;#]+)=(.*)$", &match) {
                    values[StrLower(section "." Trim(match[1]))] := Trim(match[2])
                } ; end statistics line parsing
            } ; end in-memory file scan
        } catch as err {
            MsgBox("Unable to read stats.txt. Statistics will remain in memory but will not be saved during this run.`n`n" err.Message, "RealManual", "Icon!")
            return
        } ; end existing file protection
    } ; end single file read

    sessionProcessPid := ReadStatCount(values, "Session", "ProcessPid")
    sessionShiftCount := ReadStatCount(values, "Session", "Shifts")
    sessionStallCount := ReadStatCount(values, "Session", "Stalls")
    sessionRaceRestartCount := ReadStatCount(values, "Session", "RaceRestarts")
    allTimeShiftCount := ReadStatCount(values, "AllTime", "Shifts")
    allTimeStallCount := ReadStatCount(values, "AllTime", "Stalls")
    allTimeRaceRestartCount := ReadStatCount(values, "AllTime", "RaceRestarts")

    statsSavedSnapshot := BuildStatsSnapshot()
    statsPersistenceReady := true

    if sessionProcessPid = 0 {
        sessionShiftCount := 0
        sessionStallCount := 0
        sessionRaceRestartCount := 0
    } ; end inactive-session normalization
} ; end initializestats


; ==========================================================================================================================================================
; UpdateStatsDisplay()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Builds or clears the session-statistics tooltip according to tooltip enablement, tracking settings and selected
; categories.
; ==========================================================================================================================================================
UpdateStatsDisplay() {
    global enableToolTips
    global trackShifts, trackStalls, trackRaceRestarts, sessionShiftCount, sessionStallCount, sessionRaceRestartCount
    global showShiftStats, showStallStats, showRaceRestartStats, statsToolTipId
    global overlayY

    if !enableToolTips
        || !IsStatsDisplayActive() {
        ToolTip(
            ,
            ,
            ,
            statsToolTipId
        )

        return
    } ; end display availability guard

    message := "Session Stats"

    if trackShifts && showShiftStats {
        message .=
            "`nShifts: "
            . sessionShiftCount
    } ; end shift line

    if trackStalls && showStallStats {
        message .=
            "`nStalls: "
            . sessionStallCount
    } ; end stall line

    if trackRaceRestarts && showRaceRestartStats {
        message .=
            "`nRace Restarts: "
            . sessionRaceRestartCount
    } ; end race-restart line

    ; Shows statistics overlay
    ToolTip(
        message,
        GetOverlayX("stats"),
        overlayY,
        statsToolTipId
    )
} ; end updatestatsdisplay


; ==========================================================================================================================================================
; FinalizeStatsSession(persist := true)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Transfers active session counters into all-time totals exactly once and clears session ownership.
; Normally saves the complete snapshot at NFSMW exit or PID replacement. During RealManual exit, the caller can
; defer this save until after finalization. Failed saves retain the updated in-memory totals for a later retry.
; ==========================================================================================================================================================
FinalizeStatsSession(persist := true) {
    global sessionProcessPid, sessionShiftCount, sessionStallCount, sessionRaceRestartCount, allTimeShiftCount
    global allTimeStallCount, allTimeRaceRestartCount

    if sessionProcessPid = 0 {
        return false
    } ; end inactive-session guard

    allTimeShiftCount += sessionShiftCount
    allTimeStallCount += sessionStallCount
    allTimeRaceRestartCount += sessionRaceRestartCount

    sessionProcessPid := 0
    sessionShiftCount := 0
    sessionStallCount := 0
    sessionRaceRestartCount := 0

    if persist {
        SaveStatsSnapshot()
    } ; end session-end persistence

    UpdateStatsDisplay()
    return true
} ; end finalizestatssession


; ==========================================================================================================================================================
; StartStatsSession(processPid)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Starts a new PID-owned statistics session in memory with zero counters. No disk write occurs.
; ==========================================================================================================================================================
StartStatsSession(processPid) {
    global sessionProcessPid, sessionShiftCount, sessionStallCount, sessionRaceRestartCount, statsLastGear

    if processPid <= 0 {
        return false
    } ; end invalid PID guard

    sessionProcessPid := processPid
    sessionShiftCount := 0
    sessionStallCount := 0
    sessionRaceRestartCount := 0
    statsLastGear := 1

    UpdateStatsDisplay()
    return true
} ; end startstatssession


; ==========================================================================================================================================================
; SynchronizeStatsSession(processPid)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Resumes a matching PID, finalizes and saves a different/ended session, or starts a new in-memory session.
; The ownership transition is protected against interruption by other AHK hotkey or timer threads.
; ==========================================================================================================================================================
SynchronizeStatsSession(processPid) {
    global sessionProcessPid

    previousCritical := A_IsCritical
    Critical "On"

    try {
        if processPid = sessionProcessPid {
            return
        } ; end already-synchronized guard

        if sessionProcessPid != 0 {
            FinalizeStatsSession()
        } ; end previous-session finalization

        if processPid {
            StartStatsSession(processPid)
        } ; end new-session start
    } finally {
        Critical(previousCritical)
    } ; end session ownership transaction
} ; end synchronizestatssession


; ==========================================================================================================================================================
; ApplyStatisticsStartupOptions()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Applies the explicit one-time all-time reset and persists it immediately.
; Only clears the INI request after the statistics snapshot has been saved successfully.
; ==========================================================================================================================================================
ApplyStatisticsStartupOptions() {
    global configFile
    global clearAllTimeOnStartup, statsPersistenceReady, allTimeShiftCount, allTimeStallCount, allTimeRaceRestartCount

    if !clearAllTimeOnStartup || !statsPersistenceReady {
        return
    } ; end no-clear guard

    allTimeShiftCount := 0
    allTimeStallCount := 0
    allTimeRaceRestartCount := 0

    if SaveStatsSnapshot() {
        try {
            IniWrite("0", configFile, "Statistics", "ClearAllTimeOnStartup")
        }
    } ; end successful reset persistence
} ; end applystatisticsstartupoptions


; ==========================================================================================================================================================
; RecordShift(targetGear)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Updates the statistics gear baseline and records an accepted gear change when tracking is enabled. Duplicate gear
; values do not increment the count; deferred selections may be counted when accepted. Counts stay in memory.
; ==========================================================================================================================================================
RecordShift(targetGear) {
    global trackShifts, sessionProcessPid, sessionShiftCount, statsLastGear

    if targetGear = statsLastGear {
        return
    } ; end unchanged gear guard

    statsLastGear := targetGear

    if !trackShifts || sessionProcessPid = 0 {
        return
    } ; end tracking feature guard

    sessionShiftCount++

    if IsStatsDisplayActive() {
        UpdateStatsDisplay()
    } ; end overlay availability
} ; end recordshift


; ==========================================================================================================================================================
; RecordStall()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Records a simulated stall in the active session when tracking is enabled and updates the visible overlay when
; active. Counts stay in memory until a persistence event.
; ==========================================================================================================================================================
RecordStall() {
    global trackStalls, sessionProcessPid, sessionStallCount

    if !trackStalls || sessionProcessPid = 0 {
        return
    } ; end tracking feature guard

    sessionStallCount++

    if IsStatsDisplayActive() {
        UpdateStatsDisplay()
    } ; end overlay availability
} ; end recordstall


; ==========================================================================================================================================================
; RecordRaceRestart(*)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Records a manually marked race restart in memory when tracking is enabled.
; ==========================================================================================================================================================
RecordRaceRestart(*) {
    global trackRaceRestarts, sessionProcessPid, sessionRaceRestartCount

    if !trackRaceRestarts || sessionProcessPid = 0 || ProcessExist("speed.exe") != sessionProcessPid {
        return
    } ; end tracking feature guard

    sessionRaceRestartCount++

    if IsStatsDisplayActive() {
        UpdateStatsDisplay()
    } ; end overlay availability
} ; end recordracerestart


; ==========================================================================================================================================================
; ToggleStatsDisplay(statName)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Toggles one statistics category and updates shared overlay placement.
; ==========================================================================================================================================================
ToggleStatsDisplay(statName) {
    global trackShifts, trackStalls, trackRaceRestarts, showShiftStats, showStallStats, showRaceRestartStats
    global statsOverlayOrder
    global stopwatchStarted
    global overlayActivationCounter

    wasActive := IsStatsDisplayActive()

    ; Toggle requested statistic
    switch statName {
        case "shifts":
            if !trackShifts {
                return
            }

            showShiftStats := !showShiftStats

        case "stalls":
            if !trackStalls {
                return
            }

            showStallStats := !showStallStats

        case "restarts":
            if !trackRaceRestarts {
                return
            }

            showRaceRestartStats := !showRaceRestartStats

        default:
            return
    } ; end statistic selection

    isActive := IsStatsDisplayActive()

    ; Statistics overlay became visible
    if !wasActive && isActive {
        overlayActivationCounter++
        statsOverlayOrder := overlayActivationCounter
    } ; end stats activation

    ; Statistics overlay became hidden
    if wasActive && !isActive {
        statsOverlayOrder := 0
    } ; end stats deactivation

    UpdateStatsDisplay()

    if stopwatchStarted {
        UpdateStopwatchDisplay()
    } ; end stopwatch layout refresh
    RenderPerformanceDisplay()
} ; end togglestatsdisplay


; ==========================================================================================================================================================
; SECTION 17: STOPWATCH
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; FormatStopwatchTime(totalMs)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Formats elapsed milliseconds into the stopwatch display format.
; ==========================================================================================================================================================
FormatStopwatchTime(totalMs) {
    totalMs := Max(0, Floor(totalMs))

    hours := Floor(totalMs / 3600000)
    remainingMs := Mod(totalMs, 3600000)

    minutes := Floor(remainingMs / 60000)
    remainingMs := Mod(remainingMs, 60000)

    seconds := Floor(remainingMs / 1000)
    milliseconds := Mod(remainingMs, 1000)

    if hours > 0 {
        return Format("{:02}:{:02}:{:02}.{:03}", hours, minutes, seconds, milliseconds)
    }

    return Format("{:02}:{:02}.{:03}", minutes, seconds, milliseconds)
} ; end formatstopwatchtime


; ==========================================================================================================================================================
; GetStopwatchElapsedMs()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Returns accumulated elapsed milliseconds plus the current running segment when applicable.
; ==========================================================================================================================================================
GetStopwatchElapsedMs() {
    global stopwatchStarted, stopwatchRunning, stopwatchStartTime, stopwatchAccumulatedMs

    if !stopwatchStarted {
        return 0
    }

    elapsedMs := stopwatchAccumulatedMs

    if stopwatchRunning {
        elapsedMs += A_TickCount - stopwatchStartTime
    }

    return elapsedMs
} ; end getstopwatchelapsedms


; ==========================================================================================================================================================
; UpdateStopwatchDisplay()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Refreshes or clears the stopwatch overlay and formats the visible lap history.
; ==========================================================================================================================================================
UpdateStopwatchDisplay() {
    global enableToolTips
    global stopwatchStarted, stopwatchRunning, stopwatchLaps, stopwatchToolTipId
    global overlayY

    if !enableToolTips {
        ToolTip(
            ,
            ,
            ,
            stopwatchToolTipId
        )

        return
    } ; end tooltip feature guard

    if !stopwatchStarted {
        ToolTip(
            ,
            ,
            ,
            stopwatchToolTipId
        )

        return
    } ; end stopwatch-state guard

    message := "Stopwatch"

    for lapNumber, lapTime in stopwatchLaps {
        message .=
            "`n"
            . lapNumber
            . ". "
            . FormatStopwatchTime(lapTime)
    } ; end completed-lap loop

    currentNumber := stopwatchLaps.Length + 1
    currentTime := GetStopwatchElapsedMs()

    if stopwatchRunning {
        message .=
            "`n"
            . currentNumber
            . ". "
            . FormatStopwatchTime(currentTime)
            . "  [RUNNING]"
    } else {
        message .=
            "`n"
            . currentNumber
            . ". "
            . FormatStopwatchTime(currentTime)
            . "  [PAUSED]"
    } ; end current stopwatch state

    ToolTip(
        message,
        GetOverlayX("stopwatch"),
        overlayY,
        stopwatchToolTipId
    )
} ; end updatestopwatchdisplay


; ==========================================================================================================================================================
; ToggleStopwatch(*)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Starts, pauses or resumes the stopwatch while preserving accumulated time and lap history.
; ==========================================================================================================================================================
ToggleStopwatch(*) {
    global stopwatchRefreshMs, stopwatchStarted, stopwatchRunning, stopwatchStartTime, stopwatchAccumulatedMs
    global stopwatchOverlayOrder
    global overlayActivationCounter

    ; Initial start
    if !stopwatchStarted {
        stopwatchStarted := true
        stopwatchRunning := true
        stopwatchStartTime := A_TickCount
        stopwatchAccumulatedMs := 0
        overlayActivationCounter++
        stopwatchOverlayOrder := overlayActivationCounter

        UpdateStopwatchDisplay()

        if IsStatsDisplayActive() {
            UpdateStatsDisplay()
        }

        RenderPerformanceDisplay()
        SetTimer(UpdateStopwatchDisplay, Max(20, stopwatchRefreshMs))

        return
    } ; end initial start

    ; Pause
    if stopwatchRunning {
        stopwatchAccumulatedMs += A_TickCount - stopwatchStartTime
        stopwatchRunning := false

        SetTimer(UpdateStopwatchDisplay, 0)

        UpdateStopwatchDisplay()

        return
    } ; end pause

    ; Resume
    stopwatchRunning := true
    stopwatchStartTime := A_TickCount

    UpdateStopwatchDisplay()

    SetTimer(UpdateStopwatchDisplay, Max(20, stopwatchRefreshMs))
} ; end togglestopwatch


; ==========================================================================================================================================================
; LapStopwatch(*)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Records a lap using the current elapsed time when the stopwatch permits it.
; ==========================================================================================================================================================
LapStopwatch(*) {
    global stopwatchRefreshMs, stopwatchMaxLines, stopwatchStarted, stopwatchRunning, stopwatchStartTime
    global stopwatchAccumulatedMs, stopwatchLaps

    if !stopwatchStarted {
        return
    } ; end not-started guard

    maxLines := Max(1, stopwatchMaxLines)

    if stopwatchLaps.Length >= maxLines - 1 {
        ShowToolTipMessage("Stopwatch lap limit reached")
        return
    } ; end lap limit

    currentTime := GetStopwatchElapsedMs()
    stopwatchLaps.Push(currentTime)

    stopwatchAccumulatedMs := 0
    stopwatchStartTime := A_TickCount
    stopwatchRunning := true

    UpdateStopwatchDisplay()
    SetTimer(UpdateStopwatchDisplay, Max(20, stopwatchRefreshMs))
} ; end lapstopwatch


; ==========================================================================================================================================================
; ClearStopwatch(*)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Resets elapsed time, laps and display state, and stops stopwatch refresh scheduling.
; ==========================================================================================================================================================
ClearStopwatch(*) {
    global stopwatchStarted, stopwatchRunning, stopwatchStartTime, stopwatchAccumulatedMs, stopwatchLaps
    global stopwatchToolTipId, stopwatchOverlayOrder

    ; Stops stopwatch refresh timer
    SetTimer(UpdateStopwatchDisplay, 0)

    ; Resets stopwatch state
    stopwatchStarted := false
    stopwatchRunning := false
    stopwatchStartTime := 0
    stopwatchAccumulatedMs := 0
    stopwatchLaps := []

    ; Removes from shared overlay layout
    stopwatchOverlayOrder := 0

    ; Clears stopwatch tooltip
    ToolTip(
        ,
        ,
        ,
        stopwatchToolTipId
    )

    ; Reposition remaining statistics overlay
    if IsStatsDisplayActive() {
        UpdateStatsDisplay()
    }
    RenderPerformanceDisplay()
} ; end clearstopwatch


; ==========================================================================================================================================================
; SECTION 18: PERFORMANCE OVERLAY AND CAPTURE UTILITIES
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; ReadProcessPerformance(&previous)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Samples only this AHK process through Win32 APIs.
; Returns available counters in their displayed units. No WMI, external commands or persistent handles.
; ==========================================================================================================================================================
ReadProcessPerformance(&previous) {
    result := Map()
    now := DllCall("Kernel32\GetTickCount64", "UInt64")
    process := DllCall("Kernel32\GetCurrentProcess", "Ptr")
    current := {at: now, cpu: -1, readBytes: -1, writeBytes: -1}
    elapsed := IsObject(previous) ? now - previous.at : 0

    ; cpu time is the sum of all process threads, in 100 ns units.
    try {
        times := Buffer(32, 0)
        if DllCall("Kernel32\GetProcessTimes", "Ptr", process, "Ptr", times.Ptr,
            "Ptr", times.Ptr + 8, "Ptr", times.Ptr + 16, "Ptr", times.Ptr + 24, "Int") {
            current.cpu := NumGet(times, 16, "UInt64") + NumGet(times, 24, "UInt64")
            if elapsed > 0 && previous.cpu >= 0 && current.cpu >= previous.cpu {
                corePercent := (current.cpu - previous.cpu) / (elapsed * 100.0)
                result["process CPU core (%)"] := corePercent
                processors := DllCall("Kernel32\GetActiveProcessorCount", "UShort", 0xFFFF, "UInt")
                if processors {
                    result["process CPU total (%)"] := corePercent / processors
                }
            }
        }
    } catch {
        ; unavailable CPU counters are omitted, never displayed as zero
    } ; end CPU sampling

    ; process_memory_counters_ex: two DWORDs followed by nine pointer-sized fields.
    try {
        memory := Buffer(8 + 9 * A_PtrSize, 0)
        NumPut("UInt", memory.Size, memory, 0)
        if DllCall("Kernel32\K32GetProcessMemoryInfo", "Ptr", process, "Ptr", memory.Ptr, "UInt", memory.Size, "Int") {
            result["process working set (MiB)"] := NumGet(memory, 8 + A_PtrSize, "UPtr") / 1048576.0
        }
    } catch {
    } ; end memory sampling

    ; io_counters has six ULONGLONG fields; these count process transfers.
    try {
        io := Buffer(48, 0)
        if DllCall("Kernel32\GetProcessIoCounters", "Ptr", process, "Ptr", io.Ptr, "Int") {
            current.readBytes := NumGet(io, 24, "UInt64")
            current.writeBytes := NumGet(io, 32, "UInt64")
            if elapsed > 0 && previous.readBytes >= 0 && previous.writeBytes >= 0
                && current.readBytes >= previous.readBytes && current.writeBytes >= previous.writeBytes {
                result["process read (KiB/s)"] := (current.readBytes - previous.readBytes) * 1000.0 / (elapsed * 1024.0)
                result["process write (KiB/s)"] := (current.writeBytes - previous.writeBytes) * 1000.0 / (elapsed * 1024.0)
            }
        }
    } catch {
        ; omit unavailable I/O counters
    } ; end I/O sampling

    previous := current
    return result
} ; end readprocessperformance


; ==========================================================================================================================================================
; FormatPerformanceResource(resources, name)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Formats an available process counter, or explicitly marks it unavailable.
; ==========================================================================================================================================================
FormatPerformanceResource(resources, name) {
    return resources.Has(name) ? Format("{:.2f}", resources[name]) : "--"
} ; end formatperformanceresource


; ==========================================================================================================================================================
; RenderPerformanceDisplay()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Repositions the cached performance tooltip without sampling process counters.
; ==========================================================================================================================================================
RenderPerformanceDisplay() {
    global enableToolTips
    global performanceDisplayEnabled, performanceDisplayText, performanceToolTipId
    global overlayY

    if !performanceDisplayEnabled {
        return
    }
    if !enableToolTips || !WinActive("ahk_exe speed.exe") {
        ToolTip(,,, performanceToolTipId)
        return
    }
    ToolTip(performanceDisplayText, GetOverlayX("performance"), overlayY, performanceToolTipId)
} ; end renderperformancedisplay


; ==========================================================================================================================================================
; RefreshPerformanceDisplay()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; One-second optional process resource sampling and display timer.
; Focus loss hides the panel and resets rate baselines.
; ==========================================================================================================================================================
RefreshPerformanceDisplay() {
    global performanceDisplayEnabled, performanceProcessState, performanceDisplayText

    previousCritical := A_IsCritical
    Critical "On"
    try {
        if !performanceDisplayEnabled {
            return
        }
        if !WinActive("ahk_exe speed.exe") {
            performanceProcessState := 0
            RenderPerformanceDisplay()
            return
        } ; end focus guard

        resources := ReadProcessPerformance(&performanceProcessState)
        message := "RealManual Performance`nCPU total: " FormatPerformanceResource(resources, "process CPU total (%)") "%"
        message .= "`nCPU core equiv: " FormatPerformanceResource(resources, "process CPU core (%)") "%"
        message .= "`nRAM usage: " FormatPerformanceResource(resources, "process working set (MiB)") " MiB"
        message .= "`nI/O R/W: " FormatPerformanceResource(resources, "process read (KiB/s)") " / " FormatPerformanceResource(resources, "process write (KiB/s)") " KiB/s"
        performanceDisplayText := message
        RenderPerformanceDisplay()
    } finally {
        Critical(previousCritical)
    } ; end protected display refresh
} ; end refreshperformancedisplay


; ==========================================================================================================================================================
; TogglePerformanceDisplay(*)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Enables or disables the process resource overlay and its refresh timer. No scheduler instrumentation.
; ==========================================================================================================================================================
TogglePerformanceDisplay(*) {
    global enableToolTips
    global stopwatchStarted
    global performanceDisplayEnabled, performanceProcessState, performanceDisplayText, performanceToolTipId
    global performanceOverlayOrder
    global overlayActivationCounter

    previousCritical := A_IsCritical
    Critical "On"
    try {
        if performanceDisplayEnabled {
            performanceDisplayEnabled := false
            performanceProcessState := 0
            performanceOverlayOrder := 0
            SetTimer(RefreshPerformanceDisplay, 0)
            ToolTip(,,, performanceToolTipId)
        } else {
            if !enableToolTips {
                return
            }
            performanceProcessState := 0
            overlayActivationCounter++
            performanceOverlayOrder := overlayActivationCounter
            performanceDisplayEnabled := true
            RefreshPerformanceDisplay()
            SetTimer(RefreshPerformanceDisplay, 1000)
        } ; end toggle

        UpdateStatsDisplay()
        if stopwatchStarted {
            UpdateStopwatchDisplay()
        }
    } finally {
        Critical(previousCritical)
    } ; end protected overlay change
} ; end toggleperformancedisplay


; ==========================================================================================================================================================
; SaveNvidiaInstantReplay(*)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Sends the fixed NVIDIA Alt+F10 Instant Replay shortcut.
; ==========================================================================================================================================================
SaveNvidiaInstantReplay(*) {
    SendEvent "!{F10}"
} ; end savenvidiainstantreplay


; ==========================================================================================================================================================
; CaptureNvidiaScreenshot(*)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Sends the fixed NVIDIA Alt+F1 screenshot shortcut.
; ==========================================================================================================================================================
CaptureNvidiaScreenshot(*) {
    SendEvent "!{F1}"
} ; end capturenvidiascreenshot


; ==========================================================================================================================================================
; SECTION 19: GAMEPLAY TRANSACTIONS AND TIMED OUTPUT
; ==========================================================================================================================================================


; custom exception type used to unwind cancelled gameplay transactions
; without treating intentional cancellation as a runtime failure
class GameplayCancelled extends Error {
} ; end gameplaycancelled


; ==========================================================================================================================================================
; IsNFSFocused()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Returns whether speed.exe is the active foreground window.
; ==========================================================================================================================================================
IsNFSFocused() {
    return WinActive("ahk_exe speed.exe")
} ; end isnfsfocused


; ==========================================================================================================================================================
; RunGameplayTransaction(action, args*)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Runs one external gameplay callback under a fresh scoped generation, PID and focused window. Normal state changes
; are protected by Critical; timed output returns to the caller and is completed by the scheduler.
; Nested timer/hotkey callbacks own their own contexts and restore the suspended context on return. Cancellation
; unwinds the entire obsolete call chain without running its ordinary failure or statistics commit branches.
; Unexpected errors still propagate. Returns the callback result, or false on cancellation.
; ==========================================================================================================================================================
RunGameplayTransaction(action, args*) {
    global nfsProcessPid
    global gameplayGeneration, activeGameplayTransaction

    previousCritical := A_IsCritical
    Critical "On"
    previousTransaction := activeGameplayTransaction
    try {
        activeGameplayTransaction := {generation: gameplayGeneration, pid: nfsProcessPid,
            window: WinActive("ahk_exe speed.exe"), selectorCheckpoint: 0, engineTransition: false}
        return action.Call(args*)
    } catch GameplayCancelled {
        return false
    } finally {
        activeGameplayTransaction := previousTransaction
        Critical(previousCritical)
    } ; end callback ownership
} ; end rungameplaytransaction


; ==========================================================================================================================================================
; GameplayOutputKeyId(keyName)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Identifies synthetic keys conservatively by virtual-key identity, then scan code, then case-insensitive name.
; Keys sharing a virtual key cannot steal each other's hold, even if their configured names differ.
; ==========================================================================================================================================================
GameplayOutputKeyId(keyName) {
    try {
        vk := GetKeyVK(keyName)
        if vk {
            return "vk:" vk
        }
        sc := GetKeySC(keyName)
        if sc {
            return "sc:" sc
        }
    }
    return StrLower(keyName)
} ; end gameplayoutputkeyid


; ==========================================================================================================================================================
; IsGameplayOutputAuthorized(transaction)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Checks current output ownership and fresh process/focus authority. A successful gear pulse is not game feedback.
; The tracked PID must agree with the actual process and the active HWND must belong to that PID.
; ==========================================================================================================================================================
IsGameplayOutputAuthorized(transaction) {
    global scriptPaused, nfsProcessPid
    global gameplayGeneration

    if !IsObject(transaction) || transaction.generation != gameplayGeneration
        || scriptPaused || !transaction.pid || transaction.pid != nfsProcessPid
        || ProcessExist("speed.exe") != transaction.pid
        || !transaction.window || WinActive("ahk_exe speed.exe") != transaction.window {
        return false
    }

    try {
        return WinGetPID("ahk_id " transaction.window) = transaction.pid
    } catch {
        return false ; the captured window may have disappeared
    }
} ; end isgameplayoutputauthorized


; ==========================================================================================================================================================
; TrySetOutputKeyState(keyName, pressed)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Sends a key-down or key-up event for a configured output; returns whether the operation succeeded.
; ==========================================================================================================================================================
TrySetOutputKeyState(keyName, pressed) {
    global activeGameplayTransaction, activeTimedPulse

    if IsObject(activeTimedPulse) && GameplayOutputKeyId(keyName) = activeTimedPulse.keyId {
        return false ; only the timed owner can release or reuse its key
    }

    if pressed && !IsGameplayOutputAuthorized(activeGameplayTransaction) {
        return false
    }

    if keyName = "" {
        return false
    } ; end blank output guard

    try {
        if pressed {
            SendEvent "{" keyName " down}"
        } else {
            SendEvent "{" keyName " up}"
        }

        return true
    } catch {
        if pressed {
            try {
                SendEvent "{" keyName " up}"
            }
        }

        return false
    } ; end protected output-state change
} ; end trysetoutputkeystate


; ==========================================================================================================================================================
; RestoreProvisionalSelector(transaction)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Restores only the H-pattern controller's provisional pre-command selector state. Called by the cancelling
; owner before newer state is changed; successful output clears the checkpoint. No deferred sequential intent
; or recorded statistics is restored or erased here.
; ==========================================================================================================================================================
RestoreProvisionalSelector(transaction) {
    global gearOverride, lastHPatternSelectedGear
    global lastClutchPressed, clutchNeutralSent, clutchStartGear
    global paddleTargetGear
    global reverseCommandLatched

    checkpoint := transaction.selectorCheckpoint
    if !IsObject(checkpoint) {
        return
    }

    lastHPatternSelectedGear := checkpoint.position
    gearOverride := checkpoint.override
    paddleTargetGear := checkpoint.paddle
    clutchStartGear := checkpoint.clutchStart
    reverseCommandLatched := checkpoint.reverseLatch
    lastClutchPressed := checkpoint.clutchPressed
    clutchNeutralSent := checkpoint.neutralSent
    transaction.selectorCheckpoint := 0
} ; end restoreprovisionalselector


; ==========================================================================================================================================================
; ReleaseHeldOutputsQuietly()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Releases tracked handbrake and reverse-assist outputs and both reverse-routing signals. F21 is intentionally
; retained while the engine is off; reset/exit/restart own its release. Failed releases remain in their caches.
; ==========================================================================================================================================================
ReleaseHeldOutputsQuietly() {
    global handbrakeKey
    global handbrakeHeld

    if handbrakeHeld {
        if TrySetOutputKeyState(handbrakeKey, false) {
            handbrakeHeld := false
        }
    } ; end handbrake release

    ReleaseReverseAssistQuietly()
    ForceReleaseReversePedalSignals()
} ; end releaseheldoutputsquietly


; ==========================================================================================================================================================
; OutputClockMs()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Monotonic high-resolution Windows performance-counter time in milliseconds.
; ==========================================================================================================================================================
OutputClockMs() {
    static frequency := 0
    if !frequency {
        DllCall("QueryPerformanceFrequency", "Int64*", &frequency)
    }
    counter := 0
    DllCall("QueryPerformanceCounter", "Int64*", &counter)
    return counter * 1000.0 / frequency
} ; end outputclockms


; ==========================================================================================================================================================
; ReleaseTimedPulse(pulse, keepOwner := false)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Releases only the current pulse owner. A failed key-up retains ownership for retry; a stale caller cannot release
; another pulse. keepOwner retains an already-released owner until the post-up authority check.
; The watchdog is enabled only while a pulse or failed release is outstanding. Caller is critical.
; ==========================================================================================================================================================
ReleaseTimedPulse(pulse, keepOwner := false) {
    global activeTimedPulse

    if !IsObject(activeTimedPulse) || activeTimedPulse != pulse {
        return false
    }

    if !pulse.released {
        try {
            SendEvent "{" pulse.key " up}"
            pulse.released := true
        } catch {
            return false
        }
    } ; end physical release

    if keepOwner {
        return true ; retain ownership until final authorization succeeds
    }

    activeTimedPulse := 0
    SetTimer(WatchGameplayPulse, 0) ; callback is defined with the independent handbrake handler
    return true
} ; end releasetimedpulse


; ==========================================================================================================================================================
; CancelGameplayTransaction(rebase := true)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Invalidates older gameplay work and releases the interrupted pulse before newer work can issue output. Restores
; only provisional H-pattern selector history captured before a cancelled gear command, never accepted sequential
; intent or completed statistics. A cancelled down event cannot be undone; the next active scan reconciles the
; last completed gear (with H-pattern reverse safety checks) unless a newer successful command supersedes it.
; rebase=true adopts the generation for the currently executing authorized lifecycle operation without changing
; its captured PID or HWND; false leaves the suspended owner invalid.
; ==========================================================================================================================================================
CancelGameplayTransaction(rebase := true) {
    global gameplayGeneration, activeGameplayTransaction, activeTimedPulse
    global engineStalled, engineOffSignalHeld

    gameplayGeneration++
    InvalidateInputSnapshots()
    UpdateEngineOffInputToolTip(0, true)

    if IsObject(activeTimedPulse) {
        pulse := activeTimedPulse
        if !pulse.cancelled {
            pulse.cancelled := true
            if pulse.gear {
                RestoreProvisionalSelector(pulse.owner)
            } ; end provisional selector rollback
        } ; end first cancellation
        ReleaseTimedPulse(pulse)
    } ; end timed hold cancellation

    if !engineStalled && engineOffSignalHeld != 0 {
        SetEngineOffPedalGate(false) ; discard provisional shutdown inhibition
    } ; end cancelled engine-off transition

    if rebase && IsObject(activeGameplayTransaction) {
        activeGameplayTransaction.generation := gameplayGeneration
        activeGameplayTransaction.selectorCheckpoint := 0
    } ; end current lifecycle ownership
} ; end cancelgameplaytransaction


; ==========================================================================================================================================================
; AssertGameplayOutputContext(transaction)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Aborts obsolete work before a timed output or after an interruptible wait. For a newly observed focus/process
; loss, releases continuous outputs and schedules edge cleanup; a generation mismatch is already handled by the
; newer owner and must not release its keys or change its state.
; ==========================================================================================================================================================
AssertGameplayOutputContext(transaction) {
    global gameplayGeneration, gameplayFocusCleanupPending

    if !IsObject(transaction) || transaction.generation != gameplayGeneration {
        throw GameplayCancelled("gameplay transaction superseded")
    }

    if !IsGameplayOutputAuthorized(transaction) {
        RestoreProvisionalSelector(transaction)
        CancelGameplayTransaction(false)
        gameplayFocusCleanupPending := true
        ReleaseHeldOutputsQuietly()
        throw GameplayCancelled("gameplay output authority lost")
    } ; end fresh output authorization
} ; end assertgameplayoutputcontext


; ==========================================================================================================================================================
; StartTimedPulseHold(pulse)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Starts key-down only after any routing preparation deadline. A failed send is treated as potentially emitted.
; Caller owns the pulse; release/cancellation retain the existing exclusive ownership contract.
; ==========================================================================================================================================================
StartTimedPulseHold(pulse) {
    global activeTimedPulse

    AssertGameplayOutputContext(pulse.owner)
    pulse.waitingForRouting := false
    pulse.released := false ; an attempted key-down may reach the game even on failure
    try {
        SendEvent "{" pulse.key " down}"
        pulse.deadline := OutputClockMs() + pulse.holdMs ; preserve the full configured key hold
        return true
    } catch {
        pulse.cancelled := true
        ReleaseTimedPulse(pulse)
        if IsObject(activeTimedPulse) {
            SetTimer(WatchGameplayPulse, 10)
        }
        return false
    } ; end protected key-down
} ; end starttimedpulsehold


; ==========================================================================================================================================================
; WatchGameplayPulse()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Single active-output pump for scheduled gear commands, engine effects and failed releases.
; Validates ownership before key-up and completion; executes continuations under the original transaction scope.
; Services handbrake and the engine-off input tooltip with fresh input while scheduled output is pending. No idle timer.
; Continuations may acquire the next pulse in a multi-step operation. Timer granularity is OS-dependent.
; ==========================================================================================================================================================
WatchGameplayPulse() {
    global profileSwitchInProgress
    global activeGameplayTransaction, activeTimedPulse, gameplayFocusCleanupPending

    previousCritical := A_IsCritical
    Critical "On"
    previousTransaction := activeGameplayTransaction
    try {
        if !IsObject(activeTimedPulse) {
            SetTimer(WatchGameplayPulse, 0)
            return
        }

        pulse := activeTimedPulse
        if pulse.cancelled {
            ReleaseTimedPulse(pulse)
            return
        }

        if !IsGameplayOutputAuthorized(pulse.owner) {
            CancelGameplayTransaction(false)
            gameplayFocusCleanupPending := true
            ReleaseHeldOutputsQuietly()
            return
        }

        activeGameplayTransaction := pulse.owner ; restore captured authority even after the initiating callback returned
        if IsObject(pulse.completion) && OutputClockMs() >= pulse.deadline {
            if pulse.waitingForRouting {
                if !StartTimedPulseHold(pulse) {
                    ShowToolTipMessage("Gear command failed: cannot send neutral")
                }
                return ; begin the configured hold only after the routing-settle phase
            }
            if !ReleaseTimedPulse(pulse, true) {
                CancelGameplayTransaction(false) ; abandon pulse; retry release through the existing ownership path
                ShowToolTipMessage(pulse.gear ? "Gear command cancelled: key release failed" : "Engine effect cancelled: key release failed")
                return
            }
            AssertGameplayOutputContext(pulse.owner)
            ReleaseTimedPulse(pulse) ; relinquish ownership before invoking the continuation
            pulse.completion.Call() ; successful output only; no callback on cancellation or failed key-up
            return
        } ; end deadline-driven completion

        if pulse.serviceHandbrake && !profileSwitchInProgress {
            HandleHandbrake()
            UpdateEngineOffInputToolTip()
        } ; end independent engine-effect servicing
    } catch GameplayCancelled {
        return ; the authority assertion has already performed cancellation/cleanup
    } finally {
        activeGameplayTransaction := previousTransaction
        Critical(previousCritical)
    } ; end watchdog ownership
} ; end watchgameplaypulse


; ==========================================================================================================================================================
; BeginTimedPulse(keyName, holdMs, gearCommand, serviceHandbrake, completion, prepareDefault := false)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Acquires the single timed-output owner and emits key-down. A completion function is mandatory.
; Returns a pulse object or zero; only the pump can complete the timed output.
; Optional routing preparation reserves the slot before key-down; the same pump owns both deadlines.
; The settle interval is a best-effort ordering margin.
; No queue: callers must not treat acquisition as completed output.
; ==========================================================================================================================================================
BeginTimedPulse(keyName, holdMs, gearCommand, serviceHandbrake, completion, prepareDefault := false) {
    global reverseKey, handbrakeKey, activeGameplayTransaction, activeTimedPulse, gearOutputUncertain
    global reverseAssistHeld
    global handbrakeHeld

    transaction := activeGameplayTransaction
    AssertGameplayOutputContext(transaction)

    if keyName = "" || !IsObject(completion) {
        return 0
    }

    if IsObject(activeTimedPulse) {
        if !activeTimedPulse.cancelled || !ReleaseTimedPulse(activeTimedPulse) {
            return 0
        }
    } ; end unresolved owner guard

    keyId := GameplayOutputKeyId(keyName)
    if (handbrakeHeld && keyId = GameplayOutputKeyId(handbrakeKey))
        || (reverseAssistHeld && keyId = GameplayOutputKeyId(reverseKey)) {
        return 0 ; do not steal a continuous output's hold
    }

    pulse := {owner: transaction, key: keyName, keyId: keyId, gear: gearCommand,
        cancelled: false, released: true, serviceHandbrake: serviceHandbrake,
        completion: completion, deadline: 0, holdMs: holdMs, waitingForRouting: prepareDefault}
    activeTimedPulse := pulse
    if gearCommand {
        gearOutputUncertain := true ; routing or an attempted gear send may affect the game's gear
    }

    if prepareDefault {
        if !SetReversePedalState("Default") {
            pulse.cancelled := true
            ReleaseTimedPulse(pulse) ; no gear key was pressed
            return 0
        }
        pulse.deadline := OutputClockMs() + 30 ; allow Gremlin's 20 ms refresh to publish Default before N
    } else if !StartTimedPulseHold(pulse) {
        return 0
    } ; end routing preparation or immediate key-down

    SetTimer(WatchGameplayPulse, 10)
    return pulse
} ; end begintimedpulse


; ==========================================================================================================================================================
; SECTION 20: SHARED TRANSMISSION STATE AND GEAR OUTPUT
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; ClearEdgeInputState()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Clears sequential, paddle and reverse-latch input history without cancelling accepted gear transactions.
; ==========================================================================================================================================================
ClearEdgeInputState() {
    global lastUpshiftPressed, lastDownshiftPressed
    global paddleSyncArmed, lastPaddleUpshiftPressed, lastPaddleDownshiftPressed
    global reverseCommandLatched

    lastUpshiftPressed := false
    lastDownshiftPressed := false

    lastPaddleUpshiftPressed := false
    lastPaddleDownshiftPressed := false
    paddleSyncArmed := false

    reverseCommandLatched := false
} ; end clearedgeinputstate


; ==========================================================================================================================================================
; DisarmGamepadDigitalInputs()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Clears digital action states and release-before-rearm history. Handbrake activation is level-triggered when next
; read.
; ==========================================================================================================================================================
DisarmGamepadDigitalInputs() {
    global gamepadDigitalInputState, gamepadDigitalInputArmed

    InvalidateInputSnapshots()

    gamepadDigitalInputState.Clear()
    gamepadDigitalInputArmed.Clear()
} ; end disarmgamepaddigitalinputs


; ==========================================================================================================================================================
; DisarmEdgeInputs(preserveHandbrake := false)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Disarms input edges without cancelling accepted gear transactions.
; preserveHandbrake=true retains independent shifter-handbrake arming and active Gamepad handbrake hysteresis during
; unrelated telemetry failures.
; ==========================================================================================================================================================
DisarmEdgeInputs(preserveHandbrake := false) {
    global gamepadDigitalInputState
    global sequentialShifterArmed
    global shifterHandbrakeArmed, parkingPhysicalArmed, parkingShifterArmed
    global engineStalled

    handbrakeWasActive := preserveHandbrake && gamepadDigitalInputState.Get("Handbrake", false)

    ClearEdgeInputState()

    sequentialShifterArmed := false

    if !preserveHandbrake {
        shifterHandbrakeArmed := false
        if engineStalled {
            parkingPhysicalArmed := false
            parkingShifterArmed := false
        } ; end parking input rearm; preserve the actual latch
    } ; end optional handbrake disarming

    DisarmGamepadDigitalInputs()

    if handbrakeWasActive {
        gamepadDigitalInputState["Handbrake"] := true
    } ; end handbrake state restoration
} ; end disarmedgeinputs


; ==========================================================================================================================================================
; ClearClutchTransactionState()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Clears temporary clutch-neutral, pending paddle and clutch-start state.
; ==========================================================================================================================================================
ClearClutchTransactionState() {
    global lastClutchPressed, clutchNeutralSent, clutchStartGear
    global paddleTargetGear

    lastClutchPressed := false
    clutchNeutralSent := false
    paddleTargetGear := -1
    clutchStartGear := -1
} ; end clearclutchtransactionstate


; ==========================================================================================================================================================
; ClearTransmissionInputState(disarmShifterControls := false)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Cancels all clutch, deferred sequential and alternative gear transactions and clears input history.
; With disarmShifterControls=true, also disarms the physical sequential shifter and optional shifter handbrake;
; otherwise leaves those arming flags to the caller.
; ==========================================================================================================================================================
ClearTransmissionInputState(disarmShifterControls := false) {
    global gearOverride
    global sequentialQueueStartGear

    if disarmShifterControls {
        DisarmEdgeInputs()
    } else {
        ClearEdgeInputState()
        DisarmGamepadDigitalInputs()
    } ; end input cleanup policy

    ClearClutchTransactionState()
    sequentialQueueStartGear := -2
    gearOverride := -2
} ; end cleartransmissioninputstate


; ==========================================================================================================================================================
; CommitGearOutput(targetGear, clutchNeutralRequest, driverShift, previousGear, previousGearCertain)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Shared post-key-up commit for scheduled gear output. Caller owns a current transaction.
; Preserves the original stall-event rules; a request or key-down alone never updates lastSentGear.
; ==========================================================================================================================================================
CommitGearOutput(targetGear, clutchNeutralRequest, driverShift, previousGear, previousGearCertain) {
    global activeGameplayTransaction, gearOutputUncertain
    global lastSentGear
    global requireClutch, clutchActsAsNeutral
    global enableStalling, engineStalled, stallDetectionArmed, stallClutchNeutralPending, stallEngagementGear
    global stallDriveArmed, stallDriverShiftSeen, noInputStallStartTime

    if !engineStalled && enableStalling && (requireClutch || clutchActsAsNeutral) {
        gearChanged := previousGearCertain && targetGear != previousGear

        if !requireClutch && clutchActsAsNeutral && driverShift && gearChanged && !clutchNeutralRequest {
            stallDriverShiftSeen := true
        } ; end optional-clutch first-shift gate

        if clutchActsAsNeutral && targetGear = 0 && clutchNeutralRequest {
            OpenStallClutchCycle()
        } else if !previousGearCertain || gearChanged {
            eligibleEngagement := driverShift && previousGearCertain && previousGear = 0
                && (targetGear = 1 || targetGear = -1)

            stallDetectionArmed := clutchActsAsNeutral && eligibleEngagement && stallClutchNeutralPending
            if clutchActsAsNeutral || !previousGearCertain || !driverShift {
                stallClutchNeutralPending := false
            } ; end real cycle completion or non-driver invalidation

            stallEngagementGear := eligibleEngagement ? targetGear : 0
            stallDriveArmed := false
            noInputStallStartTime := 0
        } ; end successful stall-event commit
    } ; end stall feature gate

    lastSentGear := targetGear
    gearOutputUncertain := false
    activeGameplayTransaction.selectorCheckpoint := 0
} ; end commitgearoutput


; ==========================================================================================================================================================
; CompleteScheduledGearOutput(targetGear, clutchNeutralRequest, driverShift, previousGear, previousGearCertain, completion)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Invoked by the timed-output pump only after successful release and authorization. Commit common gear state,
; then the operation-specific continuation, without resuming the old input scan.
; ==========================================================================================================================================================
CompleteScheduledGearOutput(targetGear, clutchNeutralRequest, driverShift, previousGear, previousGearCertain, completion) {
    global activeGameplayTransaction

    AssertGameplayOutputContext(activeGameplayTransaction)
    CommitGearOutput(targetGear, clutchNeutralRequest, driverShift, previousGear, previousGearCertain)
    completion.Call()
} ; end completescheduledgearoutput


; ==========================================================================================================================================================
; ScheduleGearToMod(targetGear, clutchNeutralRequest, driverShift, completion)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Acquires the existing single timed-output slot for one gear pulse. True means accepted for output, NOT completed.
; Capture previous gear certainty before acquisition. Failed/cancelled pulses never run the completion callback.
; No queue: the input scan pauses transmission acceptance until the active pulse completes, as with a blocking tap.
; An input wholly pressed and released during that interval is not sampled or accepted; a held edge is read next scan.
; ==========================================================================================================================================================
ScheduleGearToMod(targetGear, clutchNeutralRequest, driverShift, completion) {
    global keyHoldMs, gearKeys, gearOutputUncertain
    global transmissionIsSequential, lastSentGear
    global clutchActsAsNeutral
    global reversePedalMode, reversePedalState
    global engineStalled

    if !gearKeys.Has(targetGear) || (engineStalled && targetGear = -1) {
        return false
    } ; end gear validation

    continuation := CompleteScheduledGearOutput.Bind(targetGear, clutchNeutralRequest, driverShift,
        lastSentGear, !gearOutputUncertain, completion)
    ; in sequential without clutch-neutral, reverse routing must settle before a neutral key-down
    prepareDefault := !engineStalled && transmissionIsSequential && !clutchActsAsNeutral
        && reversePedalMode && targetGear = 0
        && (lastSentGear = -1 || reversePedalState = "Reverse" || reversePedalState = "ReverseClutch")
    return IsObject(BeginTimedPulse(gearKeys[targetGear], keyHoldMs, true, true, continuation, prepareDefault))
} ; end schedulegeartomod


; ==========================================================================================================================================================
; CompleteInterruptedGearRecovery(reconcilePhysicalReverse)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Commits non-driver gear recovery only after successful output. Accepted deferred gear intent remains intact.
; ==========================================================================================================================================================
CompleteInterruptedGearRecovery(reconcilePhysicalReverse) {
    global virtualGear
    global statsLastGear

    ClearStallDetectionState() ; recovery is not a driver engagement event
    if reconcilePhysicalReverse {
        virtualGear := 1
        statsLastGear := 1
    }
    DisarmEdgeInputs(true)
} ; end completeinterruptedgearrecovery


; ==========================================================================================================================================================
; RecoverInterruptedGear(clutchPressed, brakePercent, throttlePercent, selectedGear)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reconciles only an uncertain direct command after cancellation or an ambiguous output failure. 
; Uses the last completed command; a currently held clutch-neutral takes precedence. 
; H-pattern reverse is never reasserted without a current reverse selection and drive request, 
; except preservation of the engaged origin with required clutch and no clutch-neutral.
; Uses neutral when reverse authority is no longer safe, or first when conventional physical reverse would already have returned to first.
; No shift statistics are recorded; ordinary processing resumes on the next scan after a successful recovery.
; ==========================================================================================================================================================
RecoverInterruptedGear(clutchPressed, brakePercent, throttlePercent, selectedGear) {
    global transmissionIsSequential, lastSentGear, gearOverride
    global requireClutch, clutchActsAsNeutral

    if !transmissionIsSequential && selectedGear = -2 {
        return ; do not reconcile through an unreadable or ambiguous H-pattern selector
    }

    recoveryGear := lastSentGear
    reconcilePhysicalReverse := false
    if clutchActsAsNeutral && clutchPressed {
        recoveryGear := 0
    } else if !transmissionIsSequential && recoveryGear = -1 {
        reverseSelected := IsHPatternReverseSelected(selectedGear)
        manualReverse := selectedGear != -1 && reverseSelected && gearOverride = -1
        if !reverseSelected {
            recoveryGear := 0
        } else if requireClutch && clutchPressed {
            recoveryGear := lastSentGear ; preserve the engaged origin when clutch-neutral is disabled
        } else if !IsReverseDriveActive(brakePercent, throttlePercent) {
            recoveryGear := manualReverse ? 0 : 1
            reconcilePhysicalReverse := !manualReverse
        } ; end reverse-specific safety guard
    } ; end physical reverse reconciliation

    if !SetReversePedalState(ResolveReversePedalState(clutchPressed, selectedGear)) {
        DisarmEdgeInputs(true)
        ClearSequentialBrakeHoldTimer()
        ClearStallDetectionState()
        ReleaseReverseAssistQuietly()
        return
    }

    ScheduleGearToMod(recoveryGear, false, false, CompleteInterruptedGearRecovery.Bind(reconcilePhysicalReverse))
} ; end recoverinterruptedgear


; ==========================================================================================================================================================
; SECTION 21: H-PATTERN TRANSMISSION
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; ReadSelectedGear(snapshot := 0)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads all six forward H-pattern positions and reverse.
; -2 = unreadable, ambiguous or invalid map; -1 = reverse; 0 = confirmed neutral; 1-6 = physical forward position.
; Neutral is returned only after every required input has been read successfully.
; ==========================================================================================================================================================
ReadSelectedGear(snapshot := 0) {
    global hPatternMappingValid, gearButtons, reverseButton

    if !hPatternMappingValid {
        return -2
    } ; end mapping-validity guard

    selectedGear := 0
    activePositionCount := 0

    for buttonName, gearNumber in gearButtons {
        if !ReadSnapshotInput(buttonName, &buttonPressed, snapshot) {
            return -2
        } ; end unreadable forward input

        if buttonPressed {
            selectedGear := gearNumber
            activePositionCount++
        } ; end active forward position
    } ; end forward gear scan

    if !ReadSnapshotInput(reverseButton, &reversePressed, snapshot) {
        return -2
    } ; end unreadable reverse input

    if reversePressed {
        selectedGear := -1
        activePositionCount++
    } ; end reverse position

    if activePositionCount > 1 {
        return -2
    } ; end ambiguous physical state

    return selectedGear
} ; end readselectedgear


; ==========================================================================================================================================================
; IsPhysicalShifterNeutral(snapshot := 0)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Returns true only when the physical H-pattern selector is confirmed neutral.
; ==========================================================================================================================================================
IsPhysicalShifterNeutral(snapshot := 0) {
    return ReadSelectedGear(snapshot) = 0
} ; end isphysicalshifterneutral


; ==========================================================================================================================================================
; IsHPatternReverseSelected(selectedGear)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Recognizes physical reverse or persistent manual reverse authority when the physical selector position is known.
; ==========================================================================================================================================================
IsHPatternReverseSelected(selectedGear) {
    global gearOverride, lastHPatternSelectedGear

    if selectedGear = -2 {
        return false
    } ; end unknown-position guard

    if selectedGear = -1 {
        return true
    } ; end physical reverse guard

    return gearOverride = -1 && selectedGear = lastHPatternSelectedGear
} ; end ishpatternreverseselected


; ==========================================================================================================================================================
; CompleteHPatternGearCommand(targetGear, operation, hasPendingPaddleShift := false, clutchPressedAtRequest := false)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Commits H-pattern operation-specific state only after the gear pulse completes. Physical selector and
; clutch input are re-read in the next scan; no old scan resumes after completion. A cancelled pulse retains
; its pre-command selector checkpoint until cancellation restores it. Manual reverse release may be followed
; by an independent drive-edge request on the next fresh scan.
; ==========================================================================================================================================================
CompleteHPatternGearCommand(targetGear, operation, hasPendingPaddleShift := false, clutchPressedAtRequest := false) {
    global virtualGear, gearOverride
    global requireClutch, clutchActsAsNeutral, lastClutchPressed, clutchNeutralSent
    global reverseCommandLatched
    global engineStalled

    switch operation {
        case "clutch-neutral":
            virtualGear := 0
            clutchNeutralSent := true
            lastClutchPressed := true
            reverseCommandLatched := false
        case "reverse-release":
            virtualGear := -1
            ClearClutchTransactionState()
        case "reverse-drive":
            virtualGear := -1
            RecordShift(-1)
            reverseCommandLatched := true
        case "neutral-release":
            virtualGear := targetGear
            if hasPendingPaddleShift {
                gearOverride := targetGear
                RecordShift(targetGear)
            }
            ClearClutchTransactionState()
        case "forward-release":
            virtualGear := targetGear
            if hasPendingPaddleShift {
                gearOverride := targetGear
            }
            RecordShift(targetGear)
            ClearClutchTransactionState()
        case "physical-neutral":
            virtualGear := 0
            if requireClutch || clutchActsAsNeutral {
                lastClutchPressed := clutchPressedAtRequest
            }
        case "physical-forward":
            virtualGear := targetGear
            RecordShift(targetGear)
        case "paddle":
            virtualGear := targetGear
            gearOverride := targetGear
            RecordShift(targetGear)
    } ; end operation-specific commit

    if engineStalled {
        HandleHandbrake()
    } ; end gear-dependent engine-off hold
} ; end completehpatterngearcommand


; ==========================================================================================================================================================
; ScheduleHPatternGear(targetGear, operation, hasPendingPaddleShift := false, clutchPressedAtRequest := false)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Schedules one H-pattern command; failure restores provisional selector state for retry. Clutch-neutral is
; not a driver shift; all other H-pattern operations here retain their original driver-shift metadata.
; ==========================================================================================================================================================
ScheduleHPatternGear(targetGear, operation, hasPendingPaddleShift := false, clutchPressedAtRequest := false) {
    global activeGameplayTransaction

    clutchNeutralRequest := operation = "clutch-neutral"
    if ScheduleGearToMod(targetGear, clutchNeutralRequest, !clutchNeutralRequest,
        CompleteHPatternGearCommand.Bind(targetGear, operation, hasPendingPaddleShift, clutchPressedAtRequest)) {
        return true
    }
    RestoreProvisionalSelector(activeGameplayTransaction) ; no completion will follow a failed acquisition
    return false
} ; end schedulehpatterngear


; ==========================================================================================================================================================
; HandleHPatternTransmission(clutchPressed, brakePercent, throttlePercent, selectedGear)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Processes one H-pattern scan using the physical selector snapshot and normalized clutch,
; brake and throttle state supplied by MainLoop(). selectedGear is -2 for an unreadable or
; ambiguous position, -1 for reverse, 0 for neutral, or a positive forward gear.
; An unknown position returns without discarding the existing gear authority or transactions.
; Forward selections are limited by maxForwardGear; physical position history is kept separately
; from the limited gear number so a real selector movement can still be detected.
;
; Gear authority:
;   virtualGear tracks the selected/commanded gear; lastHPatternSelectedGear tracks the
;   physical lever. gearOverride (-2 = none) can temporarily override physical selection
;   after a manual gear command or paddle engagement. Physical lever movement clears
;   alternative authority and pending paddle targets. With a participating clutch,
;   clutchStartGear provides a starting point for deferred paddle selections.
;   The first observation of physical neutral initializes history without sending neutral.
;
; Clutch modes (RequireClutch / ClutchActsAsNeutral):
;   0 / 0: physical forward changes engage immediately; moving to neutral sends neutral.
;   1 / 0: forward engagement waits for a clutch-release edge; physical neutral transitions
;          still have their own output path. Held clutch does not itself command neutral.
;   0 / 1: held clutch requests neutral once; release engages the selected target.
;          Physical forward changes with clutch released may engage directly.
;   1 / 1: held clutch requests neutral once; forward engagement waits for clutch release.
;   On clutch release, a pending paddle target takes precedence over a nonnegative
;   gearOverride, then the physical selection. A successful engagement commits the
;   tracked gear and clears the clutch transaction. Failed engagement retains it for retry.
;   Failed ordinary forward/neutral transition commands restore the prior physical
;   history so the physical change can be retried.
;
; Reverse handling:
;   While engine-off, physical reverse is ignored; independent clutch-neutral remains available.
;   While running, physical reverse or a still-authoritative manual reverse uses a separate path.
;   It clears pending paddle targets and retains reverse authority. In reverse-pedal
;   mode, manual reverse or with engine simulation enabled, participating clutch features gate reverse driving.
;   When clutch-neutral applies, holding the clutch requests neutral. A manual reverse override or a confirmed
;   stall clutch cycle re-engages reverse on release even without driving input, so first/reverse stalling share
;   the same completed-gear contract. A simulated clutch cycle needs a reverse pulse only if not already commanded.
;   IsReverseDriveActive() selects throttle or brake according to ReversePedalMode.
;   A reverse command latch prevents repeated commands during one active driving input.
;   On driving-input release, physical reverse may reconcile the tracked gear to first
;   (the game can leave reverse); manual reverse retains its alternative authority.
;
; Returns no value. Acquisition is not completion; operation-specific commits happen after key-up.
; A fresh scan owns Gremlin routing, reverse assistance and stall evaluation after any pending pulse.
; ==========================================================================================================================================================
HandleHPatternTransmission(clutchPressed, brakePercent, throttlePercent, selectedGear) {
    global activeGameplayTransaction
    global maxForwardGear, virtualGear, lastSentGear, gearOverride, lastHPatternSelectedGear
    global requireClutch, clutchActsAsNeutral, lastClutchPressed, clutchNeutralSent, clutchStartGear
    global paddleTargetGear
    global reversePedalMode, reverseCommandLatched
    global enableStalling, engineStalled, stallClutchNeutralPending
    global statsLastGear

    if selectedGear = -2 {
        return
    } ; end unknown shifter-state guard

    ; preserve pre-command selector authority if a newer callback cancels a pulse
    activeGameplayTransaction.selectorCheckpoint := {position: lastHPatternSelectedGear,
        override: gearOverride, paddle: paddleTargetGear, clutchStart: clutchStartGear,
        reverseLatch: reverseCommandLatched, clutchPressed: lastClutchPressed, neutralSent: clutchNeutralSent}

    if engineStalled {
        if selectedGear = -1 {
            ; reverse position is ignored while off; only an independent clutch-neutral hold may send N
            lastHPatternSelectedGear := selectedGear
            gearOverride := -2
            reverseCommandLatched := false
            paddleTargetGear := -1
            if clutchActsAsNeutral && clutchPressed {
                if !clutchNeutralSent {
                    if lastSentGear != 0 {
                        ScheduleHPatternGear(0, "clutch-neutral")
                        return
                    }
                    virtualGear := 0
                    clutchNeutralSent := true
                }
                lastClutchPressed := true
                return
            } ; end independent clutch-neutral handling

            if requireClutch && clutchPressed {
                lastClutchPressed := true ; preserve clutch authority if the selector moves to a forward gear
                return
            }

            virtualGear := lastSentGear ; retain the completed gear, never request reverse on release
            ClearClutchTransactionState()
            return
        } ; end ignored physical reverse position

        if gearOverride = -1 {
            gearOverride := -2 ; discard an obsolete manual reverse override while off
            lastHPatternSelectedGear := -1 ; allow normal physical forward/neutral reconciliation
        }
    } ; end engine-off reverse guard

    manualReverseSelected := selectedGear != -1 && IsHPatternReverseSelected(selectedGear)

    if selectedGear = -1 || manualReverseSelected {
        paddleTargetGear := -1
        clutchStartGear := -1
        lastHPatternSelectedGear := selectedGear
        gearOverride := -1

        if (reversePedalMode || manualReverseSelected || enableStalling) && (requireClutch || clutchActsAsNeutral) {
            if clutchPressed {
                if clutchActsAsNeutral && !clutchNeutralSent {
                    ScheduleHPatternGear(0, "clutch-neutral")
                    return
                } ; end clutch-neutral request

                reverseCommandLatched := false
                lastClutchPressed := true
                return
            } ; end clutch-held handling

            if lastClutchPressed {
                realNeutralRelease := clutchActsAsNeutral && clutchNeutralSent
                    && (manualReverseSelected || (enableStalling && stallClutchNeutralPending))
                simulatedNeutralRelease := enableStalling && requireClutch && !clutchActsAsNeutral
                    && stallClutchNeutralPending && lastSentGear != -1

                if realNeutralRelease || simulatedNeutralRelease {
                    ScheduleHPatternGear(-1, "reverse-release")
                    return ; commit reverse before evaluating the one-shot clutch-release stall
                } ; end confirmed reverse clutch-release handling

                ClearClutchTransactionState()
            } ; end clutch release
        } else {
            ClearClutchTransactionState()
        } ; end reverse clutch handling

        if IsReverseDriveActive(brakePercent, throttlePercent) {
            if !reverseCommandLatched {
                ScheduleHPatternGear(-1, "reverse-drive") ; latch only on completion
            } ; end reverse command latch
        } else {
            if !manualReverseSelected && lastSentGear = -1 {
                virtualGear := 1
                statsLastGear := 1
            } ; end physical reverse reconciliation

            reverseCommandLatched := false
        } ; end reverse-driving input handling

        return
    } ; end shared reverse controller

    reverseCommandLatched := false

    ; Physical H-Pattern movement detection
    physicalGear := selectedGear
    selectedGear := Min(selectedGear, maxForwardGear)

    previousHPatternSelectedGear := lastHPatternSelectedGear
    firstPhysicalObservation := previousHPatternSelectedGear = -2
    physicalSelectionChanged := physicalGear != previousHPatternSelectedGear
    lastHPatternSelectedGear := physicalGear

    if physicalSelectionChanged {
        paddleTargetGear := -1
        gearOverride := -2
        clutchStartGear := selectedGear
    } else if clutchPressed && !lastClutchPressed {
        clutchStartGear := virtualGear
    } ; end physical selector and clutch-start handling

    ; Clutch state model
    clutchParticipates :=
        requireClutch || clutchActsAsNeutral

    clutchReleaseEdge :=
        clutchParticipates
        && lastClutchPressed
        && !clutchPressed

    ; Physical neutral
    if selectedGear = 0 {
        if clutchActsAsNeutral && clutchPressed {
            if !clutchNeutralSent {
                ScheduleHPatternGear(0, "clutch-neutral")
                return
            } ; end neutral send branch

            lastClutchPressed := true
            return
        } ; end clutch-neutral held branch

        if clutchReleaseEdge {
            hasPendingPaddleShift := paddleTargetGear >= 0

            if hasPendingPaddleShift {
                targetGear := paddleTargetGear
            } else if gearOverride >= 0 {
                targetGear := gearOverride
            } else {
                targetGear := 0
            } ; end target selection

            ScheduleHPatternGear(targetGear, "neutral-release", hasPendingPaddleShift)

            return
        } ; end neutral clutch release

        if physicalSelectionChanged && (!firstPhysicalObservation || (engineStalled && lastSentGear != 0)) {
            ScheduleHPatternGear(0, "physical-neutral", false, clutchPressed)
            return ; completion owns gear tracking and clutch history
        } ; end physical neutral transition

        if clutchParticipates {
            lastClutchPressed := clutchPressed
        }

        return
    } ; end physical neutral branch

    ; Clutch -> Neutral while forward gear is selected
    if clutchActsAsNeutral && clutchPressed {
        if !clutchNeutralSent {
            ScheduleHPatternGear(0, "clutch-neutral")
            return
        } ; end neutral send branch

        lastClutchPressed := true
        return
    } ; end clutch-neutral held branch

    ; Clutch Required, forward gear selected
    if requireClutch && clutchPressed {
        lastClutchPressed := true
        return
    } ; end clutch-required held branch

    if clutchReleaseEdge {
        hasPendingPaddleShift := paddleTargetGear >= 0

        if hasPendingPaddleShift {
            targetGear := paddleTargetGear
        } else if gearOverride >= 0 {
            targetGear := gearOverride
        } else {
            targetGear := selectedGear
        } ; end gear authority selection

        ScheduleHPatternGear(targetGear, "forward-release", hasPendingPaddleShift)

        return
    } ; end clutch release

    if !requireClutch {
        if physicalSelectionChanged {
            ScheduleHPatternGear(selectedGear, "physical-forward")
        } ; end physical forward transition

        return
    } ; end no-clutch-required branch
} ; end handlehpatterntransmission


; ==========================================================================================================================================================
; SECTION 22: SEQUENTIAL TRANSMISSION AND BRAKE-HOLD RECOVERY
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; IsBrakePressedForSequentialReset(brakePercent)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Tests normalized brake actuation against the configured brake-hold reset threshold.
; ==========================================================================================================================================================
IsBrakePressedForSequentialReset(brakePercent) {
    global brakeResetPercent

    return IsBrakePercentAboveThreshold(brakePercent, brakeResetPercent)
} ; end isbrakepressedforsequentialreset


; ==========================================================================================================================================================
; ClearBrakeResetStallGraceState()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Clears temporary brake-reset stall immunity and its release timing.
; ==========================================================================================================================================================
ClearBrakeResetStallGraceState() {
    global brakeResetStallGraceActive, brakeResetReleaseTime

    brakeResetStallGraceActive := false
    brakeResetReleaseTime := 0
} ; end clearbrakeresetstallgracestate


; ==========================================================================================================================================================
; ClearSequentialBrakeResetState()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Clears brake-hold recovery, stall grace and conventional sequential reverse-assist eligibility.
; ==========================================================================================================================================================
ClearSequentialBrakeResetState() {
    global brakeHoldStartTime, brakeHoldResetTriggered, sequentialReverseAssistEligible

    brakeHoldStartTime := 0
    brakeHoldResetTriggered := false
    sequentialReverseAssistEligible := false

    ClearBrakeResetStallGraceState()
} ; end clearsequentialbrakeresetstate


; ==========================================================================================================================================================
; ClearSequentialBrakeHoldTimer()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Clears the current brake-hold timing/latch without performing a full transmission reset.
; ==========================================================================================================================================================
ClearSequentialBrakeHoldTimer() {
    global brakeHoldStartTime

    brakeHoldStartTime := 0
} ; end clearsequentialbrakeholdtimer


; ==========================================================================================================================================================
; CompleteSequentialBrakeHoldReset()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Commits brake-hold recovery after the required first-gear pulse completes, or immediately when a held
; clutch-neutral intentionally defers gear output. No accepted reset is recorded on failed/cancelled output.
; ==========================================================================================================================================================
CompleteSequentialBrakeHoldReset() {
    global virtualGear
    global sequentialQueueStartGear, sequentialShifterArmed
    global brakeHoldResetTriggered, brakeResetStallGraceActive, brakeResetReleaseTime, sequentialReverseAssistEligible
    global statsLastGear

    sequentialReverseAssistEligible := virtualGear != 0
    virtualGear := 1
    statsLastGear := 1
    sequentialQueueStartGear := -2
    sequentialShifterArmed := false
    brakeHoldResetTriggered := true
    brakeResetStallGraceActive := true
    brakeResetReleaseTime := 0

    ShowToolTipMessage("Sequential gear reset to 1 after brake hold")
} ; end completesequentialbrakeholdreset


; ==========================================================================================================================================================
; HandleSequentialBrakeHoldReset(clutchPressed, brakePercent)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Implements conventional sequential first-gear recovery after sustained hard braking. Schedules required output,
; then resets once per brake hold on completion,
; establishes reverse-assist eligibility and protects against immediate false stalls. Accelerator-controlled reverse
; disables the feature.
; ==========================================================================================================================================================
HandleSequentialBrakeHoldReset(clutchPressed, brakePercent) {
    global transmissionIsSequential, virtualGear
    global clutchActsAsNeutral
    global enableBrakeHoldGearReset, brakeHoldResetMs, brakeHoldStartTime, brakeHoldResetTriggered
    global brakeResetStallGraceActive, brakeResetReleaseTime, sequentialReverseAssistEligible

    if !transmissionIsSequential || !enableBrakeHoldGearReset {
        ClearSequentialBrakeResetState()
        return
    } ; end feature gate

    if virtualGear = -1 {
        ClearSequentialBrakeResetState()
        return
    } ; end reverse protection

    if IsBrakePressedForSequentialReset(brakePercent) {
        if brakeHoldStartTime = 0 {
            brakeHoldStartTime := A_TickCount
        } ; end start-time branch

        heldMs := A_TickCount - brakeHoldStartTime

        if heldMs >= brakeHoldResetMs && !brakeHoldResetTriggered {
            if !(clutchActsAsNeutral && clutchPressed) {
                if !ScheduleGearToMod(1, false, false, CompleteSequentialBrakeHoldReset) {
                    ClearSequentialBrakeHoldTimer()
                    ShowToolTipMessage("Sequential gear reset failed: gear output")
                } ; end acquisition result
                return ; commit only on successful key-up
            } ; end scheduled first-gear output

            CompleteSequentialBrakeHoldReset() ; held clutch-neutral intentionally defers actual output
        }
    } else {
        brakeHoldStartTime := 0

        if !IsBrakePedalActive(brakePercent) {
            brakeHoldResetTriggered := false
            sequentialReverseAssistEligible := false

            if brakeResetStallGraceActive && brakeResetReleaseTime = 0 {
                brakeResetReleaseTime := A_TickCount
            } ; end grace release timestamp
        } ; end full-release rearm
    } ; end brake state branch
} ; end handlesequentialbrakeholdreset


; ==========================================================================================================================================================
; CompleteSequentialGearCommand(targetGear, operation)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Completes an accepted sequential gear pulse after common gear output has committed. Immediate shifts record
; one shift; deferred selections have already been counted. Neutral holds preserve virtualGear (the destination).
; A completed release clears only its own clutch/queue state. No old input snapshot is reused. Reconcile pedal
; routing from fresh clutch telemetry, and refresh the off-state handbrake after the completed gear change.
; ==========================================================================================================================================================
CompleteSequentialGearCommand(targetGear, operation) {
    global virtualGear
    global requireClutch, clutchActsAsNeutral, lastClutchPressed, clutchNeutralSent
    global sequentialQueueStartGear
    global enableReverseAssist, reverseAssistHeld, reverseCommandLatched
    global engineStalled

    switch operation {
        case "direct":
            virtualGear := targetGear
            RecordShift(targetGear)
            lastClutchPressed := false
            clutchNeutralSent := false
        case "clutch-neutral":
            clutchNeutralSent := true
            lastClutchPressed := true
            if engineStalled && virtualGear < 0 {
                virtualGear := 0 ; never re-engage a retained reverse destination while off
            }
        case "deferred":
            virtualGear := targetGear
            sequentialQueueStartGear := -2
            lastClutchPressed := false
        case "release":
            virtualGear := targetGear
            clutchNeutralSent := false
            lastClutchPressed := false
    } ; end operation-specific commit

    if operation = "clutch-neutral" || targetGear != -1 {
        reverseCommandLatched := false ; a neutral hold or departure from reverse rearms maintenance
    }

    if engineStalled {
        HandleHandbrake()
        return
    } ; end inhibited engine-off completion

    clutchPressed := false
    if requireClutch || clutchActsAsNeutral {
        if !TryReadProfileClutch(&clutchValue) {
            SetReversePedalState("Default")
            ReleaseReverseAssistQuietly()
            DisarmEdgeInputs(true)
            ClearSequentialBrakeHoldTimer()
            ClearStallDetectionState(true)
            return
        }
        clutchPressed := IsClutchPressed(clutchValue)
    } ; end fresh clutch snapshot

    if !SetReversePedalState(ResolveReversePedalState(clutchPressed, -2)) {
        DisarmEdgeInputs(true)
        ClearSequentialBrakeHoldTimer()
        ClearStallDetectionState(true)
        ReleaseReverseAssistQuietly()
        return
    } ; end post-output routing validation

    if enableReverseAssist || reverseAssistHeld {
        if ReadProfilePedalSnapshot(&brakePercent, &throttlePercent) {
            HandleReverseAssist(clutchPressed, brakePercent)
        } else {
            ReleaseReverseAssistQuietly()
        }
    } ; end fresh conventional reverse assistance
} ; end completesequentialgearcommand


; ==========================================================================================================================================================
; TrySequentialShift(direction, clutchPressed)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Accepts one bounded up/down selection (-1 through maxForwardGear while running, 0 through maxForwardGear while off).
; Required-clutch shifts reject requests without clutch; participating held clutch defers output; otherwise schedules
; a pulse and returns acceptance, with state/statistics committed by CompleteSequentialGearCommand().
; A clutch-required transaction without clutch-neutral stores its original gear so release sends only the final
; destination.
; ==========================================================================================================================================================
TrySequentialShift(direction, clutchPressed) {
    global activeGameplayTransaction
    global maxForwardGear, virtualGear
    global requireClutch, clutchActsAsNeutral
    global sequentialQueueStartGear
    global engineStalled

    if requireClutch && !clutchPressed {
        return false
    } ; end clutch requirement

    previousGear := virtualGear

    if direction = "up" {
        targetGear := Min(previousGear + 1, maxForwardGear)
    } else if direction = "down" {
        targetGear := Max(previousGear - 1, engineStalled ? 0 : -1)
    } else {
        return false
    } ; end direction resolution

    if targetGear = previousGear {
        return false
    } ; end unchanged gear guard

    deferShift := clutchPressed && (requireClutch || clutchActsAsNeutral)

    if deferShift {
        AssertGameplayOutputContext(activeGameplayTransaction)
        if requireClutch && !clutchActsAsNeutral && sequentialQueueStartGear = -2 {
            sequentialQueueStartGear := previousGear
        } ; end queue-start capture

        virtualGear := targetGear
        RecordShift(targetGear)
        return true
    } ; end deferred shift handling

    return ScheduleGearToMod(targetGear, false, true, CompleteSequentialGearCommand.Bind(targetGear, "direct"))
} ; end trysequentialshift


; ==========================================================================================================================================================
; HandleSequentialTransmission(clutchPressed, paddleShiftEngaged := false, snapshot := 0)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Processes one sequential-transmission scan for SimRig or Gamepad. The caller supplies the
; normalized clutch state and whether a paddle shift already accepted immediate output in this scan.
; Physical input is read here; TrySequentialShift() bounds the selected gear to 0..maxForwardGear while off,
; or -1..maxForwardGear while running, and handles acceptance, output and shift statistics.
;
; Clutch modes (RequireClutch / ClutchActsAsNeutral):
;   0 / 0: lever and paddle requests schedule immediate engagement, without a clutch pedal.
;   1 / 0: accept requests only with the clutch held; retain the original gear in
;          sequentialQueueStartGear, update virtualGear on each accepted request and send only
;          the final destination when the clutch is released (nothing if it equals the original).
;   0 / 1: clutch hold requests neutral once; shifts with clutch held select a deferred
;          destination, while shifts with clutch released schedule immediate engagement.
;   1 / 1: clutch hold requests neutral once and is required for shift acceptance;
;          clutch release re-engages the selected virtualGear.
;
; Input handling:
;   SimRig uses the resolved, optionally inverted lever inputs. Gamepad uses its calibrated
;   digital actions and requires both actions to be armed. Unreadable inputs or simultaneous
;   directions disarm the pair; a readable, released pair rearms it. A held direction is
;   processed on its rising edge only. An enabled conflicting shifter handbrake suppresses
;   both lever directions without suppressing clutch-release handling.
;
; Transaction handling:
;   Even with a disarmed lever, clutch release is processed. An immediate lever or paddle
;   engagement during the release scan suppresses the otherwise redundant re-engagement.
;   Scheduled neutral, final engagement and immediate shifts return to the scan gate until key-up.
;   Failed final gear output leaves the relevant deferred transaction available for retry.
;   Physical input-edge history is updated before the final release command, so a retry
;   does not consume the same lever edge again.
;
; Example: starting in second with RequireClutch=1 and ClutchActsAsNeutral=0, hold the
; clutch and request two upshifts: virtualGear becomes 4, sequentialQueueStartGear stays 2,
; and fourth is commanded once on release. The actual transmission is not read back.
;
; Returns no value. Reverse pedal routing, reverse maintenance, brake-hold recovery and
; stall evaluation are separate responsibilities coordinated by MainLoop(). Driver gear output is tagged
; for stall qualification; simulated neutral never modifies the transmission or its queue.
; Optional snapshot is owned by the current scan; omitting it preserves fresh reads for direct callers.
; ==========================================================================================================================================================
HandleSequentialTransmission(clutchPressed, paddleShiftEngaged := false, snapshot := 0) {
    global activeProfileName
    global gamepadDigitalInputArmed
    global activeTimedPulse, gearOutputUncertain
    global virtualGear
    global requireClutch, clutchActsAsNeutral, lastClutchPressed, clutchNeutralSent
    global activeSequentialUpshiftButton, activeSequentialDownshiftButton, sequentialQueueStartGear
    global sequentialShifterArmed, lastUpshiftPressed, lastDownshiftPressed
    global enableShifterHandbrake, shifterHandbrakeConflict
    global engineStalled

    ; Clutch -> Neutral
    if clutchActsAsNeutral && clutchPressed && !clutchNeutralSent {
        ScheduleGearToMod(0, true, false, CompleteSequentialGearCommand.Bind(0, "clutch-neutral"))
        return ; do not accept later input until neutral output has completed
    } ; end clutch-neutral branch

    if requireClutch && !clutchActsAsNeutral && !clutchPressed && sequentialQueueStartGear != -2 {
        targetGear := engineStalled ? Max(virtualGear, 0) : virtualGear
        if targetGear != sequentialQueueStartGear {
            if !ScheduleGearToMod(targetGear, false, true, CompleteSequentialGearCommand.Bind(targetGear, "deferred")) {
                lastClutchPressed := false
            } ; end failed acquisition; keep the deferred selection
            return
        } ; end changed destination guard

        sequentialQueueStartGear := -2
    } ; end sequential deferred engagement

    ; Reads sequential shifter inputs
    sequentialInputsReadable := true
    upshiftPressed := false
    downshiftPressed := false

    if enableShifterHandbrake && shifterHandbrakeConflict {
        sequentialShifterArmed := true
    } else {
        if activeProfileName = "Gamepad" {
            upshiftReadable := ReadGamepadDigitalAction("Upshift", &upshiftPressed, snapshot)
            downshiftReadable := ReadGamepadDigitalAction("Downshift", &downshiftPressed, snapshot)

            if !gamepadDigitalInputArmed.Get("Upshift", false) || !gamepadDigitalInputArmed.Get("Downshift", false) {
                upshiftReadable := false
                downshiftReadable := false
            } ; end paired arming requirement
        } else {
            upshiftReadable := ReadSnapshotInput(activeSequentialUpshiftButton, &upshiftPressed, snapshot)
            downshiftReadable := ReadSnapshotInput(activeSequentialDownshiftButton, &downshiftPressed, snapshot)
        } ; end active-profile sequential input adapter

        if !upshiftReadable || !downshiftReadable {
            sequentialInputsReadable := false
            sequentialShifterArmed := false
            lastUpshiftPressed := false
            lastDownshiftPressed := false
            upshiftPressed := false
            downshiftPressed := false
        } ; end unreadable sequential-input guard
    } ; end sequential-shifter availability branch

    if upshiftPressed && downshiftPressed {
        sequentialShifterArmed := false
    } ; end conflicting shift guard

    ; Sequential shifter re-arm
    if sequentialInputsReadable && !upshiftPressed && !downshiftPressed {
        sequentialShifterArmed := true
    } ; end neutral-arm branch

    ; shifter arming gate
    if !sequentialShifterArmed {
        if lastClutchPressed && !clutchPressed {
            if clutchActsAsNeutral && !paddleShiftEngaged {
                targetGear := engineStalled ? Max(virtualGear, 0) : virtualGear
                ScheduleGearToMod(targetGear, false, true, CompleteSequentialGearCommand.Bind(targetGear, "release"))
                return ; successful completion clears the release transaction
            } ; end clutch-neutral re-engagement

            clutchNeutralSent := false
        } ; end disarmed clutch release

        lastClutchPressed := clutchPressed
        return
    } ; end sequential shifter arming gate

    ; sequential shift edges
    shiftAccepted := false

    if upshiftPressed && !lastUpshiftPressed {
        shiftAccepted := TrySequentialShift("up", clutchPressed)
    } else if downshiftPressed && !lastDownshiftPressed {
        shiftAccepted := TrySequentialShift("down", clutchPressed)
    } ; end sequential shift request

    ; record physical input edges before attempting clutch re-engagement
    lastUpshiftPressed := upshiftPressed
    lastDownshiftPressed := downshiftPressed

    if IsObject(activeTimedPulse) || gearOutputUncertain {
        return ; accepted edge is retained; the continuation owns all remaining gear commits
    }

    ; clutch release
    if lastClutchPressed && !clutchPressed {
        if clutchActsAsNeutral && !shiftAccepted && !paddleShiftEngaged {
            targetGear := engineStalled ? Max(virtualGear, 0) : virtualGear
            ScheduleGearToMod(targetGear, false, true, CompleteSequentialGearCommand.Bind(targetGear, "release"))
            return ; successful completion clears the release transaction
        } ; end clutch-neutral handling

        clutchNeutralSent := false
    } ; end clutch release

    lastClutchPressed := clutchPressed
} ; end handlesequentialtransmission


; ==========================================================================================================================================================
; SECTION 23: PADDLE SHIFTING
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; TryReadPaddleShiftRequest(&direction, snapshot := 0)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads both paddle directions, detects new unambiguous requests and requires released inputs before rearming. Returns
; the requested direction by reference.
; ==========================================================================================================================================================
TryReadPaddleShiftRequest(&direction, snapshot := 0) {
    global paddleUpshiftButton, paddleDownshiftButton, paddleSyncArmed, lastPaddleUpshiftPressed
    global lastPaddleDownshiftPressed

    direction := ""

    upshiftReadable := ReadSnapshotInput(paddleUpshiftButton, &upshiftPressed, snapshot)
    downshiftReadable := ReadSnapshotInput(paddleDownshiftButton, &downshiftPressed, snapshot)

    if !upshiftReadable || !downshiftReadable {
        paddleSyncArmed := false
        lastPaddleUpshiftPressed := false
        lastPaddleDownshiftPressed := false
        return false
    } ; end unreadable paddle guard

    if !paddleSyncArmed {
        if !upshiftPressed && !downshiftPressed {
            paddleSyncArmed := true
            lastPaddleUpshiftPressed := false
            lastPaddleDownshiftPressed := false
        } ; end released-input rearm

        return false
    } ; end paddle rearm gate

    if upshiftPressed && downshiftPressed {
        paddleSyncArmed := false
        lastPaddleUpshiftPressed := false
        lastPaddleDownshiftPressed := false
        return false
    } ; end simultaneous paddle guard

    if upshiftPressed && !lastPaddleUpshiftPressed {
        direction := "up"
    } else if downshiftPressed && !lastPaddleDownshiftPressed {
        direction := "down"
    } ; end paddle direction detection

    lastPaddleUpshiftPressed := upshiftPressed
    lastPaddleDownshiftPressed := downshiftPressed

    return direction != ""
} ; end tryreadpaddleshiftrequest


; ==========================================================================================================================================================
; HandlePaddleShift(clutchPressed, selectedGear, snapshot := 0)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Processes a new paddle request through the sequential or H-pattern controller. Sequential return value indicates a
; accepted immediate output with the clutch released; the scheduler commits it after key-up. H-pattern
; preserves its scheduled/deferred/override authority as applicable.
; ==========================================================================================================================================================
HandlePaddleShift(clutchPressed, selectedGear, snapshot := 0) {
    global activeGameplayTransaction
    global transmissionIsSequential, maxForwardGear, virtualGear, gearOverride, lastHPatternSelectedGear
    global requireClutch, clutchActsAsNeutral, clutchStartGear
    global paddleTargetGear

    if !TryReadPaddleShiftRequest(&direction, snapshot) {
        return false
    } ; end paddle request guard

    if transmissionIsSequential {
        shiftAccepted := TrySequentialShift(direction, clutchPressed)
        return shiftAccepted && !clutchPressed
    } ; end sequential mode

    if selectedGear < 0 || selectedGear != lastHPatternSelectedGear || IsHPatternReverseSelected(selectedGear) {
        return
    } ; end h-pattern selector guard

    if requireClutch && !clutchPressed {
        return
    } ; end clutch requirement

    deferShift := clutchPressed && (requireClutch || clutchActsAsNeutral)

    if !deferShift && paddleTargetGear >= 0 {
        return
    } ; end pending transaction guard

    if deferShift && paddleTargetGear >= 0 {
        currentGear := paddleTargetGear
    } else if deferShift && clutchActsAsNeutral {
        currentGear := clutchStartGear >= 0 ? clutchStartGear : virtualGear
    } else {
        currentGear := virtualGear
    } ; end starting gear selection

    currentGear := Max(0, Min(currentGear, maxForwardGear))

    if direction = "up" {
        targetGear := Min(currentGear + 1, maxForwardGear)
    } else if direction = "down" {
        targetGear := Max(currentGear - 1, 0)
    } else {
        return
    } ; end requested direction

    if targetGear = currentGear {
        return
    } ; end unchanged target guard

    if deferShift {
        AssertGameplayOutputContext(activeGameplayTransaction)
        paddleTargetGear := targetGear
        return
    } ; end deferred paddle shift

    ScheduleHPatternGear(targetGear, "paddle") ; commit override and statistics after key-up
} ; end handlepaddleshift


; ==========================================================================================================================================================
; SECTION 24: REVERSE PEDAL ROUTING, ASSISTANCE AND MAINTENANCE
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; IsReverseDriveActive(brakePercent, throttlePercent)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Uses accelerator actuation in accelerator-controlled reverse and brake actuation in conventional reverse.
; ==========================================================================================================================================================
IsReverseDriveActive(brakePercent, throttlePercent) {
    global brakeActivePercent
    global reversePedalMode

    reverseDrivePercent := reversePedalMode ? throttlePercent : brakePercent

    return reverseDrivePercent > brakeActivePercent
} ; end isreversedriveactive


; ==========================================================================================================================================================
; IsBrakePressedForReverseAssist(brakePercent)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Tests normalized brake actuation against the conventional reverse-assist engagement threshold.
; ==========================================================================================================================================================
IsBrakePressedForReverseAssist(brakePercent) {
    global engageBrakePercent

    return IsBrakePercentAboveThreshold(brakePercent, engageBrakePercent)
} ; end isbrakepressedforreverseassist


; ==========================================================================================================================================================
; ForceReleaseReversePedalSignals()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Unconditionally releases both Gremlin signal keys. Records Default only if both succeed; otherwise records Unknown
; and returns false.
; ==========================================================================================================================================================
ForceReleaseReversePedalSignals() {
    global reverseSignalKey, reverseClutchSignalKey, reversePedalState

    clutchReleased := TrySetOutputKeyState(reverseClutchSignalKey, false)
    reverseReleased := TrySetOutputKeyState(reverseSignalKey, false)

    success := clutchReleased && reverseReleased
    reversePedalState := success ? "Default" : "Unknown"

    return success
} ; end forcereleasereversepedalsignals


; ==========================================================================================================================================================
; ReleaseReverseAssistQuietly()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Releases the conventional reverse-assist key if held; updates its output cache only after successful release.
; ==========================================================================================================================================================
ReleaseReverseAssistQuietly() {
    global reverseKey
    global reverseAssistHeld

    if reverseAssistHeld {
        if TrySetOutputKeyState(
            reverseKey,
            false
        ) {
            reverseAssistHeld := false
        }
    } ; end reverse-assist release
} ; end releasereverseassistquietly


; ==========================================================================================================================================================
; ResolveReversePedalState(clutchPressed, selectedGear)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Derives Gremlin routing from engine state, reverse selection and clutch behavior. A pending sequential transaction
; without clutch-neutral uses its original engaged gear.
; Reverse with clutch-neutral active selects ReverseClutch; otherwise selected reverse selects Reverse. Non-reverse or
; engine-off selects Default.
; ==========================================================================================================================================================
ResolveReversePedalState(clutchPressed, selectedGear) {
    global transmissionIsSequential, virtualGear
    global clutchActsAsNeutral
    global sequentialQueueStartGear
    global reversePedalMode
    global engineStalled

    if !reversePedalMode || engineStalled {
        return "Default"
    } ; end reverse routing eligibility

    if transmissionIsSequential {
        effectiveGear := virtualGear

        if !clutchActsAsNeutral && sequentialQueueStartGear != -2 {
            effectiveGear := sequentialQueueStartGear
        } ; end deferred engagement handling

        reverseSelected := effectiveGear = -1
    } else {
        reverseSelected := IsHPatternReverseSelected(selectedGear)
    } ; end transmission-specific gear resolution

    if !reverseSelected {
        return "Default"
    } ; end reverse selection guard

    if clutchActsAsNeutral && clutchPressed {
        return "ReverseClutch"
    } ; end clutch-neutral routing

    return "Reverse"
} ; end resolvereversepedalstate


; ==========================================================================================================================================================
; SetReversePedalState(targetState)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Applies the requested Gremlin routing only when it differs from the cached state.
; Default = both keys released; Reverse = ReverseSignalKey held; ReverseClutch = ReverseClutchSignalKey held.
; Presses the destination signal before releasing the other; failures trigger cleanup and mark the cached state
; Unknown.
; ==========================================================================================================================================================
SetReversePedalState(targetState) {
    global reverseSignalKey, reverseClutchSignalKey, reversePedalState

    if targetState != "Default" && targetState != "Reverse" && targetState != "ReverseClutch" {
        return false
    } ; end state validation

    if targetState = reversePedalState {
        return true
    } ; end unchanged-state guard

    if targetState = "Default" {
        return ForceReleaseReversePedalSignals()
    } ; end default-state handling

    if targetState = "ReverseClutch" {
        success := TrySetOutputKeyState(reverseClutchSignalKey, true)

        if success {
            success := TrySetOutputKeyState(reverseSignalKey, false)
        } ; end reverse-clutch transition
    } else {
        success := TrySetOutputKeyState(reverseSignalKey, true)

        if success {
            success := TrySetOutputKeyState(reverseClutchSignalKey, false)
        } ; end reverse transition
    } ; end requested-state handling

    if !success {
        ForceReleaseReversePedalSignals()
        reversePedalState := "Unknown"
        return false
    } ; end failed transition handling

    reversePedalState := targetState
    return true
} ; end setreversepedalstate


; ==========================================================================================================================================================
; HandleReverseAssist(clutchPressed, brakePercent, selectedGear := -2)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Maintains conventional SimRig digital reverse assistance when the configured clutch, brake, reverse selection and
; brake-reset conditions permit it. Disabled under accelerator-controlled reverse.
; ==========================================================================================================================================================
HandleReverseAssist(clutchPressed, brakePercent, selectedGear := -2) {
    global reverseKey
    global transmissionIsSequential, virtualGear
    global enableReverseAssist, reverseAssistHeld, reverseCommandLatched
    global brakeHoldResetTriggered, sequentialReverseAssistEligible

    if !enableReverseAssist || clutchPressed {
        ReleaseReverseAssistQuietly()
        return
    } ; end feature / clutch gate

    if reverseAssistHeld {
        brakeConditionMet :=
            IsBrakePedalActive(brakePercent)
    } else {
        brakeConditionMet := IsBrakePressedForReverseAssist(brakePercent)
    } ; end brake engagement / release state

    reverseAssistRequested := false
    if brakeConditionMet {
        ; Sequential Mode
        if transmissionIsSequential {
            reverseAssistRequested :=
                brakeHoldResetTriggered
                && sequentialReverseAssistEligible
                && virtualGear != 0

        ; H-Pattern Mode
        } else {
            reverseAssistRequested := IsHPatternReverseSelected(selectedGear) && reverseCommandLatched
        }
    } ; end assist eligibility

    if reverseAssistRequested {
        if !reverseAssistHeld {
            if TrySetOutputKeyState(reverseKey, true) {
                reverseAssistHeld := true
            }
        } ; end press guard
    } else {
        ReleaseReverseAssistQuietly()
    } ; end requested-state branch
} ; end handlereverseassist


; ==========================================================================================================================================================
; CompleteSequentialReverseMaintenance(driveActive)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Commit the existing reverse edge latch only after its maintenance pulse succeeds. Released-input initialization
; retains the cleared latch. The next scan samples fresh driving input; this callback does not count a shift.
; ==========================================================================================================================================================
CompleteSequentialReverseMaintenance(driveActive) {
    global reverseCommandLatched

    reverseCommandLatched := driveActive
} ; end completesequentialreversemaintenance


; ==========================================================================================================================================================
; MaintainSequentialReverse(clutchPressed, brakePercent, throttlePercent)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Maintains selected reverse against NFSMW's automatic first-gear fallback. Does not engage during a participating
; clutch hold or unresolved deferred shift; re-arms reverse engagement after the driving pedal is released.
; Both existing reverse output paths use scheduled pulses; their conditions are otherwise unchanged.
; ==========================================================================================================================================================
MaintainSequentialReverse(clutchPressed, brakePercent, throttlePercent) {
    global virtualGear, lastSentGear
    global requireClutch, clutchActsAsNeutral
    global sequentialQueueStartGear
    global reverseCommandLatched

    if virtualGear != -1 {
        reverseCommandLatched := false
        return
    } ; end selected reverse guard

    if (requireClutch || clutchActsAsNeutral) && clutchPressed {
        reverseCommandLatched := false
        return
    } ; end clutch engagement guard

    if sequentialQueueStartGear != -2 {
        reverseCommandLatched := false
        return
    } ; end pending transaction guard

    reverseDriveActive := IsReverseDriveActive(brakePercent, throttlePercent)

    if !reverseDriveActive {
        reverseCommandLatched := false

        if lastSentGear != -1 {
            ScheduleGearToMod(-1, false, false, CompleteSequentialReverseMaintenance.Bind(false))
        } ; end initial reverse selection

        return
    } ; end released reverse-driving input

    if !reverseCommandLatched {
        ScheduleGearToMod(-1, false, false, CompleteSequentialReverseMaintenance.Bind(true)) ; latch on completion
    } ; end reverse-drive activation
} ; end maintainsequentialreverse


; ==========================================================================================================================================================
; SECTION 25: MANUAL GEAR SYNCHRONIZATION AND LIVE TRANSMISSION SETTINGS
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; CompleteSyncGear(gearNumber, physicalGearAtSync)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Commits manual gear tracking, override authority and notification after the scheduled command succeeds.
; ==========================================================================================================================================================
CompleteSyncGear(gearNumber, physicalGearAtSync) {
    global transmissionIsSequential, virtualGear, gearOverride, lastHPatternSelectedGear
    global sequentialShifterArmed
    global engineStalled
    global statsLastGear

    ClearTransmissionInputState()
    ClearSequentialBrakeResetState()
    ClearStallDetectionState()

    sequentialShifterArmed := false

    if engineStalled {
        HandleHandbrake()
    }

    if gearNumber = -1 {
        virtualGear := -1
        statsLastGear := -1

        if !transmissionIsSequential {
            gearOverride := -1
            lastHPatternSelectedGear := physicalGearAtSync
        } ; end h-pattern override setup

        ShowToolTipMessage("Synced gear reverse")
        return
    } ; end manual reverse branch

    virtualGear := gearNumber
    statsLastGear := gearNumber

    if !transmissionIsSequential {
        gearOverride := gearNumber
    } ; end persistent override selection

    if gearNumber = 0 {
        ShowToolTipMessage("Synced gear neutral")
    } else {
        ShowToolTipMessage("Synced gear " gearNumber)
    } ; end synchronization status
} ; end completesyncgear


; ==========================================================================================================================================================
; SyncGear(gearNumber)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Handles a fixed manual gear hotkey during active gameplay. Validates and clamps the target, sends it before
; resetting transactions, and updates gear/statistics authority.
; Reverse remains tracked as -1 in both modes; H-pattern manual reverse captures the physical position and retains
; authority until physical movement. Forward and neutral also establish H-pattern overrides.
; ==========================================================================================================================================================
SyncGear(gearNumber) {
    global scriptPaused
    global profileSwitchInProgress
    global gearKeys, activeTimedPulse
    global transmissionIsSequential, maxForwardGear
    global engineStalled

    if scriptPaused || profileSwitchInProgress || !IsNFSFocused() {
        return
    } ; end gameplay availability

    if IsObject(activeTimedPulse) && !activeTimedPulse.cancelled && activeTimedPulse.owner.engineTransition {
        return ; ignition owns this pulse; do not select another gear mid-restart/shutdown
    }

    if engineStalled && !SetEngineOffPedalGate(true) {
        return
    } ; end engine-off guard

    if engineStalled && gearNumber = -1 {
        return ; no new reverse selection while off, including manual synchronization
    }

    if !gearKeys.Has(gearNumber) {
        return
    } ; end protocol gear validation

    if gearNumber > maxForwardGear {
        gearNumber := maxForwardGear
    } ; end maximum gear guard

    CancelGameplayTransaction()

    physicalGearAtSync := -2
    if !transmissionIsSequential && gearNumber = -1 {
        physicalGearAtSync := ReadSelectedGear()

        if physicalGearAtSync = -2 {
            ShowToolTipMessage("Reverse sync blocked: shifter position unavailable")
            return
        } ; end physical position validation
    } ; end h-pattern reverse preparation

    if !ScheduleGearToMod(gearNumber, false, false, CompleteSyncGear.Bind(gearNumber, physicalGearAtSync)) {
        ShowToolTipMessage("Manual gear synchronization failed")
    } ; end scheduled output acquisition
} ; end syncgear


; ==========================================================================================================================================================
; SetTransmissionMode(useSequential)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Changes SimRig transmission mode only when gameplay, clutch transaction state and target hardware permit it.
; H-pattern entry requires confirmed physical neutral; sequential entry needs a usable lever or paddle pair.
; Resets mode-specific transactions and input arming; H-pattern disables the shifter handbrake.
; ==========================================================================================================================================================
SetTransmissionMode(useSequential) {
    global scriptPaused
    global activeProfileName, profileSwitchInProgress
    global transmissionIsSequential, lastHPatternSelectedGear
    global hPatternMappingValid, gearButtons, reverseButton
    global requireClutch, clutchActsAsNeutral, lastClutchPressed, clutchNeutralSent
    global sequentialUpshiftButton, sequentialDownshiftButton, sequentialQueueStartGear, sequentialShifterArmed
    global paddleUpshiftButton, paddleDownshiftButton, paddleTargetGear
    global enableShifterHandbrake, shifterHandbrakeArmed
    global engineStalled

    if activeProfileName = "Gamepad" && !useSequential {
        return false
    } ; end profile transmission guard

    if transmissionIsSequential = useSequential {
        return false
    } ; end unchanged-mode guard

    if scriptPaused || profileSwitchInProgress || engineStalled || !IsNFSFocused() {
        return false
    } ; end lifecycle guard

    if lastClutchPressed || clutchNeutralSent || sequentialQueueStartGear != -2 || paddleTargetGear >= 0 {
        ShowToolTipMessage("Mode change blocked: finish clutch transaction")
        return false
    } ; end transaction guard

    if requireClutch || clutchActsAsNeutral {
        if !TryReadProfileClutch(&clutchReleasePercent) {
            ShowToolTipMessage("Mode change blocked: clutch unavailable")
            return false
        } ; end clutch availability

        if IsClutchPressed(clutchReleasePercent) {
            ShowToolTipMessage("Mode change blocked: release clutch first")
            return false
        } ; end physical clutch guard
    } ; end clutch participation

    ; target mode must have a usable physical control path
    if useSequential {
        leverAvailable := HasProfileShiftPair(sequentialUpshiftButton, sequentialDownshiftButton)
            && IsProfileInputAvailable(sequentialUpshiftButton, "Digital") && IsProfileInputAvailable(sequentialDownshiftButton, "Digital")
        paddlesAvailable := HasProfileShiftPair(paddleUpshiftButton, paddleDownshiftButton)
            && IsProfileInputAvailable(paddleUpshiftButton, "Digital") && IsProfileInputAvailable(paddleDownshiftButton, "Digital")
        if !leverAvailable && !paddlesAvailable {
            ShowToolTipMessage("Mode change blocked: sequential inputs unavailable")
            return false
        }
    } else {
        if !hPatternMappingValid {
            ShowToolTipMessage("Mode change blocked: H-pattern mapping unavailable")
            return false
        }
        for buttonName, gearIndex in gearButtons {
            if !IsProfileInputAvailable(buttonName, "Digital") {
                ShowToolTipMessage("Mode change blocked: H-pattern input unavailable")
                return false
            }
        }
        if !IsProfileInputAvailable(reverseButton, "Digital") || ReadSelectedGear() != 0 {
            ShowToolTipMessage("Mode change blocked: H-pattern must be available and neutral")
            return false
        }
    } ; end target hardware validation

    CancelGameplayTransaction()

    transmissionIsSequential := useSequential
    ForceReleaseReversePedalSignals()

    ClearTransmissionInputState()
    ClearSequentialBrakeResetState()
    ClearStallDetectionState(false, true)

    if transmissionIsSequential {
        sequentialShifterArmed := false
    } else {
        lastHPatternSelectedGear := -2
        sequentialShifterArmed := true

        enableShifterHandbrake := false
        shifterHandbrakeArmed := true

        HandleHandbrake()
    } ; end target-mode initialization

    return true
} ; end settransmissionmode


; ==========================================================================================================================================================
; ToggleTransmissionMode()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Requests the opposite SimRig transmission mode and reports success.
; ==========================================================================================================================================================
ToggleTransmissionMode() {
    global activeProfileName
    global transmissionIsSequential

    if activeProfileName = "Gamepad" {
        return
    } ; end unsupported-mode guard

    if SetTransmissionMode(!transmissionIsSequential) {
        ShowLiveModeStatus("Changed: Transmission Mode")
    } ; end successful mode change
} ; end toggletransmissionmode


; ==========================================================================================================================================================
; ToggleSequentialShifterInvert()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Changes SimRig sequential direction and refreshes the effective input bindings.
; ==========================================================================================================================================================
ToggleSequentialShifterInvert() {
    global activeProfileName
    global invertSequentialShifter, sequentialUpshiftButton, sequentialDownshiftButton, sequentialShifterArmed
    global lastUpshiftPressed, lastDownshiftPressed

    if activeProfileName = "Gamepad" {
        return
    } ; end Gamepad guard

    if !HasProfileShiftPair(sequentialUpshiftButton, sequentialDownshiftButton) {
        ShowToolTipMessage("Sequential lever unavailable")
        return
    }

    CancelGameplayTransaction()

    invertSequentialShifter := !invertSequentialShifter

    RefreshActiveSequentialBindings()

    lastUpshiftPressed := false
    lastDownshiftPressed := false

    sequentialShifterArmed := false

    ShowLiveModeStatus("Changed: Sequential Shifter Invert")
} ; end togglesequentialshifterinvert


; ==========================================================================================================================================================
; CompleteLiveTransmissionSettings(nextRequireClutch, nextClutchNeutral, nextMaxGear, targetGear, clutchPressed, keepNeutral, nextQueueStart, physicalSelectionChanged, physicalGear, statusMessage)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Commits a captured settings proposal only after successful gear output, or immediately when engagement
; is intentionally deferred. Success notification belongs to this commit, not the scheduling request.
; ==========================================================================================================================================================
CompleteLiveTransmissionSettings(nextRequireClutch, nextClutchNeutral, nextMaxGear, targetGear, clutchPressed, keepNeutral, nextQueueStart, physicalSelectionChanged, physicalGear, statusMessage) {
    global transmissionIsSequential, maxForwardGear, virtualGear, gearOverride, lastHPatternSelectedGear
    global requireClutch, clutchActsAsNeutral, lastClutchPressed, clutchNeutralSent
    global sequentialQueueStartGear
    global statsLastGear

    requireClutch := nextRequireClutch
    clutchActsAsNeutral := nextClutchNeutral
    maxForwardGear := nextMaxGear
    virtualGear := targetGear

    if !transmissionIsSequential {
        gearOverride := targetGear

        if physicalSelectionChanged {
            lastHPatternSelectedGear := physicalGear
        } ; end physical history update
    } ; end h-pattern synchronization

    DisarmEdgeInputs()
    ClearClutchTransactionState()

    sequentialQueueStartGear := nextQueueStart
    lastClutchPressed := clutchPressed && (nextRequireClutch || nextClutchNeutral)
    clutchNeutralSent := keepNeutral
    statsLastGear := targetGear

    ClearSequentialBrakeResetState()
    ClearStallDetectionState(false, true)

    ShowLiveModeStatus(statusMessage)
} ; end completelivetransmissionsettings


; ==========================================================================================================================================================
; ApplyLiveTransmissionSettings(nextRequireClutch, nextClutchNeutral, nextMaxGear, statusMessage)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reconciles the current gear and any accepted deferred shifts before applying clutch or maximum-gear changes.
; Keeps neutral or defers engagement when required; otherwise sends the authoritative gear before committing.
; Preserves or rebuilds only the transaction still needed by the new settings. True means accepted;
; only the completion callback announces success. A no-output deferred proposal commits immediately.
; ==========================================================================================================================================================
ApplyLiveTransmissionSettings(nextRequireClutch, nextClutchNeutral, nextMaxGear, statusMessage) {
    global scriptPaused
    global profileSwitchInProgress
    global gearKeys
    global transmissionIsSequential, virtualGear, lastSentGear, gearOverride, lastHPatternSelectedGear
    global requireClutch, clutchActsAsNeutral, lastClutchPressed, clutchNeutralSent, clutchStartGear
    global sequentialQueueStartGear
    global paddleTargetGear
    global engineStalled

    if scriptPaused || profileSwitchInProgress || engineStalled || !IsNFSFocused() {
        return false
    } ; end lifecycle guard

    if !gearKeys.Has(nextMaxGear) {
        return false
    } ; end gear-limit validation

    CancelGameplayTransaction()
    previousCritical := A_IsCritical
    Critical "On"

    try {
        needsClutchRead := requireClutch || clutchActsAsNeutral || nextRequireClutch || nextClutchNeutral
        needsClutchRead := needsClutchRead || lastClutchPressed || clutchNeutralSent || sequentialQueueStartGear != -2 || paddleTargetGear >= 0

        if needsClutchRead {
            if !TryReadProfileClutch(&clutchReleasePercent) {
                return false
            } ; end clutch-read failure

            clutchPressed := IsClutchPressed(clutchReleasePercent)
        } else {
            clutchPressed := false
        } ; end clutch snapshot

        physicalSelectionChanged := false
        physicalGear := -2

        if transmissionIsSequential {
            targetGear := virtualGear
        } else {
            physicalGear := ReadSelectedGear()

            if physicalGear < 0 {
                return false
            } ; end physical position guard

            physicalSelectionChanged := lastHPatternSelectedGear != -2 && physicalGear != lastHPatternSelectedGear

            if physicalSelectionChanged {
                targetGear := physicalGear
            } else if paddleTargetGear >= 0 {
                targetGear := paddleTargetGear
            } else if gearOverride != -2 {
                targetGear := gearOverride
            } else if clutchActsAsNeutral && clutchPressed && clutchStartGear >= 0 {
                targetGear := clutchStartGear
            } else {
                targetGear := virtualGear
            } ; end h-pattern gear authority resolution
        } ; end transmission-specific target selection

        targetGear := Min(targetGear, nextMaxGear)

        if !gearKeys.Has(targetGear) {
            return false
        } ; end target validation

        keepNeutral := nextClutchNeutral && clutchPressed
        deferEngagement := !keepNeutral && nextRequireClutch && clutchPressed

        nextQueueStart := -2

        if transmissionIsSequential && deferEngagement {
            if sequentialQueueStartGear != -2 {
                nextQueueStart := sequentialQueueStartGear
            } else if lastSentGear != targetGear {
                nextQueueStart := lastSentGear
            } ; end queue-start selection
        } ; end sequential deferral

        completion := CompleteLiveTransmissionSettings.Bind(nextRequireClutch, nextClutchNeutral, nextMaxGear,
            targetGear, clutchPressed, keepNeutral, nextQueueStart, physicalSelectionChanged, physicalGear, statusMessage)
        if !deferEngagement {
            outputGear := keepNeutral ? 0 : targetGear
            return ScheduleGearToMod(outputGear, false, false, completion)
        } ; end immediate output

        completion.Call() ; no physical command required for this deferred configuration
        return true
    } finally {
        Critical(previousCritical)
    } ; end protected configuration transaction
} ; end applylivetransmissionsettings


; ==========================================================================================================================================================
; ToggleClutchRequired()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Changes clutch-required shifting through the shared live reconciliation transaction.
; ==========================================================================================================================================================
ToggleClutchRequired() {
    global maxForwardGear
    global requireClutch, clutchActsAsNeutral, clutchAxis

    if !requireClutch && clutchAxis = "" {
        ShowToolTipMessage("Clutch feature unavailable: configure a usable clutch input")
        return
    }

    if !ApplyLiveTransmissionSettings(!requireClutch, clutchActsAsNeutral, maxForwardGear, "Changed: Clutch Required") {
        ShowToolTipMessage("Clutch-required change blocked: cannot safely synchronize")
        return
    } ; end failed configuration transaction
} ; end toggleclutchrequired


; ==========================================================================================================================================================
; ToggleClutchNeutral()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Changes clutch-to-neutral behavior through the shared live reconciliation transaction.
; ==========================================================================================================================================================
ToggleClutchNeutral() {
    global maxForwardGear
    global requireClutch, clutchActsAsNeutral, clutchAxis

    if !clutchActsAsNeutral && clutchAxis = "" {
        ShowToolTipMessage("Clutch feature unavailable: configure a usable clutch input")
        return
    }

    if !ApplyLiveTransmissionSettings(requireClutch, !clutchActsAsNeutral, maxForwardGear, "Changed: Clutch -> Neutral") {
        ShowToolTipMessage("Clutch-neutral change blocked: cannot safely synchronize")
        return
    } ; end failed configuration transaction
} ; end toggleclutchneutral


; ==========================================================================================================================================================
; ToggleMaxForwardGear(*)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Cycles the maximum forward-gear setting 5 -> 6 -> 7 -> 5 through the live reconciliation transaction.
; ==========================================================================================================================================================
ToggleMaxForwardGear(*) {
    global maxForwardGear
    global requireClutch, clutchActsAsNeutral

    nextMaxGear := maxForwardGear = 5 ? 6 : maxForwardGear = 6 ? 7 : 5

    if !ApplyLiveTransmissionSettings(requireClutch, clutchActsAsNeutral, nextMaxGear, "Changed: Gearbox Limit") {
        ShowToolTipMessage("Gearbox-limit change blocked: cannot safely synchronize")
        return
    } ; end failed configuration transaction
} ; end togglemaxforwardgear


; ==========================================================================================================================================================
; SECTION 26: HANDBRAKE AND PARKING BRAKE
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; ReadHandbrakeAxis(snapshot := 0, &readable := false)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads the optional SimRig analog lever and normalizes its polarity to 0-100% actuation. A blank, unreadable or
; invalid axis reports released. Readability is returned separately so a failed read cannot rearm parking input.
; ==========================================================================================================================================================
ReadHandbrakeAxis(snapshot := 0, &readable := false) {
    global handbrakeAxis, handbrakeAxisIncreasesWhenPulled

    readable := false
    if handbrakeAxis = "" {
        readable := true ; absent optional source is inactive
        return 0
    } ; end optional input guard

    if !ReadSnapshotInput(handbrakeAxis, &handbrakeValue, snapshot) {
        return 0
    } ; end input availability guard

    if !IsNumber(handbrakeValue) || handbrakeValue < 0 || handbrakeValue > 100 {
        return 0
    } ; end numeric validation

    if !handbrakeAxisIncreasesWhenPulled {
        handbrakeValue := 100 - handbrakeValue
    } ; end polarity normalization

    readable := true
    return handbrakeValue
} ; end readhandbrakeaxis


; ==========================================================================================================================================================
; IsShifterHandbrakeActive(snapshot := 0, &readable := false)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads the optional SimRig sequential shifter handbrake. Requires a successfully observed released position before
; arming and disarms on an unreadable input. Readability excludes a held, not-yet-armed slot; this is not release
; evidence for the parking latch. Sequential shift conflicts are handled separately.
; ==========================================================================================================================================================
IsShifterHandbrakeActive(snapshot := 0, &readable := false) {
    global transmissionIsSequential
    global enableShifterHandbrake, shifterHandbrakeButton, shifterHandbrakeArmed

    readable := false
    if !enableShifterHandbrake || !transmissionIsSequential {
        readable := true
        return false
    } ; end inactive-mode guard

    if !ReadSnapshotInput(
        shifterHandbrakeButton,
        &handbrakeSlotPressed,
        snapshot
    ) {
        shifterHandbrakeArmed := false
        return false
    } ; end unreadable-input guard

    if !shifterHandbrakeArmed {
        if !handbrakeSlotPressed {
            shifterHandbrakeArmed := true
            readable := true
        } ; end released-state check

        return false
    } ; end re-arm gate

    readable := true
    return handbrakeSlotPressed
} ; end isshifterhandbrakeactive


; ==========================================================================================================================================================
; IsAnalogHandbrakeActive(snapshot := 0, &readable := false, requireReleaseEvidence := false)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reads the active profile's normal handbrake: Gamepad's calibrated digital action (including axes, keys and POV) or
; the SimRig USB lever threshold. Unavailable sources report inactive but cannot rearm parking input. When a
; release must be observed, check the Gamepad analog release threshold even if hysteresis history was reset.
; ==========================================================================================================================================================
IsAnalogHandbrakeActive(snapshot := 0, &readable := false, requireReleaseEvidence := false) {
    global activeProfileName
    global gamepadInputDefinitions, gamepadActivationSettings
    global handbrakeThreshold

    readable := false

    if activeProfileName = "Gamepad" {
        if !ReadGamepadDigitalAction("Handbrake", &pressed, snapshot) {
            return false
        } ; end controller read guard

        readable := true
        if requireReleaseEvidence && !pressed && gamepadInputDefinitions["Handbrake"].kind = "Axis" {
            if !ReadGamepadActionPercent("Handbrake", &percent, snapshot)
                || percent > gamepadActivationSettings["Handbrake"].off {
                readable := false ; hysteresis gap is not a confirmed release after an input-state reset
            }
        } ; end analog release confirmation
        return pressed
    } ; end gamepad profile branch

    return ReadHandbrakeAxis(snapshot, &readable) > handbrakeThreshold
} ; end isanaloghandbrakeactive


; ==========================================================================================================================================================
; UpdateHandbrakeSource(pressed, readable, &armed, toggleMode)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; In toggle mode, return a single activation per valid release/press cycle. In normal mode, return the held level
; once rearmed; a successful restart requires release before a held control may apply braking again.
; ==========================================================================================================================================================
UpdateHandbrakeSource(pressed, readable, &armed, toggleMode) {
    if !readable {
        if toggleMode {
            armed := false ; a missing reading cannot serve as a release
        }
        return false
    } ; end unavailable-input guard

    if !pressed {
        armed := true
        return false
    } ; end observed release

    if !armed {
        return false
    } ; end held-input guard

    if toggleMode {
        armed := false ; consume this pull until a valid release
    }
    return true
} ; end updatehandbrakesource


; ==========================================================================================================================================================
; HandleHandbrake(snapshot := 0)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Arbitrates momentary handbrake inputs when running and a manual parking latch when off. Both physical sources
; have independent release-to-rearm gates. Forced braking follows last completed non-neutral gear output (or output/
; gate uncertainty) independently of the parking latch. Changes HandbrakeKey only on success.
; Guards paused/unfocused gameplay. Gremlin's separate reverse brake-to-vJoy output is not controlled here.
; Optional snapshot is owned by the current scan; omitting it preserves fresh reads for direct callers.
; ==========================================================================================================================================================
HandleHandbrake(snapshot := 0) {
    global scriptPaused
    global handbrakeKey, gearOutputUncertain
    global lastSentGear
    global handbrakeHeld, parkingHandbrakeLatched, parkingPhysicalArmed, parkingShifterArmed
    global engineStalled, engineOffSignalHeld

    if scriptPaused || !IsNFSFocused() {
        if engineStalled {
            parkingPhysicalArmed := false
            parkingShifterArmed := false
        } ; end inactive parking input rearm
        if handbrakeHeld && TrySetOutputKeyState(handbrakeKey, false) {
            handbrakeHeld := false
        } ; end inactive-output release

        return
    } ; end gameplay availability guard

    ; evaluates both sources even if the other has already requested braking
    physicalPressed := IsAnalogHandbrakeActive(snapshot, &physicalReadable, !parkingPhysicalArmed)
    shifterPressed := IsShifterHandbrakeActive(snapshot, &shifterReadable)
    physicalRequest := UpdateHandbrakeSource(physicalPressed, physicalReadable, &parkingPhysicalArmed, engineStalled)
    shifterRequest := UpdateHandbrakeSource(shifterPressed, shifterReadable, &parkingShifterArmed, engineStalled)

    if engineStalled && (physicalRequest || shifterRequest) {
        parkingHandbrakeLatched := !parkingHandbrakeLatched ; simultaneous pulls toggle only once
    } ; end manual parking toggle

    ; forced engine resistance and the manual parking latch are independent
    forcedHandbrake := engineStalled && (engineOffSignalHeld != 1 || gearOutputUncertain || lastSentGear != 0)
    handbrakeRequested := engineStalled ? (forcedHandbrake || parkingHandbrakeLatched)
        : (physicalRequest || shifterRequest)

    if handbrakeRequested = handbrakeHeld {
        return
    } ; end unchanged-output guard

    if TrySetOutputKeyState(handbrakeKey, handbrakeRequested) {
        handbrakeHeld := handbrakeRequested
    } ; end output transition
} ; end handlehandbrake


; ==========================================================================================================================================================
; ToggleShifterHandbrake(*)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Toggles the optional SimRig sequential shifter handbrake. Enabling it requires sequential mode and a usable
; configured slot; resets relevant input arming.
; ==========================================================================================================================================================
ToggleShifterHandbrake(*) {
    global activeProfileName
    global transmissionIsSequential
    global sequentialShifterArmed
    global paddleUpshiftButton, paddleDownshiftButton
    global enableShifterHandbrake, shifterHandbrakeButton, shifterHandbrakeConflict, shifterHandbrakeArmed

    if activeProfileName = "Gamepad" {
        return
    } ; end Gamepad guard

    if !enableShifterHandbrake {
        if !IsProfileInputAvailable(shifterHandbrakeButton, "Digital") {
            ShowToolTipMessage("Shifter handbrake unavailable")
            return
        }
        if shifterHandbrakeConflict && !(HasProfileShiftPair(paddleUpshiftButton, paddleDownshiftButton)
            && IsProfileInputAvailable(paddleUpshiftButton, "Digital") && IsProfileInputAvailable(paddleDownshiftButton, "Digital")) {
            ShowToolTipMessage("Shifter handbrake blocked: would disable the only shift pair")
            return
        }
        if !transmissionIsSequential && !SetTransmissionMode(true) {
            return
        } ; end sequential-mode requirement

        CancelGameplayTransaction()

        enableShifterHandbrake := true

        shifterHandbrakeArmed := false

    ; Disables shifter handbrake
    } else {
        CancelGameplayTransaction()

        enableShifterHandbrake := false
        shifterHandbrakeArmed := true

        sequentialShifterArmed := false

        HandleHandbrake()
    } ; end feature-state branch

    ShowLiveModeStatus("Changed: Shifter Handbrake")
} ; end toggleshifterhandbrake


; ==========================================================================================================================================================
; SECTION 27: ENGINE SIMULATION, IGNITION AND STALL DETECTION
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; ClearStallDetectionState(preserveEngagement := false, resetDriverShift := false)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Clears pending clutch evidence, one-shot release eligibility, driving-input activation and the low-input timer.
; Temporary telemetry failures and brake-reset grace may retain an already completed engagement. Explicit
; session, mode, profile or engine resets also clear the optional-clutch first-shift gate; focus/pause and
; temporary input loss do not pretend that a previously completed driver shift never happened.
; ==========================================================================================================================================================
ClearStallDetectionState(preserveEngagement := false, resetDriverShift := false) {
    global stallDetectionArmed, stallClutchNeutralPending, stallEngagementGear, stallDriveArmed, stallDriverShiftSeen
    global noInputStallStartTime

    stallDetectionArmed := false
    stallClutchNeutralPending := false
    stallDriveArmed := false
    noInputStallStartTime := 0

    if !preserveEngagement {
        stallEngagementGear := 0
    } ; end engagement reset

    if resetDriverShift {
        stallDriverShiftSeen := false
    } ; end first-shift reset
} ; end clearstalldetectionstate


; ==========================================================================================================================================================
; OpenStallClutchCycle()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Opens a stall-only neutral transaction. Called after a successful clutch-neutral output, or after a valid
; clutch press when neutral output is disabled but the clutch is required. No gear or transmission state changes.
; An engagement in first/reverse must complete before either stall mechanism becomes eligible.
; ==========================================================================================================================================================
OpenStallClutchCycle() {
    global stallDetectionArmed, stallClutchNeutralPending, stallEngagementGear, stallDriveArmed, noInputStallStartTime

    stallClutchNeutralPending := true
    stallDetectionArmed := false
    stallEngagementGear := 0
    stallDriveArmed := false
    noInputStallStartTime := 0
} ; end openstallclutchcycle


; ==========================================================================================================================================================
; GetStallEligibleGear(brakePercent, selectedGear := -2)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Returns -1 for reverse, 1 for first or 0 for no eligible gear. Includes persistent reverse selection and the
; H-pattern target retained during temporary clutch-neutral.
; ==========================================================================================================================================================
GetStallEligibleGear(brakePercent, selectedGear := -2) {
    global transmissionIsSequential, virtualGear, lastSentGear, gearOverride
    global clutchNeutralSent
    global paddleTargetGear

    if transmissionIsSequential {
        return virtualGear = -1 || virtualGear = 1 ? virtualGear : 0
    } ; end sequential gear resolution

    if selectedGear = -2 {
        return 0
    } ; end physical gear validity

    if IsHPatternReverseSelected(selectedGear) {
        return -1
    } ; end reverse selection

    if clutchNeutralSent {
        if paddleTargetGear >= 0 {
            targetGear := paddleTargetGear
        } else if gearOverride >= 0 {
            targetGear := gearOverride
        } else {
            targetGear := selectedGear
        } ; end final gear authority

        return targetGear = 1 ? 1 : 0
    } ; end clutch-neutral gear resolution

    if lastSentGear = -1 && IsBrakePedalActive(brakePercent) {
        return 0
    } ; end reverse fallback guard

    return virtualGear = 1 ? 1 : 0
} ; end getstalleligiblegear


; ==========================================================================================================================================================
; IsClutchFullyPressedForRestart(clutchValue)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Tests normalized clutch release against RestartClutchThreshold.
; ==========================================================================================================================================================
IsClutchFullyPressedForRestart(clutchValue) {
    global restartClutchThreshold

    return clutchValue <= restartClutchThreshold
} ; end isclutchfullypressedforrestart


; ==========================================================================================================================================================
; SetEngineOffPedalGate(blocked, force := false)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Independent higher-priority Gremlin inhibit. Held across pause/focus and profile changes while the engine is off.
; Release is permitted without focus; a failed transition remains unknown for retry. Activate inhibition first,
; then release pre-existing physical driving-key output on initial entry or explicit resynchronization.
; No Gremlin acknowledgement is available; true means the key event was emitted.
; ==========================================================================================================================================================
SetEngineOffPedalGate(blocked, force := false) {
    global forwardKey, reverseKey
    global engineOffSignalKey, engineOffSignalHeld

    if !force && engineOffSignalHeld = (blocked ? 1 : 0) {
        return true
    }

    if blocked {
        engineOffSignalHeld := -1
    }
    if !TrySetOutputKeyState(engineOffSignalKey, blocked) {
        engineOffSignalHeld := -1
        return false
    }

    if blocked {
        ; releases pre-existing driving keys on initial inhibition or explicit resynchronization
        forwardReleased := TrySetOutputKeyState(forwardKey, false)
        reverseReleased := TrySetOutputKeyState(reverseKey, false)
        if !forwardReleased || !reverseReleased {
            return false
        }
    }

    engineOffSignalHeld := blocked ? 1 : 0
    return true
} ; end setengineoffpedalgate


; ==========================================================================================================================================================
; IsEngineOffKeyboardBlocked(*)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Context predicate for physical forward/reverse hook hotkeys. The provisional engine-off signal also blocks during
; shutdown effects. Synthetic SendEvent pulses at default send level bypass the hook; no global keyboard block.
; ==========================================================================================================================================================
IsEngineOffKeyboardBlocked(*) {
    global engineStalled, engineOffSignalHeld

    return (engineStalled || engineOffSignalHeld != 0) && IsNFSFocused()
} ; end isengineoffkeyboardblocked


; ==========================================================================================================================================================
; RegisterEngineOffKeyboardBlock()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Registers non-passthrough wildcard keyboard hooks for configured driving keys, including key-up. Other keys
; remain available. Fails startup rather than advertising pedal inhibition without the required keyboard hooks.
; ==========================================================================================================================================================
RegisterEngineOffKeyboardBlock() {
    global forwardKey, reverseKey, handbrakeKey

    keys := Map()
    for keyName in [forwardKey, reverseKey] {
        vk := GetKeyVK(keyName)
        if !vk || IsJoystickAxisBinding(keyName) || RegExMatch(keyName, "i)Joy") {
            throw Error("Engine-off suppression requires valid keyboard driving keys: " keyName)
        }
        if vk = GetKeyVK(handbrakeKey) {
            throw Error("Engine-off driving keys must differ from HandbrakeKey")
        }
        keys[Format("vk{:02X}", vk)] := true
    }

    HotIf(IsEngineOffKeyboardBlocked)
    try {
        for keyName in keys {
            Hotkey("$*" keyName, (*) => 0, "On")
            Hotkey("$*" keyName " Up", (*) => 0, "On")
        }
    } finally {
        HotIf()
    }
} ; end registerengineoffkeyboardblock


; ==========================================================================================================================================================
; TapThrottleBlip(completion)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Starts a scheduled ignition effect and reports acquisition only; completion is mandatory.
; ==========================================================================================================================================================
TapThrottleBlip(completion) {
    global forwardKey
    global throttleBlipMs

    return IsObject(BeginTimedPulse(forwardKey, throttleBlipMs, false, true, completion))
} ; end tapthrottleblip


; ==========================================================================================================================================================
; CompleteEngineRestart()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Runs only after the scheduled ignition blip has completed with current output authority. Rechecks the physical
; H-pattern neutral position, restores Default reverse routing before releasing F21, then commits engine running.
; ==========================================================================================================================================================
CompleteEngineRestart() {
    global activeGameplayTransaction
    global transmissionIsSequential
    global parkingHandbrakeLatched, parkingPhysicalArmed, parkingShifterArmed
    global engineStalled

    AssertGameplayOutputContext(activeGameplayTransaction)
    if !transmissionIsSequential && !IsPhysicalShifterNeutral() {
        activeGameplayTransaction.engineTransition := false
        ShowToolTipMessage("Restart failed: shifter left neutral")
        return
    } ; end fresh physical-neutral validation

    if !ForceReleaseReversePedalSignals() {
        activeGameplayTransaction.engineTransition := false
        ShowToolTipMessage("Restart failed: cannot restore reverse routing")
        return
    } ; end default routing before pedal release

    if !SetEngineOffPedalGate(false) {
        SetEngineOffPedalGate(true, true) ; remain inhibited after a failed restore
        activeGameplayTransaction.engineTransition := false
        ShowToolTipMessage("Restart failed: cannot restore pedal routing")
        return
    } ; end pedal restoration

    engineStalled := false
    parkingHandbrakeLatched := false
    parkingPhysicalArmed := false
    parkingShifterArmed := false ; ignore held controls until released

    activeGameplayTransaction.engineTransition := false
    UpdateEngineOffInputToolTip(0, true)
    HandleHandbrake()
    ShowToolTipMessage("Engine started")
} ; end completeenginerestart


; ==========================================================================================================================================================
; CompleteRestartNeutral()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Commits the completed restart-neutral command, discards deferred selections, and starts the ignition blip
; under the same transaction owner. The engine stays off until CompleteEngineRestart succeeds.
; ==========================================================================================================================================================
CompleteRestartNeutral() {
    global activeGameplayTransaction
    global transmissionIsSequential, virtualGear, lastHPatternSelectedGear
    global sequentialShifterArmed
    global statsLastGear

    ; neutral is already emitted; do not resurrect the pre-restart destination if a later step fails
    virtualGear := 0
    statsLastGear := 0
    ClearTransmissionInputState()
    ClearSequentialBrakeResetState()
    ClearStallDetectionState(false, true)
    sequentialShifterArmed := false
    if !transmissionIsSequential {
        lastHPatternSelectedGear := 0
    }

    if !TapThrottleBlip(CompleteEngineRestart) {
        activeGameplayTransaction.engineTransition := false
        ShowToolTipMessage("Restart failed: cannot start throttle blip")
    } ; end ignition effect acquisition; completion owns engine-state commit
} ; end completerestartneutral


; ==========================================================================================================================================================
; TryRestartEngine(snapshot := 0)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Restarts only during active gameplay. H-pattern always requires a readable physical neutral position, even
; if clutch-neutral or manual synchronization already sent neutral. Sequential may restart from any gear;
; a successful neutral command discards the previous destination and all deferred clutch/shift transactions.
; Required clutch input is checked before output. Driving pedals need not be released; F21 stays active through
; neutral and the blip.
; A completed neutral command commits neutral tracking even if the later blip or routing restoration fails.
; The blip is deadline-driven; the original transaction is retained by its single owned pulse.
; The engine remains off on failure. H-pattern neutral is checked again after the blip using fresh input.
; Reverse signals are explicitly released before F21 is released so sequential restarts in Default routing.
; Shift inputs must return to their released state before accepting a new selection. Optional snapshot is owned
; by the current scan; direct callers and post-blip checks read fresh input.
; ==========================================================================================================================================================
TryRestartEngine(snapshot := 0) {
    global scriptPaused
    global profileSwitchInProgress
    global activeGameplayTransaction
    global transmissionIsSequential
    global requireClutch
    global enableStalling, engineStalled

    if scriptPaused || profileSwitchInProgress || !IsNFSFocused() {
        return
    } ; end ignition availability guard

    if !enableStalling || !engineStalled {
        return
    } ; end restart-state guard

    if !SetEngineOffPedalGate(true) {
        ShowToolTipMessage("Restart blocked: cannot inhibit pedals")
        return
    } ; end pedal inhibition guard

    if !transmissionIsSequential && !IsPhysicalShifterNeutral(snapshot) {
        ShowToolTipMessage("Restart blocked: shifter not neutral")
        return
    } ; end H-pattern physical-neutral guard

    if requireClutch {
        if !TryReadProfileClutch(&restartClutchRelease, snapshot) {
            ShowToolTipMessage("Restart blocked: clutch input unavailable")
            return
        } ; end clutch availability

        if !IsClutchFullyPressedForRestart(restartClutchRelease) {
            ShowToolTipMessage("Restart blocked: press clutch fully")
            return
        } ; end restart threshold
    } ; end optional clutch requirement

    CancelGameplayTransaction()
    activeGameplayTransaction.engineTransition := true

    if !ScheduleGearToMod(0, false, false, CompleteRestartNeutral) {
        activeGameplayTransaction.engineTransition := false
        ShowToolTipMessage("Restart failed: cannot send neutral")
    } ; end scheduled neutral acquisition
} ; end tryrestartengine


; ==========================================================================================================================================================
; CompleteEngineOffState(playStallJerk, statusMessage)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Commits shutdown and its statistic after any required output has completed; retains the engaged gear.
; ==========================================================================================================================================================
CompleteEngineOffState(playStallJerk, statusMessage) {
    global activeGameplayTransaction
    global transmissionIsSequential, virtualGear, lastSentGear
    global clutchNeutralSent
    global sequentialQueueStartGear, sequentialShifterArmed
    global parkingHandbrakeLatched, parkingPhysicalArmed, parkingShifterArmed
    global engineStalled
    global statsLastGear

    AssertGameplayOutputContext(activeGameplayTransaction)
    engineStalled := true
    parkingHandbrakeLatched := false
    parkingPhysicalArmed := false
    parkingShifterArmed := false ; require a fresh pull after shutdown
    if transmissionIsSequential && virtualGear < 0
        && (lastSentGear != -1 || sequentialQueueStartGear != -2 || clutchNeutralSent) {
        virtualGear := 0 ; remove a deferred reverse destination
        statsLastGear := 0 ; policy normalization is not a new shift
    }
    ClearSequentialBrakeResetState()

    sequentialShifterArmed := false

    if playStallJerk {
        RecordStall()
    } ; end committed automatic stall statistic

    activeGameplayTransaction.engineTransition := false
    HandleHandbrake()
    UpdateEngineOffInputToolTip()
    ShowToolTipMessage(statusMessage)
} ; end completeengineoffstate


; ==========================================================================================================================================================
; EnterEngineOffState(playStallJerk, statusMessage, stallGear := 1)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Schedules the optional directional stall jerk before committing simulated engine-off state. Blocks driving input
; before the jerk and preserves engaged gear and clutch transactions. Cancellation releases provisional inhibition.
; ==========================================================================================================================================================
EnterEngineOffState(playStallJerk, statusMessage, stallGear := 1) {
    global forwardKey, reverseKey, activeGameplayTransaction, activeTimedPulse
    global engineStalled, throttleBlipMs

    if engineStalled {
        return
    } ; end duplicate engine-off guard

    AssertGameplayOutputContext(activeGameplayTransaction)
    CancelGameplayTransaction()
    activeGameplayTransaction.engineTransition := true

    ClearStallDetectionState(false, true)
    ReleaseReverseAssistQuietly()

    if !SetEngineOffPedalGate(true) {
        SetEngineOffPedalGate(false)
        activeGameplayTransaction.engineTransition := false
        ShowToolTipMessage("Engine shutdown failed: cannot inhibit pedals")
        return
    }
    ForceReleaseReversePedalSignals() ; F21 already has priority

    if playStallJerk {
        jerkKey := stallGear = -1 ? reverseKey : forwardKey
        if IsObject(BeginTimedPulse(jerkKey, throttleBlipMs, false, true,
            CompleteEngineOffState.Bind(playStallJerk, statusMessage))) {
            return ; engine state commits only in the completion callback
        }
        if IsObject(activeTimedPulse) {
            CancelGameplayTransaction(false) ; do not commit while a failed key release is outstanding
            ShowToolTipMessage("Engine shutdown cancelled: key release pending")
            return
        }
    } ; end optional directional effect acquisition (best effort, as before)

    CompleteEngineOffState(playStallJerk, statusMessage)
} ; end enterengineoffstate


; ==========================================================================================================================================================
; ShutOffEngine()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Manually enters engine-off state without a stall jerk.
; ==========================================================================================================================================================
ShutOffEngine() {
    EnterEngineOffState(false, "Engine shut off")
} ; end shutoffengine


; ==========================================================================================================================================================
; ProcessIgnitionRequest(snapshot := 0)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Handles the ignition request by shutting off or restarting the simulated engine when stalling is enabled and
; gameplay is active.
; ==========================================================================================================================================================
ProcessIgnitionRequest(snapshot := 0) {
    global scriptPaused
    global profileSwitchInProgress
    global activeTimedPulse
    global enableStalling, engineStalled

    if scriptPaused || profileSwitchInProgress || !IsNFSFocused() {
        return
    } ; end ignition availability guard

    if IsObject(activeTimedPulse) && !activeTimedPulse.cancelled && activeTimedPulse.owner.engineTransition {
        return ; an ignition transition is already underway
    }

    if !enableStalling {
        return
    } ; end feature gate

    if engineStalled {
        TryRestartEngine(snapshot)
    } else {
        ShutOffEngine()
    } ; end ignition state branch
} ; end processignitionrequest


; ==========================================================================================================================================================
; HandleIgnitionButton(*)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Hotkey callback for SimRig ignition. Ignores AutoHotkey callback arguments and uses fresh physical reads.
; ==========================================================================================================================================================
HandleIgnitionButton(*) {
    RunGameplayTransaction(ProcessIgnitionRequest)
} ; end handleignitionbutton


; ==========================================================================================================================================================
; HandleGamepadIgnition(snapshot := 0)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Polls the calibrated Gamepad ignition action and routes an accepted edge through the common ignition handler.
; Returns true when an ignition edge was dispatched (even if restart is refused), requiring a new sampling epoch
; before normal gameplay resumes. An acquired ignition effect ends the scan until its completion.
; Restart preflight shares raw samples; post-blip handbrake reads are fresh.
; ==========================================================================================================================================================
HandleGamepadIgnition(snapshot := 0) {
    global activeProfileName
    global gamepadDigitalInputState
    global enableStalling

    if activeProfileName != "Gamepad" || !enableStalling {
        return false
    } ; end profile/feature guard

    wasPressed := gamepadDigitalInputState.Get("Ignition", false)
    if !ReadGamepadDigitalAction("Ignition", &isPressed, snapshot) {
        return false
    } ; end input-validity gate

    if isPressed && !wasPressed {
        ProcessIgnitionRequest(snapshot)
        return true
    } ; end ignition edge

    return false
} ; end handlegamepadignition


; ==========================================================================================================================================================
; CompleteOffGearRecovery(recoveryGear)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Reconciles a completed interrupted off-state command without incrementing shift statistics.
; ==========================================================================================================================================================
CompleteOffGearRecovery(recoveryGear) {
    global virtualGear
    global statsLastGear

    if virtualGear < 0 {
        virtualGear := recoveryGear
        statsLastGear := recoveryGear
    }
    HandleHandbrake()
} ; end completeoffgearrecovery


; ==========================================================================================================================================================
; MaintainStalledState(snapshot := 0)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Processes clutch and gear selection without reverse assist, brake reset, automatic stalling or periodic neutral sends.
; The automatic handbrake follows completed gear output; physical handbrake remains independent. Returns true
; when the engine-off path owns the scan.
; ==========================================================================================================================================================
MaintainStalledState(snapshot := 0) {
    global scriptPaused
    global activeProfileName
    global gamepadDigitalInputState, gamepadDigitalInputArmed
    global activeGameplayTransaction, activeTimedPulse, gearOutputUncertain
    global transmissionIsSequential, lastSentGear
    global requireClutch, clutchActsAsNeutral
    global sequentialShifterArmed
    global paddleSyncConfigured
    global engineStalled

    if !engineStalled {
        return false
    } ; end stalled-state check

    if scriptPaused || !IsNFSFocused() {
        return true
    } ; end gameplay availability guard

    if !SetEngineOffPedalGate(true) {
        HandleHandbrake(snapshot)
        return true
    }
    SetReversePedalState("Default")
    ReleaseReverseAssistQuietly()
    HandleHandbrake(snapshot)

    if gearOutputUncertain {
        recoveryGear := Max(lastSentGear, 0) ; never reissue reverse while off
        ScheduleGearToMod(recoveryGear, false, false, CompleteOffGearRecovery.Bind(recoveryGear))
        return true
    }

    selectedGear := transmissionIsSequential ? -2 : ReadSelectedGear(snapshot)
    clutchPressed := false
    clutchReadable := true
    if requireClutch || clutchActsAsNeutral {
        clutchReadable := TryReadProfileClutch(&clutchValue, snapshot)
        if clutchReadable {
            clutchPressed := IsClutchPressed(clutchValue)
        }
    }
    if !clutchReadable || (!transmissionIsSequential && selectedGear = -2) {
        ; disarm only transmission edges; ignition and physical handbrake remain independent
        ClearEdgeInputState()
        sequentialShifterArmed := false
        if activeProfileName = "Gamepad" {
            for action in ["Upshift", "Downshift"] {
                gamepadDigitalInputState[action] := false
                gamepadDigitalInputArmed[action] := false
            }
        }
        return true
    } ; end unavailable off-state transmission input

    paddleShiftEngaged := false
    if paddleSyncConfigured {
        paddleShiftEngaged := HandlePaddleShift(clutchPressed, selectedGear, snapshot)
        if IsObject(activeTimedPulse) || gearOutputUncertain {
            return true ; scheduled paddle output owns the scan
        }
    }
    if transmissionIsSequential {
        HandleSequentialTransmission(clutchPressed, paddleShiftEngaged, snapshot)
        if IsObject(activeTimedPulse) || gearOutputUncertain {
            return true ; handbrake will be serviced by the pump and completion
        }
    } else {
        HandleHPatternTransmission(clutchPressed, 0, 0, selectedGear)
        if IsObject(activeTimedPulse) || gearOutputUncertain {
            return true ; retain provisional selector authority until the pulse completes
        }
        activeGameplayTransaction.selectorCheckpoint := 0
    }
    HandleHandbrake(snapshot) ; use the newly completed gear output, not a deferred selection
    return true
} ; end maintainstalledstate


; ==========================================================================================================================================================
; ShouldSuppressStallForBrakeReset(brakePercent)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Preserves sequential brake-reset stall immunity while braking, then for the configured grace period after brake
; release.
; ==========================================================================================================================================================
ShouldSuppressStallForBrakeReset(brakePercent) {
    global transmissionIsSequential
    global enableBrakeHoldGearReset, brakeResetStallGraceMs, brakeResetStallGraceActive, brakeResetReleaseTime

    if !brakeResetStallGraceActive {
        return false
    } ; end inactive guard

    if !transmissionIsSequential || !enableBrakeHoldGearReset {
        ClearBrakeResetStallGraceState()
        return false
    } ; end feature-state guard

    if IsBrakePedalActive(brakePercent) {
        brakeResetReleaseTime := 0
        return true
    } ; end brake-held protection

    if brakeResetReleaseTime = 0 {
        brakeResetReleaseTime := A_TickCount
        return true
    } ; end release detection

    graceMs := Max(0, brakeResetStallGraceMs)

    if A_TickCount - brakeResetReleaseTime < graceMs {
        return true
    } ; end post-release grace period

    brakeResetStallGraceActive := false
    brakeResetReleaseTime := 0

    return false
} ; end shouldsuppressstallforbrakereset


; ==========================================================================================================================================================
; StallEngine(stallGear := 1, reason := "", clutchValue := 0, drivePercent := 0)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Records a simulated stall and enters engine-off state with a directional jerk. The status tooltip identifies
; the triggering branch and its normalized input sample; no periodic or per-scan logging is added.
; ==========================================================================================================================================================
StallEngine(stallGear := 1, reason := "", clutchValue := 0, drivePercent := 0) {
    global reversePedalMode
    global engineStalled

    if engineStalled {
        return
    } ; end duplicate stall guard

    pedalLabel := stallGear = -1 && !reversePedalMode ? "Brake" : "Throttle"
    statusMessage := reason = "" ? "Stalled" : "Stalled: " reason "`nClutch release: " Round(clutchValue, 1) "% | " pedalLabel ": " Round(drivePercent, 1) "%"
    EnterEngineOffState(true, statusMessage, stallGear)
} ; end stallengine


; ==========================================================================================================================================================
; HandleStallDetection(clutchPressed, clutchValue, brakePercent, throttlePercent, selectedGear := -2)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Evaluates first/reverse stalling using one shared real/simulated clutch-cycle model. With clutch-neutral enabled,
; only a completed tagged neutral pulse supplies clutch evidence; otherwise a required, valid clutch press opens
; the same stall-only cycle before transmission processing. The release must complete in first/reverse (including
; a sequential no-op release in the same gear) before the one-shot clutch stall may run. No pending deferred
; shift, ambiguous selector, uncertain command or failed release is treated as a completed engagement.
; Optional-clutch mode additionally requires a successful driver gear change after initialization. Once unlocked,
; direct first/reverse selections need not pass through neutral. In all modes delayed stalling needs adequate
; driving input in the eligible engagement before starting the low-input timer. Brake-reset grace is preserved.
; ==========================================================================================================================================================
HandleStallDetection(clutchPressed, clutchValue, brakePercent, throttlePercent, selectedGear := -2) {
    global gearOutputUncertain
    global transmissionIsSequential, lastSentGear
    global requireClutch, clutchActsAsNeutral, lastClutchPressed, clutchNeutralSent
    global sequentialQueueStartGear
    global reversePedalMode
    global enableStalling, engineStalled, clutchReleaseThreshold, throttleThreshold, noInputStallDelayMs
    global stallDetectionArmed, stallClutchNeutralPending, stallEngagementGear, stallDriveArmed, stallDriverShiftSeen
    global noInputStallStartTime

    if !enableStalling || engineStalled || !(requireClutch || clutchActsAsNeutral) || gearOutputUncertain {
        ClearStallDetectionState()
        return
    } ; end stall availability gate

    if ShouldSuppressStallForBrakeReset(brakePercent) {
        ClearStallDetectionState(true)
        return
    } ; end brake-reset protection

    if !transmissionIsSequential && selectedGear = -2 {
        ClearStallDetectionState(true)
        return
    } ; end unavailable selector guard

    if clutchPressed {
        noInputStallStartTime := 0
        if clutchActsAsNeutral && lastSentGear != 0 {
            stallDetectionArmed := false
            stallDriveArmed := false
        } ; end failed or superseded real neutral protection
        return
    } ; end clutch-held protection

    if lastClutchPressed || sequentialQueueStartGear != -2 {
        noInputStallStartTime := 0
        return
    } ; end incomplete release or deferred engagement guard

    stallGear := GetStallEligibleGear(brakePercent, selectedGear)

    if lastSentGear = 0 || stallGear = 0 || lastSentGear != stallGear {
        noInputStallStartTime := 0
        if stallClutchNeutralPending && stallGear = -1 && lastSentGear != -1 {
            return ; physical reverse can wait for driving input before its first command
        }
        if !clutchNeutralSent {
            ClearStallDetectionState()
        } ; end neutral or ineligible engagement cleanup
        return
    } ; end eligible engaged-command guard

    if !clutchActsAsNeutral && stallClutchNeutralPending {
        ; the required clutch was pressed and its release completed; no physical neutral output was necessary
        stallClutchNeutralPending := false
        stallEngagementGear := stallGear
        stallDetectionArmed := true
        stallDriveArmed := false
        noInputStallStartTime := 0
    } ; end simulated clutch engagement

    if !requireClutch && !stallDriverShiftSeen {
        stallDetectionArmed := false
        stallDriveArmed := false
        noInputStallStartTime := 0
        return
    } ; end optional-clutch startup protection

    if clutchValue < clutchReleaseThreshold {
        noInputStallStartTime := 0
        return
    } ; end clutch release threshold

    drivePercent := stallGear = -1 && !reversePedalMode ? brakePercent : throttlePercent

    if stallDetectionArmed {
        stallDetectionArmed := false
        noInputStallStartTime := 0

        if drivePercent < throttleThreshold {
            StallEngine(stallGear, "clutch release", clutchValue, drivePercent)
            return
        } ; end confirmed clutch-release stall
    } ; end one-shot clutch-release evaluation

    eligibleEngagement := !requireClutch || stallEngagementGear = stallGear

    if drivePercent >= throttleThreshold {
        if eligibleEngagement {
            stallDriveArmed := true
        } ; end independent driving-input activation
        noInputStallStartTime := 0
        return
    } ; end sufficient driving input

    if !eligibleEngagement || !stallDriveArmed {
        noInputStallStartTime := 0
        return
    } ; end unarmed low-input guard

    if noInputStallStartTime = 0 {
        noInputStallStartTime := A_TickCount
    } ; end timer initialization

    if A_TickCount - noInputStallStartTime >= noInputStallDelayMs {
        noInputStallStartTime := 0
        StallEngine(stallGear, "low driving input", clutchValue, drivePercent)
    } ; end sustained stall
} ; end handlestalldetection


; ==========================================================================================================================================================
; ToggleStalling(*)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Toggles simulated engine stalling and handles the existing engine-off state according to the live setting.
; ==========================================================================================================================================================
ToggleStalling(*) {
    global activeProfileName
    global ignitionButton
    global gamepadInputDefinitions
    global parkingHandbrakeLatched, parkingPhysicalArmed, parkingShifterArmed
    global enableStalling, engineStalled

    ignitionAvailable := activeProfileName = "SimRig" ? IsProfileInputAvailable(ignitionButton, "Hotkey")
        : IsProfileInputAvailable(gamepadInputDefinitions["Ignition"].source)
    if !enableStalling && !ignitionAvailable {
        ShowToolTipMessage("Stalling unavailable: configure a usable ignition input")
        return
    } ; end optional ignition availability guard

    CancelGameplayTransaction()

    enableStalling := !enableStalling
    ClearStallDetectionState(false, true)

    if activeProfileName = "Gamepad" {
        DisarmGamepadDigitalInputs()
    } ; end controller input rearm

    if !enableStalling && engineStalled {
        engineStalled := false
        parkingHandbrakeLatched := false
        parkingPhysicalArmed := false
        parkingShifterArmed := false
        SetEngineOffPedalGate(false)
        HandleHandbrake()
    } ; end stalled disable branch

    ShowLiveModeStatus("Changed: Stalling")
} ; end togglestalling


; ==========================================================================================================================================================
; SECTION 28: PROFILE SWITCHING AND HOTKEY REGISTRATION
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; TryRegisterHotkey(definition, registeredHotkeys, registrationResults)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Registers one nonblank dynamic hotkey. Rejects reserved and duplicate bindings; catches registration failures and
; records diagnostic results.
; ==========================================================================================================================================================
TryRegisterHotkey(definition, registeredHotkeys, registrationResults) {
    hotkeyName := Trim(definition.hotkey)

    if hotkeyName = "" {
        return true
    } ; end blank hotkey guard

    normalizedHotkey := StrLower(hotkeyName)
    reservedPurpose := GetReservedProtocolConflict(hotkeyName)

    if reservedPurpose != "" {
        registrationResults.Push({
            setting: definition.setting,
            label: definition.label,
            hotkey: hotkeyName,
            status: "reserved",
            detail: reservedPurpose
        })

        return false
    } ; end reserved protocol guard

    if registeredHotkeys.Has(normalizedHotkey) {
        registrationResults.Push({
            setting: definition.setting,
            label: definition.label,
            hotkey: hotkeyName,
            status: "duplicate",
            detail: registeredHotkeys[normalizedHotkey]
        })

        return false
    } ; end duplicate guard

    try {
        Hotkey(hotkeyName, definition.callback, "On")

        registeredHotkeys[normalizedHotkey] := definition.label

        registrationResults.Push({
            setting: definition.setting,
            label: definition.label,
            hotkey: hotkeyName,
            status: "registered",
            detail: ""
        })

        return true
    } catch as err {
        errorText := StrReplace(
            StrReplace(err.Message, "`r", " "),
            "`n",
            " "
        )

        registrationResults.Push({
            setting: definition.setting,
            label: definition.label,
            hotkey: hotkeyName,
            status: "failed",
            detail: errorText
        })

        return false
    } ; end protected registration
} ; end tryregisterhotkey


; ==========================================================================================================================================================
; GetOutgoingProfileHardwareState()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Checks whether the outgoing primary controller still occupies its resolved slot. Returns present, disconnected,
; relocated or unverified.
; ==========================================================================================================================================================
GetOutgoingProfileHardwareState() {
    global activeProfileName, autoEnumerateDevices, joystickRoleSlots

    if !autoEnumerateDevices {
        return "unverified"
    } ; end automatic-mode requirement

    role := activeProfileName = "Gamepad" ? "Gamepad" : "Wheel"
    roleKey := StrLower(role)
    expectedId := StrUpper(Trim(ReadText("JoystickDevices", role "HardwareId")))

    if !RegExMatch(expectedId, "^VID_[0-9A-F]{4}&PID_[0-9A-F]{4}$") {
        return "unverified"
    } ; end identity format guard

    matches := []

    try {
        for device in EnumerateJoystickDevices() {
            if device.hardwareId = expectedId {
                matches.Push(device.slot)
            } ; end identity match
        } ; end connected-device scan
    } catch {
        return "unverified"
    } ; end protected enumeration

    if matches.Length = 0 {
        return "disconnected"
    } ; end absent-controller condition

    if matches.Length != 1 {
        return "unverified"
    } ; end uniqueness requirement

    if !joystickRoleSlots.Has(roleKey) || matches[1] != joystickRoleSlots[roleKey] {
        return "relocated"
    } ; end moved-slot check

    return "present"
} ; end getoutgoingprofilehardwarestate


; ==========================================================================================================================================================
; CaptureProfileMutableOptions()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Stores live-adjustable configuration separately for the active profile so later activation restores its preferences.
; ==========================================================================================================================================================
CaptureProfileMutableOptions() {
    global activeProfileName, profileMutableOverrides
    global transmissionIsSequential, maxForwardGear
    global requireClutch, clutchActsAsNeutral
    global invertSequentialShifter
    global enableShifterHandbrake
    global enableStalling

    profileMutableOverrides[activeProfileName] := Map(
        "requireClutch", requireClutch, "clutchActsAsNeutral", clutchActsAsNeutral,
        "maxForwardGear", maxForwardGear, "transmissionIsSequential", transmissionIsSequential,
        "invertSequentialShifter", invertSequentialShifter, "enableShifterHandbrake", enableShifterHandbrake,
        "enableStalling", enableStalling)
} ; end captureprofilemutableoptions


; ==========================================================================================================================================================
; BuildProfileSwitchCandidate(target)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Enumerates current controller roles, constructs the shared profile candidate with saved runtime preferences and
; enforces live gearbox-limit and physical H-pattern neutral restrictions.
; ==========================================================================================================================================================
BuildProfileSwitchCandidate(target) {
    global virtualGear

    roles := ResolveConfiguredJoystickRoles(&deviceWarnings)
    s := BuildProfileCandidate(target, roles, deviceWarnings, true)

    if virtualGear > s["maxForwardGear"] {
        throw Error("target gearbox limit is below current gear " virtualGear)
    } ; end live limit guard

    if target = "SimRig" && !s["transmissionIsSequential"] {
        for buttonName, gearIndex in s["gearButtons"] {
            if RequireProfileInputAvailable(buttonName, "H-pattern gear " gearIndex) {
                throw Error("place the physical H-shifter in neutral before switching to H-pattern")
            } ; end active gear guard
        } ; end forward gear scan

        if RequireProfileInputAvailable(s["reverseButton"], "H-pattern reverse") {
            throw Error("place the physical H-shifter in neutral before switching to H-pattern")
        } ; end reverse release guard
    } ; end h-pattern neutral gate

    return s
} ; end buildprofileswitchcandidate


; ==========================================================================================================================================================
; GetRigProfileHotkeys(s)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Returns the four SimRig-specific shortcut definitions and callbacks from a profile configuration map.
; ==========================================================================================================================================================
GetRigProfileHotkeys(s) {
    return [
        {name: s["toggleTransmissionModeButton"], callback: (*) => RunGameplayTransaction(ToggleTransmissionMode)},
        {name: s["toggleSequentialShifterInvertButton"], callback: (*) => RunGameplayTransaction(ToggleSequentialShifterInvert)},
        {name: s["toggleShifterHandbrakeButton"], callback: (*) => RunGameplayTransaction(ToggleShifterHandbrake)},
        {name: s["ignitionButton"], callback: HandleIgnitionButton}
    ] ; end rig-only list
} ; end getrigprofilehotkeys


; ==========================================================================================================================================================
; SetRigHotkeysEnabled(enabled)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Disables all historically registered SimRig shortcuts, or enables only registered bindings from the currently
; committed configuration. The switch transaction disables historical shortcuts before enabling the new set. Reapplies
; the current callbacks to reused bindings.
; ==========================================================================================================================================================
SetRigHotkeysEnabled(enabled) {
    global profileRigHotkeys

    HotIfWinActive("ahk_exe speed.exe")

    try {
        if !enabled {
            for _, keyName in profileRigHotkeys {
                Hotkey(keyName, "Off")
            } ; end registered hotkey loop
            return
        } ; end disable gate

        for hot in GetRigProfileHotkeys(CaptureFullProfileSnapshot()) {
            if hot.name = "" {
                continue
            } ; end optional binding

            binding := StrLower(hot.name)

            if !profileRigHotkeys.Has(binding) {
                continue
            } ; end registration guard

            Hotkey(hot.name, hot.callback, "On")
        } ; end current hotkey loop
    } finally {
        HotIfWinActive()
    } ; end protected toggles
} ; end setrighotkeysenabled


; ==========================================================================================================================================================
; GetDynamicHotkeyDefinitions()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Returns shared and active-profile hotkey metadata and callback objects used by startup registration and validation.
; Callback references do not execute until the hotkey fires.
; ==========================================================================================================================================================
GetDynamicHotkeyDefinitions() {
    global helpButton, resetButton, pauseButton, reloadButton, profileToggleButton, toggleTransmissionModeButton
    global toggleMaxForwardGearButton, toggleClutchRequiredButton, toggleClutchNeutralButton
    global toggleSequentialShifterInvertButton, toggleShifterHandbrakeButton, toggleStallingButton, ignitionButton
    global stopwatchButton, stopwatchLapButton, stopwatchClearButton, statsShiftsButton, statsStallsButton
    global statsRaceRestartsButton, raceRestartButton, performanceDisplayButton, saveInstantReplayButton
    global captureScreenshotButton

    return [
        {
            setting: "HelpButton",
            label: "Help",
            hotkey: helpButton,
            callback: ShowHotkeyHelp
        },
        {
            setting: "ResetButton",
            label: "Reset",
            hotkey: resetButton,
            callback: (*) => RunGameplayTransaction(ResetInputs)
        },
        {
            setting: "PauseButton",
            label: "Pause",
            hotkey: pauseButton,
            callback: (*) => RunGameplayTransaction(ToggleScriptPause)
        },
        {
            setting: "ReloadButton",
            label: "Reload",
            hotkey: reloadButton,
            callback: (*) => Reload()
        },
        {
            setting: "ToggleProfileButton",
            label: "Switch Controller Profile",
            hotkey: profileToggleButton,
            callback: (*) => RunGameplayTransaction(ToggleControllerProfile)
        },
        {
            setting: "ToggleTransmissionModeButton",
            label: "Transmission Mode Toggle",
            hotkey: toggleTransmissionModeButton,
            callback: (*) => RunGameplayTransaction(ToggleTransmissionMode)
        },
        {
            setting: "ToggleSequentialShifterInvertButton",
            label: "Sequential Shifter Invert",
            hotkey: toggleSequentialShifterInvertButton,
            callback: (*) => RunGameplayTransaction(ToggleSequentialShifterInvert)
        },
        {
            setting: "ToggleClutchRequiredButton",
            label: "Clutch Required Toggle",
            hotkey: toggleClutchRequiredButton,
            callback: (*) => RunGameplayTransaction(ToggleClutchRequired)
        },
        {
            setting: "ToggleClutchNeutralButton",
            label: "Clutch Neutral Toggle",
            hotkey: toggleClutchNeutralButton,
            callback: (*) => RunGameplayTransaction(ToggleClutchNeutral)
        },
        {
            setting: "ToggleShifterHandbrakeButton",
            label: "Shifter Handbrake Toggle",
            hotkey: toggleShifterHandbrakeButton,
            callback: (*) => RunGameplayTransaction(ToggleShifterHandbrake)
        },
        {
            setting: "ToggleMaxForwardGearButton",
            label: "Maximum Forward Gear Toggle",
            hotkey: toggleMaxForwardGearButton,
            callback: (*) => RunGameplayTransaction(ToggleMaxForwardGear)
        },
        {
            setting: "IgnitionButton",
            label: "Ignition",
            hotkey: ignitionButton,
            callback: HandleIgnitionButton
        },
        {
            setting: "ToggleStallingButton",
            label: "Stalling Toggle",
            hotkey: toggleStallingButton,
            callback: (*) => RunGameplayTransaction(ToggleStalling)
        },
        {
            setting: "StopwatchButton",
            label: "Stopwatch Start/Pause",
            hotkey: stopwatchButton,
            callback: ToggleStopwatch
        },
        {
            setting: "StopwatchLapButton",
            label: "Stopwatch Lap",
            hotkey: stopwatchLapButton,
            callback: LapStopwatch
        },
        {
            setting: "StopwatchClearButton",
            label: "Stopwatch Clear",
            hotkey: stopwatchClearButton,
            callback: ClearStopwatch
        },
        {
            setting: "StatsShiftsButton",
            label: "Stats Display - Shifts",
            hotkey: statsShiftsButton,
            callback: (*) => ToggleStatsDisplay("shifts")
        },
        {
            setting: "StatsStallsButton",
            label: "Stats Display - Stalls",
            hotkey: statsStallsButton,
            callback: (*) => ToggleStatsDisplay("stalls")
        },
        {
            setting: "StatsRaceRestartsButton",
            label: "Stats Display - Race Restarts",
            hotkey: statsRaceRestartsButton,
            callback: (*) => ToggleStatsDisplay("restarts")
        },
        {
            setting: "PerformanceDisplayButton",
            label: "Performance Display",
            hotkey: performanceDisplayButton,
            callback: TogglePerformanceDisplay
        },
        {
            setting: "RaceRestartButton",
            label: "Record Race Restart",
            hotkey: raceRestartButton,
            callback: (*) => RunGameplayTransaction(RecordRaceRestart)
        },
        {
            setting: "SaveInstantReplayButton",
            label: "Save NVIDIA Instant Replay",
            hotkey: saveInstantReplayButton,
            callback: SaveNvidiaInstantReplay
        },
        {
            setting: "CaptureScreenshotButton",
            label: "Capture NVIDIA Screenshot",
            hotkey: captureScreenshotButton,
            callback: CaptureNvidiaScreenshot
        }
    ]
} ; end getdynamichotkeydefinitions


; ==========================================================================================================================================================
; PrepareRigHotkeys(s)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Checks incoming SimRig shortcuts against shared bindings and reserved keys. Registers newly encountered shortcuts
; disabled, leaving activation to the commit phase. Invalid optional shortcuts are disabled without rejecting the
; candidate; loss of ignition also disables engine simulation.
; ==========================================================================================================================================================
PrepareRigHotkeys(s) {
    global profileRigHotkeys

    if s["activeProfileName"] != "SimRig" {
        return
    } ; end Gamepad guard

    protected := Map()

    for definition in GetDynamicHotkeyDefinitions() {
        if definition.setting = "ToggleTransmissionModeButton"
            || definition.setting = "ToggleSequentialShifterInvertButton"
            || definition.setting = "ToggleShifterHandbrakeButton"
            || definition.setting = "IgnitionButton" {
            continue
        } ; end rig-only skip

        if definition.hotkey != "" {
            protected[StrLower(definition.hotkey)] := true
        } ; end registered global binding
    } ; end shared hotkey scan

    HotIfWinActive("ahk_exe speed.exe")

    try {
        for index, hot in GetRigProfileHotkeys(s) {
            if hot.name = "" {
                continue
            } ; end optional binding

            binding := StrLower(hot.name)

            try {
                if protected.Has(binding) || GetReservedProtocolConflict(hot.name) != "" {
                    throw Error("shortcut conflicts with another control: " hot.name)
                }

                if !profileRigHotkeys.Has(binding) {
                    Hotkey(hot.name, hot.callback, "Off")
                    profileRigHotkeys[binding] := hot.name
                }
                protected[binding] := true
            } catch as err {
                property := ["toggleTransmissionModeButton", "toggleSequentialShifterInvertButton", "toggleShifterHandbrakeButton", "ignitionButton"][index]
                setting := ["ToggleTransmissionModeButton", "ToggleSequentialShifterInvertButton", "ToggleShifterHandbrakeButton", "IgnitionButton"][index]
                section := index = 4 ? "Profile.SimRig.Hotkeys" : "Hotkeys"
                s[property] := ""
                s["resolvedInputBindings"][ConfigRuleKey(section, setting)] := ""
                s["profileResolutionWarnings"].Push(setting " disabled: " err.Message)
                if index = 4 {
                    s["enableStalling"] := false
                }
            } ; end optional shortcut preflight
        } ; end rig-only hotkey list
    } finally {
        HotIfWinActive()
    } ; end hotkey preflight
} ; end preparerighotkeys


; ==========================================================================================================================================================
; TryActivateProfile(target, freshGameSession := false, refreshSameProfile := false)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Validates and commits a controller switch or refresh while preserving tracked gear and engine state. Blocks unsafe
; live clutch transactions, releases outputs, disarms inputs and changes rig-only shortcuts.
; Rolls back configuration and gear authority on a failed commit; pauses if rollback itself fails.
; ==========================================================================================================================================================
TryActivateProfile(target, freshGameSession := false, refreshSameProfile := false) {
    global scriptPaused, nfsInstanceResetPending
    global activeProfileName, profileSwitchInProgress
    global transmissionIsSequential, virtualGear, gearOverride, lastHPatternSelectedGear
    global requireClutch, clutchActsAsNeutral, lastClutchPressed, clutchNeutralSent
    global sequentialQueueStartGear
    global reversePedalState, reverseAssistHeld
    global handbrakeHeld
    global engineStalled

    if profileSwitchInProgress || (target = activeProfileName && !refreshSameProfile) {
        return false
    } ; end duplicate request

    gameRunning := !!ProcessExist("speed.exe")

    if !gameRunning {
        MonitorNFSProcess()
    } ; end offline process reconciliation

    if gameRunning && nfsInstanceResetPending && !freshGameSession {
        ShowToolTipMessage("Profile switch blocked: wait for game instance synchronization")
        return false
    } ; end process reset guard

    if scriptPaused {
        ShowToolTipMessage("Profile switch blocked: resume RealManual before switching")
        return false
    } ; end non-driving mode guard

    if gameRunning && !freshGameSession && (clutchNeutralSent || lastClutchPressed) {
        ShowToolTipMessage("Profile switch blocked: release clutch first")
        return false
    } ; end clutch transaction gate

    if gameRunning && !freshGameSession && (requireClutch || clutchActsAsNeutral) {
        outgoingHardwareState := GetOutgoingProfileHardwareState()

        if outgoingHardwareState = "relocated" {
            ShowToolTipMessage("Profile switch blocked: old controller moved slots; exit game and reload")
            return false
        } ; end stale-slot guard

        if outgoingHardwareState != "disconnected" {
            if !TryReadProfileClutch(&releasePercent) {
                ShowToolTipMessage("Profile switch blocked: clutch unreadable; exit NFSMW to switch")
                return false
            } ; end trusted clutch read

            if IsClutchPressed(releasePercent) {
                ShowToolTipMessage("Profile switch blocked: release clutch first")
                return false
            } ; end physical clutch gate
        } ; end disconnect-aware clutch gate
    } ; end clutch feature guard

    if gameRunning && !freshGameSession && sequentialQueueStartGear != -2 {
        ShowToolTipMessage("Profile switch blocked: finish pending clutch-required shifts")
        return false
    } ; end queued shift gate

    CancelGameplayTransaction()

    previousCritical := A_IsCritical
    profileSwitchInProgress := true
    oldSnapshot := ""
    oldHPatternPosition := lastHPatternSelectedGear
    oldGearOverride := gearOverride
    oldProfile := activeProfileName
    committing := false

    try {
        if refreshSameProfile {
            CaptureProfileMutableOptions()
        } ; end same-profile option capture

        candidate := BuildProfileSwitchCandidate(target)

        if target = "SimRig" {
            PrepareRigHotkeys(candidate)
        } ; end rig hotkey preparation

        if engineStalled && !candidate["enableStalling"] {
            throw Error("restart engine before switching to a profile with stalling disabled")
        } ; end engine-state compatibility guard

        oldSnapshot := CaptureFullProfileSnapshot()

        if !refreshSameProfile {
            CaptureProfileMutableOptions()
        } ; end mutable option capture

        Critical "On"
        committing := true
        ReleaseHeldOutputsQuietly()

        if handbrakeHeld || reverseAssistHeld || reversePedalState != "Default" {
            throw Error("unable to release a synthetic game or gremlin input")
        } ; end output release check

        ClearTransmissionInputState(true)
        ClearStallDetectionState(false, true)
        ClearSequentialBrakeResetState()

        SetRigHotkeysEnabled(false)
        CommitProfileConfiguration(candidate)

        if target = "SimRig" && !transmissionIsSequential {
            lastHPatternSelectedGear := 0
        } ; end rig H-pattern transition history

        if target = "SimRig" {
            SetRigHotkeysEnabled(true)
        } ; end rig-only enabling

        committing := false
        profileSwitchInProgress := false
        Critical(previousCritical)

        if engineStalled {
            SetEngineOffPedalGate(true, true)
            HandleHandbrake()
        } else {
            SetEngineOffPedalGate(false, true) ; reconcile any Gremlin mode that missed the prior release
        } ; end engine-off output

        ShowToolTipMessage("Profile switched: " target " | gear " virtualGear " | engine " (engineStalled ? "off" : "on"))

        return true
    } catch GameplayCancelled {
        throw
    } catch as err {
        if committing && IsObject(oldSnapshot) {
            try {
                SetRigHotkeysEnabled(false)
                CommitProfileConfiguration(oldSnapshot)

                lastHPatternSelectedGear := oldHPatternPosition
                gearOverride := oldGearOverride

                SetRigHotkeysEnabled(oldProfile = "SimRig")
                profileSwitchInProgress := false
                committing := false

                if engineStalled {
                    SetEngineOffPedalGate(true, true)
                    HandleHandbrake()
                } else {
                    SetEngineOffPedalGate(false, true)
                } ; end stalled rollback output
            } catch GameplayCancelled {
                throw
            } catch as restoreError {
                scriptPaused := true
                ReleaseHeldOutputsQuietly()
                ShowToolTipMessage("Profile rollback failed: RealManual paused; reload safely")
            } ; end rollback recovery
        } ; end partial commit guard

        ShowToolTipMessage("Profile switch refused: " err.Message)

        return false
    } finally {
        Critical(previousCritical)
        profileSwitchInProgress := false
    } ; end profile switching transaction
} ; end tryactivateprofile


; ==========================================================================================================================================================
; ToggleControllerProfile(*)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Requests activation of the other controller profile through the profile-switch transaction.
; ==========================================================================================================================================================
ToggleControllerProfile(*) {
    global activeProfileName

    target := activeProfileName = "Gamepad" ? "SimRig" : "Gamepad"

    TryActivateProfile(target)
} ; end togglecontrollerprofile


; ==========================================================================================================================================================
; RegisterDynamicHotkeys()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Registers configured hotkeys in the NFSMW window context, plus the profile toggle when no NFSMW window exists.
; Returns registration diagnostics.
; ==========================================================================================================================================================
RegisterDynamicHotkeys() {
    definitions := GetDynamicHotkeyDefinitions()

    registeredHotkeys := Map()
    registrationResults := []

    HotIfWinActive("ahk_exe speed.exe")

    try {
        for definition in definitions {
            TryRegisterHotkey(definition, registeredHotkeys, registrationResults)
        }
    } finally {
        HotIfWinActive()
    }

    for result in registrationResults {
        if result.setting != "ToggleProfileButton" || result.status != "registered" {
            continue
        } ; end shared toggle validation

        HotIfWinNotExist("ahk_exe speed.exe")

        try {
            Hotkey(result.hotkey, (*) => RunGameplayTransaction(ToggleControllerProfile), "On")
        } catch as err {
            result.detail := "offline registration failed: " err.Message
        } finally {
            HotIfWinActive()
        } ; end offline toggle registration

        break
    } ; end profile toggle registration

    return registrationResults
} ; end registerdynamichotkeys


; ==========================================================================================================================================================
; SECTION 29: APPLICATION CONTROL, GAME PROCESS LIFECYCLE AND EXIT
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; SetMainLoopTimerInterval(intervalMs)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Changes the MainLoop timer only when its requested interval differs from the scheduled one. Zero stops the timer.
; ==========================================================================================================================================================
SetMainLoopTimerInterval(intervalMs) {
    global mainLoopTimerIntervalMs

    intervalMs := Max(0, intervalMs)

    if intervalMs = mainLoopTimerIntervalMs {
        return
    } ; end unchanged interval guard

    SetTimer(MainLoop, intervalMs)

    mainLoopTimerIntervalMs := intervalMs
} ; end setmainlooptimerinterval


; ==========================================================================================================================================================
; UpdateMainLoopSchedule()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Selects stopped, focused fast polling or unfocused idle polling from the current pause and focus state.
; ==========================================================================================================================================================
UpdateMainLoopSchedule() {
    global scriptPaused, scanIntervalMs, mainLoopIdleIntervalMs

    if scriptPaused {
        SetMainLoopTimerInterval(0)
        return
    } ; end suspended-state scheduling

    targetInterval := IsNFSFocused() ? scanIntervalMs : mainLoopIdleIntervalMs

    SetMainLoopTimerInterval(
        targetInterval
    )
} ; end updatemainloopschedule


; ==========================================================================================================================================================
; CompleteResetInputs(syncGame, showStatus)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Completes manual first-gear reset after successful output, or performs an internal no-output session reset.
; Does not record a driver shift; preserves existing counters and engine/pedal cleanup.
; ==========================================================================================================================================================
CompleteResetInputs(syncGame, showStatus) {
    global gearOutputUncertain, gameplayFocusCleanupPending
    global virtualGear, lastSentGear, lastHPatternSelectedGear
    global sequentialShifterArmed
    global shifterHandbrakeArmed, parkingHandbrakeLatched, parkingPhysicalArmed, parkingShifterArmed
    global engineStalled
    global statsLastGear

    gameplayFocusCleanupPending := false

    ; transmission tracking
    virtualGear := 1
    statsLastGear := 1
    lastHPatternSelectedGear := -2

    ClearTransmissionInputState()
    ClearSequentialBrakeResetState()

    ; physical input arming
    sequentialShifterArmed := false
    shifterHandbrakeArmed := false

    ; engine simulation
    parkingHandbrakeLatched := false
    if engineStalled {
        parkingPhysicalArmed := false
        parkingShifterArmed := false
    } ; end held parking input cleanup
    engineStalled := false
    SetEngineOffPedalGate(false)

    ClearStallDetectionState(false, true)

    ; game and synthetic output synchronization
    if syncGame {
        HandleHandbrake()
    } else {
        ReleaseHeldOutputsQuietly()
        lastSentGear := 1
        gearOutputUncertain := false
    } ; end synchronization mode

    if showStatus {
        ShowToolTipMessage("Transmission bridge reset to gear 1")
    } ; end status notification
} ; end completeresetinputs


; ==========================================================================================================================================================
; ResetInputs(syncGame := true, showStatus := true)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Resets transmission, engine and input tracking to first gear.
; syncGame=true first sends first gear during active gameplay; a failed output leaves transmission tracking unchanged.
; syncGame=false performs an internal reset and releases existing synthetic outputs without sending a gear command.
; New-instance and manual resets restore startup stall protection.
; showStatus controls the notification; stopwatch, counters and live settings remain intact.
; ==========================================================================================================================================================
ResetInputs(syncGame := true, showStatus := true) {
    global scriptPaused
    global profileSwitchInProgress

    if syncGame && (scriptPaused || profileSwitchInProgress || !IsNFSFocused()) {
        return
    } ; end manual reset guard

    CancelGameplayTransaction()
    if syncGame {
        ForceReleaseReversePedalSignals()
        ReleaseReverseAssistQuietly()
        if !ScheduleGearToMod(1, false, false, CompleteResetInputs.Bind(true, showStatus)) {
            ShowToolTipMessage("Reset failed: cannot send first gear")
        }
        return
    } ; end authoritative game reset

    CompleteResetInputs(false, showStatus)
} ; end resetinputs


; ==========================================================================================================================================================
; ToggleScriptPause(*)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Pauses or resumes gameplay polling, releasing held outputs and disarming input edges on pause. Updates the tray
; label and timer schedule.
; ==========================================================================================================================================================
ToggleScriptPause(*) {
    global scriptPaused
    global engineStalled

    CancelGameplayTransaction()

    scriptPaused := !scriptPaused

    if scriptPaused {
        ReleaseHeldOutputsQuietly()
        DisarmEdgeInputs()
        ClearStallDetectionState()
        ClearSequentialBrakeHoldTimer()

        A_TrayMenu.Rename("Pause RealManual", "Resume RealManual")
        ShowToolTipMessage("RealManual paused")
    } else {
        if engineStalled && IsNFSFocused() {
            SetEngineOffPedalGate(true, true)
        }
        A_TrayMenu.Rename("Resume RealManual", "Pause RealManual")
        ShowToolTipMessage("RealManual running")
    } ; end pause state branch

    UpdateMainLoopSchedule()
} ; end togglescriptpause


; ==========================================================================================================================================================
; InitializeNFSProcessTracking()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Initializes NFSMW PID tracking and synchronizes statistics session ownership for the process present at startup.
; ==========================================================================================================================================================
InitializeNFSProcessTracking() {
    global nfsProcessPid, nfsProcessSeen

    currentPid := ProcessExist("speed.exe")
    SynchronizeStatsSession(currentPid)

    if currentPid {
        nfsProcessPid := currentPid
        nfsProcessSeen := true
    } else {
        nfsProcessPid := 0
        nfsProcessSeen := false
    } ; end initial process state
} ; end initializenfsprocesstracking


; ==========================================================================================================================================================
; RefreshProfileForNewGame()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Re-enumerates primary controllers on a new NFSMW process in auto mode and switches or refreshes active bindings when
; required. Both controllers use the configured startup preference.
; ==========================================================================================================================================================
RefreshProfileForNewGame() {
    global scriptPaused
    global preferredStartupProfileName, activeProfileName, autoEnumerateDevices, joystickRoleSlots
    global profileSwitchInProgress

    if !autoEnumerateDevices || profileSwitchInProgress || scriptPaused {
        return
    } ; end refresh eligibility

    try {
        roles := ResolveConfiguredJoystickRoles(&warnings)
        for _, warning in warnings {
            if RegExMatch(warning, "i)^(?:Gamepad|Wheel)HardwareId .* is invalid") {
                ShowToolTipMessage("Auto profile refresh refused: invalid primary hardware ID")
                return
            } ; end invalid identity

            if RegExMatch(warning, "i)^(?:Gamepad|Wheel)HardwareId .* matched ([0-9]+) connected devices", &matches) && matches[1] > 1 {
                ShowToolTipMessage("Auto profile refresh refused: ambiguous primary hardware ID")
                return
            } ; end duplicate match
        } ; end identity validation

        hasGamepad := roles.Has("gamepad")
        hasWheel := roles.Has("wheel")

        if !hasGamepad && !hasWheel {
            ShowToolTipMessage("Auto profile refresh skipped: no primary controller detected")
            return
        } ; end absent drivers

        target := hasGamepad && hasWheel ? preferredStartupProfileName : (hasGamepad ? "Gamepad" : "SimRig")
        role := target = "Gamepad" ? "gamepad" : "wheel"
        needsRebind := target = activeProfileName && (!joystickRoleSlots.Has(role) || joystickRoleSlots[role] != roles[role])

        if target = "SimRig" && target = activeProfileName {
            previousHandbrake := joystickRoleSlots.Has("handbrake") ? joystickRoleSlots["handbrake"] : 0
            currentHandbrake := roles.Has("handbrake") ? roles["handbrake"] : 0
            needsRebind := needsRebind || previousHandbrake != currentHandbrake
        } ; end handbrake movement check

        if target != activeProfileName || needsRebind {
            if !TryActivateProfile(target, true, needsRebind) {
                ShowToolTipMessage("Auto profile refresh failed; verify target controller and bindings")
            } ; end safe transaction result
        } ; end desired profile differs
    } catch GameplayCancelled {
        throw
    } catch as err {
        ShowToolTipMessage("Auto profile refresh error: " err.Message)
    } ; end protected re-enumeration
} ; end refreshprofilefornewgame


; ==========================================================================================================================================================
; MonitorNFSProcess()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Observes NFSMW process disappearance or replacement, finalizes statistics as appropriate, handles configured
; auto-exit and resets/refreshes the active profile for a new instance. Schedules silent internal synchronization
; rather than forcing a gear command.
; ==========================================================================================================================================================
MonitorNFSProcess() {
    global exitWhenNFSCloses, nfsProcessPid, nfsProcessSeen, nfsInstanceResetPending

    currentPid := ProcessExist("speed.exe")

    if currentPid != nfsProcessPid {
        CancelGameplayTransaction()
    } ; end process sampling invalidation

    if !currentPid {
        if nfsProcessPid != 0 {
            SynchronizeStatsSession(0)

            if exitWhenNFSCloses {
                ExitApp()
            } ; end automatic termination

            ResetInputs(false, false)
            nfsInstanceResetPending := false
        } ; end previously tracked instance cleanup

        nfsProcessPid := 0
        return
    } ; end no-process branch

    ; First game instance
    if !nfsProcessSeen {
        SynchronizeStatsSession(currentPid)
        nfsProcessPid := currentPid
        nfsProcessSeen := true
        nfsInstanceResetPending := true
        ResetInputs(false, false)
        RefreshProfileForNewGame()
        return
    } ; end first-instance branch

    ; Game returned after previous instance disappeared
    if nfsProcessPid = 0 {
        SynchronizeStatsSession(currentPid)
        nfsProcessPid := currentPid
        nfsInstanceResetPending := true
        ResetInputs(false, false)
        RefreshProfileForNewGame()
        return
    } ; end replacement-after-exit branch

    ; PID changed without observing an empty interval
    if currentPid != nfsProcessPid {
        if exitWhenNFSCloses && !ProcessExist(nfsProcessPid) {
            SynchronizeStatsSession(0)
            ExitApp()
        } ; end rapid process replacement check

        SynchronizeStatsSession(currentPid)
        ResetInputs(false, false)
        nfsProcessPid := currentPid
        nfsInstanceResetPending := true
        RefreshProfileForNewGame()
    } ; end direct replacement branch
} ; end monitornfsprocess


; ==========================================================================================================================================================
; HandleScriptExit(exitReason, exitCode)
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Releases synthetic outputs, then saves pending statistics once during graceful exit or reload.
; If NFSMW has already disappeared, finalizes the session before saving. If NFSMW is still running, retains the
; active PID and counts so a new RealManual instance can resume them. Skips unchanged snapshots.
; OnExit already prevents ordinary timer/hotkey interruption; no explicit Critical setting is needed here.
; ==========================================================================================================================================================
HandleScriptExit(exitReason, exitCode) {
    global forwardKey, reverseKey, handbrakeKey, gearKeys, activeTimedPulse
    global statsPersistenceReady, sessionProcessPid

    CancelGameplayTransaction(false)
    if IsObject(activeTimedPulse) {
        ReleaseTimedPulse(activeTimedPulse) ; final best-effort retry before script termination
    }

    ForceReleaseReversePedalSignals()
    SetEngineOffPedalGate(false, true)
    TrySetOutputKeyState(handbrakeKey, false)
    TrySetOutputKeyState(forwardKey, false)
    TrySetOutputKeyState(reverseKey, false)

    for _, gearKey in gearKeys {
        TrySetOutputKeyState(
            gearKey,
            false
        )
    }

    if sessionProcessPid && ProcessExist("speed.exe") != sessionProcessPid {
        FinalizeStatsSession(false)
    } ; end unobserved NFSMW exit

    if statsPersistenceReady && !SaveStatsSnapshot() {
        if exitReason != "Shutdown" && exitReason != "Logoff" {
            MsgBox("Statistics could not be saved. The previous stats.txt was retained; check stats.txt.tmp if it exists.", "RealManual", "Icon! T5")
        }
    } ; end final persistence attempt
} ; end handlescriptexit


; ==========================================================================================================================================================
; SECTION 30: MAIN GAMEPLAY LOOP
; ==========================================================================================================================================================


; ==========================================================================================================================================================
; ProcessGameplayScan()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Main gameplay scan inside a scoped transaction. Guards profile switching, active timed pulses and pause,
; reconciles cancelled gear output, handles focus/PID transitions, polls ignition and stalled-state maintenance and evaluates handbrake.
; Owns a lazy raw/digital input snapshot per sampling epoch; accepted ignition edges start a fresh epoch.
; Reads H-pattern and pedal/clutch snapshots only when needed; unrelated input failures disarm transmission edges without disarming the handbrake.
; Processes paddles, resolves Gremlin routing, runs the active transmission controller, refreshes sequential reverse
; routing and handles reverse assistance and stalling.
; ==========================================================================================================================================================
ProcessGameplayScan() {
    global scriptPaused, lastNFSFocused, nfsProcessPid, nfsInstanceResetPending, scanIntervalMs, mainLoopIdleIntervalMs
    global activeProfileName, profileSwitchInProgress
    global activeGameplayTransaction, activeTimedPulse, gearOutputUncertain, gameplayFocusCleanupPending
    global transmissionIsSequential, virtualGear, lastSentGear
    global requireClutch, clutchActsAsNeutral
    global paddleSyncConfigured
    global reversePedalMode, enableReverseAssist, reverseAssistHeld
    global enableBrakeHoldGearReset, brakeResetStallGraceActive
    global enableStalling, engineStalled, engineOffSignalHeld, stallClutchNeutralPending

    if profileSwitchInProgress {
        UpdateEngineOffInputToolTip(0, true)
        return
    } ; end switching gate

    if scriptPaused {
        UpdateEngineOffInputToolTip(0, true)
        return
    }

    if IsObject(activeTimedPulse) {
        if !activeTimedPulse.cancelled || !ReleaseTimedPulse(activeTimedPulse) {
            return ; scheduled output owns a pulse, or a failed release still needs retry
        }
    } ; end cross-callback pulse gate

    if gameplayFocusCleanupPending {
        gameplayFocusCleanupPending := false
        DisarmEdgeInputs()
        ClearStallDetectionState()
        ClearSequentialBrakeHoldTimer()
    } ; end deferred focus-loss edge cleanup

    nfsFocused := IsNFSFocused()

    if nfsFocused != lastNFSFocused {
        if nfsFocused {
            MonitorNFSProcess()
            activeGameplayTransaction.pid := nfsProcessPid
            activeGameplayTransaction.window := nfsFocused
            SetMainLoopTimerInterval(scanIntervalMs)
            SetEngineOffPedalGate(engineStalled, true)
        } else {
            CancelGameplayTransaction()
            ReleaseHeldOutputsQuietly()
            DisarmEdgeInputs()
            ClearStallDetectionState()
            ClearSequentialBrakeHoldTimer()

            SetMainLoopTimerInterval(mainLoopIdleIntervalMs)
        } ; end focus-state branch

        lastNFSFocused := nfsFocused
    } ; end focus transition

    if !nfsFocused {
        UpdateEngineOffInputToolTip(0, true)
        return
    }

    ; new NFSMW instance synchronization
    if nfsInstanceResetPending {
        nfsInstanceResetPending := false
        ResetInputs(false, false)

        return
    } ; end new-instance reset

    AssertGameplayOutputContext(activeGameplayTransaction)

    snapshot := NewInputSnapshot(nfsFocused)
    UpdateEngineOffInputToolTip(snapshot)

    if engineStalled && !SetEngineOffPedalGate(true) {
        HandleHandbrake() ; retain forced brake while inhibition state is uncertain
        return
    }

    if activeProfileName = "Gamepad" && enableStalling {
        if HandleGamepadIgnition(snapshot) {
            if IsObject(activeTimedPulse) && !activeTimedPulse.cancelled {
                return ; the scheduled engine effect owns progression until completion
            }
            ; ignition may have completed immediately without a pulse
            focusedWindow := IsNFSFocused()
            if !focusedWindow || scriptPaused || profileSwitchInProgress {
                return
            } ; end post-ignition availability check

            AssertGameplayOutputContext(activeGameplayTransaction)
            snapshot := NewInputSnapshot(focusedWindow)
            UpdateEngineOffInputToolTip(snapshot)
        } ; end ignition sampling epoch
    } ; end focused Gamepad ignition polling

    if !engineStalled && engineOffSignalHeld != 0 && !SetEngineOffPedalGate(false) {
        return ; retry failed gate release before ordinary driving logic
    }

    if MaintainStalledState(snapshot) {
        return
    } ; end engine-off gate

    HandleHandbrake(snapshot)

    ; physical H-pattern snapshot
    selectedGear := -2

    if !transmissionIsSequential {
        selectedGear := ReadSelectedGear(snapshot)
    } ; end H-pattern snapshot

    ; pedal input snapshot
    needsClutchSample := requireClutch || clutchActsAsNeutral || enableReverseAssist

    if needsClutchSample {
        if !TryReadProfileClutch(&clutchValue, snapshot) {
            SetReversePedalState("Default")
            ReleaseReverseAssistQuietly()
            DisarmEdgeInputs(true)
            ClearSequentialBrakeHoldTimer()
            ClearStallDetectionState(true)
            return
        } ; end invalid-clutch gate
        clutchPressed := IsClutchPressed(clutchValue)
    } else {
        clutchValue := 100
        clutchPressed := false
    } ; end clutch snapshot

    stallLogicActive := enableStalling && (requireClutch || clutchActsAsNeutral)

    ; sample released-clutch driving input even while delayed stalling is unarmed
    ; a held clutch normally protects against stalling; reverse and brake-reset grace still need telemetry
    stallNeedsPedalSample :=
        stallLogicActive
        && (
            brakeResetStallGraceActive
            || lastSentGear = -1
            || !clutchPressed
        )

    ; sample pedals only for reverse driving, brake-hold recovery, reverse assistance or stall evaluation
    needsPedalSample :=
        (!transmissionIsSequential && IsHPatternReverseSelected(selectedGear))
        || (transmissionIsSequential && (reversePedalMode || virtualGear = -1))
        || (transmissionIsSequential && enableBrakeHoldGearReset)
        || (enableReverseAssist && !clutchPressed)
        || stallNeedsPedalSample

    brakePercent := 0
    throttlePercent := 0

    if needsPedalSample {
        if !ReadProfilePedalSnapshot(&brakePercent, &throttlePercent, snapshot) {
            SetReversePedalState("Default")
            DisarmEdgeInputs(true)
            ClearSequentialBrakeHoldTimer()
            ClearStallDetectionState(true)
            ReleaseReverseAssistQuietly()
            return
        } ; end unavailable pedal guard
    } ; end pedal snapshot

    if gearOutputUncertain {
        RecoverInterruptedGear(clutchPressed, brakePercent, throttlePercent, selectedGear)
        return
    } ; end interrupted gear reconciliation

    ; stall-only neutral event when the clutch is required but neutral output is disabled
    if stallLogicActive && requireClutch && !clutchActsAsNeutral && clutchPressed
        && !stallClutchNeutralPending && (transmissionIsSequential || selectedGear != -2) {
        OpenStallClutchCycle()
    } ; end simulated clutch-neutral activation

    paddleShiftEngaged := false

    if paddleSyncConfigured {
        if transmissionIsSequential {
            paddleShiftEngaged := HandlePaddleShift(clutchPressed, selectedGear, snapshot)
            if IsObject(activeTimedPulse) || gearOutputUncertain {
                return ; scheduled sequential paddle output owns progression
            }
        } else {
            HandlePaddleShift(clutchPressed, selectedGear, snapshot)
            if IsObject(activeTimedPulse) || gearOutputUncertain {
                return ; scheduled H-pattern paddle output owns progression
            }
        } ; end transmission-specific paddle processing
    } ; end paddle input processing

    ; Reverse Pedal State
    targetPedalState := ResolveReversePedalState(clutchPressed, selectedGear)

    if !SetReversePedalState(targetPedalState) {
        DisarmEdgeInputs(true)
        ClearSequentialBrakeHoldTimer()
        ClearStallDetectionState(true)
        ReleaseReverseAssistQuietly()
        return
    } ; end gremlin output failure guard

    if transmissionIsSequential {
        if enableBrakeHoldGearReset {
            HandleSequentialBrakeHoldReset(clutchPressed, brakePercent)
            if IsObject(activeTimedPulse) || gearOutputUncertain {
                return ; scheduled brake-reset output owns progression
            }
        } ; end sequential brake-reset routing

        HandleSequentialTransmission(clutchPressed, paddleShiftEngaged, snapshot)
        if IsObject(activeTimedPulse) || gearOutputUncertain {
            return ; never run reverse maintenance or stalling on an uncommitted gear
        }

        targetPedalState := ResolveReversePedalState(clutchPressed, selectedGear)

        if !SetReversePedalState(targetPedalState) {
            DisarmEdgeInputs(true)
            ClearSequentialBrakeHoldTimer()
            ClearStallDetectionState(true)
            ReleaseReverseAssistQuietly()
            return
        } ; end sequential pedal output validation

        MaintainSequentialReverse(clutchPressed, brakePercent, throttlePercent)
        if IsObject(activeTimedPulse) || gearOutputUncertain {
            return ; scheduled reverse maintenance owns progression
        }

        if enableReverseAssist || reverseAssistHeld {
            HandleReverseAssist(clutchPressed, brakePercent)
        } ; end reverse-assist routing

        if stallLogicActive {
            HandleStallDetection(clutchPressed, clutchValue, brakePercent, throttlePercent)
        } ; end stall-detection routing
    } else {
        HandleHPatternTransmission(clutchPressed, brakePercent, throttlePercent, selectedGear)
        if IsObject(activeTimedPulse) || gearOutputUncertain {
            return ; retains selector checkpoint for cancellation, never evaluate an uncommitted gear
        }
        activeGameplayTransaction.selectorCheckpoint := 0 ; normal selector processing completed

        if enableReverseAssist || reverseAssistHeld {
            HandleReverseAssist(clutchPressed, brakePercent, selectedGear)
        } ; end reverse-assist routing

        if stallLogicActive {
            HandleStallDetection(clutchPressed, clutchValue, brakePercent, throttlePercent, selectedGear)
        } ; end stall-detection routing
    }
} ; end processgameplayscan


; ==========================================================================================================================================================
; MainLoop()
; ----------------------------------------------------------------------------------------------------------------------------------------------------------
; Stable timer entry point. A new callback scope owns each gameplay scan; cancelled scans unwind here.
; ==========================================================================================================================================================
MainLoop() {
    RunGameplayTransaction(ProcessGameplayScan)
} ; end mainloop


; ==========================================================================================================================================================
; SECTION 31: FIXED H-SHIFTER HOTKEYS
; ==========================================================================================================================================================

#HotIf IsNFSFocused()
$0::RunGameplayTransaction(SyncGear, -1)
$n::RunGameplayTransaction(SyncGear, 0)
$1::RunGameplayTransaction(SyncGear, 1)
$2::RunGameplayTransaction(SyncGear, 2)
$3::RunGameplayTransaction(SyncGear, 3)
$4::RunGameplayTransaction(SyncGear, 4)
$5::RunGameplayTransaction(SyncGear, 5)
$6::RunGameplayTransaction(SyncGear, 6)
$7::RunGameplayTransaction(SyncGear, 7)
#HotIf
