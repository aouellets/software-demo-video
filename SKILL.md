---
name: software-demo-video
description: >-
  Build polished, animated software product demo videos in code with Remotion
  (React-based programmatic video rendered to an MP4). Use whenever someone wants
  to make, build, or create a video that shows software working: a product demo,
  feature walkthrough, launch or teaser, animated explainer, "show how this
  works" video, or a highlight reel of several features — for dev tools, SaaS
  features, APIs, CLIs, MCP servers, or AI/agent products. Catch loose phrasings
  too: "make a demo video", "animate this feature", "turn this into a video",
  even when Remotion isn't named. It scaffolds the project, supplies an animation
  toolkit (typewriters, cursors, node graphs, request/response flows, data
  transforms), enforces pacing and honest real-data use, and verifies renders by
  sampling frames. Do NOT use for slide decks, static graphics or banners, 3D
  renders, screen recording, trimming or captioning existing footage,
  transcription, or video analytics — it makes animated video from code, not
  edits or recordings.
---

# Software Demo Video

Make demo videos that show how software *actually works*, rendered programmatically
from React so they're precise, repeatable, and easy to revise. The deliverable is
an MP4.

## The one idea that matters

**Demo the mechanism, not a description of it.** A weak demo shows a card that says
"Real-time sync." A strong demo shows two panels and an edit on the left appearing
on the right a beat later. For every feature, ask: *what does the user actually see
happen when this works?* Then animate that. If a scene could be replaced by a bullet
point, it isn't a demo yet.

Everything else in this skill serves that idea: the primitives are ways to show
mechanisms, the pacing rules make the mechanism legible, and the verification loop
proves it rendered the way you intended.

## Workflow

1. **Set up the project.** Scaffold Remotion, install fonts, add the official
   animation skill. The exact commands and their gotchas live in
   [references/setup.md](references/setup.md) — read it before scaffolding, because
   the obvious `create-video --yes` invocation fails without a template and the
   skills installer hangs on an interactive prompt.

2. **Storyboard before coding.** Write a small table: scene → frame range → what
   mechanism it shows → accent color. Decide total duration and fps first
   (30fps is standard; `durationInFrames = seconds * fps`). A typical product demo
   is 30–60s. Budget frames per scene up front — see the pacing math below.

3. **Build each scene from primitives.** Don't reinvent fades, cursors, traveling
   pulses, typewriters, or progress rings each time. The toolkit with copy-ready
   code is in [references/animation-primitives.md](references/animation-primitives.md).
   For choosing *how* to visualize a given kind of feature (a transform, a test run,
   an agent graph, an API call, a data pipeline, an error path), use the pattern
   catalog in [references/mechanism-demos.md](references/mechanism-demos.md).

4. **Pace it, then verify by sampling frames.** Render, then extract specific frames
   as images and actually look at them — you can "see" your video headlessly this way.
   Both the pacing discipline and the frame-sampling technique are in
   [references/verification-and-pacing.md](references/verification-and-pacing.md).
   A bundled script, [scripts/sample_frames.sh](scripts/sample_frames.sh), does the
   extraction and frame-count check in one call.

5. **Render the final MP4** and confirm the frame count matches your composition.

## Hard rules of Remotion (don't fight the renderer)

These are not style preferences — breaking them produces a video that looks fine in
the editor preview but renders wrong or frozen:

- **Animate from frame, never from CSS.** Drive everything off `useCurrentFrame()`
  with `interpolate()` and `spring()`. CSS transitions, CSS keyframe animations, and
  Tailwind `animate-*` classes are forbidden — the renderer snapshots discrete frames,
  so time-based CSS never advances. A per-frame *computed* style (e.g.
  `style={{ opacity }}` where `opacity` came from `interpolate`) is correct; a
  `transition: opacity 0.3s` is not.
- **Stay deterministic.** No `Date.now()`, `Math.random()`, or `new Date()` in render
  — every frame must be reproducible. Seed randomness from the frame index or props.
- **Sequence frames are local.** Inside `<Sequence from={120}>`, `useCurrentFrame()`
  returns 0 at absolute frame 120. Write each scene as if it starts at 0; let the
  `from` offset place it on the timeline. This is the single most common source of
  "my animation starts at the wrong time" confusion.
- **Clamp your interpolations.** Pass
  `{ extrapolateLeft: "clamp", extrapolateRight: "clamp" }` unless you deliberately
  want values to shoot past the range.
- **Ease for life.** A good default easing is `Easing.bezier(0.16, 1, 0.3, 1)`
  (fast-out, soft-settle) — it reads as "modern UI." Springs with
  `{ damping: 18–22, stiffness: 80–90 }` give a clean entrance with no bounce.

The official `remotion-best-practices` skill (installed during setup) has the
authoritative API reference — consult it for anything beyond these rules.

## Design principles (the "why" behind good demos)

- **One narrative spine.** Cold-open/title → the problem or promise → per-feature
  demos → a moment that ties them together → CTA. Keep titles short; viewers came for
  the product, not your logo. Trim intros hard — 1.5–2s is plenty.
- **A consistent chrome makes it feel like one product, not a slideshow.** Reuse a
  header (index, feature name), a progress indicator, and a per-scene accent color.
  This "guided tour" framing is what separates a product demo from a pile of clips.
- **Pace for comprehension: build, then *hold*.** The most common mistake is letting a
  typewriter or animation finish at the exact frame the scene cuts. Schedule each
  scene's build to complete well before its end, then hold on the finished state so
  the viewer can read it. See the budget math in the pacing reference.
- **Use real product data, and don't fabricate metrics.** If you're demoing a real
  product, pull its real feature names, copy, and numbers. If you don't have a real
  metric (install counts, ratings, benchmarks), don't invent one — show what the
  feature *does* instead. Fake numbers are the fastest way to make a demo feel
  dishonest, and the user often can't un-ship a video that overclaims.
- **Devices are seasoning, not the meal.** A simulated cursor is powerful when it
  *triggers* something (clicks a button → the result animates). It's a distracting tic
  when it drifts through every scene doing nothing. Same for sound, particles, and
  camera moves: use them where they carry meaning, drop them where they don't.
- **Restraint in the visual system.** Dark background, a small palette, one accent per
  scene, monospace for anything code/technical, generous whitespace. A subtle living
  backdrop (faint moving grid + soft glow) keeps frames from feeling dead without
  competing with the content.

## Verifying you actually built what was asked

When demoing a *real* product, the feature names, copy, and structure must come from
that product's source of truth (its repo, catalog, or docs), not from the prompt's
placeholder text or your assumptions. Before building, find the real data; after
building, sanity-check the claims. A beautiful video about the wrong feature set is a
failed deliverable — and it's an easy mistake when the prompt hands you convenient
round numbers.

## Definition of done

- The MP4 exists and is non-trivial in size.
- `ffprobe` reports the exact expected frame count (`seconds * fps`).
- You have looked at sampled frames from every scene and confirmed each mechanism
  reads correctly — not just that it rendered without error.
- No fabricated data; pacing holds on finished states; no forbidden CSS animation.
