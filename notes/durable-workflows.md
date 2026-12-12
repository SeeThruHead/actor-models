# Durable workflows: Temporal, Durable Functions, Effect Cluster and Workflow

Durable execution engines let you write a long job as ordinary code that survives crashes, restarts and weeks of
waiting. They are sagas, event sourcing and the outbox (see `notes/sagas-es-cqrs.md`) packaged as a runtime.
For agents they answer most of the "infrastructure" questions directly: an agent run that survives a restart,
steering a running agent, stopping it cleanly, and parking it for weeks until a human says yes.

The common mechanism, in every system below: the engine records each step's result (activity, tool call, timer,
received message) in a durable log; on restart it re-runs the code from the top and feeds back the recorded
results instead of redoing the work, until it reaches the first step with no record. That only works if the
orchestration code is deterministic, so everything non-deterministic (network calls, model calls, clocks, random
ids) goes inside a recorded step.

## Microsoft "Durable Functions: Semantics for Stateful Serverless" (Burckhardt et al., OOPSLA 2021)

- **What it is**: Sebastian Burckhardt, Chris Gillum, David Justo, Konstantinos Kallas, Connor McMahon and
  Christopher S. Meiklejohn give Azure Durable Functions a formal semantics. Durable Functions combines workflows
  (orchestrations), actors (entities) and critical sections. The paper models the runtime's "record-replay"
  mechanism and proves it is sound for deterministic orchestrations by showing the replay-based model and the
  fault-free model are bisimilar (abstract and section 1 of the paper; Theorem 6.4). Published in PACMPL vol 5,
  OOPSLA 2021, https://dl.acm.org/doi/abs/10.1145/3485510.
- **What it teaches for agents**: this is the paper that says, with proof, why "replay the log and skip finished
  steps" gives the same result as an agent run that never crashed, and exactly what you must keep deterministic
  for that to hold. It also shows workflows and actors living together: a long-running task (workflow) that talks
  to long-lived stateful agents (entities), which is the lead/worker/room shape.
- **Key sources**:
  - Author PDF, Microsoft Research (free): https://www.microsoft.com/en-us/research/wp-content/uploads/2021/10/DF-Semantics-Final.pdf
  - Author PDF, Konstantinos Kallas' site (free): https://angelhof.github.io/files/papers/durable-functions-2021-oopsla.pdf
  - ACM Digital Library: https://dl.acm.org/doi/abs/10.1145/3485510
- **Length**: 35 pages (author PDF on angelhof.github.io, checked with pdfinfo).
- **Read first?**: yes, after you have used one engine (Temporal or Effect Workflow) a little. Sections 1 to 3
  are readable without the formal parts.

## Netherite (Burckhardt et al., VLDB 2022)

- **What it is**: a newer execution engine for Durable Functions that partitions work, pipelines state
  persistence per partition so dependent workflow steps can group commit, and uses the FASTER hybrid log for
  larger-than-memory state (abstract). PVLDB vol 15. Also on arXiv as 2103.00033 (cited in the OOPSLA paper's
  references).
- **What it teaches for agents**: how to make the durable log fast enough that you can afford to record every
  agent step. Useful if you build an engine; skip if you use one.
- **Key sources**: VLDB PDF (free): https://www.vldb.org/pvldb/vol15/p1591-burckhardt.pdf ; code:
  https://github.com/microsoft/durabletask-netherite
- **Length**: 14 pages (checked with pdfinfo).
- **Read first?**: no. Optional, for engine internals.

## Azure Durable Functions (orchestrations, external events, entities)

- **What it is**: Microsoft's durable execution framework on Azure Functions. Orchestrator functions "use event
  sourcing to ensure reliable execution and to maintain local variable state", and so must only call
  deterministic APIs (code constraints page). Orchestrations wait for external events such as "human approvals,
  webhook callbacks, or other systems"; a raised event that arrives before the orchestrator waits is buffered
  (external events page). Durable Entities are actors: "a single entity runs operations serially, one after
  another", and signalling an entity is one-way with guaranteed delivery (entities page).
- **What it teaches for agents**: the same three tools Temporal gives (replay, external events for steering and
  consent, actor-style entities) in a second, independent design. The buffering rule matters for agents: a
  steering message sent before the agent is ready must not be lost.
- **Key sources** (Microsoft Learn, free):
  - https://learn.microsoft.com/en-us/azure/azure-functions/durable/durable-functions-code-constraints
  - https://learn.microsoft.com/en-us/azure/azure-functions/durable/durable-functions-external-events
  - https://learn.microsoft.com/en-us/azure/azure-functions/durable/durable-functions-entities
- **Read first?**: no, read alongside the OOPSLA paper.

## Temporal (and its ancestor Cadence)

- **What it is**: an open-source durable execution platform. Cadence, which Temporal grew out of, describes the
  model as a "fault-oblivious stateful workflow": the workflow code's state, "including local variables and
  threads it creates, is immune to process and Cadence service failures" (Cadence workflows page). The core
  pieces in Temporal's documentation:
  - **Event History**: "an append-only log of Events" per workflow execution. Replay checks the commands the code
    produces against this history, and "if a failure occurs, the Workflow Execution picks up where the last
    recorded event occurred" (events page; workflow execution page).
  - **Determinism**: workflow code must make "the same Workflow API calls in the same sequence" given the same
    input (workflow definition page).
  - **Activities**: the place for non-deterministic work. Temporal recommends they be idempotent; failed attempts
    are retried by a retry policy, and heartbeats can checkpoint progress (activities page).
  - **Signals, Queries, Updates**: signals are "asynchronous write requests" with no response; updates are
    "synchronous, tracked write requests" the sender can wait on; queries read state (message passing page).
  - **Cancellation**: a workflow can be asked to cancel and handle it, ending in the Cancelled state; activities
    only see a cancellation if they heartbeat, and the workflow chooses whether to wait for the activity to
    acknowledge (workflow execution page; TypeScript cancellation page).
  - **Timers**: durable; "Workers consume no additional resources while waiting for a Timer to fire", and a timer
    can be "as long as several years" (timers page). There is no limit on how long a workflow runs, but the
    history is capped (51,200 events, 2,000 updates, 10,000 signals), and Continue-As-New "checkpoint[s] your
    Workflow's state and start[s] a fresh Workflow" (events page; Continue-As-New page).
- **What it teaches for agents**:
  - An agent run as a workflow survives restarts: the agent loop is workflow code, each model call and tool call
    is an activity whose result is recorded, so a crashed worker resumes without re-calling the model or
    re-sending the email.
  - Steering is a signal or, better, an update (the sender learns the agent accepted it). Status checks are
    queries, which cannot change the agent (the CQRS split).
  - Stopping is cancellation, not a kill: the agent gets a chance to run compensations and clean up, and long tool
    calls must heartbeat or they cannot be cancelled.
  - Waiting weeks for consent is a durable timer raced against a signal, costing nothing while idle.
  - A long-lived agent (a PM that runs for months) must Continue-As-New periodically, carrying a summary of its
    state forward, which is also a natural place to compact its context.
- **Key sources** (Temporal docs, free):
  - https://docs.temporal.io/workflow-execution
  - https://docs.temporal.io/workflow-execution/event
  - https://docs.temporal.io/workflow-definition
  - https://docs.temporal.io/activities
  - https://docs.temporal.io/encyclopedia/workflow-message-passing
  - https://docs.temporal.io/workflow-execution/timers-delays
  - https://docs.temporal.io/workflow-execution/continue-as-new
  - https://docs.temporal.io/develop/typescript/cancellation
  - Cadence: https://cadenceworkflow.io/docs/concepts/workflows
- **Read first?**: yes, first in this topic. The workflow execution, event history and message passing pages are
  the clearest description of durable execution anywhere.

## AWS Step Functions

- **What it is**: AWS's managed state-machine workflow service. Standard workflows run up to one year, follow "an
  exactly-once model, where your tasks and states are never run more than once, unless you have specified Retry
  behavior", and keep history for 90 days; Express workflows run up to five minutes with at-least-once execution
  (workflow type page). The "Wait for a Callback with Task Token" pattern passes a token to an outside service and
  pauses until that token is returned with a payload (service integration page).
- **What it teaches for agents**: the task token is the cleanest form of "park until someone answers": hand out a
  token, sleep, resume when the token comes back. The Standard versus Express split is a plain statement that
  exactly-once costs more and at-least-once requires idempotent steps.
- **Key sources** (AWS docs, free):
  - https://docs.aws.amazon.com/step-functions/latest/dg/choosing-workflow-type.html
  - https://docs.aws.amazon.com/step-functions/latest/dg/connect-to-resource.html
- **Read first?**: no.

## Restate

- **What it is**: a durable execution server (a single Rust binary) that sits in front of services like a reverse
  proxy. It records every step of a handler in a journal and, after a crash, "replays the journal, skipping
  completed steps"; it proxies calls between services with retries and no duplicates (key concepts page).
  Virtual Objects are keyed instances with their own state where "only one write handler runs at a time per key"
  (durable sessions page).
- **What it teaches for agents**: Restate documents the agent case directly: a Virtual Object per conversation or
  session gives an agent persistent, isolated state with built-in queueing of concurrent requests, and its agent
  reference architecture splits the agent controller and the turn execution into two Virtual Objects "so you can
  steer a running turn or respond to approvals while it works" (durable sessions page). That split (a control
  mailbox separate from the busy worker) is the answer to "how do I steer an agent that is mid-turn".
- **Key sources** (Restate docs, free):
  - https://docs.restate.dev/foundations/key-concepts
  - https://docs.restate.dev/ai/patterns/sessions
  - https://docs.restate.dev/foundations/actions
- **Read first?**: yes, the sessions page, after Temporal. It is the closest existing match to an agent room.

## DBOS

- **What it is**: an open-source library for durable workflows built on Postgres. You annotate workflows and
  steps; DBOS checkpoints workflow inputs and step outputs to Postgres and recovers from them after a crash, with
  "no separate orchestration server" (architecture page). It grew from the research system "DBOS: A
  DBMS-oriented Operating System" by Skiadopoulos, Li, Kraft, Kaffes, Hong, Kozyrakis, Kraska, Stonebraker,
  Suresh, Zaharia and others (PVLDB vol 15), which argued OS services can be built as database queries.
- **What it teaches for agents**: durable execution does not need a new server; if you already have Postgres, one
  write per step gives you restartable agent runs. The cost is in the size of what you checkpoint, so record
  model outputs, not whole contexts, when you can (architecture page notes write size follows step output size).
- **Key sources**:
  - https://docs.dbos.dev/architecture (free)
  - VLDB paper (free): https://vldb.org/pvldb/vol15/p21-skiadopoulos.pdf
  - CIDR 2022 progress report (free): https://www.cidrdb.org/cidr2022/papers/p26-li.pdf
- **Length**: the VLDB paper is 10 pages (checked with pdfinfo).
- **Read first?**: no.

## Inngest

- **What it is**: a hosted durable execution service where a function is a series of named steps; "when a step
  succeeds, Inngest stores its result as a checkpoint" and reuses saved results after a failure (durable workflows
  page). `step.waitForEvent()` pauses a run until a matching event or a timeout, "without keeping your function
  process running while it waits", for example up to seven days for an invoice review (waitForEvent page).
- **What it teaches for agents**: Inngest documents human-in-the-loop agent flows directly: draft, wait for
  approval with `waitForEvent`, then send or abort (human-in-the-loop page). The match-by-field rule (resume the
  run whose `invoiceId` matches) is the correlation id from Enterprise Integration Patterns.
- **Key sources** (Inngest docs, free):
  - https://www.inngest.com/docs/durable-execution/durable-workflows
  - https://www.inngest.com/docs/durable-execution/primitives/step-waitforevent
  - https://www.inngest.com/docs/durable-execution/durable-agents/human-in-the-loop
- **Read first?**: no.

## Effect Cluster (Effect v4)

- **What it is**: the cluster modules in Effect v4 (`effect/cluster`, read in a local checkout of
  Effect-TS/effect at version 4.2.0, files under `packages/effect/src/cluster/`). Pieces:
  - **Entity**: "an entity gives a stable name and RPC protocol to a group of values that are addressed by id. The
    cluster uses that information to choose a shard and route each request to the runner responsible for that id"
    (`Entity.ts` module doc). This is a virtual actor.
  - **Sharding**: "decides which shard owns an entity id, tracks which shards belong to the local runner, and
    sends cluster messages to local handlers or remote runners" (`Sharding.ts`).
  - **MessageStorage**: keeps "mailbox state recoverable": saves requests and replies, finds unprocessed messages
    for assigned shards, tracks duplicate requests (`MessageStorage.ts`). SQL and in-memory backends exist
    (`SqlMessageStorage.ts`, `layerMemory`).
  - **Persisted** annotation on an RPC: persisted requests survive and are retried; replies are recorded only
    after commit, and "handlers must tolerate retries" (`ClusterSchema.ts`). Persisted requests "resume under the
    next owner" when a shard moves.
  - **Idle and keep-alive**: entities are passivated after `entityMaxIdleTime` (default one minute) unless they
    call `Entity.keepAlive(true)` (`ShardingConfig.ts`, `Entity.ts`). Mailboxes have a capacity (default 4096).
  - **Singleton**: an effect with one active owner across the cluster, moved and interrupted when ownership moves
    (`Singleton.ts`).
  - **DeliverAt**: a message payload can carry its own delivery time (`DeliverAt.ts`).
- **What it teaches for agents**: an Effect Cluster entity per agent gives a stable address (type plus id) that
  works whichever machine hosts it, a mailbox that survives a restart when messages are persisted, duplicate
  detection, and automatic move to another runner. A Singleton is the "exactly one PM" answer. Passivation after
  idle is how thousands of mostly idle agents fit in memory; the state must live in storage, not in the fiber.
- **Key sources**: Effect source, MIT licence, https://github.com/Effect-TS/effect (directory
  `packages/effect/src/cluster/`). Module docs are in the files themselves.
- **Read first?**: yes for Shane, since his new code is Effect v4; read `Entity.ts`, `Sharding.ts` module docs
  and `ClusterSchema.ts` (Persisted, Uninterruptible) first.

## Effect Workflow (Effect v4)

- **What it is**: the workflow modules in Effect v4 (`effect/workflow`, files under
  `packages/effect/src/workflow/`, same checkout):
  - **Workflow**: a definition with "a stable tag, schemas for payload, success, and failure, and an idempotency
    key used to derive execution ids"; executions can be "executed, discarded, polled, interrupted, resumed"
    (`Workflow.ts`). `withCompensation` registers a compensation that runs "if the entire workflow fails", only
    for top-level effects (`Workflow.ts`). `SuspendOnFailure` parks a failed run for a later `resume` instead of
    failing it.
  - **Activity**: "an Effect with a stable name and schemas for its success and error values" whose result the
    engine stores and replays; `Activity.retry`, `CurrentAttempt`, and `Activity.idempotencyKey`, which hashes the
    execution id, the name and optionally the attempt (`Activity.ts`).
  - **DurableDeferred**: a named wait point; the workflow suspends until a result is recorded, and a token naming
    the workflow, execution and deferred lets outside code complete it later (`DurableDeferred.ts`).
  - **DurableClock**: durable sleep; short sleeps run in memory, longer ones (over 60 seconds by default,
    `InMemoryThreshold`) are scheduled through the engine and awaited as a durable deferred (`DurableClock.ts`).
  - **DurableQueue**: hand work to persisted background workers and resume with the result; delivery is
    at-least-once so handlers must be idempotent, and exhausted items are dead-lettered while the workflow stays
    parked (`DurableQueue.ts`).
  - **ClusterWorkflowEngine**: runs workflows on Cluster, so "workflow executions, activities, deferred
    completions, resumes, interrupts, and durable clock wakeups are represented as persisted cluster entity
    messages" (`cluster/ClusterWorkflowEngine.ts`). There is also an in-memory engine for tests and a Cloudflare
    engine (`packages/platform/cloudflare/src/CloudflareWorkflowEngine.ts`).
- **What it teaches for agents**: every agent need on the list has a named primitive here, in Shane's own stack:
  - survive restarts: model and tool calls as Activities, replayed from storage;
  - no duplicate side effects: `Activity.idempotencyKey` passed to the tool;
  - half-failed multi-step task: `withCompensation` on each top-level step (a saga);
  - steering and consent: a DurableDeferred whose token is posted to the human or the lead, completed with
    `DurableDeferred.succeed`;
  - sleeping for weeks: `DurableClock.sleep`, raced with a deferred for "consent or timeout";
  - stopping: `interrupt(executionId)`, which runs compensations (test "interrupts a suspended workflow and runs
    compensation" in `ClusterWorkflowEngine.test.ts`);
  - poison work: DurableQueue's dead letter, which leaves the run parked for a person to requeue.
  The module docs are frank about the gotchas (compensation only at top level; completing a deferred interrupts
  and replays the run), which is worth reading before designing on top of it.
- **Key sources**: Effect source, MIT licence, https://github.com/Effect-TS/effect (directory
  `packages/effect/src/workflow/`, plus `packages/effect/src/cluster/ClusterWorkflowEngine.ts`). Tests under
  `packages/effect/test/workflow/` and `packages/effect/test/cluster/ClusterWorkflowEngine.test.ts` show use.
- **Read first?**: yes, alongside Temporal: Temporal's docs explain the model, Effect's modules are where Shane
  would build it.

## Reading order

1. Temporal docs: workflow execution, event history, workflow definition (determinism), activities.
2. Temporal docs: message passing (signals, queries, updates), timers, cancellation, Continue-As-New.
3. Effect Workflow module docs: `Workflow.ts`, `Activity.ts`, `DurableDeferred.ts`, `DurableClock.ts`,
   `DurableQueue.ts`.
4. Effect Cluster module docs: `Entity.ts`, `Sharding.ts`, `MessageStorage.ts`, `ClusterSchema.ts`,
   `Singleton.ts`, then `ClusterWorkflowEngine.ts`.
5. Restate durable sessions page (agent sessions and steering).
6. Burckhardt et al., "Durable Functions: Semantics for Stateful Serverless" (35 pages), sections 1 to 3 first.
7. Azure Durable Functions pages: code constraints, external events, entities.
8. Step Functions (task tokens; Standard versus Express), Inngest (waitForEvent, human in the loop), DBOS
   architecture, as comparisons.
9. Optional internals: Netherite (14 pages), DBOS VLDB paper (10 pages).

## Problems this answers

| Agent problem | Durable workflow answer | Source above |
| --- | --- | --- |
| Agent run lost on restart | Record each step's result; replay deterministic code from the log | Temporal events and replay; Burckhardt et al.; Effect Activity |
| Retried tool call repeats a side effect | Activity results recorded; idempotency key derived from execution id | Temporal activities; Effect `Activity.idempotencyKey` |
| Multi-step task half-fails | Compensation per completed step (saga in code) | Effect `withCompensation` |
| Steering a running agent | Signal or tracked update into the run; separate control object from busy worker | Temporal message passing; Restate sessions; Durable Functions external events |
| Checking status without disturbing the agent | Query (read-only) | Temporal message passing |
| Stopping an agent cleanly | Cancellation or interrupt that runs cleanup; long calls must heartbeat | Temporal cancellation; Effect `interrupt` |
| Waiting weeks for a human's consent | Durable timer raced with an external event or token, zero cost while idle | Temporal timers; Effect DurableClock and DurableDeferred; Step Functions task token; Inngest waitForEvent |
| Steering message sent before the agent is ready | Buffer events that arrive before the wait | Durable Functions external events |
| Stable address for an agent wherever it runs | Entity addressed by type and id, routed by sharding | Effect Cluster Entity and Sharding; Durable Entities; Restate Virtual Objects |
| Lost messages to an agent | Persisted mailbox, replayed to the next owner | Effect MessageStorage and Persisted |
| Exactly one PM agent | Cluster singleton | Effect Singleton |
| Thousands of idle agents | Passivate after idle, keep state in storage | Effect `entityMaxIdleTime`, `keepAlive` |
| A PM agent that runs for months | Continue-As-New with a carried summary | Temporal Continue-As-New |
| Work that keeps failing | Dead letter and park the run for a person | Effect DurableQueue |

## Sources checked

- https://angelhof.github.io/files/papers/durable-functions-2021-oopsla.pdf (downloaded; 35 pages)
- https://www.microsoft.com/en-us/research/wp-content/uploads/2021/10/DF-Semantics-Final.pdf (download did not
  produce a PDF; link from search results)
- https://www.vldb.org/pvldb/vol15/p1591-burckhardt.pdf (downloaded; 14 pages)
- https://vldb.org/pvldb/vol15/p21-skiadopoulos.pdf (downloaded; 10 pages)
- https://docs.temporal.io/encyclopedia/workflow-message-passing
- https://docs.temporal.io/workflow-execution
- https://docs.temporal.io/workflow-definition
- https://docs.temporal.io/workflow-execution/event
- https://docs.temporal.io/workflow-execution/timers-delays
- https://docs.temporal.io/activities
- https://docs.temporal.io/workflow-execution/continue-as-new
- https://docs.temporal.io/develop/typescript/cancellation
- https://cadenceworkflow.io/docs/concepts/workflows
- https://docs.aws.amazon.com/step-functions/latest/dg/connect-to-resource.html
- https://docs.aws.amazon.com/step-functions/latest/dg/choosing-workflow-type.html
- https://learn.microsoft.com/en-us/azure/azure-functions/durable/durable-functions-code-constraints
- https://learn.microsoft.com/en-us/azure/azure-functions/durable/durable-functions-external-events
- https://learn.microsoft.com/en-us/azure/azure-functions/durable/durable-functions-entities
- https://docs.restate.dev/foundations/key-concepts
- https://docs.restate.dev/ai/patterns/sessions
- https://docs.restate.dev/foundations/actions
- https://docs.dbos.dev/architecture
- https://www.inngest.com/docs/durable-execution/primitives/step-waitforevent
- https://www.inngest.com/docs/durable-execution/durable-workflows
- https://www.inngest.com/docs/durable-execution/durable-agents/human-in-the-loop
- Effect source, local checkout of Effect-TS/effect at 4.2.0 (commit 3ea8862bcb): `packages/effect/src/workflow/`
  (Workflow.ts, Activity.ts, DurableDeferred.ts, DurableClock.ts, DurableQueue.ts, WorkflowEngine.ts) and
  `packages/effect/src/cluster/` (Entity.ts, Sharding.ts, MessageStorage.ts, ClusterSchema.ts, ShardingConfig.ts,
  Singleton.ts, DeliverAt.ts, ClusterWorkflowEngine.ts)
