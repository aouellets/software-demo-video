# Setup: scaffolding a Remotion demo project

Read this before running any scaffold command. Two of these steps have non-obvious
failure modes that waste time if you hit them blind.

## 0. Preconditions

- Node 18+ (`node --version`). Remotion needs a modern Node.
- The first render downloads a headless Chromium (~90 MB) automatically — expect a
  one-time delay on the first `render`.

## 1. Scaffold the project

`create-video` **requires a template**; the bare `--yes` form errors with
`A template must be specified`. Pick the template by what you need:

```bash
# Minimal blank canvas (recommended for a custom demo — nothing to delete):
npx create-video@latest my-demo --yes --blank

# Or the hello-world template if you want an example "HelloWorld" composition
# to render as a pipeline smoke-test before writing your own:
npx create-video@latest my-demo --yes --hello-world
```

The scaffold copies files but does **not** install dependencies. Install them:

```bash
cd my-demo
npm install
```

> Note: the working directory can reset between separate shell invocations. If a
> later `npx remotion ...` fails with "could not determine executable to run",
> you're in the wrong directory — `cd` back into the project.

## 2. Add the official Remotion animation skill

This gives you (the model) the authoritative Remotion API reference. The friendly
command is interactive and **hangs on an "Install to" agent-picker prompt** even with
`--yes`. Bypass it by calling the underlying `skills` package directly with explicit
`--agent` and `--skill`:

```bash
npx -y skills@latest add remotion-dev/skills \
  --agent claude-code --skill remotion-best-practices --yes
```

(`npx remotion skills add remotion` just shells out to this same package; the direct
call is what lets you skip the prompt. Flags: `-g/--global`, `-a/--agent`,
`-s/--skill`, `-y/--yes`, `--all`.)

## 3. Fonts

Install Google Fonts for Remotion and load per-family. `loadFont()` returns a
`fontFamily` string you use inline in styles:

```bash
npm install @remotion/google-fonts
```

```tsx
import { loadFont as loadInter } from "@remotion/google-fonts/Inter";
import { loadFont as loadMono } from "@remotion/google-fonts/IBMPlexMono";

const { fontFamily: INTER } = loadInter();
const { fontFamily: MONO } = loadMono();
// ...style={{ fontFamily: INTER }}
```

A monospace family (IBM Plex Mono, JetBrains Mono) plus one clean UI sans (Inter)
covers almost every software demo: mono for code/terminal/technical labels, sans for
headlines and body.

> The default `loadFont()` pulls every weight and subset and logs "Made N network
> requests to load fonts" during render. It's harmless. To silence it and speed
> renders, pass options: `loadFont("normal", { weights: ["400", "600", "700"], subsets: ["latin"] })`.

## 4. Folders

```bash
mkdir -p src/compositions src/components public/assets
```

Put compositions in `src/compositions/`, register them in `src/Root.tsx`, and place
any static images/video/audio under `public/` (reference with `staticFile()`).

## 5. Register the composition

In `src/Root.tsx`, add a `<Composition>` with a stable `id` (you render by this id),
`durationInFrames`, `fps`, `width`, `height`:

```tsx
<Composition
  id="ProductDemo"
  component={ProductDemo}
  durationInFrames={1350}   // seconds * fps  → 45s @ 30fps
  fps={30}
  width={1920}
  height={1080}
  defaultProps={{}}
/>
```

## 6. Smoke-test the pipeline

Before writing the real composition, prove rendering works end to end with a tiny
render (or the hello-world template if you used it):

```bash
npx remotion render src/index.ts HelloWorld out/test.mp4 --frames=0-0
```

If that produces a file, your toolchain is good. If it fails, fix the toolchain
before building — don't debug your composition and the toolchain at the same time.

## 7. Render

```bash
npx remotion render src/index.ts ProductDemo out/product-demo.mp4 --concurrency=4
```

`--concurrency` trades CPU for speed. A 45s 1080p composition with moderate SVG/DOM
animation renders in roughly half a minute on a typical laptop.
