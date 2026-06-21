#!/usr/bin/env bash
# Sample specific frames from a rendered video as PNGs, and report the frame count.
# Lets you "see" a headless render: extract frames, then Read the PNGs as images.
#
# Usage:
#   bash sample_frames.sh <video.mp4> <fps> "<space-separated absolute frame numbers>"
#
# Example:
#   bash sample_frames.sh out/demo.mp4 30 "50 226 393 560 727 894 1061 1228 1320"
#
# Writes <video_dir>/frames/f_<N>.png for each frame number and prints the total
# frame count (which should equal seconds * fps).

set -euo pipefail

if [ "$#" -lt 3 ]; then
  echo "usage: bash sample_frames.sh <video.mp4> <fps> \"<frame numbers>\"" >&2
  exit 1
fi

VIDEO="$1"
FPS="$2"
FRAMES="$3"

if [ ! -f "$VIDEO" ]; then
  echo "error: video not found: $VIDEO" >&2
  exit 1
fi
for bin in ffmpeg ffprobe; do
  command -v "$bin" >/dev/null 2>&1 || { echo "error: $bin not on PATH" >&2; exit 1; }
done

OUTDIR="$(dirname "$VIDEO")/frames"
mkdir -p "$OUTDIR"

echo "== frame count =="
ffprobe -v error -count_frames -select_streams v:0 \
  -show_entries stream=nb_read_frames,duration,r_frame_rate,width,height \
  -of default=noprint_wrappers=1 "$VIDEO"

echo "== sampling frames =="
for FR in $FRAMES; do
  # seek by timestamp = frame / fps; -ss before -i is fast and accurate enough here
  TS="$(awk "BEGIN { printf \"%.4f\", $FR / $FPS }")"
  OUT="$OUTDIR/f_${FR}.png"
  ffmpeg -loglevel error -y -ss "$TS" -i "$VIDEO" -frames:v 1 "$OUT"
  echo "  wrote $OUT  (t=${TS}s)"
done

echo "Done. Read the PNGs in $OUTDIR to inspect each scene."
