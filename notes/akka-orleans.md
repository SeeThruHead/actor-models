# Akka, Pekko, Orleans and other actor runtimes

The JVM and .NET descendants of Erlang, plus newer runtimes (Ray, Dapr, Proto.Actor). Two ideas here matter most
for agents and are missing from plain Erlang: **virtual actors** (Orleans), which treat an idle agent as always
existing and only loaded when needed, and **sharding plus event sourcing** (Akka), which keeps exactly one live
copy of each agent and rebuilds it from its history after a crash or a move.

## Akka (typed actors)

- **What it is**: an actor toolkit for Scala and Java, started by Jonas Bonér (he writes "when I initially chose
  the Apache 2.0 license for Akka" in the 2022 license post), now maintained by Lightbend. Akka Typed is the
  current API; "an actor instance processes one message at a time" (Akka docs, "Actors").
- **What it teaches for agents**:
  - **One message at a time.** No locks inside an actor because it processes one message at a time (Akka docs,
    "Actors"). An agent should take one instruction at a time from its mailbox, not juggle concurrent edits to
    its own context.
  - **Stop by default.** In Akka Typed, "the default supervision strategy is to stop the actor if an exception is
    thrown"; Classic actors restarted by default (Akka docs, "Fault Tolerance"). Restarts are opt-in, with limits
    such as `SupervisorStrategy.restart.withLimit(maxNrOfRetries = 10, withinTimeRange = 10.seconds)`, and
    failures can bubble up through the hierarchy (same page). The safe default for an agent that throws is to
    stop and tell its parent, not to retry silently.
  - **Watching.** `context.watch(ref)` gives a `Terminated` signal when the watched actor stops (Akka docs,
    "Actors"). This is Erlang's monitor.
  - **Delivery is at-most-once.** Akka's base guarantee is "at-most-once delivery, i.e. no guaranteed delivery"
    and "message ordering per sender-receiver pair" (Akka docs, "Message Delivery Reliability"). The page defines
    at-most-once, at-least-once and exactly-once and explains why the toolkit only promises the first. Messages
    to stopped actors go to dead letters, but "messages sent via unreliable network transports will be lost
    without turning up as dead letters" (same page). For agents: a message to a stopped or crashed agent can
    vanish; you need acknowledgements or a durable queue.
  - **Reliable delivery when you need it.** Akka's reliable delivery module gives at-least-once delivery or
    effectively-once processing, with lost messages "detected, resent and deduplicated", and flow control driven
    by the consumer so a fast producer cannot overwhelm a slow consumer (Akka docs, "Reliable delivery"). Its
    patterns are point-to-point, work pulling (workers ask for work) and sharding. A durable queue on the producer
    side redelivers unconfirmed messages after the producer restarts (same page). Work pulling is the right model
    for a pool of worker agents taking tickets.
- **Key sources**: Akka docs, free: https://doc.akka.io/libraries/akka-core/current/typed/actors.html ;
  https://doc.akka.io/libraries/akka-core/current/typed/fault-tolerance.html ;
  https://doc.akka.io/libraries/akka-core/current/general/message-delivery-reliability.html ;
  https://doc.akka.io/libraries/akka-core/current/typed/reliable-delivery.html
- **Read first?**: yes. "Message Delivery Reliability" is the single most useful page in this file for the lost
  messages problem. Read it second, after the Orleans paper.

## Akka Cluster Sharding

- **What it is**: distributes entities (actors identified by an entity id) across a cluster. Messages go to a
  `ShardRegion` "which knows how to route the message with the entity id to the final destination" (Akka docs,
  "Cluster Sharding").
- **What it teaches for agents**:
  - **Address by id, not location.** Callers send to an entity id; the system finds or starts the actor. The shard
    for an id must always be the same, "otherwise the entity actor might accidentally be started in several places
    at the same time" (same page). One live copy per agent id is the property that stops two copies of the same
    agent acting at once.
  - **Rebalancing** moves shards to new nodes when the cluster grows (same page).
  - **Passivation** stops idle entities. The default strategy passivates entities that have not received a
    message in a configured interval, "enabled automatically with a timeout of 2 minutes" (the docs then show
    how to change it). To stop
    without losing messages, an entity sends `ClusterSharding.Passivate`; the shard buffers incoming messages
    until the entity has stopped and then "delivered to a new incarnation of the entity" (same page). That is the
    exact pattern for putting an idle agent to sleep without dropping a message sent at the wrong moment.
  - **Remember entities** optionally restarts entities that were running after a rebalance or crash, and
    disables automatic passivation (same page).
- **Key sources**: https://doc.akka.io/libraries/akka-core/current/typed/cluster-sharding.html
- **Read first?**: yes, after "Message Delivery Reliability". Read the Passivation section closely.

## Akka Persistence (event sourcing)

- **What it is**: stores the events an actor persists, not its state, and rebuilds the actor by replaying them:
  "only the events that are persisted by the actor are stored, not the actual state", and "a stateful actor is
  recovered by replaying the stored events", optionally from a snapshot (Akka docs, "Event Sourcing").
- **What it teaches for agents**:
  - An agent's memory can be an event log (instructions received, decisions made, tool results) rather than a
    mutable state blob. After a crash or move it is rebuilt by replay.
  - Commands can fail; events cannot, because "only the persisted events are replayed of which we know that they
    can be successfully applied" (same page). Validate a request, then record what was decided.
  - **Single writer.** "For a particular persistenceId only one persistent actor instance should be active at one
    time. If multiple instances were to persist events at the same time, the events would be interleaved", so
    persistence is typically used with Cluster Sharding to ensure one active entity per id (same page). Two
    copies of one agent writing to the same history corrupt it.
- **Key sources**: https://doc.akka.io/libraries/akka-core/current/typed/persistence.html
- **Read first?**: yes, third in this file. Event sourcing in general is covered in its own note.

## Akka license change (2022) and Apache Pekko

- **What it is**: on September 7, 2022 Lightbend moved Akka from Apache 2.0 to the Business Source License 1.1,
  with an extra grant for some open source use, and "after 3 years, the BSL license indefinitely reverts to an
  Apache 2.0 license" (Bonér, Lightbend blog). The current FAQ says BSL allows development and non-production use
  freely and "production use of Akka requires a commercial license from Lightbend" (Akka BSL License FAQ). As of
  today the core repo's LICENSE names "Akka 2.11.1", Change Date 2029-12-03, Change License Apache 2.0 (akka-core
  LICENSE on GitHub). Apache Pekko "is a fork of Akka 2.6.x, prior to the Akka project's adoption of the Business
  Source License" (Pekko home page), under Apache 2.0. The Apache Software Foundation announced Pekko as a
  top-level project on May 16, 2024 (search result snippet from news.apache.org, page not opened).
- **What it teaches for agents**: none about coordination. Practical: if you want Akka's ideas in open source on
  the JVM, use Pekko; Akka's own docs remain the clearest explanation of the ideas either way.
- **Key sources**: https://www.lightbend.com/blog/why-we-are-changing-the-license-for-akka (also at
  https://akka.io/blog/why-we-are-changing-the-license-for-akka) ; https://akka.io/bsl-license-faq ;
  https://raw.githubusercontent.com/akka/akka-core/main/LICENSE ; https://pekko.apache.org/ ; Pekko typed actors
  docs https://pekko.apache.org/docs/pekko/current/typed/actors.html
- **Read first?**: no.

## Akka in Action, 2nd edition (López-Sancho Abraham, 2023)

- **What it is**: Manning book teaching Akka Typed, June 2023, ISBN 9781617299216. The second edition was
  "extensively revised by Akka contributor Francisco López-Sancho Abraham"; Raymond Roestenburg, Rob Bakker and
  Rob Williams wrote the first (Manning page).
- **What it teaches for agents**: worked examples of typed actors, supervision, sharding and persistence together.
- **Key sources**: https://www.manning.com/books/akka-in-action-second-edition
- **Length**: 400 pages (Manning page).
- **Read first?**: no. Only if you want to build on Akka or Pekko.

## Orleans: "Distributed Virtual Actors for Programmability and Scalability" (Bernstein et al., 2014)

- **What it is**: Microsoft Research technical report MSR-TR-2014-41, March 2014, by Phil Bernstein, Sergey Bykov,
  Alan Geller, Gabriel Kliot and Jorgen Thelin (MSR page). Introduces virtual actors and describes Orleans as used
  for "all cloud services for the Halo 4 video game" (report, section 4).
- **What it teaches for agents**: this is the paper to read for long-idle agents.
  - **Perpetual existence**: "actors are purely logical entities that always exist, virtually. An actor cannot be
    explicitly created or destroyed and its virtual existence is unaffected by the failure of a server" (2.1).
    An agent for ticket X always exists as an address; whether it is loaded right now is the runtime's business.
  - **Automatic instantiation**: a request to an actor with no in-memory copy creates one on some server; if
    that server fails, the actor is re-created elsewhere on its next call. The authors say this means "Orleans has
    no need for supervision trees as in Erlang and Akka" (2.1). Idle actors are reclaimed; the runtime calls
    `DeactivateAsync` for cleanup (2.1). If an actor "is idle for a configurable time or the server experiences
    memory pressure, the runtime automatically deactivates it", which avoids distributed garbage collection
    (3.1, hosting).
  - **Location transparency**, compared to virtual memory paging (2.1).
  - **Single activation**, with stateless workers as the exception for read-only work (2.1). But "in
    failure-free times, Orleans guarantees that an actor only has a single activation. However, when failures
    occur, this is only guaranteed eventually" (3.9). Two copies of one agent can briefly exist after a crash;
    design writes to tolerate it (compare Akka's single-writer rule).
  - **Turns**: activations are single threaded and by default finish one request (including all its promises)
    before starting the next; `[Reentrant]` allows interleaving between turns (2.5). This is the question of
    whether a steering message can interrupt an agent mid-task: by default it waits for the current request.
  - **Reminders**: persistent timers that fire whether or not the actor is active and activate it if needed
    (2.7). The model for "wake this agent tomorrow to check the PR".
  - **Delivery**: "at-least-once message delivery, by resending messages that were not acknowledged after a
    configurable timeout". Exactly-once would need persisted message ids, which they judged too costly; "this can
    still be implemented at the application level" (3.10). They dropped per-pair FIFO ordering because it needs
    n squared state, and ask developers to express ordering with a handshake: send the next call only after the
    reply (3.10). Duplicates are therefore possible; agent message handlers should be idempotent.
- **Key sources**: MSR page and free PDF:
  https://www.microsoft.com/en-us/research/publication/orleans-distributed-virtual-actors-for-programmability-and-scalability/
  ; PDF https://www.microsoft.com/en-us/research/wp-content/uploads/2016/02/Orleans-MSR-TR-2014-41.pdf
- **Length**: 13 pages (checked, PDF).
- **Read first?**: yes, first in this file.

## Orleans: "Cloud Computing for Everyone" (Bykov et al., SoCC 2011)

- **What it is**: the earlier Orleans paper, by Sergey Bykov, Alan Geller, Gabriel Kliot, Jim Larus, Ravi Pandya
  and Jorgen Thelin, ACM Symposium on Cloud Computing, October 2011 (MSR page). It describes grains as "isolated
  units of state" before the virtual actor framing (MSR abstract).
- **What it teaches for agents**: history only; the 2014 report supersedes it.
- **Key sources**: https://www.microsoft.com/en-us/research/publication/orleans-cloud-computing-for-everyone/
  (PDF link on that page; my download of the PDF failed).
- **Read first?**: no.

## Orleans documentation (current)

- **What it is**: Microsoft's docs for Orleans on .NET. "In terms of the actor model, a grain is a virtual actor"
  (Orleans overview).
- **What it teaches for agents**:
  - **Idle collection defaults**: `CollectionAge` 15 minutes, "minimum time a grain must be idle before eligible
    for collection", checked every `CollectionQuantum` of 1 minute (Grain lifecycle page). A concrete starting
    point for when to unload an idle agent.
  - **Reminders** "are persistent and continue to trigger in almost all situations (including partial or full
    cluster restarts) unless explicitly canceled", and need durable storage in production (Timers and reminders
    page). Timers are not durable.
  - **Placement** strategies: resource-optimized (default), random, hash-based, activation-count-based,
    stateless worker, silo-role-based (Grain placement page). Choosing which machine runs an agent is a pluggable
    policy, for example by role (GPU machine) or by load.
- **Key sources**: https://learn.microsoft.com/en-us/dotnet/orleans/overview ;
  https://learn.microsoft.com/en-us/dotnet/orleans/grains/grain-lifecycle ;
  https://learn.microsoft.com/en-us/dotnet/orleans/grains/timers-and-reminders ;
  https://learn.microsoft.com/en-us/dotnet/orleans/grains/grain-placement
- **Read first?**: yes, after the 2014 report: lifecycle and reminders pages.

## Dapr actors

- **What it is**: Dapr's actor building block "specifically implements the Virtual Actor pattern" (Dapr docs,
  actors overview), run through Dapr sidecars with a placement service that tells each sidecar which instance
  hosts which actor id.
- **What it teaches for agents**: virtual actors offered as a language-neutral sidecar service. It uses a
  "turn-based access model", garbage-collects unused actors, and offers timers (not retained after deactivation)
  and reminders (persisted in the actor state store) (same page). Evidence that the Orleans model ports to any
  language over HTTP or gRPC, which is what an agent runtime built from separate processes needs.
- **Key sources**: https://docs.dapr.io/developing-applications/building-blocks/actors/actors-overview/
- **Read first?**: no.

## Proto.Actor

- **What it is**: an actor framework for .NET and Go from Asynkron, with "message-driven actors, virtual actors,
  and cluster support" (Asynkron docs intro).
- **What it teaches for agents**: the same mix of Akka-style actors and Orleans-style virtual actors in Go; useful
  if an agent runtime is written in Go.
- **Key sources**: https://proto.actor/docs/intro
- **Read first?**: no.

## Ray actors

- **What it is**: Ray is a distributed framework for AI workloads (Moritz, Nishihara, Wang et al., arXiv
  1712.05889, OSDI 2018 per the arXiv comments). A Ray actor is "a stateful worker or service"; methods on one
  actor run serially or concurrently depending on the actor type (Ray docs, "Actors").
- **What it teaches for agents**:
  - Ray does not restart crashed actors by default: `max_restarts` defaults to 0 (Ray docs, "Actor Fault
    Tolerance"). A restarted actor "is reconstructed by rerunning its constructor", so in-memory state is lost
    unless you checkpoint it yourself (same page).
  - Actor calls are at-most-once by default (`max_task_retries=0`); setting retries gives at-least-once, and Ray
    keeps submission order for retried tasks (same page).
  - Lesson: the AI-focused runtime has weaker default supervision and delivery than Erlang or Orleans. If agents
    run on Ray, restarts, state recovery and idempotency are your job.
- **Key sources**: https://docs.ray.io/en/latest/ray-core/actors.html ;
  https://docs.ray.io/en/latest/ray-core/fault_tolerance/actors.html ; paper https://arxiv.org/abs/1712.05889
- **Length**: paper 17 pages (checked, PDF).
- **Read first?**: no, but read the fault tolerance page if Ray is ever a candidate.

## Reading order

1. Orleans MSR-TR-2014-41 (13 pages).
2. Akka "Message Delivery Reliability".
3. Akka "Cluster Sharding", Passivation section.
4. Akka "Event Sourcing" (persistence), single-writer section.
5. Orleans docs: grain lifecycle, timers and reminders.
6. Akka "Reliable delivery" (work pulling).
7. Optional: Dapr actors overview, Ray actor fault tolerance, Akka in Action.

## Problems this answers

- **Long-idle agents**: virtual actors; deactivate on idle, reactivate on the next message (Orleans 2.1, 3.1;
  Orleans CollectionAge; Akka passivation).
- **Agent identity independent of machine**: address by id, runtime places it (Orleans location transparency;
  Akka sharding entity ids; Dapr placement).
- **Two copies of the same agent**: one live entity per id (Akka sharding); single writer per history (Akka
  persistence); Orleans only guarantees this eventually after failures (Orleans 3.9).
- **Lost messages**: base delivery is at-most-once (Akka; Ray default); add acknowledgements, resend and dedupe
  (Akka reliable delivery; Orleans at-least-once).
- **Duplicate messages**: at-least-once means duplicates, so handlers must be idempotent (Orleans 3.10).
- **Ordering**: per sender-receiver pair only (Akka); none across pairs, use handshakes (Orleans 3.10).
- **Sleeping without dropping messages**: graceful passivation buffers messages for the next incarnation (Akka
  sharding).
- **Recovering an agent after a crash**: replay its event log (Akka persistence); otherwise state is lost (Ray).
- **Wake an agent later**: persistent reminders (Orleans; Dapr).
- **Can steering interrupt a task**: turn-based by default, reentrancy opt-in (Orleans 2.5; Dapr turn-based).
- **Crash handling defaults**: stop and notify (Akka Typed), no restart (Ray), automatic re-activation (Orleans).
- **Work distribution to a pool of workers**: work pulling with consumer-driven flow control (Akka reliable
  delivery).
- **Choosing where an agent runs**: placement strategies (Orleans).

## Sources checked

- https://doc.akka.io/libraries/akka-core/current/typed/actors.html
- https://doc.akka.io/libraries/akka-core/current/typed/fault-tolerance.html
- https://doc.akka.io/libraries/akka-core/current/general/message-delivery-reliability.html
- https://doc.akka.io/libraries/akka-core/current/typed/reliable-delivery.html
- https://doc.akka.io/libraries/akka-core/current/typed/cluster-sharding.html
- https://doc.akka.io/libraries/akka-core/current/typed/persistence.html
- https://www.lightbend.com/blog/why-we-are-changing-the-license-for-akka
- https://akka.io/blog/why-we-are-changing-the-license-for-akka
- https://akka.io/bsl-license-faq
- https://raw.githubusercontent.com/akka/akka-core/main/LICENSE
- https://pekko.apache.org/ and https://pekko.apache.org/docs/pekko/current/typed/actors.html
- https://www.manning.com/books/akka-in-action-second-edition
- https://www.microsoft.com/en-us/research/publication/orleans-distributed-virtual-actors-for-programmability-and-scalability/
- https://www.microsoft.com/en-us/research/wp-content/uploads/2016/02/Orleans-MSR-TR-2014-41.pdf (downloaded and
  read)
- https://www.microsoft.com/en-us/research/publication/orleans-cloud-computing-for-everyone/
- https://learn.microsoft.com/en-us/dotnet/orleans/overview
- https://learn.microsoft.com/en-us/dotnet/orleans/grains/grain-lifecycle
- https://learn.microsoft.com/en-us/dotnet/orleans/grains/timers-and-reminders
- https://learn.microsoft.com/en-us/dotnet/orleans/grains/grain-placement
- https://docs.dapr.io/developing-applications/building-blocks/actors/actors-overview/
- https://proto.actor/docs/intro
- https://docs.ray.io/en/latest/ray-core/actors.html
- https://docs.ray.io/en/latest/ray-core/fault_tolerance/actors.html
- https://arxiv.org/abs/1712.05889 and https://arxiv.org/pdf/1712.05889
- Search results only: news.apache.org Pekko top-level announcement; discuss.akka.io thread on the 3-year change
  date.
