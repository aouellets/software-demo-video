# Pacing and headless verification

Two tightly related disciplines: pace the animation so it's legible, then verify it
rendered that way by *looking at frames* — without ever opening a browser.

## Pacing: budget, build, hold

A demo fails when too much happens too fast or when an element finishes exactly as the
scene cuts. Fix this with a frame budget per scene and a deliberate hold.

**1. Budget top-down.** Decide total duration and scene count first.

```
total_frames = seconds * fps                  // e.g. 45 * 30 = 1350
demo_frames  = total_frames - intro - outro   // trim intro/outro hard (≈48–60 frames each)
per_scene    = demo_frames / scene_count
```

**2. Within each scene, reserve a hold.** Split the per-scene budget into three:

```
[ entrance ~16f ] [ build: the mechanism plays out ] [ HOLD: finished state, ≥30f ]
```

The single most common pacing bug is scheduling the last action (a typewriter
finishing, a final badge) to land at or after the scene's end frame. Instead, make the
build complete by roughly `per_scene - 35` and let the finished state hold until the
cut. At 30fps a ~35–45 frame hold (1.2–1.5s) is enough to read a short result; longer
for denser content.

**3. Sequence-local timing.** Because `useCurrentFrame()` is 0-based inside a
`<Sequence>`, write each scene's schedule in local frames (0…per_scene) and let the
`from` offset place it. Don't scatter absolute timeline numbers inside scene code.

**4. If it still feels rushed, the honest fix is more time, not faster animation.**
Either cut a scene or extend total duration. Cramming 8 mechanisms into 30s reads as
frantic; the same 8 in 50s reads as confident. Tell the user that tradeoff explicitly
rather than silently speeding everything up.

## Verification: see your render without a browser

You can inspect a rendered MP4 by extracting specific frames as PNGs and reading them
as images. This is how you confirm a scene's mechanism actually looks right — not just
that the render exited 0. **Always look at a frame from every scene before calling it
done**, and especially look at a *hold* frame near each scene's end to confirm the
build completed and isn't mid-animation at the cut.

### Frame-count check

```bash
ffprobe -v error -count_frames -select_streams v:0 \
  -show_entries stream=nb_read_frames,duration -of default=noprint_wrappers=1 out/demo.mp4
```

`nb_read_frames` must equal `seconds * fps`. A mismatch means your `durationInFrames`
or `fps` is wrong.

### Sample frames at chosen timeline positions

Use the bundled script — it extracts a list of absolute frame numbers and prints the
frame count:

```bash
bash scripts/sample_frames.sh out/demo.mp4 30 "50 226 393 560 727 894 1061 1228 1320"
# args: <mp4> <fps> "<space-separated absolute frame numbers>"
# writes out/frames/f_<N>.png for each
```

Then **Read each PNG** to actually look at it. Choose frames that land in the middle
and near the end of each scene (mid = mechanism in motion; end = the hold). To convert
a scene-local frame to absolute: `absolute = scene_from + local`.

### What to check on each frame

- The right scene's content is showing (header/index correct).
- The mechanism reads — a viewer who paused here would understand what the feature does.
- Text finished typing (on hold frames) — nothing caught mid-stroke at the cut.
- Real data is correct — feature names, numbers, copy match the product's source of
  truth, not placeholder text.
- No layout overflow, no element stuck at opacity 0, colors on-brand.

### Iterate tightly

When a frame is wrong, fix the specific cause in the composition and re-render. Don't
rewrite the whole file for a one-scene timing tweak. A 45s 1080p render is ~30s, so the
edit→render→sample loop is fast; use it liberally rather than guessing.
