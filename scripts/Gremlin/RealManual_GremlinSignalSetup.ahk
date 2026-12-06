#Requires AutoHotkey v2.0
#SingleInstance Force

SetKeyDelay -1, -1 ; avoids extra automatic delays between synthetic key events
signalKeys := ["F23", "F22", "F21"] ; matches the order of the gremlin script variables
intervalMs := 3000 ; waits three seconds before the first press and between subsequent presses
holdMs := 100 ; holds each key briefly so the keyboard listener can capture it

Sleep intervalMs ; allows time to select the first record button in gremlin

for index, keyName in signalKeys { ; sends each configured signal once in order
    SendEvent "{" keyName " down}"
    try {
        Sleep holdMs
    } finally {
        SendEvent "{" keyName " up}"
    }

    if index < signalKeys.Length
        Sleep intervalMs - holdMs
}

ExitApp
