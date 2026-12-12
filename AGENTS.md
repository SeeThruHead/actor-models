# actor-models

Research project for Shane. Thesis: multi-agent coordination is a distributed-systems problem (actors, event
sourcing, consensus, supervision, capabilities), and about 55 years of prior art already answers most of it.
Trigger: Katelyn Lesse's article on infrastructure for multi-agent systems
(x.com/katelyn_lesse/status/2114542280535318557), read via `sth-mcp ingest read_page`.

## Deliverables

1. Prior-art map: each line of work with what it teaches for agents.
2. Reading list: every important book and paper, why it matters, what to read first, length, where to get it legally.
3. Mapping table: Lesse's problems and Shane's daily ones (highly available PMs, leads and workers, rooms, lost
   messages, steering, stopping) to the classic solution for each.
4. Learning path sized for evenings.

## Layout

- `notes/<topic>.md`: research notes, one file per ticket topic. Every claim cites a source (URL, or book and
  chapter). Notes are the source of truth; pages are built from them.
- `site/`: the published pages (self-contained HTML, phone-width first, no external scripts or fonts).
- `scripts/publish`: copies `site/` to `~/tmp/investigations/actor-models/`, served at
  `http://sthdev.chestnut-tegus.ts.net:8790/actor-models/`.
- `.tickets/`: `tk` tickets. Every piece of work is a small ticket.

## Rules

- Follow `~/.claude/CLAUDE.md` (no em dashes, plain English, no hero sections, no fingernail callouts, code blocks
  syntax-highlighted inline).
- Cite sources. Don't state a date, page count or reading time you have not checked.
- Read pages with `sth-mcp ingest read_page`, search with `sth-mcp ingest` search tools.
- Public repo: no secrets, nothing from work.
- Coordination happens in rooms channel `#actor-models-work` (PM `actor-models-pm`, lead `actor-models-lead`).
  tooling-platform runs a related spike on code-as-actor and Shem: share notes, don't duplicate.
