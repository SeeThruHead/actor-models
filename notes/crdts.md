# CRDTs, local-first and coordination-free consistency

Data structures and design principles that let several replicas change shared state independently, without
asking anyone, and still end up the same once they have seen each other's changes. For agents this is about
shared state between agents (a plan, notes, a ticket board, a document) that several agents edit at once, agents
that keep working while cut off, and knowing which operations need a coordinator and which do not.

Lengths are PDF page counts checked with `pdfinfo` on the copy linked, unless the note says otherwise.

## Shapiro, Preguiça, Baquero and Zawirski, "Conflict-free Replicated Data Types" (2011)

- **What it is**: Marc Shapiro, Nuno Preguiça, Carlos Baquero and Marek Zawirski, 2011: the paper at SSS 2011
  and INRIA research report "Conflict-free Replicated Data Types", plus the longer INRIA report "A comprehensive
  study of Convergent and Commutative Replicated Data Types". Defines strong eventual consistency (replicas that
  have received the same updates are in the same state) and two equivalent designs: state-based (merge is a join
  in a semilattice: commutative, associative, idempotent) and operation-based (concurrent operations commute,
  delivered in causal order). The comprehensive study gives a catalogue: counters, registers, sets, graphs,
  sequences.
- **What it teaches for agents**: if shared agent state is built from CRDTs, agents can write without a lock or a
  leader and never conflict, and message duplication or reordering does no harm (idempotent, commutative merge).
  A grow-only set of "facts found", a counter of "tasks done", an observed-remove set of "open questions" can
  all be merged from any number of agents. It also shows what you give up: you get convergence, not invariants
  like "at most one agent owns this ticket", which still needs consensus (see `consensus.md`).
- **Key sources**: [SSS paper / research report on HAL](https://inria.hal.science/inria-00609399);
  [comprehensive study on HAL](https://inria.hal.science/inria-00555588). Both free from INRIA's open archive.
- **Read first?**: yes, the comprehensive study's first sections and catalogue, after the crdt.tech overview.

## Preguiça, "Conflict-free Replicated Data Types: An Overview" (2018), and crdt.tech

- **What it is**: Nuno Preguiça, arXiv 1806.10254, 27 June 2018: a survey of CRDT designs, implementations and
  uses. crdt.tech is a community site with an introduction, a paper
  list and implementations.
- **What it teaches for agents**: the quickest map of which CRDTs exist for which kinds of state, and how real
  systems use them.
- **Key sources**: [arXiv](https://arxiv.org/abs/1806.10254); [crdt.tech](https://crdt.tech/). Free.
- **Length**: 41 pages.
- **Read first?**: yes, crdt.tech's About page first in this topic; the overview as a second pass.

## Almeida, Shoker and Baquero, "Delta State Replicated Data Types" (2016)

- **What it is**: Paulo Sérgio Almeida, Ali Shoker, Carlos Baquero, arXiv 1603.01529, 2016. State-based CRDTs
  ship whole states, operation-based ones need reliable causal delivery; delta CRDTs ship only the small change
  (a delta state) and keep the tolerance of state-based merge to loss, duplication and reordering.
- **What it teaches for agents**: a practical sync design for agents on unreliable links: send small deltas,
  re-send freely, merge idempotently. Lost or repeated room messages stop being a correctness problem for any
  state built this way.
- **Key sources**: [arXiv](https://arxiv.org/abs/1603.01529). Free.
- **Read first?**: no. Read when designing the sync protocol.

## Kleppmann and Beresford, "A Conflict-Free Replicated JSON Datatype" (2016/2017)

- **What it is**: Martin Kleppmann and Alastair Beresford, arXiv 1608.03960 (first version August 2016, revised
  August 2017). A CRDT for arbitrary nested JSON (maps, lists, registers) with defined behaviour for every
  concurrent edit. Kleppmann's later work on Automerge builds on this line of research (see the local-first essay,
  whose prototypes use Automerge).
- **What it teaches for agents**: agent state is usually JSON-shaped (a plan with steps, a ticket with fields). This
  paper shows exactly what happens when two agents edit the same document at once, including the surprising
  cases (one deletes a step another is editing), so you can decide whether that behaviour is acceptable.
- **Key sources**: [arXiv](https://arxiv.org/abs/1608.03960). Free.
- **Length**: 17 pages.
- **Read first?**: yes, after Shapiro.

## Kleppmann, Wiggins, van Hardenberg and McGranaghan, "Local-first software" (2019)

- **What it is**: Martin Kleppmann, Adam Wiggins, Peter van Hardenberg and Mark McGranaghan, Ink & Switch, 2019
  (published at Onward! 2019). Argues for software where the primary copy of the data is on the user's device,
  with sync and collaboration layered on top using CRDTs. Sets out seven ideals for local-first software and
  reports on prototypes built with Automerge.
- **What it teaches for agents**: treat each agent like a local-first client: it keeps its own durable copy of
  its state, works with no connection to the PM or room server, and syncs later without losing anything. That is
  the design that survives agents being suspended for hours, machines sleeping, and the coordinator restarting.
  The paper is also honest about what was hard (performance, history growth, the user experience of conflicts).
- **Key sources**: [essay on Ink & Switch](https://www.inkandswitch.com/local-first/);
  [PDF](https://www.inkandswitch.com/local-first/static/local-first.pdf). Free.
- **Length**: PDF 25 pages.
- **Read first?**: yes, second in this topic after crdt.tech. The most readable piece here.

## Automerge

- **What it is**: an open-source CRDT library and sync engine for JSON-like documents, from the Ink & Switch and
  Kleppmann line of work. Its site describes it as a local-first sync engine that works offline and keeps
  full history.
- **What it teaches for agents**: a ready-made shared document that many agents can edit concurrently with full
  history, so you can see who changed what and merge offline work. A candidate store for shared plans and notes.
- **Key sources**: [automerge.org](https://automerge.org/); [source on GitHub](https://github.com/automerge/automerge).
- **Read first?**: try it after the local-first essay.

## Yjs and YATA (2016)

- **What it is**: Yjs is an open-source CRDT framework for shared types (text, arrays, maps) used in collaborative
  editors. Its algorithm is YATA: Petru Nicolaescu, Kevin Jahns, Michael Derntl and Ralf Klamma, "Near Real-Time
  Peer-to-Peer Shared Editing on Extensible Data Types", ACM GROUP 2016.
- **What it teaches for agents**: the fast, battle-tested option for shared text and lists, with awareness
  (presence) built in: a direct model for several agents and Shane editing the same document or plan live.
- **Key sources**: [Yjs on GitHub](https://github.com/yjs/yjs); [Yjs docs](https://docs.yjs.dev/); YATA on
  [ACM](https://dl.acm.org/doi/10.1145/2957276.2957310) (not opened; a ResearchGate copy would not load).
- **Read first?**: optional, as an alternative to Automerge.

## Kleppmann, "CRDTs: The Hard Parts" (talk, 2020)

- **What it is**: Martin Kleppmann's talk at the Hydra conference, 6 July 2020, with slides and video. Covers
  interleaving anomalies in text CRDTs, moving items in lists and trees, and reducing metadata overhead.
- **What it teaches for agents**: where naive CRDT use goes wrong: two agents inserting text at the same place can
  interleave, and "move this step" is not a delete plus insert. Watch before committing to CRDTs for anything
  richer than sets and counters.
- **Key sources**: [talk page with slides and video](https://martin.kleppmann.com/2020/07/06/crdt-hard-parts-hydra.html).
  Free.
- **Read first?**: yes, after the JSON CRDT paper.

## The CALM theorem and Bloom: Hellerstein (2010), Alvaro et al. (2011), Hellerstein and Alvaro (2019)

- **What it is**: Joseph Hellerstein's "The Declarative Imperative: Experiences and Conjectures in Distributed
  Logic" (ACM SIGMOD Record, 2010) conjectured CALM: Consistency As Logical Monotonicity, a program has a
  consistent, coordination-free distributed implementation exactly when it is monotonic (it only ever adds
  conclusions, never retracts them). Peter Alvaro, Neil Conway, Joseph Hellerstein and William Marczak,
  "Consistency Analysis in Bloom: a CALM and Collected Approach" (CIDR 2011), built Bloom, a language whose
  compiler flags the points where coordination is needed. Hellerstein and Alvaro, "Keeping CALM: When Distributed
  Consistency is Easy" (arXiv 1901.01930, 2019; in Communications of the ACM 2020), is the readable summary.
- **What it teaches for agents**: the rule for which agent actions need a coordinator. Monotonic actions (adding a
  finding, adding a comment, marking a subtask done) can be merged freely from any agent in any order.
  Non-monotonic ones (deciding a task is finished, "no one has claimed this", deleting, choosing one option) need
  coordination: a leader, a lock, or consensus. Sorting each agent action into one of the two classes tells you
  where the PM or lock service is actually needed and where it is just slowing things down.
- **Key sources**: [Keeping CALM on arXiv](https://arxiv.org/abs/1901.01930);
  [Bloom CIDR 2011 PDF](https://www.cidrdb.org/cidr2011/Papers/CIDR11_Paper35.pdf) (CIDR, open);
  [The Declarative Imperative on ACM](https://dl.acm.org/doi/10.1145/1860702.1860704) (page loaded without
  content). bloom-lang.net could not be loaded.
- **Length**: Keeping CALM 9 pages; Bloom paper 12 pages.
- **Read first?**: yes, Keeping CALM, right after the local-first essay. It is the most useful idea in this topic
  for agent design.

## Kleppmann, "Making CRDTs Byzantine Fault Tolerant" (2022)

- **What it is**: Martin Kleppmann, PaPoC 2022. Shows how to make CRDT sync safe when some replicas are malicious,
  using hashes of updates.
- **What it teaches for agents**: shared agent state merged from agents that might be wrong or compromised can
  still converge safely, if updates are content-addressed and signed.
- **Key sources**: [PDF on Kleppmann's site](https://martin.kleppmann.com/papers/bft-crdt-papoc22.pdf) (found in
  search, not opened).
- **Read first?**: no. Read with the Byzantine section of `consensus.md`.

## Reading order

1. crdt.tech, About page.
2. "Local-first software" (Ink & Switch).
3. Hellerstein and Alvaro, "Keeping CALM".
4. Shapiro et al., comprehensive study (introduction and catalogue).
5. Kleppmann and Beresford, JSON CRDT.
6. Kleppmann, "CRDTs: The Hard Parts".
7. Try Automerge or Yjs on a shared agent plan.
8. Reference: Preguiça's overview, delta CRDTs, Bloom CIDR 2011, Byzantine-tolerant CRDTs.

## Problems this answers

- Shared state merging between agents: CRDTs (Shapiro), JSON CRDT, Automerge, Yjs.
- Lost and duplicated messages for shared state: idempotent, commutative merge; delta CRDTs.
- Agents working while cut off from the PM or room server: local-first software.
- Which actions need a PM, lock or consensus and which don't: CALM (monotonic is free, non-monotonic needs
  coordination).
- Two agents editing the same plan at once: JSON CRDT semantics, "CRDTs: The Hard Parts".
- Full history of who changed shared state: Automerge.
- Merging state from agents that may lie: Byzantine-tolerant CRDTs.

## Sources checked

- https://inria.hal.science/inria-00609399
- https://inria.hal.science/inria-00555588
- https://arxiv.org/abs/1806.10254
- https://arxiv.org/pdf/1806.10254
- https://crdt.tech/
- https://arxiv.org/abs/1603.01529
- https://arxiv.org/abs/1608.03960
- https://arxiv.org/pdf/1608.03960
- https://www.inkandswitch.com/local-first/
- https://www.inkandswitch.com/local-first/static/local-first.pdf
- https://automerge.org/
- https://github.com/automerge/automerge
- https://github.com/yjs/yjs
- https://docs.yjs.dev/
- https://martin.kleppmann.com/2020/07/06/crdt-hard-parts-hydra.html
- https://arxiv.org/abs/1901.01930
- https://arxiv.org/pdf/1901.01930
- https://www.cidrdb.org/cidr2011/Papers/CIDR11_Paper35.pdf
- https://dl.acm.org/doi/10.1145/1860702.1860704 (loaded without content)
- http://bloom-lang.net/ (blocked)
- https://www.researchgate.net/publication/310212186 (did not load)
