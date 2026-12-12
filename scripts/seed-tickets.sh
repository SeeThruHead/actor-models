#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

epic=$(tk create "Prior art for multi-agent coordination" -t epic -p 1 -d "Map, reading list, mapping table and learning path. See AGENTS.md.")

note() {
  tk create "$1" -t task -p "$2" --parent "$epic" --tags research -d "$3" \
    --acceptance "notes/$4.md exists; each work covered has: what it is, what it teaches for agents, key sources with links or book/chapter, legal place to get each, suggested reading order and length where verified."
}

lesse=$(tk create "Read Lesse article in full and list its problems" -t task -p 0 --parent "$epic" --tags research \
  -d "Read x.com/katelyn_lesse/status/2114542280535318557 via sth-mcp ingest read_page. Isolated, stateful, single-instance, long-idle workloads; agent identity and short-lived certs; on-behalf-of authz and consent over weeks; agent-to-agent trust; isolation; monitoring and a stop button." \
  --acceptance "notes/lesse.md: faithful summary, quoted key lines, numbered list of every problem she names.")

note "Actor model: Hewitt 1973, Agha, Clinger" 1 "Hewitt/Bishop/Steiger 1973, Agha 1986 book, Clinger semantics, Hewitt later papers." actors
note "Erlang/OTP: Armstrong thesis, supervision, let it crash" 1 "Armstrong 2003 thesis, Programming Erlang, OTP design principles, supervision trees, links/monitors, hot code load." erlang-otp
note "Akka and Orleans virtual actors" 2 "Akka typed, cluster sharding, persistence; Orleans virtual actors paper (Bernstein et al.), grains, activation, placement." akka-orleans
note "Capabilities: object-capability, E, Mark Miller, Pony" 1 "Miller 2006 thesis Robust Composition, E language, Dennis/Van Horn 1966, KeyKOS, Pony reference capabilities, macaroons, UCAN, SPIFFE as modern relatives." capabilities
note "Time and consensus: Lamport clocks, Paxos, Raft, FLP" 1 "Lamport 1978, Paxos Made Simple, Raft paper and thesis, FLP, CAP, vector clocks, leases, failure detectors." consensus
note "CSP and pi-calculus" 2 "Hoare CSP book (free PDF), Milner pi-calculus, session types, Go channels." process-calculi
note "Sagas, event sourcing, CQRS" 1 "Garcia-Molina and Salem 1987, Fowler/Young event sourcing and CQRS, outbox, idempotency." sagas-es-cqrs
note "CRDTs and local-first" 2 "Shapiro et al. 2011, Kleppmann local-first, Automerge." crdts
note "Durable workflows: Temporal, Effect Cluster and Workflow" 1 "Temporal (and Cadence) model, deterministic replay; Effect Cluster entities, sharding, Effect Workflow, activities, durable clock." durable-workflows
note "John De Goes's Shem" 1 "Look it up properly (talks, posts, repo). Coordinate with tooling-platform's code-as-actor/Shem spike in rooms first; share, don't duplicate." shem
note "Multi-agent systems research: BDI, FIPA, contract net, blackboard" 2 "Rao and Georgeff BDI, Wooldridge book, FIPA ACL and contract net (Smith 1980), Hearsay-II blackboard, KQML." mas-research
note "Today's agent frameworks and protocols" 2 "LangGraph, AutoGen, CrewAI, OpenAI Agents SDK, Claude Agent SDK, MCP, A2A, and how each maps to the classics (or doesn't)." agent-frameworks

map=$(tk create "Page: prior-art map" -t task -p 1 --parent "$epic" --tags page -d "site/map.html from notes/*.md. Each entry: what it is, year, what it teaches for agents. Cite." --acceptance "Readable at 390px wide, every entry cited.")
reading=$(tk create "Page: reading list" -t task -p 1 --parent "$epic" --tags page -d "site/reading.html: every important book and paper, why, read-first marker, length, legal source." --acceptance "Readable at 390px, lengths and sources verified.")
table=$(tk create "Page: problem to classic solution table" -t task -p 1 --parent "$epic" --tags page -d "site/mapping.html: Lesse's problems plus Shane's daily ones (HA PMs/leads/workers, rooms, lost messages, steering, stopping) to classic solution and source." --acceptance "Every Lesse problem from notes/lesse.md appears; readable at 390px.")
path=$(tk create "Page: evening learning path" -t task -p 1 --parent "$epic" --tags page -d "site/path.html: ordered evenings, each with what to read or do and what it unlocks." --acceptance "Each step sized for one evening; links to reading list entries.")
shell=$(tk create "Site shell, index and publish script" -t task -p 1 --parent "$epic" --tags page -d "site/index.html linking the four pages, shared inline CSS (light/dark), scripts/publish to ~/tmp/investigations/actor-models/." --acceptance "http://sthdev.chestnut-tegus.ts.net:8790/actor-models/ serves the index; headless screenshot at 390px read.")
report=$(tk create "Report to chief-of-staff" -t chore -p 1 --parent "$epic" -d "PM posts link and a few lines to chief-of-staff.")

tk dep "$table" "$lesse"
for p in "$map" "$reading" "$table" "$path"; do tk dep "$p" "$shell"; done
tk dep "$path" "$reading"
for p in "$map" "$reading" "$table" "$path"; do tk dep "$report" "$p"; done
echo "epic $epic"
