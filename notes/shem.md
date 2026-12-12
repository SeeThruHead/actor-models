# Shem (John De Goes, 2026) and the classics it draws on

Shem is the newest work in this project and the only one built for agents from the start, so this note covers
Shem itself, its upgrade story, and the older systems that solve the parts Shem has not solved yet.

Built on tooling-platform's research, which this note reuses rather than repeats, and cites by path:

- `~/tmp/investigations/tooling-platform/notes-aha-actors.md` (Shem vs Effect Cluster, hot code loading prior art),
  written against a Shem clone at commit `18c7938` (10 Dec 2026).
- `~/tmp/investigations/tooling-platform/check-aha.md` (claim check of those notes; its corrections are applied here).
- `~/tmp/investigations/tooling-platform/notes-repo-entity.md` (what an Effect Cluster entity gives and lacks:
  no per-entity database, state rebuilt per activation; summarised in `notes-aha-actors.md` section 2). This is
  the gap Shem's per-turn snapshot fills on Cluster.
- `~/tmp/investigations/tooling-platform/aha-deck.html`, slide "Shem or plain Effect Cluster" (the side-by-side
  table and its speaker notes, built from the two files above).
- `~/tmp/investigations/tooling-platform/notes-temporal-types.md` and `temporal-types.html`, section "Does it fall
  out of Shem?" (code as an actor, Shem looked at for a "codebase actor"), and `check-temporal-types.md`, its
  claim check.
- `~/tmp/investigations/flue-golem-shem/report.html` (identifies Shem, and compares it with Golem and Flue).

New here: Shem's repository has moved on since those notes (23 more commits, now at `45ce968`, 12 Dec 2026), and
the newer commits add an open ticket and a tentative design for deploying new code. Repo links below are pinned to
`45ce968`, written as `B/` for `https://github.com/jdegoes/shem/blob/45ce968/`.

## Shem: durable actors and functions on Effect

- **What it is**: a TypeScript library by John De Goes of "actors and functions on Effect, with Schemas for
  everything, and providers that run them in memory, on SQLite, on Effect Cluster, on Cloudflare and on Golem"
  (`B/README.md`, lines 3-5). Released at Effect Days on 10 Dec 2026 (De Goes's post,
  https://x.com/jdegoes/status/2131070764539601321). Apache 2.0 (`B/LICENSE`). It calls itself "an unpublished,
  provisional preview. Names and behaviour will change" (`B/README.md`, lines 7-8), and is not on npm
  (flue-golem-shem `report.html`, "Shem itself"). The core accepts any `effect` `^4.0.0` as a peer
  (`B/shem/package.json`, line 86); only the Cluster provider pins `4.1.2` (`B/shem-cluster/package.json`, line 18;
  correction from `check-aha.md` row 18).
- **The model in one paragraph**: a call to a function or an actor method opens an invocation, with one argument,
  any number of streamed elements each way, and exactly one end: a result, an error or an interruption. An actor
  handles one input per turn: "decide, then evolve, then outputs. Implementations are pure; the invocations they
  request happen outside them" (`B/shem/src/shem/README.md`, lines 10-22). Handlers may be run more than once per
  turn for replay, "so side effects belong in functions", which run outside the turn and get an idempotency key
  (same file, lines 1425-1432). De Goes's own summary from the talk: "Shem gives you two primitives: stateless
  functions and stateful actors", all of which "suspend to zero" (talk thread, link above).
- **Durability**: "Each turn's state is snapshotted into the store, with the open routes"; a new process restores
  actors on first use and re-sends unfinished requests at least once with the same idempotency key; triggers,
  timers and `triggerAt` sends survive a restart (`B/shem/src/shem/README.md`, lines 601-645). Requests an actor
  makes derive their keys from its own key and its request count, so a replay sends the same keys and the callee
  can drop the repeat (lines 594-599). `submit` returns a receipt any process can re-attach to (same section). On
  Effect Cluster every input is a persisted message and "a runner killed at any point loses nothing and sends
  nothing twice" (`B/shem-cluster/README.md`, line 46), but there is no ordering between messages, decision 293
  (same file, line 53). Mapping table: `notes-aha-actors.md` section 1.
- **Waiting for a human**: a method can `park()` its invocation, keeping it open past the turn; another method
  ends it later with `succeedFor`, and "A parked invocation is durable" (`B/shem/src/shem/README.md`, lines
  1393-1415). The approver example is the talk's human-in-the-loop slide (flue-golem-shem `report.html`, "Shem and
  Storm"). flue-golem-shem points out that keying the wait by invocation, not by the question's wording, is what
  lets a question to a person survive a restart (`report.html`, mapping table row on questions to a human).
- **The agent as an actor**: `Harness.loop` runs the agent loop as an actor; model steps and tool calls are
  requests it makes, so "on a durable provider a crash mid-prompt resumes where it stopped"
  (https://degoes.net/shem/, "agents"). A running prompt can be steered (steering "joins the next model step of
  each open prompt", never given twice), interrupted (callers see an interruption and the interrupted prompt adds
  nothing to the history) and compacted (`B/shem/src/shem/README.md`, lines 466-505). A second implementation of
  the same actor definition wraps the Claude Agent SDK (flue-golem-shem `report.html`, "Shem itself").
- **Typed availability**: an actor's requirements are computed from its implementation, so running it without a
  function it calls does not compile (https://degoes.net/shem/, "Availability, checked";
  `notes-temporal-types.md` table row "Shem").
- **What it teaches for agents**:
  - An agent's code, state and pending work can be one durable actor. The turn is the unit of saving: state and
    outbox are saved together, then sent, so a crash between "decided" and "told the other agent" cannot lose or
    double a message (lost messages). This is the transactional-outbox idea from `notes/sagas-es-cqrs.md`, built
    into the actor runtime.
  - Pure turns make an agent replayable and testable without a model (`Model.scripted`, degoes.net/shem
    "Deterministic tests"). The cost is that every effect must be a separate function call, which
    flue-golem-shem found would mean rewriting every node kind of an effectful actor layer (`report.html`, "Why
    not Shem today").
  - Steering, stopping and waiting on a person are ordinary typed methods on the agent actor, not side channels
    (steering, stopping, long idle state).
  - Idempotency keys derived from the parent's key give exactly-once effects across agent-to-agent calls on top
    of at-least-once delivery (lost and duplicated messages, delegation chains).
  - One program, many providers: placement and durability are a Layer choice, so the same agent runs in memory
    for tests and on Cluster, Cloudflare or Golem in production (degoes.net/shem, "One program, five providers").
- **Key sources**:
  - Repository and guide: https://github.com/jdegoes/shem, core guide `shem/src/shem/README.md` (free, Apache 2.0).
  - Site: https://degoes.net/shem/ (free).
  - Effect Days talk "Introducing Shem: Principled Agents & Beyond", 10 Dec 2026. No video found yet (searched
    SearXNG videos on 12 Dec 2026). The slides live in the repo at `shem-website/src/pages/talk/index.astro`
    (title from its header comment), and De Goes posted the talk as a thread:
    https://x.com/jdegoes/status/2131070764539601321.
  - Tooling-platform's analysis: `notes-aha-actors.md` sections 1 and 3, `check-aha.md`.
- **Length**: the core guide is 1,700 lines at `45ce968` (counted with `wc -l`). Talk length not verified.
- **Read first?**: yes, first in this topic. Read the talk thread, then the guide's "The model", "Durability",
  "Harnesses" and "Patterns" sections.

## Shem's origin and claims (the Effect Days talk)

- **What it is**: De Goes's account of why Shem exists, from his talk thread of 10 Dec 2026
  (https://x.com/jdegoes/status/2131070764539601321).
- **What the talk says**:
  - Shem comes from Golem, "an OSS durable runtime for agents, tools, and apps" whose "killer use case is custom
    agents, AI workflows, & agent orchestration". Agent frameworks did not want to support Golem; instead "One by
    one, they all added 'durability', which is always course-grained and isn't automatic like Golem." So he built
    "Flue for Golem", aiming to be better: "type-safe, compositional, and, of course, purely functional".
  - "Shem is actually NOT an agent framework like Flue ... Agents are just ONE application." The missing
    primitive for decades was "durable actors"; with functions and actors "in many cases, we don't even need
    databases".
  - Coming next: actors as "purely-functional state machines" make implicit state (heap, stack, instruction
    pointer) explicit, which should allow a given/when/then specification DSL checked by generative testing, with
    failures shrunk and clustered, and "would allow agents to see and edit their own state", including working
    around bugs in the harness itself.
- **What it teaches for agents**: the claim to test is that an agent system needs only two primitives, a
  stateless function and a durable actor. That is the actor model plus durable execution (see
  `notes/actors.md` and `notes/durable-workflows.md`). The "agent edits its own state" idea is Smalltalk's live
  image applied to agents (see below), and the state-machine form is what makes it possible.
- **Key sources**: the thread above; slides in `B/shem-website/src/pages/talk/index.astro`; Golem identification
  in flue-golem-shem `report.html` ("Which projects these are": "A shem is the word that animates a golem").
- **Read first?**: yes, before the guide. It is short and gives the why.

## Upgrading code under a running actor: what Shem has, and its open design

- **What it is**: how Shem handles a change to an actor's code or Schemas while actors hold state and work is in
  flight. Today: nothing built, a tentative design agreed on 11 Dec 2026.
- **What exists at `45ce968`**:
  - A definition fingerprint (the JSON Schemas of constructor and methods) guards hosting: a type already hosted
    "from a different definition" is refused, as is a second implementation in one process "by another
    implementation", and a remote whose definition differs fails `Unavailable`
    (`B/shem/src/shem/internal/launch.ts`, lines 305, 411-414, 450). Both refusals happen at run time, when
    hosting and when called; nothing in Shem compares a definition against stored state
    (`check-temporal-types.md`, row on the Shem fingerprint, citing `shem-cluster.ts:343` and `:549`). Handler code is not fingerprinted, so a
    changed handler behind the same definition runs after a restart (`notes-aha-actors.md` section 1, with the
    in-process nuance from `check-aha.md`).
  - State migration is hand-written decode-old-fields code inside Shem's own harness (`notes-aha-actors.md`
    section 1, `bookkeeping.ts`). Note: the "decision 271" warning in the guide is a narrow caveat about the
    Claude SDK's `/compact`, not Shem's upgrade story (`check-aha.md`, row on decision 271).
  - On Golem, an agent keeps the code revision it was created with; Shem's Golem router moves an actor's agent to
    the new code before addressing it, but "Nothing yet updates an agent reached any other way"
    (`B/shem-website/src/content/docs/docs/providers/index.md`, lines 160-195).
- **The open ticket**: ticket 13, "Deploying new code while work is in flight has no story": "Neither the guide nor
  the website says what happens to open invocations and stored snapshots when actor or function code changes ...
  Every reader in the market research and cold reads asked about it" (`B/shem-tickets/0013-deploying-new-code-while-work-is-in-flight-has-no-story.md`,
  lines 15-20). Its log records decision 409: "newest code wins; old state and pending requests must decode under
  the new Schemas, failing loudly; a removed method fails its callers; old and new code interoperate during a
  Cluster rollout ... Not yet implemented" (same file, lines 48-54).
- **What it teaches for agents**: long-running agents outlive the code they started on, so every agent runtime
  needs an answer to "which version handles this agent now, and how does its state get there". Decision 409 picks
  the simplest rule (one version, decode or fail loudly), which is Cloudflare Durable Objects' and Akka's rule more
  than Erlang's or Orleans's (prior art in `notes-aha-actors.md` section 4). Tooling-platform's list of what a
  safe upgrade needs (a version on the state, a pure migration per step, a quiet point between turns, compatible
  queued messages, a failure path that stays on the old version, or rebuild from the log) is the checklist to hold
  any agent runtime to (`notes-aha-actors.md` section 4, "What state migration on upgrade requires"). Shem's pure
  turns give the quiet point for free: no handler runs between turns.
- **Key sources**: ticket 13 (link above); providers page (link above); `notes-aha-actors.md` sections 1 and 4;
  `notes-temporal-types.md` Q1 (every version ever stored still handled on read, with Lamdera Evergreen as the one
  system that ties migrations to deploys).
- **Read first?**: after the guide. Watch ticket 13; when it closes it will be Shem's real answer.

## Golem (Shem's parent runtime)

- **What it is**: golem.cloud, an open-source durable runtime that runs agents as WASM components; De Goes is its
  founder and Shem ships a Golem provider (flue-golem-shem `report.html`, "Which projects these are").
- **How it relates**: Golem makes durability automatic by recording every nondeterministic host call in an oplog
  and replaying it after a crash; Shem gets durability from pure turns plus snapshots instead
  (`~/tmp/investigations/flue-golem-shem/notes-golem.md`, "Three axioms" and "Oplog"). Golem has the upgrade story
  Shem lacks: automatic update replays the old oplog against new code and leaves the agent on the old revision if
  replay diverges (`FailedUpdate`); manual update saves a snapshot from the old revision and loads it into the new
  (`notes-golem.md`, "Updates"; `notes-aha-actors.md` section 4).
- **What it teaches for agents**: two ways to make an agent survive a crash: record everything it did and replay
  (no code discipline, but replay must stay deterministic across code changes), or make each step pure and save
  state per step (needs discipline, but upgrades are a Schema question, not a replay question).
- **Key sources**: https://github.com/golemcloud/golem (open source); `notes-golem.md`; flue-golem-shem
  `report.html`.
- **Read first?**: no. Read after Shem, for contrast.

## Erlang/OTP hot code loading

- **What it is**: Erlang's VM keeps two versions of a module, current and old; a gen_server is suspended and its
  `code_change(OldVsn, State, Extra)` returns the new state; releases are scripted with `.appup` and `.relup`
  (Ericsson, OTP documentation). Summary and links in `notes-aha-actors.md` section 4; I could not reopen
  erlang.org on 12 Dec 2026 (certificate error from the homelab browser), and `check-aha.md` lists the Erlang rows
  as not rechecked, so treat the details as tooling-platform's.
- **How it relates**: Shem's decision 409 (newest wins, decode or fail) is the opposite end from Erlang, where old
  and new code run side by side and each process migrates its own state at a quiet point.
- **What it teaches for agents**: an agent's state change on upgrade is an explicit, versioned function from old
  state to new, run by the agent between messages. The two-version limit exists to bound memory and force old
  work to finish.
- **Key sources**: OTP Design Principles, "Release Handling" and "Appup Cookbook"
  (https://www.erlang.org/doc/system/release_handling.md, https://www.erlang.org/doc/system/appup_cookbook.md,
  free). The wider Erlang story belongs to `notes/erlang-otp.md`.
- **Read first?**: yes, second, after Shem: it is the reference design for live upgrades of actors.

## Smalltalk images (live, persistent object systems)

- **What it is**: a Smalltalk system runs from an image: "a snapshot of a running Pharo system ... all the objects
  of a running system and their state at a given point in time, including all the classes and the compiled
  methods (since they are objects too)"; a changes file logs every source change and allows recovery after a crash
  (Pharo by Example 9, "Getting Started with Pharo",
  https://books.pharo.org/pharo-by-example9/site/getting-started-with.html).
- **How it relates**: code and state live together and are saved together, and code is changed while the system
  runs. De Goes's "agents could see and edit their own state" (talk thread) is the same idea for one actor.
- **What it teaches for agents**: the appeal and the risk of one durable unit holding code and state. The image
  never stops, but its code history must be kept apart (the changes file, or git) to rebuild it, which is the
  same split as Shem's definitions in source and state in the store.
- **Key sources**: Pharo by Example 9 (free online and PDF from books.pharo.org).
- **Read first?**: no, optional background.

## Unison (content-addressed code)

- **What it is**: a language where "Each Unison definition is identified by a hash of its syntax tree", so
  definitions are typechecked once and cached forever and the codebase is "never in a broken state"
  (https://www.unison-lang.org/docs/the-big-idea/, quoted in `notes-temporal-types.md`). Unison Cloud names
  deployed services by hash, so rollback and promotion move a name (`notes-aha-actors.md` section 4).
- **How it relates**: Shem identifies a definition by a fingerprint of its Schemas but not its implementation;
  "Neither has code-as-data. Both assume code is the process's bundle" (`notes-aha-actors.md` section 3, about
  Shem and Effect Cluster). Tooling-platform's conclusion: "code is an actor" can be written in Shem, but "the
  actor's code is the code in the actor" cannot today (`notes-temporal-types.md`, "Does it fall out of Shem?").
- **What it teaches for agents**: give each agent version a content hash, record the hash with the agent's state,
  and an old agent can keep running old code with no ambiguity about which code that is. That is the missing
  "implementation version beside the definition fingerprint" `notes-aha-actors.md` section 3 says Shem would need.
- **Key sources**: https://www.unison-lang.org/docs/the-big-idea/ (free).
- **Read first?**: yes, third.

## Durable workflows and versioned code (Temporal)

- **What it is**: Temporal replays a workflow's event history through its code, so "A Workflow Definition must be
  deterministic to support replay"; adding, removing or reordering commands needs "Versioning Workflow code and
  Patching", or replay fails with a non-determinism error (https://docs.temporal.io/workflow-definition,
  "Deterministic constraints" and "Versioning Workflow code and Patching"). The full Temporal entry is in
  `notes/durable-workflows.md`.
- **How it relates**: Shem's "handlers are pure ... side effects belong in functions" is Temporal's workflow and
  activity split, applied to every actor turn. Because Shem snapshots state each turn instead of replaying all
  history, a code change does not have to replay old turns, only decode old state.
- **What it teaches for agents**: replay-based durability ties every running agent to the exact code that
  started it; snapshot-based durability ties it only to its state's Schema. For agents that run for weeks, the
  second is easier to upgrade.
- **Key sources**: Temporal docs above (free).
- **Read first?**: no, read with `notes/durable-workflows.md`.

## Reading order

1. De Goes's talk thread (why Shem exists, the two-primitive claim).
2. Shem's guide: "The model", "Durability", "Harnesses", "Patterns"; then `B/shem-cluster/README.md`.
3. Tooling-platform's `notes-aha-actors.md` sections 1, 3 and 4, with `check-aha.md` corrections.
4. Shem ticket 13 (the upgrade design).
5. Erlang release handling and `code_change`.
6. Unison's "The big idea".
7. Golem's update model (`notes-golem.md`), then Temporal versioning, then Pharo's image as background.

## Problems this answers

- **Lost messages between agents**: state and outbox saved per turn, re-sent at least once with derived
  idempotency keys (Shem durability; transactional outbox).
- **Agent crashes mid-task**: restore from the last turn's snapshot and resume pending requests (Shem); or replay
  the oplog (Golem).
- **Steering and stopping a running agent**: `steer` and `interrupt` as typed methods on the harness actor (Shem
  `Harness`).
- **Long idle state, waiting on a person**: a parked invocation that survives restarts, keyed by invocation (Shem
  `park()`).
- **Duplicate side effects after retry**: derived idempotency keys (Shem), as in Golem and Temporal activities.
- **Upgrading a long-running agent's code**: versioned state plus per-step migration at a quiet point (Erlang
  `code_change`); one version with decode-or-fail (Shem decision 409, Durable Objects); content-hashed code so old
  agents keep old code (Unison).
- **Testing agents without a model**: pure turns plus a scripted model (Shem `Model.scripted`).
- **Running the same agent in tests and production**: provider as a Layer (Shem).

## Gaps

- No video of the Effect Days talk found; talk length unknown.
- erlang.org would not load from the homelab browser (certificate error), so the Erlang details are
  tooling-platform's, not rechecked here.
- Shem's design notes and decision log (decision 409, `research/shem-deploys-golem-updates.md`) are in its
  working repository, which is not public (`B/README.md`, "Where this repository comes from"); only ticket
  summaries are visible.

## Sources checked

- https://x.com/jdegoes/status/2131070764539601321 (talk thread, read in full)
- https://degoes.net/shem/
- https://github.com/jdegoes/shem/commits/main, and a clone at `45ce968` in
  `~/tmp/investigations/actor-models/src/shem/`: `README.md`, `AGENTS.md`, `shem/src/shem/README.md`,
  `shem/src/shem/internal/launch.ts`, `shem/package.json`, `shem-cluster/README.md`, `shem-cluster/package.json`,
  `shem-tickets/0010-*.md`, `shem-tickets/0013-*.md`, `shem-website/src/content/docs/docs/providers/index.md`,
  `shem-website/src/pages/talk/index.astro`
- https://books.pharo.org/pharo-by-example9/site/getting-started-with.html
- https://docs.temporal.io/workflow-definition
- Local: `~/tmp/investigations/tooling-platform/notes-aha-actors.md`, `check-aha.md`, `notes-temporal-types.md`,
  `temporal-types.html`, `aha-deck.html`, `notes-repo-entity.md` (header and section 1 only);
  `~/tmp/investigations/flue-golem-shem/report.html`, `notes-golem.md`
- Tried and failed: https://www.erlang.org/doc/system/code_loading.html and
  https://erlang.org/doc/system/code_loading.html (certificate error / page failed)
