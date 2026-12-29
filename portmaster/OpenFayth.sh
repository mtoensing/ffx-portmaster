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
binary=ffx-play
if [[ -n "${FFX_TEST_DIR:-}" && "${FFX_PROBE_UI:-}" == 1 ]]; then
    binary=engine-probe
elif [[ ! -f ./ffx-play ]]; then
    pm_show_error "OpenFayth needs a local build. Run OpenFayth Setup.command on your Mac and select roms/ports."
    exit 1
elif [[ ! -f game.iso && ! -f game.iso.001 ]]; then
    pm_show_error "Copy your European Final Fantasy X PS2 disc image to roms/ports/openfayth/game.iso."
    exit 1
fi
chmod +x "./$binary" || exit 1
get_controls
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
# Avoid repeated buffer allocation in wgpu's GL_EXT_buffer_storage path on Mali-G31.
if grep -qs 'Mali-G31' /sys/class/misc/mali*/device/gpuinfo; then
    export FFX_GL_WITHOUT_STORAGE=1
    if [[ ! -e "${FFX_DATA_DIR:-.}/settings.txt" ]]; then
        (set -C; echo "frame_rate=30" > "${FFX_DATA_DIR:-.}/settings.txt")
    fi
fi
export HOME="$GAMEDIR" FFX_ISO="$GAMEDIR/game.iso" FFX_MC_DIR="$GAMEDIR/memcard0"
export FFX_GLES=1 FFX_NATIVE_SCALE=480 FFX_PLAY_FULLSCREEN=1 FFX_PLAY_QUIT_PAD=1
export FFX_PLAY_STATS_STDOUT=1
unset FFX_169
pm_platform_helper "$GAMEDIR/$binary"
if [[ -z "${FFX_TEST_DIR:-}" ]]; then
    $GPTOKEYB2 "$binary" -x &
fi
./"$binary"
if [[ -z "${FFX_TEST_DIR:-}" ]]; then
    pm_finish
fi
