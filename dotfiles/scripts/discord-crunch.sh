#!/usr/bin/env bash

MAX_SIZE_BYTES=$((5 * 1024 * 1024))
TARGET_SIZE_BYTES=$((45 * 1024 * 1024 / 10))
TARGET_SIZE_BITS=$((TARGET_SIZE_BYTES * 8))
AUDIO_BITRATE=64

read -er -i "$HOME/Videos/" -p "Video file path: " INPUT

# Strip quotes if the user pasted a quoted path
INPUT="${INPUT%\"}"
INPUT="${INPUT#\"}"
INPUT="${INPUT%\'}"
INPUT="${INPUT#\'}"

if [[ ! -f "$INPUT" ]]; then
    echo "Error: file not found: $INPUT"
    exit 1
fi

DIR="$(dirname "$INPUT")"
EXT="${INPUT##*.}"
BASE="$(basename "$INPUT" ".$EXT")"
OUTPUT="$DIR/${BASE}_c.$EXT"

DURATION=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$INPUT")
if [[ -z "$DURATION" || "$DURATION" == "N/A" ]]; then
    echo "Error: could not determine video duration."
    exit 1
fi

echo "Duration: ${DURATION}s"

CURRENT_SIZE=$(stat --printf="%s" "$INPUT")
CURRENT_SIZE_MB=$(awk "BEGIN {printf \"%.2f\", $CURRENT_SIZE / 1048576}")
echo "Current size: ${CURRENT_SIZE_MB}MiB"

if [[ "$CURRENT_SIZE" -le "$MAX_SIZE_BYTES" ]]; then
    echo "File is already under 5MB, no crunching needed."
    exit 0
fi

# Calculate target video bitrate (total - audio overhead)
TOTAL_BITRATE=$(awk -v bits="$TARGET_SIZE_BITS" -v duration="$DURATION" \
    'BEGIN {printf "%.0f", bits / duration}')
VIDEO_BITRATE=$((TOTAL_BITRATE - AUDIO_BITRATE * 1000))

if [[ "$VIDEO_BITRATE" -le 0 ]]; then
    echo "Error: video is too long to fit under 5MB even at minimum quality."
    exit 1
fi

VIDEO_BITRATE_K=$((VIDEO_BITRATE / 1000))
echo "Target video bitrate: ${VIDEO_BITRATE_K}k"
echo "Crunching..."

# Two-pass encode for best quality at target bitrate
ffmpeg -y -i "$INPUT" \
    -c:v libx264 -b:v "${VIDEO_BITRATE_K}k" \
    -preset slow -pass 1 -an -f null /dev/null 2>/dev/null

ffmpeg -y -i "$INPUT" \
    -c:v libx264 -b:v "${VIDEO_BITRATE_K}k" \
    -preset slow -pass 2 \
    -c:a aac -b:a "${AUDIO_BITRATE}k" \
    -movflags +faststart \
    "$OUTPUT" 2>/dev/null

# Clean up ffmpeg 2-pass log files
rm -f ffmpeg2pass-0.log ffmpeg2pass-0.log.mbtree

FINAL_SIZE=$(stat --printf="%s" "$OUTPUT")
FINAL_SIZE_KB=$((FINAL_SIZE / 1024))
FINAL_SIZE_MB=$(awk "BEGIN {printf \"%.2f\", $FINAL_SIZE / 1048576}")

if [[ "$FINAL_SIZE" -ge "$MAX_SIZE_BYTES" ]]; then
    echo "Error: output is still too large (${FINAL_SIZE_MB}MiB)."
    exit 1
fi

echo "Done! Output: $OUTPUT (${FINAL_SIZE_MB}MiB)"
