## Notes

Thanks to Rootless Studio and NEOWIZ for creating 8Doors: Arum's Afterlife Adventure!

No game files come with this port. You need your own copy of the Windows build from GOG (Unity 2021.1.2f1): https://www.gog.com/game/8doors_arums_afterlife_adventure. The Steam copy has not been tested.

1. Copy the installed game folder (the one with `8Doors.exe` and `8Doors_Data`) into `ports/8doors/gamedata/`.
2. Start 8Doors from the Ports menu. The first start converts the game on the handheld: about an hour, once. Keep it charging and have at least 16 GB free on the card. If it is interrupted, start it again: it continues where it stopped. The log is `ports/8doors/patchlog.txt`.
3. When it is done the game starts. The setup uses up the game folder in `gamedata/`.

The game runs on Unity's 64-bit Android player through [portmaster-unity](https://github.com/wild1walker/portmaster-unity)'s `ua_host` (aarch64 only, GLES 3). The picture fills 16:9 and 3:2 screens. 4:3 and 1:1 screens show it in 3:2 with thin bars, which keeps the dialogue whole; to fill a 4:3 screen instead (the sides of the view and of some dialogue are cut, the menus and HUD stay whole), add `export UA_ASPECT=4:3` to `8doors/port.env`. Saves and settings are in `ports/8doors/data/`; `ports/8doors/log.txt` is the last run's log.

The port answers the game's Steam calls as a PC without Steam does (no user, ownership or DLC is faked). Source: https://github.com/wild1walker/portmaster-unity/blob/main/runtime/host/steamstub.c

## Controls

| Button | Action |
|--|--|
| D-Pad / Left stick | Move, look up and down |
| A | Jump |
| X | Attack |
| L2 | Dodge roll |
| R2 | Transform into the frog |
| Start | Pause menu |
| Select | Map |
| Select + Start | Quit |

## Compile

`ua_host`, the setup tool `pmu` and the bundled Mono come from portmaster-unity (MIT), built with its `setup-rs/tools/build_pmu.sh` and `runtime/` Makefiles. The port's own patcher (`setup/files/8doors-patcher`, source in the port's `patch/` folder) is a .NET program using Mono.Cecil:

```shell
git clone https://github.com/wild1walker/portmaster-unity
portmaster-unity/setup-rs/tools/pmu.sh port package <this port's source folder> --out out
```

Licences of everything shipped are in `ports/8doors/licenses/`.
