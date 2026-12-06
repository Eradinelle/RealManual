# Third-Party Notices

RealManual includes or relies upon third-party software developed and maintained independently from the RealManual project.

The use of third-party software does not imply endorsement of RealManual by its respective authors or maintainers. The licensing terms of each third-party component remain applicable to that component.

## MW2005-HShifter

RealManual uses the maintained MW2005-HShifter fork as its native gear-selection interface for Need for Speed: Most Wanted (2005). The ASI receives direct gear-selection commands for reverse, neutral, and gears 1–7. RealManual itself implements the higher-level transmission, clutch, engine simulation, handbrake, synchronization, and input-management logic.

- Original project: [x0reaxeax/MW2005-HShifter](https://github.com/x0reaxeax/MW2005-HShifter)
- Original author: x0reaxeax
- Maintained fork: [Eradinelle/MW2005-HShifter](https://github.com/Eradinelle/MW2005-HShifter)
- Release for RealManual v1.4.0: [MW2005-HShifter v1.2](https://github.com/Eradinelle/MW2005-HShifter/releases/tag/HShifter-v1.2)
- License: MIT License

Copyright (c) 2025 x0reaxeax  
Copyright (c) 2026 Eradinelle

The RealManual v1.4.0 downloadable release ZIP bundles the compiled MW2005-HShifter v1.2 ASI and its applicable license and attribution notices. The same ASI is independently distributed through the maintained H-Shifter fork's releases. The binary is not tracked in the RealManual source repository and is not included in GitHub-generated source archives.

The complete MIT license text is provided in [licenses/MW2005-HShifter-LICENSE.txt](licenses/MW2005-HShifter-LICENSE.txt).

## MinHook

MW2005-HShifter incorporates MinHook, the Minimalistic API Hooking Library for x64/x86. MinHook is a dependency of the native ASI, rather than a separate library loaded by the RealManual AutoHotkey script.

- Original project: [TsudaKageyu/minhook](https://github.com/TsudaKageyu/minhook)
- Original author and maintainer: Tsuda Kageyu
- License: BSD 2-Clause

Copyright (C) 2009-2017 Tsuda Kageyu.  
All rights reserved.

The complete license text and contributor attribution are provided in:

- [licenses/MinHook-LICENSE.txt](licenses/MinHook-LICENSE.txt)
- [licenses/MinHook-AUTHORS.txt](licenses/MinHook-AUTHORS.txt)

## Hacker Disassembler Engine

MinHook contains portions derived from the Hacker Disassembler Engine (HDE), including Hacker Disassembler Engine 32 C and Hacker Disassembler Engine 64 C.

Copyright (c) 2008-2009, Vyacheslav Patkov.  
All rights reserved.

The applicable copyright notices, redistribution conditions, and disclaimers for both HDE components are included in [licenses/MinHook-LICENSE.txt](licenses/MinHook-LICENSE.txt). The maintained H-Shifter build targets Win32/x86.

## External Software Dependencies

RealManual relies on the following independently distributed software. These applications and drivers are obtained separately according to the installation instructions in [README.md](README.md).

| Software | Role in the RealManual integration |
| --- | --- |
| AutoHotkey v2 | Executes RealManual and its supporting AutoHotkey utilities. |
| Joystick Gremlin R16 | Hosts the controller profile templates and RealManual Python pedal-routing modules. |
| vJoy | Provides the virtual joystick through which controller axes, buttons, and hat inputs are delivered to the game. |
| HidHide | Controls physical controller visibility so that the game receives the intended virtual-controller inputs. |
| ASI loader | Loads the maintained MW2005-HShifter plugin into the game process. |

These external programs retain their own licenses and copyright notices. RealManual's supporting scripts and profile templates are not distributions of the external programs themselves. Refer to each program's original distribution for its applicable license terms.

## Need for Speed: Most Wanted

Need for Speed: Most Wanted, and related names, trademarks, game content, and assets are the property of Electronic Arts Inc. and/or their respective rights holders.

RealManual is an unofficial community-created modification and is not affiliated with, authorized by, sponsored by, or endorsed by Electronic Arts.

No Electronic Arts game files are distributed as part of RealManual.

## RealManual Licensing

RealManual's own licensing terms are recorded in the root [LICENSE](LICENSE) file. A distribution copy is provided in [licenses/RealManual-LICENSE.txt](licenses/RealManual-LICENSE.txt).

The RealManual license does not replace or override the separate licenses of the third-party software identified above.
