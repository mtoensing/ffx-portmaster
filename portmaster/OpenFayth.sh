#!/bin/bash
# PORTMASTER: openfayth.zip, OpenFayth.sh

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
for controlfolder in /opt/system/Tools/PortMaster /opt/tools/PortMaster "$XDG_DATA_HOME/PortMaster" /roms/ports/PortMaster; do
    [[ -f "$controlfolder/control.txt" ]] && break
done
source "$controlfolder/control.txt" || exit 1
if [[ -f "$controlfolder/mod_${CFW_NAME}.txt" ]]; then
    source "$controlfolder/mod_${CFW_NAME}.txt"
fi
GAMEDIR=${FFX_TEST_DIR:-/$directory/ports/openfayth}
cd "$GAMEDIR" || exit 1
exec > >(tee log.txt) 2>&1
if [[ -z "${FFX_TEST_DIR:-}" ]]; then
    trap pm_finish EXIT
fi

binary=ffx-play
if [[ -n "${FFX_TEST_DIR:-}" && "${FFX_PROBE_UI:-}" == 1 ]]; then
    binary=engine-probe
elif [[ ! -x ./ffx-play || ! -f game.iso ]]; then
    pm_show_error "Copy your own prepared ffx-play and European game.iso into ports/openfayth." --title OpenFayth
    exit 1
fi
if [[ -f /etc/os-release ]] && grep -q '^OS_NAME="knulli"' /etc/os-release; then
    export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/var/run}
    # Avoid repeated buffer allocation in wgpu's GL_EXT_buffer_storage path on Mali-G31.
    if [[ "${DEVICE_NAME:-}" == RG40XX-H ]]; then
        export FFX_GL_WITHOUT_STORAGE=1
    fi
    if [[ -z "${SDL_GAMECONTROLLERCONFIG:-}" ]]; then
        export SDL_GAMECONTROLLERCONFIG_FILE="$controlfolder/knulli/gamecontrollerdb.txt"
    fi
else
    get_controls
    export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
fi
export HOME="$GAMEDIR" FFX_ISO="$GAMEDIR/game.iso" FFX_MC_DIR="$GAMEDIR/memcard0"
export FFX_GLES=1 FFX_NATIVE_SCALE=480 FFX_PLAY_FULLSCREEN=1 FFX_PLAY_QUIT_PAD=1
export FFX_PLAY_STATS_STDOUT=1
unset FFX_169
pm_platform_helper "$GAMEDIR/$binary"
./"$binary"
