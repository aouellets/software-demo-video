# software-demo-video

A [Claude Agent Skill](https://docs.anthropic.com/en/docs/claude-code/skills) for building
polished, animated **software product demo videos** in code with
[Remotion](https://www.remotion.dev) (React → MP4).

Its guiding principle: **demo the mechanism, not a description of it.** A weak demo shows
a card that says "Real-time sync." A strong demo shows an edit on one panel appearing on
the other a beat later. The skill is a toolkit and a discipline for animating what a
feature actually *does*.

## What's inside

| File | Purpose |
| --- | --- |
| [`SKILL.md`](SKILL.md) | The workflow, the hard rules of Remotion, and the design principles. |
| [`references/setup.md`](references/setup.md) | Exact scaffold commands and their non-obvious failure modes. |
| [`references/animation-primitives.md`](references/animation-primitives.md) | Copy-ready toolkit: timing helpers, cursor, traveling pulses, typewriter, progress ring, scene chrome. |
| [`references/mechanism-demos.md`](references/mechanism-demos.md) | Seven patterns for visualizing how a feature works (transform, test-runner, node graph, request/response, fan-out/fan-in, table transform, failure/recovery). |
| [`references/verification-and-pacing.md`](references/verification-and-pacing.md) | Frame-budget math (build-then-hold) and headless render verification by sampling frames. |
| [`scripts/sample_frames.sh`](scripts/sample_frames.sh) | Extract chosen frames as PNGs + frame-count check, so you can "see" a render without a browser. |

## Install

Drop it into a skills directory that your agent loads. For Claude Code, the personal
library is `~/.claude/skills/`:

```bash
# clone wherever you keep repos, then symlink it in (so edits here stay live):
git clone <this-repo> ~/code/software-demo-video
ln -s ~/code/software-demo-video ~/.claude/skills/software-demo-video
```

Or copy the folder directly into `~/.claude/skills/software-demo-video`.

## Requirements

- Node 18+ (Remotion)
- `ffmpeg` / `ffprobe` on `PATH` (frame sampling + verification)

## How it works

Skills load progressively: the `SKILL.md` description decides when the skill triggers,
the body loads when it does, and the `references/` files are pulled in only as needed —
so the skill stays light in context until you're actually building a video.

## License

[MIT](LICENSE)
