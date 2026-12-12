# Katelyn Lesse, "The new set of problems for engineers to solve"

Source: X article by Katelyn Lesse (head of platform at Anthropic, per her X bio), posted 25 Oct 2026,
https://x.com/katelyn_lesse/status/2114542280535318557 (article view:
https://x.com/katelyn_lesse/article/2114542280535318557). X labels it a 5 minute read. Read in full on
2026-12-12 with `sth-mcp ingest read_page` (the reader reported the text was not truncated).

It links one earlier post of hers, read in full the same day: "Secure agents: architecture and sandboxing",
2026-09-13, https://www.katelynlesse.com/blog/secure-agents-architecture-and-sandboxing. It is summarised at
the end because it says how she would answer two of the problems.

## Summary

Agents went from human-in-the-loop chats to long-running cloud agents, then to small multi-agent setups (an
orchestrator spawning subagents, agents given jobs like grading, advising or "dreaming"). Some teams now build
systems of "thousands of agents, persistently working" on research, discovery and hardware design. Lesse argues
these systems create a new set of engineering problems, in four areas: infrastructure, identity and access,
security and isolation, and monitoring and halting. Models will keep improving, but the power is only unlocked,
and only trusted, if engineers solve these. She ends by telling engineers in an "identity crisis" that their
skills are what decides whether these problems get solved.

## Key lines (quoted)

- "Picture thousands of agents, persistently working towards these outcomes."
- "We need proper authentication and authorization to identify agents, let them work together, enable them to
  take the actions they should, and prevent them from taking the actions they shouldn't."
- "Kubernetes, which was designed for stateless, replicated apps or stable numbered sets of stateful pods.
  Agents are totally different. They're essentially isolated, stateful, single-instance workloads."
- "They can go idle for arbitrary amounts of time between bits of work, and they spend a lot of time waiting on
  tools, model inference, other agents, or human input."
- "workload identity with short-lived certs rather than static keys, and folks are beginning to apply these
  concepts to agents."
- "Agent authorization as a problem space is much more wide open - what do you allow an agent to do?"
- "If multiagent systems are working for weeks, how does the human meaningfully approve what their agent can
  do?"
- "how does an agent trust another agent that asked it for something?"
- "A compromised agent could pass injected instructions to other agents it's working with, and those
  instructions could end up in memory for future agents to accidentally trust."
- "We need OTel tracing across agents, and to ensure that an agent can never modify its own trace or another
  agent's trace."
- "We need kill switches that monitoring can trigger, that truly stop the whole system at once and cut off its
  creds."
- "Well-intentioned persistence to solve a problem can look a lot like maliciousness - repeated attempts to
  reach a domain that isn't on its allowlist, for example."

## Every problem she names

Infrastructure

1. Workload shape: agents are isolated, stateful, single-instance workloads, which Kubernetes (stateless
   replicas, or numbered stateful pods) was not built for.
2. Long and arbitrary idle time: agents sit idle between bits of work and wait a lot on tools, inference, other
   agents and humans; compute should not be wasted while they wait.
3. Bursty and mixed demands: some workloads need fast startup, some need to avoid wasted compute, some need
   very large scale ("burstier workloads").

Identity and access

4. Agent authentication: identifying which agent took an action, ideally with workload identity and
   short-lived certificates instead of static keys.
5. Agent authorization: deciding what an agent is allowed to do, and stopping what it shouldn't do.
6. On-behalf-of attribution: an agent using a human's identity and credentials must still be distinguishable
   from the human in what it did.
7. Consent over long runs: how a human meaningfully approves what their agents can do when the system runs for
   weeks; per-tool auto approval is not enough at scale.
8. Agents with their own identity: authorization for agents that act as themselves, not for a human, is even
   less solved.
9. Agent-to-agent trust: how an agent decides whether to trust another agent that asked it to do something.

Security and isolation

10. Hardening the core software (kernels, browsers, runtimes, common libraries) that thousands of persistent
    agents run on while they write untrusted code and read untrusted content, at a time when vulnerabilities
    surface faster than they are patched.
11. Injection that spreads between agents: a compromised agent passes injected instructions to other agents.
12. Poisoned memory: injected instructions end up in memory that future agents trust.
13. Blast radius: how much of the system is at risk once one agent is compromised.
14. Isolation for actions: agents should act from strongly isolated sandboxed execution environments.

Monitoring and halting

15. Tracing across agents (she names OpenTelemetry).
16. Tamper-proof traces: no agent may modify its own trace or another agent's.
17. Kill switches that monitoring can trigger, that stop the whole system at once and cut off its credentials.
18. Knowing when the system is heading the wrong way, when well-meant persistence looks like malice.

## Her linked post: "Secure agents: architecture and sandboxing" (2026-09-13)

- "Split the brain from the hands": the harness, session state and credentials live outside the sandbox on
  trusted durable infrastructure; the sandbox is only a tool for execution.
- Credentials never enter the sandbox. Outbound calls go through an egress proxy that injects a credential
  scoped to that one destination; users' OAuth tokens sit in a vault-like service next to the harness.
- With an agent inside the box, "Your kill switch is basically inside the thing you're trying to kill."
- Isolation levels, weakest to strongest: containers (shared kernel, not a security boundary for untrusted
  code), user-space kernel (gVisor), microVMs (Firecracker), full VMs or dedicated hosts. She recommends
  microVMs, and ephemeral sandboxes ("cattle instead of pets") with hard time and resource limits.
- Egress default-deny through a proxy, narrow allowlist by host and HTTP method, DNS closed.
- Log tool calls, commands and network access somewhere the sandbox can't reach; a kill switch that stops
  anything in the fleet mid-session.

These map directly onto prior art: credentials held outside the actor and handed out per call is the
object-capability pattern (see notes/capabilities.md); "kill switch outside the thing you're trying to kill"
is the Erlang supervisor and link model (see notes/erlang-otp.md).

## Shane's daily problems (from the project brief, for the mapping table)

Not from the article; listed in ticket am-f18p and AGENTS.md:

- S1. Highly available PMs, leads and workers (a role survives a crashed or restarted thread).
- S2. Rooms: group channels between agents and Shane.
- S3. Lost messages.
- S4. Steering a running agent.
- S5. Stopping an agent or a whole tree of them.

## Sources checked

- https://x.com/katelyn_lesse/status/2114542280535318557
- https://www.katelynlesse.com/blog/secure-agents-architecture-and-sandboxing
