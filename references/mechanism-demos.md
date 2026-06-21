# Mechanism demo patterns

A catalog of ways to *show* a feature working. When you have a feature to demo, find
the closest archetype here and adapt it. The goal each time: the viewer sees a cause
and an effect, not a label. Each pattern notes what it's for, the beats, and which
[primitives](animation-primitives.md) to reach for.

Pick an accent color per scene and keep a consistent scene chrome around all of them.

## 1. Transform (input → output)

**For:** anything that takes a messy/raw input and produces a better structured
output — formatters, prompt builders, codegen, "clean up my data," compilers.

**Beats:** show the raw input (give it a "before" treatment — dashed red border,
"unreliable" tag). A trigger fires (a cursor click on a button is ideal here). An
arrow. The structured output assembles block-by-block, each block's text typed in.
Land a "✓ done" badge.

**Primitives:** `typed` for each output line, `fade`/`rise` + `seg(translateX)` for
blocks sliding in, `Cursor` to click the trigger, color-coded left bars per block.

## 2. Test run / dashboard (work being verified)

**For:** test suites, evals, CI, validators, scanners, health checks, anything that
*scores* or *passes/fails* a batch.

**Beats:** a list of cases appears. A scan highlight sweeps top-to-bottom, each row
flipping from "running…" to ✓ or ✗ as the scan passes. Meanwhile score bars fill and a
pass-rate ring counts up. Deliberately include one realistic failure and label it
("1 regression caught") — a demo where everything passes is less believable and less
informative than one that shows the tool catching something.

**Primitives:** [staggered list / scan](animation-primitives.md#staggered-list-and-scan),
[progress ring](animation-primitives.md#progress-ring), [count-up](animation-primitives.md#count-up-number),
bar fills via `interpolate` on width %.

## 3. Node graph / DAG (orchestration)

**For:** multi-agent systems, job schedulers, workflow/pipeline engines, service
meshes — anything where a coordinator fans work out to workers and collects results.

**Beats:** a coordinator node pops in. Edges draw out to worker nodes (draw-on). Task
pulses travel coordinator→workers (outbound, accent color); workers light up as they
receive. Result pulses travel workers→coordinator (return, a success color). Caption
the two phases ("routing tasks →", "← merging results").

**Primitives:** [traveling pulse](animation-primitives.md#traveling-pulse) for the
dots, [SVG draw-on](animation-primitives.md#svg-path-draw-on) for edges, a `Node`
component with an `active` glow. Place nodes at fixed coords and use straight edges so
pulses interpolate cleanly.

## 4. Request / response (an API or protocol call)

**For:** APIs, SDKs, MCP servers, webhooks, RPC, any client↔server interaction.

**Beats:** left panel = the server/definition (type its schema or handler in). Right
panel = the client (show the human-language ask). A request packet travels
client→server with the actual call (`get_invoice(id:"inv_88")`). The server "resolves"
(brief glow/spinner). A response packet travels back with the result. The client shows
the resolved answer. Badge "called correctly, first try."

**Primitives:** `typed` for the schema, a small pill (`Tag`) that animates its `left`
across the gap as the packet, panel border glow keyed to a `serverHot` interpolation.

## 5. Fan-out / fan-in (research, aggregation, map-reduce)

**For:** research tools, search, crawlers, data aggregation, ensemble/voting systems.

**Beats:** a query at top. Lines fan out to several source cards that pop in around an
arc. Sources dim slightly (="read"). Lines then converge into a synthesis panel at the
bottom that writes a conclusion, with citation chips `[1][2][3]` appearing after the
text. Honesty note: make the synthesized claim specific and plausible, and actually
cite the right number of sources.

**Primitives:** two sets of [draw-on](animation-primitives.md#svg-path-draw-on) lines
(out then in), `fade`+scale for source cards, `typed` for the finding, staggered
`fade` for citation chips.

## 6. Data table transform (ETL, feature engineering, migrations)

**For:** anything that reshapes tabular data — ML feature pipelines, ETL, schema
migrations, spreadsheet tools.

**Beats:** a raw table (a few rows, a few columns). New columns slide in one at a time
(width 0→full), each demonstrating one operation (one-hot encode, scale, derive,
join). Then show the tool *catching a problem*: a bad column (e.g. data leakage, a
PII field) gets flagged red and struck out/removed. Badge "N features · 0 leaks."

**Primitives:** render columns as flex children; animate each column's `width` with
`seg`; per-cell `fade`; a `leakFlag`/`leakFade` interpolation to flag-then-remove the
bad column.

## 7. Flow with failure and recovery (resilience, error handling, retries)

**For:** error handling, retry/circuit-breaker logic, failover, observability — the
"what happens when it goes wrong" story, which is often the most compelling.

**Beats:** a request flows through nodes (Request → Handler → DB). The last node fails
(flashes red, ✗, edge turns red). A typed error bubbles up (`throw TimeoutError`). An
error boundary catches it (the Handler glows, a "🛡 boundary" tag). A retry arc loops
back. A fallback path lights green to a "cache" node and the response returns. An
observability log line types in at the bottom
(`WARN caught=TimeoutError retries=1 fallback=cache recovered=true`). End green and
stable. This pattern is a strong *climax* for a reel because it shows the product under
stress, not in the happy path.

**Primitives:** `Node` with `hot`/`color`, [traveling pulse](animation-primitives.md#traveling-pulse)
(including a green recovery pulse), an SVG retry arc via a bezier `path` + draw-on, a
`typed` log line.

## Choosing and sequencing

- Map each feature to the archetype whose cause→effect matches it. If two features map
  to the same archetype, differentiate them with accent color and content so the reel
  doesn't feel repetitive.
- Order scenes to tell a story (e.g. the natural build order of using the product), and
  put the most visually dramatic mechanism — often #7, the failure/recovery — late, as
  a climax before the outro.
- If a feature genuinely has no visible mechanism (a policy, a guarantee), represent it
  as a property of something visible (a badge on a flow, a check in a list) rather than
  a standalone text card.
