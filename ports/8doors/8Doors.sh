#!/bin/bash

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR="/$directory/ports/8doors"
cd $GAMEDIR
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1
echo "8Doors: $CFW_NAME on $DEVICE_NAME ($DEVICE_ARCH), ${DISPLAY_WIDTH}x${DISPLAY_HEIGHT}"

# First launch: PortMaster's patcher builds the game from the player's copy in gamedata/
if [ ! -f "$GAMEDIR/.setup_done" ]; then
  if [ -f "$GAMEDIR/setup/patchscript" ] && [ -f "$controlfolder/utils/patcher.txt" ]; then
    export GAMEDIR DEVICE_ARCH controlfolder
    chmod +x "$GAMEDIR/setup/patchscript"
    export PATCHER_FILE="$GAMEDIR/setup/patchscript"
    export PATCHER_GAME="8Doors"
    export PATCHER_TIME="about an hour, once"
    source "$controlfolder/utils/patcher.txt"
    cd $GAMEDIR
  fi
  if [ ! -f "$GAMEDIR/.setup_done" ]; then
    pm_message "8Doors is not set up yet: copy your GOG game folder into ports/8doors/gamedata and launch again (log: ports/8doors/patchlog.txt)."
    sleep 8
    pm_finish
    exit 1
  fi
fi

# Pad mapping; skipped where PortMaster hands over its whole database (too big for the environment)
[ "${#sdl_controllerconfig}" -lt 60000 ] && export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
# Screens narrower than 3:2 (4:3, 1:1) show the game in 3:2 with bars; 3:2 and wider are filled
[ $((DISPLAY_WIDTH * 2)) -lt $((DISPLAY_HEIGHT * 3)) ] && export UA_ASPECT=3:2
# The game's runtime options for ua_host
source "$GAMEDIR/port.env"

# dArkOS: libEGL.so.1 is glvnd/Mesa while SDL draws through the Mali driver it names in
# SDL_VIDEO_EGL_DRIVER. ua_host gets that driver as its libEGL.so.1; nothing changes where the variable is unset.
egl_env=""
egl=${SDL_VIDEO_EGL_DRIVER:-none}
[ "${egl#/}" = "$egl" ] && egl=/usr/lib/aarch64-linux-gnu/$egl
egl=$(readlink -f "$egl")
if [ -f "$egl" ]; then
  mkdir -p /tmp/8doors-egl && ln -sf "$egl" /tmp/8doors-egl/libEGL.so.1
  egl_env="env LD_LIBRARY_PATH=/tmp/8doors-egl${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi

chmod +x "$GAMEDIR/ua_host"
$GPTOKEYB2 "ua_host" &
pm_platform_helper "$GAMEDIR/ua_host"
$egl_env ./ua_host "$GAMEDIR"

pm_finish
