# Animation primitives toolkit

Copy-ready building blocks. They're deliberately small and frame-driven so they
compose. Drop the helpers near the top of your composition file and the components
where you need them. Everything here obeys the hard rules (frame-based, deterministic,
clamped).

## Table of contents

- [Timing helpers](#timing-helpers) — fade, rise, seg, typewriter
- [Tokens](#tokens) — a starting palette
- [Backdrop](#backdrop) — living grid + glow so frames aren't dead
- [Simulated cursor](#simulated-cursor) — moves between points, clicks
- [Traveling pulse along an edge](#traveling-pulse) — data flowing between nodes
- [SVG path draw-on](#svg-path-draw-on) — connectors that draw themselves
- [Count-up number](#count-up-number) and [progress ring](#progress-ring)
- [Staggered list / scan](#staggered-list-and-scan) — dashboards, test runners
- [Scene chrome](#scene-chrome) — header + progress dots for the guided-tour feel

## Timing helpers

The backbone. `seg` is a clamped, eased interpolation between two frames; `fade` and
`rise` are entrance shorthands; `typed` is a frame-driven typewriter.

```tsx
import { interpolate, Easing } from "remotion";

const CL = { extrapolateLeft: "clamp" as const, extrapolateRight: "clamp" as const };
const EASE = Easing.bezier(0.16, 1, 0.3, 1);

const seg = (f: number, a: number, b: number, from: number, to: number) =>
  interpolate(f, [a, b], [from, to], { ...CL, easing: EASE });

const fade = (f: number, start: number, dur = 14) =>
  interpolate(f, [start, start + dur], [0, 1], CL);

const rise = (f: number, start: number, dur = 18, amount = 18) =>
  interpolate(f, [start, start + dur], [amount, 0], { ...CL, easing: EASE });

// Frame-driven typewriter: reveals `str` char-by-char from `start` over `dur` frames.
const typed = (str: string, f: number, start: number, dur: number) =>
  str.slice(0, Math.floor(interpolate(f, [start, start + dur], [0, str.length], CL)));
```

Usage in a component:

```tsx
const f = useCurrentFrame();
return <div style={{ opacity: fade(f, 8), transform: `translateY(${rise(f, 8)}px)` }}>…</div>;
```

## Tokens

A restrained dark palette to start from. One accent per scene; everything else
neutral.

```tsx
const C = {
  bg: "#08090B", text: "#F5F5F0", muted: "#8A8F98", faint: "#4A4F58",
  panel: "#0F1115", border: "#23262E",
  // accents — give each feature/scene its own:
  gold: "#C9A84C", green: "#6EE7B7", blue: "#7CA8FF",
  violet: "#A78BFA", cyan: "#67E8F9", amber: "#F0A868", red: "#FF6B6B",
};
const hexRGB = (hex: string) => {
  const h = hex.replace("#", "");
  return `${parseInt(h.slice(0,2),16)},${parseInt(h.slice(2,4),16)},${parseInt(h.slice(4,6),16)}`;
};
// rgba helper: `rgba(${hexRGB(C.gold)},0.4)`
```

## Backdrop

A faint moving grid plus a slow glow and a vignette. Keeps the frame alive without
stealing focus. Tint the glow with the scene's accent for cohesion.

```tsx
const Backdrop: React.FC<{ accent: string }> = ({ accent }) => {
  const f = useCurrentFrame();
  const shift = (f * 0.3) % 64;                                   // grid drifts
  const glow = interpolate(Math.sin(f / 50), [-1, 1], [0.05, 0.13]); // glow breathes
  return (
    <AbsoluteFill style={{ backgroundColor: C.bg }}>
      <AbsoluteFill style={{
        backgroundImage:
          `linear-gradient(${C.border} 1px, transparent 1px),
           linear-gradient(90deg, ${C.border} 1px, transparent 1px)`,
        backgroundSize: "64px 64px",
        backgroundPosition: `${shift}px ${shift}px`,
        opacity: 0.35,
      }} />
      <AbsoluteFill style={{
        background: `radial-gradient(circle at 50% 36%, rgba(${hexRGB(accent)},${glow}) 0%, transparent 60%)`,
      }} />
      <AbsoluteFill style={{
        background: "radial-gradient(circle at 50% 50%, transparent 52%, rgba(0,0,0,0.6) 100%)",
      }} />
    </AbsoluteFill>
  );
};
```

## Simulated cursor

Interpolates position across keyframes and shows a click ring + press scale. **Use it
only where it triggers an action** — drift-for-drift's-sake reads as a tic.

```tsx
type Pt = { f: number; x: number; y: number };
function chan(f: number, pts: Pt[], k: "x" | "y") {
  if (f <= pts[0].f) return pts[0][k];
  for (let i = 0; i < pts.length - 1; i++)
    if (f <= pts[i + 1].f)
      return interpolate(f, [pts[i].f, pts[i + 1].f], [pts[i][k], pts[i + 1][k]], { ...CL, easing: EASE });
  return pts[pts.length - 1][k];
}

const Cursor: React.FC<{ path: Pt[]; clicks?: number[] }> = ({ path, clicks = [] }) => {
  const f = useCurrentFrame();
  const x = chan(f, path, "x"), y = chan(f, path, "y");
  const ring = clicks.reduce((a, c) => Math.max(a, interpolate(f, [c-5, c, c+12], [0,1,0], CL)), 0);
  const press = clicks.reduce((a, c) => Math.max(a, interpolate(f, [c-3, c, c+6], [0,1,0], CL)), 0);
  return (
    <div style={{ position: "absolute", left: x, top: y, zIndex: 50 }}>
      {ring > 0 && <div style={{ position: "absolute", width: 18+ring*34, height: 18+ring*34,
        marginLeft: -(9+ring*17), marginTop: -(9+ring*17), borderRadius: "50%",
        border: `2px solid rgba(255,255,255,${0.5*(1-ring)})` }} />}
      <svg width="26" height="28" viewBox="0 0 24 26" style={{ transform: `scale(${1-press*0.12})` }}>
        <path d="M2 1 L2 21 L7.2 16.4 L10.6 23.8 L13.8 22.3 L10.4 15 L17.2 15 Z"
          fill="#FFF" stroke="#0A0A0A" strokeWidth="1.3" strokeLinejoin="round" />
      </svg>
    </div>
  );
};
// <Cursor path={[{f:0,x:980,y:560},{f:28,x:300,y:470}]} clicks={[36]} />
```

## Traveling pulse

A glowing dot moving from one node to another — the workhorse for "data flows from A
to B" (agent dispatch, request/response, pipeline stages). Use **straight segments**
and linear-interpolate between node centers; this is robust and needs no
`getPointAtLength`.

```tsx
// inside an <svg>; returns a <circle> or null
const pulse = (from: {x:number;y:number}, to: {x:number;y:number}, t0: number, t1: number, color: string) => {
  if (f < t0 || f > t1) return null;
  const p = interpolate(f, [t0, t1], [0, 1], CL);
  return <circle cx={from.x + (to.x-from.x)*p} cy={from.y + (to.y-from.y)*p} r="7" fill={color} />;
};
```

## SVG path draw-on

Make a connector or shape draw itself by animating `strokeDashoffset` from the path
length down to 0. (This is a per-frame attribute, not a CSS transition — allowed.)

```tsx
const LEN = 1400; // >= actual path length; overshoot is fine
<line x1={ax} y1={ay} x2={bx} y2={by} stroke={`rgba(${hexRGB(accent)},0.45)`} strokeWidth="2"
  strokeDasharray={LEN} strokeDashoffset={seg(f, drawStart, drawStart + 26, LEN, 0)} />
```

## Count-up number

Numbers should tick up, not pop in. Round a clamped interpolation.

```tsx
const value = Math.round(interpolate(f, [start, start + 40], [0, target], { ...CL, easing: EASE }));
```

## Progress ring

A circular gauge via `strokeDasharray`/`strokeDashoffset`. Pair with a count-up label.

```tsx
const R = 70, CIRC = 2 * Math.PI * R;
const p = interpolate(f, [start, start + 60], [0, fraction], { ...CL, easing: EASE });
<svg width="170" height="170" viewBox="0 0 170 170">
  <circle cx="85" cy="85" r={R} fill="none" stroke={C.border} strokeWidth="12" />
  <circle cx="85" cy="85" r={R} fill="none" stroke={accent} strokeWidth="12" strokeLinecap="round"
    strokeDasharray={CIRC} strokeDashoffset={CIRC * (1 - p)} transform="rotate(-90 85 85)" />
</svg>
```

## Staggered list and scan

For dashboards and test-runners: rows appear staggered, then a "scan" highlight sweeps
down resolving each row's status. `scanY` is a fractional row index driven by frame.

```tsx
const start = 30, step = 13;
const scanY = interpolate(f, [start, start + rows.length * step + 8], [0, rows.length], CL);
// row i is "resolved" once the scan passes it:
const resolved = scanY > i + 0.5;
// optional moving highlight band:
<div style={{ position: "absolute", left: 0, right: 0,
  top: 16 + Math.min(scanY, rows.length - 0.01) * ROW_H, height: ROW_H,
  background: `linear-gradient(90deg, rgba(${hexRGB(accent)},0.14), transparent)` }} />
```

## Scene chrome

A shared wrapper that brands every scene the same way — header (index + name + tag),
an accent rule, and progress dots — is what makes a sequence feel like one guided
tour. Keep one `<DemoFrame cfg={...}>` and pass each scene its config (index, name,
accent). Render the live mechanism as its children. The progress dots highlight the
active scene:

```tsx
const ProgressDots: React.FC<{ active: number; total: number; accent: string }> = ({ active, total, accent }) => (
  <div style={{ position: "absolute", bottom: 54, left: 0, right: 0, display: "flex",
    justifyContent: "center", gap: 10 }}>
    {Array.from({ length: total }).map((_, i) => (
      <div key={i} style={{ width: i === active ? 26 : 7, height: 7, borderRadius: 4,
        backgroundColor: i === active ? accent : i < active ? C.faint : C.border }} />
    ))}
  </div>
);
```
