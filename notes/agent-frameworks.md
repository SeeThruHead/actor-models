# Today's agent frameworks and protocols, and the classics they map to

Ticket am-l3is. State as of 12 December 2026, from each project's own docs read that day. For each
framework or protocol: what it is, which classic it re-invents (actors, virtual actors, blackboard, contract
net, FIPA performatives, durable workflows, capabilities), and what it lacks next to the classics. The
classics are covered in notes/actors.md, notes/akka-orleans.md, notes/erlang-otp.md,
notes/durable-workflows.md, notes/capabilities.md and notes/mas-research.md.

The short version: the protocols (MCP, A2A) have rebuilt the FIPA envelope and task lifecycle and the OAuth
side of capabilities; the durable-execution runtimes (Temporal, Restate, Dapr) have rebuilt workflows and
virtual actors and now host agent SDKs; the agent SDKs themselves (LangGraph, OpenAI Agents SDK, Claude
Agent SDK, CrewAI, Microsoft Agent Framework, Google ADK) are mostly agent loops with checkpointing. Almost
none of them has supervision with restart policies, a durable per-agent mailbox, an agent identity separate
from the user's, or a cancel that is guaranteed to cascade down a tree of agents.

## LangGraph (LangChain)

- **What it is**: LangChain's graph runtime for agents. Two persistence systems: **checkpointers** "persist
  a thread's graph state as checkpoints" (short-term, per thread: "conversation continuity,
  human-in-the-loop workflows, time travel, and fault tolerance") and **stores** for long-term data across
  threads (https://docs.langchain.com/oss/python/langgraph/persistence). **Interrupts**: calling
  `interrupt()` saves state and the graph "waits indefinitely until you resume execution"; `thread_id` "is
  effectively your persistent cursor"; you resume with `Command(resume=...)`
  (https://docs.langchain.com/oss/python/langgraph/interrupts). LangChain's multi-agent page lists the
  patterns subagents (a main agent calls subagents as tools), handoffs, and skills
  (https://docs.langchain.com/oss/python/langchain/multi-agent).
- **Classic it maps to**: a durable workflow with checkpoints, closer to the "save the whole state" style
  than to Temporal's event-history replay. A thread is an addressable, persistent conversation, which is a
  weak form of a virtual actor keyed by `thread_id`.
- **What it lacks**: resume is at node granularity. "The node restarts from the beginning of the node where
  the interrupt was called when resumed, so any code before the interrupt runs again", so "side effects
  called before interrupt should (ideally) be idempotent", and "If a node fails after committing a side
  effect but before completing, retrying the node can repeat the effect" (interrupts page). That is
  at-least-once with no built-in idempotency key, the gap Temporal activities and Effect's
  `Activity.idempotencyKey` close (notes/durable-workflows.md). The default `InMemorySaver` loses
  everything on restart (persistence page). No supervision tree, no per-agent mailbox (the thread is a
  state blob, not a queue of messages), no agent identity.
- **Key sources**: the two docs pages above (free).
- **Read first?**: yes, the interrupts page, step 3. It states the at-least-once trap plainly.

## Microsoft AutoGen, AutoGen Core, and Microsoft Agent Framework

- **What it is**: AutoGen was Microsoft Research's multi-agent framework. Its repository now says
  "Microsoft is not providing bug fixes, security fixes, new features, or support for this project" and
  "New users should start with Microsoft Agent Framework" (https://github.com/microsoft/autogen; last
  Python tag shown: python-v0.7.5). **AutoGen Core** (the v0.4 rewrite) was an actor-style runtime: "the
  framework provides a runtime environment, which facilitates communication between agents, manages their
  identities and lifecycles", with a standalone runtime and a distributed runtime of a host servicer and
  workers
  (https://microsoft.github.io/autogen/stable/user-guide/core-user-guide/core-concepts/architecture.html).
  An **Agent ID** is "(Agent Type, Agent Key)", the "address" of an instance; the runtime "either fetches
  the instance, or creates it if it does not exist" on message delivery
  (https://microsoft.github.io/autogen/stable/user-guide/core-user-guide/core-concepts/agent-identity-and-lifecycle.html).
  Messages go direct (by agent ID) or by broadcast to topics with subscriptions
  (topic-and-subscription page).
  **Microsoft Agent Framework (MAF)** is "the direct successor, created by the same teams", combining
  "AutoGen's simple abstractions" with "Semantic Kernel's enterprise-grade features such as session-based
  state management, type safety, filters, telemetry", plus graph-based workflows "for long-running and
  human-in-the-loop scenarios"
  (https://learn.microsoft.com/en-us/agent-framework/overview/agent-framework-overview). Its repository
  lists sequential, concurrent, handoff and group collaboration patterns "with checkpointing, streaming,
  human-in-the-loop, and time-travel", A2A hosting, and a separate Durable Agent Framework extension for
  Durable Task and Azure Functions (https://github.com/microsoft/agent-framework; the README calls it
  "Microsoft Agent Framework 1.0", and the latest commit shown bumps Python packages to 1.21.0).
- **Classic it maps to**: AutoGen Core is the clearest re-invention of **Orleans virtual actors** in the
  agent world: identity = type plus key, activation on first message, location-transparent across a
  distributed runtime (notes/akka-orleans.md). Topics and subscriptions are publish/subscribe. MAF
  workflows map to durable workflows, and via the Durable Task extension to Durable Functions
  (notes/durable-workflows.md).
- **What it lacks**: AutoGen Core's docs say the runtime is responsible for "paging in" or "out" agent
  instances "to conserve resources and balance load across multiple machines. This is not implemented
  yet." That is the part of Orleans (deactivation of idle grains with state persisted) that answers
  Lesse's idle-agent problem (2), and it was never built before the project was archived. No supervision
  or restart policy is described in the core concepts pages read. MAF moved the emphasis from actors to
  workflow graphs; the actor runtime is not the centre of the successor.
- **Key sources**: pages above (free).
- **Read first?**: yes, the AutoGen Core identity and lifecycle page, step 4: two screens long, and the
  best illustration of an agent framework rediscovering virtual actors.

## CrewAI

- **What it is**: an open-source Python framework with two layers: **Flows** ("structured, event-driven
  workflows that manage state and control execution") and **Crews** ("teams of autonomous agents that
  collaborate to solve specific tasks delegated to them by the Flow")
  (https://docs.crewai.com/en/introduction). Flows use `@start`, `@listen` and router decorators; each
  flow instance gets a UUID; `@persist` saves flow state ("SQLiteFlowPersistence by default") so it
  survives restarts (https://docs.crewai.com/en/concepts/flows).
- **Classic it maps to**: Flows are an event-driven workflow (listeners on method outputs, closer to a
  dataflow graph than to Temporal-style code). Crews with roles and delegation are an informal **contract
  net** without bidding: roles are assigned up front by the developer.
- **What it lacks**: persistence is a state snapshot per method, not a log of steps, so the same
  repeated-side-effect question as LangGraph applies (the docs read do not discuss idempotency). No
  agent identity beyond the flow UUID, no supervision, no cancellation semantics in the pages read.
- **Key sources**: the two docs pages above (free).
- **Read first?**: no; skim if you use it.

## OpenAI Agents SDK

- **What it is**: OpenAI's agent library, "a production-ready upgrade of our previous experimentation for
  agents, Swarm", with "a very small set of primitives": agents, **handoffs** and agents-as-tools,
  **guardrails**, sessions, tracing, plus sandbox agents with "resumable sandbox sessions"
  (https://openai.github.io/openai-agents-python/). "Handoffs are represented as tools to the LLM", named
  `transfer_to_<agent_name>`; "When a handoff occurs, it's as though the new agent takes over the
  conversation, and gets to see the entire previous conversation history" unless an `input_filter` trims
  it (https://openai.github.io/openai-agents-python/handoffs/). Guardrails check inputs and outputs; a
  tripped guardrail raises an exception. By default they run in parallel with the agent, so "if the
  guardrail's tripwire is triggered, the agent may have already consumed tokens"; blocking mode runs the
  check first. "Input guardrails run only for the first agent by default", and a tripwire "stops the
  destination model call. Tools on the source agent, handoff callbacks, and destination setup may already
  have run" (https://openai.github.io/openai-agents-python/guardrails/). Sessions store history in SQLite,
  Redis or SQLAlchemy backends (sessions page).
- **Classic it maps to**: a handoff is a **become** in actor terms (the conversation's behaviour is
  replaced by the next agent's), or a **FIPA Proxy/Propagate** act done by passing the whole transcript.
  Guardrails are a reference monitor, a check on each message crossing a boundary.
- **What it lacks**: handoffs pass the entire history by default, so whatever was injected upstream reaches
  the next agent too (Lesse 11); there is no typed message force, only "the transcript plus a tool call".
  Guardrails in default parallel mode are a check that can lose the race with the action it guards, and
  they guard only the first agent unless configured. Durability is not built in: Temporal maintains the
  integration (it moved from `temporalio.contrib.openai_agents` to its own `temporalio-openai-agents`
  package, per https://github.com/temporalio/sdk-python/tree/main/temporalio/contrib/openai_agents), and
  Restate offers one too (below). No supervision, no agent identity.
- **Key sources**: the three docs pages above (free).
- **Read first?**: yes, the guardrails page, step 5, for its honest description of what a tripwire does and
  does not stop.

## Claude Agent SDK (subagents)

- **What it is**: Anthropic's library that "gives you the same tools, agent loop, and context management
  that power Claude Code", runs the Claude Code binary, and exposes "built-in tools, permissions, sessions,
  and hooks"; Anthropic also offers Managed Agents, "a hosted agent harness that runs the agent loop"
  (https://docs.claude.com/en/docs/agent-sdk/overview). **Subagents** are "separate agent instances that
  your main agent can spawn"; each "runs in its own conversation" and "only its final message returns to
  the parent"; they can run in parallel and can be restricted with `tools` and `disallowedTools`; by
  default a spawned subagent "runs in the background" and "the report arrives in a later turn"; "a
  subagent can spawn subagents of its own", limited by `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH` (default 3
  layers); `maxTurns` stops an agent and marks its output partial; a subagent can be resumed with its "full
  conversation history" by session ID and agent ID (https://docs.claude.com/en/docs/agent-sdk/subagents).
- **Classic it maps to**: spawn-with-isolated-state, reply-with-one-message is the **actor** spawn and
  reply pattern. Per-subagent tool lists are **attenuated capabilities** (notes/capabilities.md): the child
  gets a subset of the parent's authority. A spawn-depth limit and `maxTurns` are resource bounds, a crude
  form of the contract net expiration time. Resume by ID is a persisted actor that can be re-activated.
- **What it lacks**: no supervisor strategy (if a subagent fails, the parent model decides what to do in
  prose; there is no restart policy). Messages to a running subagent and a cascading cancel down the
  spawn tree are not described on the subagents page. Subagent identity is a local `agent_id` inside a
  session, not a credential another system can verify.
- **Key sources**: the two docs pages above (free).
- **Read first?**: yes for Shane's own setups (this project runs on it), step 2.

## Google ADK, and Agent Substrate

- **What it is**: Google's open-source Agent Development Kit, "available in Python, TypeScript, Go, Java,
  and Kotlin" (https://google.github.io/adk-docs/). Its navigation now centres on graph workflows, human
  input nodes, retries and timeouts, and multi-agent workflows. **Resume**: "The Resume feature works by
  logging completed Agent workflow tasks", reinstating the results of tools that already succeeded and
  "re-running the tool C request" that was in flight; "the Resume feature ensures that the Tools in an
  agent are run at least once, and may run more than once", so tools like purchases should check for
  duplicates (https://adk.dev/runtime/resume/). Human input pauses a graph node until a reply arrives
  (https://google.github.io/adk-docs/workflows/human-input/).
  **Agent Substrate** is a separate project: "A secure-by-default agent execution runtime for running
  millions of sandboxes", accepted to the CNCF on September 28, 2026 at Sandbox level
  (https://www.cncf.io/projects/agent-substrate/). NVIDIA's post explains it: Kubernetes runs a pool of
  ready pods, and a separate control plane "maps a large set of actors (agents and their environments) onto
  that smaller pool of workers. When an actor goes idle, it is snapshotted out of its sandbox"; waking
  restores it onto an existing worker without a trip through the scheduler
  (https://developer.nvidia.com/blog/agent-substrate-advancing-kubernetes-for-agents-at-scale/). kagent's
  docs list its CRDs (WorkerPool, ActorTemplate), gVisor sandboxes, and "persisting idle actors to object
  storage instead of holding a pod each"
  (https://kagent.dev/docs/kagent/0.x/concepts/agent-substrate/). The CNCF page links a TechTarget story
  titled "Nvidia, Google agent sandboxes meet within CNCF"; who originally wrote it was not confirmed.
- **Classic it maps to**: ADK Resume is the durable-workflow activity log (record completed steps, replay,
  re-run the in-flight one), with the same at-least-once caveat Temporal documents. Agent Substrate is
  **virtual actors at the infrastructure level**: Orleans-style activation and deactivation of idle actors
  with state persisted, applied to whole sandboxes. It answers Lesse's problems 1 and 2 (single-instance
  stateful workloads; arbitrary idle time) almost word for word, and uses the word "actor".
- **What it lacks**: Agent Substrate is about placement, isolation and density; messaging, supervision and
  identity are left to the layer above, per the pages read. ADK's resume gives at-least-once tools and
  leaves deduplication to the tool author.
- **Key sources**: pages above (free).
- **Read first?**: the NVIDIA Agent Substrate post, step 6, as the infrastructure answer to Lesse.

## MCP (Model Context Protocol) and its authorization spec

- **What it is**: a JSON-RPC 2.0 protocol between **hosts** ("LLM applications that initiate
  connections"), **clients** ("connectors within the host application") and **servers** ("services that
  provide context and capabilities"). Current revision: 2026-07-28 (https://modelcontextprotocol.io/specification/latest
  redirects to https://modelcontextprotocol.io/specification/2026-07-28). Servers offer tools, resources
  and prompts; clients can offer elicitation ("server requests for additional information from users").
  The spec says hosts "must obtain explicit user consent before invoking any tool". **Tasks** is now an
  opt-in extension: a server can return "a durable handle instead of blocking"; tasks have statuses
  working, input_required, completed, failed, cancelled; "Cancellation is cooperative: the server
  acknowledges the intent but is not obligated to stop the work"
  (https://modelcontextprotocol.io/extensions/tasks/overview). **Authorization**: a protected MCP server
  "acts as an OAuth 2.1 resource server"; servers "MUST implement OAuth 2.0 Protected Resource Metadata
  (RFC9728)"; clients "MUST implement Resource Indicators for OAuth 2.0 as defined in RFC 8707"; servers
  "MUST validate that access tokens were issued specifically for them as the intended audience" and "MUST
  NOT accept or transit any other tokens"; Client ID Metadata Documents are the recommended registration
  and Dynamic Client Registration "is deprecated"
  (https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization).
- **Classic it maps to**: MCP is a tool protocol, not an agent-to-agent one: the closest classic is a
  **KQML facilitator** or **FIPA Directory Facilitator** plus request/inform. The authorization rules are
  the OAuth form of **capability attenuation and confused-deputy defence**: audience-bound tokens and no
  token passthrough (notes/capabilities.md covers the security guide's confused-deputy cases). Tasks are a
  **durable promise** (a handle you can poll after a crash) and repeat A2A's task lifecycle.
- **What it lacks**: authority is tied to a user's OAuth grant; there is no notion of an agent acting as
  itself (Lesse 8) and no delegation chain that shows which agent asked for what on whose behalf (Lesse 6).
  Cancellation is advisory. The spec's consent rule ("before invoking any tool") is the per-tool approval
  Lesse says does not scale to weeks-long runs (Lesse 7).
- **Key sources**: the spec, tasks and authorization pages above (free).
- **Read first?**: yes, the authorization page, step 7, together with notes/capabilities.md.

## A2A (Agent2Agent protocol)

- **What it is**: "an open standard designed to facilitate communication and interoperability between
  independent, potentially opaque AI agent systems"; latest released version 1.0.0
  (https://a2a-protocol.org/latest/specification/). Created by Google, launched in April 2025, and moved
  to the Linux Foundation on June 23, 2025 (https://www.linuxfoundation.org/press/linux-foundation-launches-the-agent2agent-protocol-project-to-enable-secure-intelligent-communication-between-ai-agents).
  Agents publish an **Agent Card**, "a JSON metadata document published by an A2A Server, describing
  its identity, capabilities, skills, service endpoint, and authentication requirements"; cards can be
  signed, and there is an authenticated extended card. Work is a **Task** with states `SUBMITTED`, `WORKING`, `INPUT_REQUIRED`
  and `AUTH_REQUIRED` (interrupted), and terminal `COMPLETED`, `FAILED`, `CANCELED`, `REJECTED` ("the agent
  has decided to not perform the task"). Updates come by polling, streaming, or push notifications.
  Cancel: "The server will attempt to cancel the task, but success is not guaranteed"; cancel is
  idempotent; "Send Message operations MAY be idempotent. Agents may utilize the messageId to detect
  duplicate messages" (spec sections 3.1.5 and 3.3.1, and 4.1.3 TaskState). "Opaque Execution: Agents
  collaborate based on declared capabilities and exchanged information, without needing to share their
  internal thoughts, plans, or tool implementations."
- **Classic it maps to**: the most direct re-invention of **FIPA** in this list. Agent Card = FIPA
  Directory Facilitator entry or KQML `advertise`. Task states = FIPA Request protocol (agree/refuse, then
  inform/failure) plus the contract net's announce and award. `REJECTED` is FIPA `refuse`;
  `INPUT_REQUIRED` is a query back to the requester; `contextId` threads a conversation the way FIPA's
  `conversation-id` does. Opaque execution is the actor principle of encapsulated state.
- **What it lacks**: idempotent send is optional (MAY), so lost and duplicated messages are left to the
  implementer (S3). Cancel is best effort and nothing says it cascades to sub-tasks the remote agent
  started, unlike the contract net's termination message. There is no supervision concept, and the parts of
  the spec read (the reader stopped at about 60,000 characters) have no reply-deadline field like FIPA's
  `reply-by`. Identity is the transport's (the card says which auth schemes to
  use), not a per-agent workload identity.
- **Key sources**: spec and Linux Foundation announcement above (free).
- **Read first?**: yes, step 1: the TaskState table and the cancel and idempotency sections side by side
  with FIPA's Request protocol.

## ACP (Agent Client Protocol)

- **What it is**: "standardizes communication between code editors/IDEs and coding agents", "similar to how
  the Language Server Protocol (LSP) standardized language server integration"; local agents run as
  subprocesses over JSON-RPC on stdio, remote ones over HTTP or WebSocket ("Full support for remote agents
  is a work in progress"); it "re-uses the JSON representations used in MCP where possible"
  (https://agentclientprotocol.com/overview/introduction).
- **Classic it maps to**: a client-server UI protocol, not a coordination protocol. Its relevance here is
  steering (S4): the editor is the human's channel into a running agent.
- **What it lacks**: by design, anything about agent-to-agent coordination.
- **Key sources**: page above (free).
- **Read first?**: no.

## Ray (actors)

- **What it is**: a distributed Python runtime with actors. "By default, Ray doesn't restart actors or
  retry actor tasks when actors crash unexpectedly" (https://docs.ray.io/en/latest/ray-core/actors.html).
  "An actor can fail if its process dies or if its owner dies. The owner of an actor is the worker that
  originally created the actor"; detached actors have no owner. `max_restarts` (default 0) restarts a
  crashed actor; actor tasks are at-most-once by default and at-least-once with `max_task_retries`, with
  submission order kept; but restart "doesn't automatically restore application-level state in your
  actor. Instead, manually checkpoint your actor's state and recover it when the actor restarts"
  (https://docs.ray.io/en/latest/ray-core/fault_tolerance/actors.html).
- **Classic it maps to**: classic **actors** with owner-based fate sharing (an Erlang **link** from child to
  creator) and a per-actor restart count (one piece of an OTP supervisor's restart intensity).
- **What it lacks**: state recovery is the developer's job, so a restarted actor comes back empty unless you
  checkpoint; no supervision tree with strategies (one-for-one, one-for-all); no durable mailbox (in-flight
  messages to a dead actor fail or are retried, not stored). It is a good substrate for agents that are
  stateless between calls, not for long-lived ones.
- **Key sources**: the two docs pages above (free).
- **Read first?**: the fault tolerance page, optional, as a contrast with Erlang.

## Dapr Agents

- **What it is**: "a Python framework for building LLM-powered autonomous agentic applications using
  Dapr's distributed systems capabilities", now "v1.0 and production ready"
  (https://docs.dapr.io/developing-ai/dapr-agents/). It "builds on top of Dapr's Workflow API, which under
  the hood uses actors"; it lists service invocation, durable workflow, state management, pub/sub, and
  "Actors: Implements the Virtual Actor pattern, allowing agents to operate as self-contained, stateful
  units that handle messages sequentially" (https://github.com/dapr/dapr-agents). The plain `Agent` class
  "is deprecated as of v1.0.0-rc.1"; `DurableAgent` uses Dapr Workflows, whose "execution model uses event
  sourcing. This means the workflow code is re-executed (replayed) from the beginning to rebuild local
  state" (https://docs.dapr.io/developing-ai/dapr-agents/dapr-agents-core-concepts/).
- **Classic it maps to**: the closest to "what this project would recommend" among the frameworks: virtual
  actors (Orleans), durable workflows with event-sourced replay (Temporal, Durable Functions), and
  pub/sub, all named as such.
- **What it lacks**: supervision trees and agent identity are not described in the pages read; security is
  Dapr's service-level mTLS and access policies, which identify services, not individual agents (not
  verified in depth here).
- **Key sources**: pages above (free).
- **Read first?**: optional, step 8, as an example of an agent framework built on the right primitives.

## Temporal and Restate agent integrations

- **What it is**: the durable-execution engines from notes/durable-workflows.md, now selling themselves to
  agent builders. Temporal: "AI Requires Durable Execution To Run. Every AI team is rebuilding the same
  abstractions. Long running sessions, state persistence, ... resilience to external failures"
  (https://temporal.io/solutions/ai); its OpenAI Agents SDK integration lives in the
  `temporalio-openai-agents` package (see OpenAI section). Restate: "a durable runtime for agents and
  backends", usable via its own Restate Harness, via integrations with the Vercel AI SDK, OpenAI Agents
  SDK, Google ADK, Pydantic AI or LangChain, or via a custom loop. It suspends an agent while it waits for
  a person, webhook or timer, and its UI lets you "cancel, pause, resume, or restart a running agent, and
  concurrency limits cap how many agents run at once" (https://docs.restate.dev/ai).
- **Classic it maps to**: durable workflows (event history and replay) and, for Restate, Virtual Objects,
  which are keyed single-writer actors (notes/durable-workflows.md).
- **What it lacks**: these are the strongest answers to lost work and long waits in this list. What they
  do not give an agent by themselves is agent-level identity or authorization; and cancel or pause is an
  operator action on one invocation unless the workflow code propagates it to children.
- **Key sources**: pages above (free); details in notes/durable-workflows.md.
- **Read first?**: Restate's AI page, step 9 (short).

## Letta (formerly MemGPT)

- **What it is**: "The platform for building stateful agents"; "all state, includes memories, user
  messages, reasoning, tool calls, are all persisted in a database, so they are never lost, even once
  evicted" from the context window (https://docs.letta.com/ and https://docs.letta.com/guides/agents/memory).
  It grew out of the MemGPT paper by Packer, Wooders, Lin, Fang, Patil, Stoica and Gonzalez, "MemGPT:
  Towards LLMs as Operating Systems" (arXiv 2310.08560, submitted 12 October 2023), which proposes "virtual
  context management, a technique drawing inspiration from hierarchical memory systems in traditional
  operating systems" (https://arxiv.org/abs/2310.08560).
- **Classic it maps to**: virtual memory and paging applied to the context window; at the agent level, a
  persistent actor whose state outlives any one activation (the Orleans grain with persisted state).
- **What it lacks**: it addresses one agent's memory, not coordination between agents. A shared memory
  that many agents trust is exactly Lesse's poisoned-memory risk (12); the blackboard literature's habit of
  attributing and rating each entry (notes/mas-research.md) is the missing piece.
- **Key sources**: Letta docs and the MemGPT paper (arXiv, free).
- **Length**: MemGPT paper 13 pages (PDF checked).
- **Read first?**: no; optional for memory design.

## Summary table: what each one re-invents and what it is missing

| Framework or protocol | Classic it re-invents | Missing next to the classics |
| --- | --- | --- |
| LangGraph | Checkpointed workflow; thread as a keyed persistent conversation | Node-level re-run means repeated side effects; no supervision, mailbox or identity |
| AutoGen Core (archived) | Orleans virtual actors (type plus key, activate on message), pub/sub | Paging idle agents out "not implemented yet"; no supervision |
| Microsoft Agent Framework | Durable workflows (graph), A2A hosting, Durable Task extension | Actor runtime no longer central; supervision not described |
| CrewAI | Event-driven workflow; roles and delegation as contract net without bidding | State snapshots only; no identity, supervision or cancel semantics in docs read |
| OpenAI Agents SDK | Handoff as actor "become" or FIPA proxy; guardrails as reference monitor | Full history handed on; parallel guardrails can lose the race; durability external |
| Claude Agent SDK | Actor spawn and single reply; tool lists as attenuated capabilities; resume by ID | No restart policy; no described cascading cancel or mid-run messages to a subagent |
| Google ADK | Durable workflow activity log (resume) | At-least-once tools, dedup left to the tool |
| Agent Substrate | Virtual actors at the sandbox level (snapshot idle, restore on wake) | Messaging, supervision, identity left to the layer above |
| MCP | Facilitator plus request/inform; OAuth audience binding as capability defence; tasks as durable promises | No agent-as-itself identity or delegation chain; advisory cancel; per-tool consent |
| A2A | FIPA: Agent Card as directory entry, task states as Request/Contract Net, contextId as conversation-id | Optional idempotency; best-effort, non-cascading cancel; no reply-by; no supervision |
| ACP | Client-server UI protocol (LSP for agents) | Not a coordination protocol |
| Ray | Actors with owner fate sharing and restart counts | No state recovery, no supervision strategies, no durable mailbox |
| Dapr Agents | Virtual actors, event-sourced durable workflows, pub/sub | Per-agent identity and supervision not described |
| Temporal, Restate | Durable workflows; Restate Virtual Objects as keyed actors | No agent-level identity; cancel does not cascade unless coded |
| Letta / MemGPT | Virtual memory for context; persistent actor state | Single-agent memory; no provenance for shared memory |

## Reading order

1. A2A spec: TaskState (4.1.3), Cancel Task (3.1.5), Idempotency (3.3.1). Compare with FIPA Request in
   notes/mas-research.md.
2. Claude Agent SDK subagents page.
3. LangGraph interrupts page (the idempotency warning).
4. AutoGen Core agent identity and lifecycle page.
5. OpenAI Agents SDK guardrails and handoffs pages.
6. NVIDIA's Agent Substrate post, then kagent's Agent Substrate page.
7. MCP authorization spec and the Tasks extension overview.
8. Dapr Agents core concepts (DurableAgent).
9. Restate AI page; Microsoft Agent Framework overview; Ray actor fault tolerance as a contrast.
10. Optional: MemGPT paper; CrewAI flows; ACP introduction.

## Problems this answers (and does not)

| Agent problem | Best current answer | Classic it comes from | Gap |
| --- | --- | --- | --- |
| Thousands of idle stateful agents (Lesse 1, 2) | Agent Substrate snapshots idle actors; Dapr and Restate virtual actors | Orleans virtual actors | AutoGen never built paging |
| Agent run lost on crash (S1) | Temporal, Restate, Dapr DurableAgent, ADK Resume, LangGraph checkpointers | Durable workflows | Most give at-least-once tools; dedup is on you |
| Repeated side effect on resume | Idempotency keys (Temporal, Effect); LangGraph and ADK warn only | Durable workflow activities | Not built into the agent SDKs |
| Lost or duplicate agent-to-agent messages (S3) | A2A `messageId` dedup (optional); MCP task handles | FIPA conversation fields; durable mailboxes | No framework has a durable per-agent mailbox |
| Delegating to another agent (S1) | A2A tasks; Claude subagents; OpenAI handoffs | Contract net; FIPA Request | No bidding, eligibility or expiry |
| Stopping a tree of agents (S5, Lesse 17) | Restate cancel, Claude `maxTurns` and spawn depth | Contract net termination; FIPA AMS quit; Erlang links | A2A and MCP cancel are best effort and do not cascade |
| Steering a running agent (S4) | LangGraph interrupts; MCP and A2A input-required; Restate pause and resume | Durable workflow signals; BDI reconsideration | Mid-run messages to a busy subagent not standard |
| Agent identity (Lesse 4, 8) | AutoGen Agent ID (address only); A2A signed Agent Cards | FIPA AID from the AMS; SPIFFE | No per-agent credential in any SDK |
| Authorization and confused deputy (Lesse 5, 6) | MCP audience-bound OAuth tokens, no passthrough | Capabilities; OAuth token exchange | No on-behalf-of chain across agents |
| Injection spreading through handoffs (Lesse 11) | OpenAI `input_filter`; Claude subagent returns only its final message | Speech-act typing; electronic institutions | Default is to pass free text |
| Supervision and restart | Ray `max_restarts` (no state); none in agent SDKs | Erlang/OTP supervisors | The largest gap across the board |

## Sources checked

- https://docs.langchain.com/oss/python/langgraph/persistence (the durable-execution URL redirected here)
- https://docs.langchain.com/oss/python/langgraph/interrupts
- https://docs.langchain.com/oss/python/langchain/multi-agent
- https://github.com/microsoft/autogen
- https://microsoft.github.io/autogen/stable/user-guide/core-user-guide/core-concepts/architecture.html
- https://microsoft.github.io/autogen/stable/user-guide/core-user-guide/core-concepts/agent-identity-and-lifecycle.html
- https://microsoft.github.io/autogen/stable/user-guide/core-user-guide/core-concepts/topic-and-subscription.html
- https://learn.microsoft.com/en-us/agent-framework/overview/agent-framework-overview
- https://github.com/microsoft/agent-framework
- https://docs.crewai.com/en/introduction (served as v1.15.52)
- https://docs.crewai.com/en/concepts/flows
- https://openai.github.io/openai-agents-python/
- https://openai.github.io/openai-agents-python/handoffs/
- https://openai.github.io/openai-agents-python/guardrails/
- https://openai.github.io/openai-agents-python/sessions/
- https://docs.claude.com/en/docs/agent-sdk/overview
- https://docs.claude.com/en/docs/agent-sdk/subagents
- https://google.github.io/adk-docs/
- https://google.github.io/adk-docs/agents/multi-agents/ (navigation only)
- https://google.github.io/adk-docs/workflows/human-input/
- https://adk.dev/runtime/resume/
- https://www.cncf.io/projects/agent-substrate/
- https://developer.nvidia.com/blog/agent-substrate-advancing-kubernetes-for-agents-at-scale/
- https://kagent.dev/docs/kagent/0.x/concepts/agent-substrate/
- https://modelcontextprotocol.io/specification/2026-07-28
- https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization
- https://modelcontextprotocol.io/extensions/tasks/overview
- https://a2a-protocol.org/latest/specification/
- https://a2a-protocol.org/latest/
- https://www.linuxfoundation.org/press/linux-foundation-launches-the-agent2agent-protocol-project-to-enable-secure-intelligent-communication-between-ai-agents
- https://agentclientprotocol.com/overview/introduction
- https://docs.ray.io/en/latest/ray-core/actors.html
- https://docs.ray.io/en/latest/ray-core/fault_tolerance/actors.html
- https://docs.dapr.io/developing-ai/dapr-agents/
- https://docs.dapr.io/developing-ai/dapr-agents/dapr-agents-core-concepts/
- https://github.com/dapr/dapr-agents
- https://temporal.io/solutions/ai
- https://github.com/temporalio/sdk-python/tree/main/temporalio/contrib/openai_agents
- https://docs.restate.dev/ai
- https://docs.letta.com/
- https://docs.letta.com/guides/agents/memory
- https://arxiv.org/abs/2310.08560 and https://arxiv.org/pdf/2310.08560v2 (downloaded; 13 pages)
