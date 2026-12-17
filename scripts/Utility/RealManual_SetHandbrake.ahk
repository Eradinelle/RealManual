#Requires AutoHotkey v2.0
#SingleInstance Force

dll := A_ProgramFiles "\vJoy\x64\vJoyInterface.dll" ; locates the 64-bit vjoy interface
deviceId := 1 ; selects vjoy device 1
buttonId := 30 ; selects the reverse handbrake button

module := DllCall("LoadLibrary", "Str", dll, "Ptr") ; loads and retains the vjoy library

if !module {
    MsgBox "Could not load vJoyInterface.dll"
    ExitApp
}

if !DllCall(dll "\AcquireVJD", "UInt", deviceId, "CDecl Int") { ; acquires exclusive access to vjoy
    MsgBox "Could not acquire vJoy. Deactivate Gremlin first."
    ExitApp
}

try {
    Sleep 5000 ; allows five seconds to select the handbrake binding
    DllCall(dll "\SetBtn", "Int", 1, "UInt", deviceId, "UChar", buttonId, "CDecl Int") ; press button 30
    Sleep 500 ; holds the button for half a second
} finally {
    DllCall(dll "\SetBtn", "Int", 0, "UInt", deviceId, "UChar", buttonId, "CDecl Int") ; releases button 30
    DllCall(dll "\RelinquishVJD", "UInt", deviceId, "CDecl") ; returns ownership of the device
}

ExitApp