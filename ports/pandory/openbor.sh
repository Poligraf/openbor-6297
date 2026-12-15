#!/bin/sh
# OpenBOR launcher for Pandory DX. Lives in <card>/roms_pandory/scripts/; the game is in <card>/pandory/openbor/.
# Starts OpenBOR from the game folder; its paks (Paks/) are the user's own files.
BIN_NAME="OpenBOR"
GAME_DIR=""
for DIR in \
    "/media/usb0/pandory/openbor" \
    "/media/sdcard/pandory/openbor" \
    "/mnt/sdcard/pandory/openbor" \
    "/media/mmcblk1p1/pandory/openbor"
do
    if [ -x "${DIR}/${BIN_NAME}" ]; then GAME_DIR="$DIR"; break; fi
done
if [ -z "$GAME_DIR" ]; then echo "ERROR: Could not find ${BIN_NAME}" >&2; exit 1; fi
cd "$GAME_DIR" || exit 1
for GOV in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
    echo performance > "$GOV" 2>/dev/null
done
LOG="${GAME_DIR}/openbor.log"
echo "governor: $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null)" > "$LOG"
echo "stack limit: $(ulimit -s), $(grep -E 'MemAvailable|MemFree' /proc/meminfo 2>/dev/null | head -1)" >> "$LOG"
# Sound (playbook 6.3, 20.10): the stock sound setup first, then the stock card. SDL's "default" can be busy.
[ -x /usr/bin/av_config_hp.sh ] && /usr/bin/av_config_hp.sh --set-playback internal >/dev/null 2>&1
amixer cset name='Playback Path' 'HP' >/dev/null 2>&1
AUDIODEV=internal; export AUDIODEV
HOLD=""; for P in $(fuser /dev/snd/pcmC*p 2>/dev/null); do case "$P" in *[!0-9]*) continue;; esac; HOLD="$HOLD $P($(cat /proc/$P/comm 2>/dev/null))"; done
echo "audio: /tmp/alsa_device.cfg = $(cat /tmp/alsa_device.cfg 2>/dev/null), AUDIODEV=$AUDIODEV, card held by:${HOLD:- nobody}" >> "$LOG"
echo "volume: mixer at $(amixer cget name='Master Playback Volume' 2>/dev/null | sed -n 's/.*: values=//p')" >> "$LOG"
# Only the device's libSDL2 and zlib are on the box; the rest is in the game's libs/ folder.
LD_LIBRARY_PATH="$GAME_DIR/libs${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"; export LD_LIBRARY_PATH
HOME="$GAME_DIR" \
    ./"$BIN_NAME" "$@" >> "$LOG" 2>&1
EXIT_CODE=$?
echo "${BIN_NAME} exit code: $EXIT_CODE (128 + n: killed by signal n)" >> "$LOG"
unset BIN_NAME GAME_DIR DIR GOV LOG P HOLD
exit "$EXIT_CODE"
