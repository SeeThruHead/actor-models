# Time, consensus and coordination

How a group of processes that can crash, stall or lie agrees on who is in charge, what happened in what order,
and what the shared state is. For agents this covers highly available PMs and leads (leader election), stopping a
stale lead from acting (fencing, leases), the order of messages in rooms (logical clocks), detecting a dead
worker (failure detectors), and trusting agents that may be wrong or lie (Byzantine fault tolerance).

Lengths are PDF page counts checked with `pdfinfo` on the copy linked, unless the note says otherwise.

## Lamport, "Time, Clocks, and the Ordering of Events in a Distributed System" (1978)

- **What it is**: Leslie Lamport, Communications of the ACM 21(7), 1978. Defines "happened before" as the order
  you can actually know from messages, and logical clocks (a counter bumped on every event and carried on every
  message) that give a total order consistent with it. Ends with using that order to build a replicated state
  machine. ([PDF from Lamport's site](https://lamport.azurewebsites.net/pubs/time-clocks.pdf); his
  [writings page](https://lamport.azurewebsites.net/pubs/pubs.html) lists it.)
- **What it teaches for agents**: wall-clock timestamps from different agents cannot order a room's messages;
  only causality can. A message that answers another must carry enough to show it came after. A Lamport counter
  on each room message gives every reader the same total order, and ties broken by agent id make it
  deterministic. The state machine idea at the end is the root of every "replay the log to rebuild the agent"
  design.
- **Key sources**: the paper above. Legal copy: author PDF.
- **Length**: 8 pages.
- **Read first?**: yes, first in this topic.

## Vector clocks: Fidge (1988) and Mattern (1988)

- **What it is**: Colin Fidge, "Timestamps in Message-Passing Systems That Preserve the Partial Ordering",
  Proceedings of the 11th Australian Computer Science Conference, 1988; Friedemann Mattern, "Virtual Time and
  Global States of Distributed Systems", 1988. Found independently: each process keeps one counter per process,
  so you can tell "A caused B" apart from "A and B were concurrent", which a single Lamport counter cannot.
- **What it teaches for agents**: when two agents edit the same plan or answer the same question at the same
  time, a vector clock tells you they were concurrent and need a merge or a decision, rather than letting the
  later timestamp silently win. It is also how CRDTs and Automerge track causality (see `crdts.md`). Cost grows
  with the number of writers, which matters for large agent swarms.
- **Key sources**: [Fidge PDF](https://classpages.cselabs.umn.edu/Spring-2018/csci8980/Papers/Foundations/fidge.pdf)
  (course-page copy, University of Minnesota); [Mattern PDF](https://www.vs.inf.ethz.ch/publ/papers/VirtTimeGlobStates.pdf)
  (ETH Zurich group page).
- **Length**: Fidge 11 pages; Mattern 15 pages.
- **Read first?**: yes, second, after Lamport 1978. Mattern is the easier read.

## Chandy and Lamport, "Distributed Snapshots" (1985)

- **What it is**: K. Mani Chandy and Leslie Lamport, ACM Transactions on Computer Systems, 1985. An algorithm for
  recording a consistent global state of a running system without stopping it, by sending marker messages along
  every channel. Used to detect stable properties such as deadlock or termination.
  ([PDF](https://lamport.azurewebsites.net/pubs/chandy.pdf))
- **What it teaches for agents**: "is the team done?" and "are these agents deadlocked waiting on each other?"
  are global questions that no single agent can answer by looking at itself. A snapshot that includes messages
  in flight is how you answer them, and how you checkpoint a whole team so it can be restarted from a consistent
  point rather than from each agent's private, mutually inconsistent memory.
- **Key sources**: the paper above. Legal copy: author PDF.
- **Length**: 13 pages.
- **Read first?**: no, after the clocks papers.

## Fischer, Lynch and Paterson, "Impossibility of Distributed Consensus with One Faulty Process" (FLP, 1985)

- **What it is**: Michael Fischer, Nancy Lynch, Michael Paterson, Journal of the ACM, 1985. Proves that in an
  asynchronous system (no bound on message delay) no deterministic protocol can guarantee consensus if even one
  process may crash. ([PDF from MIT's TDS group](https://groups.csail.mit.edu/tds/papers/Lynch/jacm85.pdf))
- **What it teaches for agents**: you cannot tell a slow agent from a dead one. An LLM worker thinking for four
  minutes and a crashed worker look the same from outside. Every real system escapes FLP with timeouts,
  randomness or failure detectors, which means it can sometimes wrongly decide an agent is dead. Design for that
  (fencing, below) instead of hoping timeouts are right.
- **Key sources**: the paper above. Legal copy: MIT group page.
- **Length**: 9 pages.
- **Read first?**: yes for the result, the proof is optional. Read after Lamport 1978.

## Paxos: "The Part-Time Parliament" (1998) and "Paxos Made Simple" (2001)

- **What it is**: Leslie Lamport. The Part-Time Parliament (ACM Transactions on Computer Systems, 1998) presents
  the Paxos consensus algorithm as a story about a Greek parliament. Paxos Made Simple (dated 1 November 2001 on
  the PDF) restates it plainly: proposers, acceptors and learners agree on one value as long as a majority is up,
  and numbered ballots stop an old proposer from overriding a newer one.
  ([Part-Time Parliament PDF](https://lamport.azurewebsites.net/pubs/lamport-paxos.pdf),
  [Paxos Made Simple PDF](https://lamport.azurewebsites.net/pubs/paxos-simple.pdf))
- **What it teaches for agents**: the ballot number is the key idea. Any decision a PM or lead makes should carry
  the "term" under which it was made, and the rest of the team should ignore decisions from an older term. A
  majority quorum means two halves of a split team can never both believe they decided.
- **Key sources**: both PDFs above (author's site). Also Chandra, Griesemer and Redstone, "Paxos Made Live: An
  Engineering Perspective" (PODC 2007), Google's account of what it took to run Paxos in Chubby
  ([course-page PDF](https://www.cs.utexas.edu/users/lorenzo/corsi/cs380d/papers/paper2-1.pdf), University of
  Texas).
- **Length**: Part-Time Parliament 33 pages; Paxos Made Simple 14 pages; Paxos Made Live 16 pages.
- **Read first?**: Paxos Made Simple yes, after Raft. The Part-Time Parliament is optional history. Paxos Made
  Live is the best "what goes wrong in practice" paper.

## Viewstamped Replication (1988, revisited 2012)

- **What it is**: Brian Oki and Barbara Liskov, "Viewstamped Replication: A New Primary Copy Method to Support
  Highly-Available Distributed Systems", PODC 1988; Barbara Liskov and James Cowling, "Viewstamped Replication
  Revisited", MIT technical report, 2012. A primary replicates operations to backups; when the primary fails the
  group runs a view change to install a new one. Developed at the same time as Paxos and very close to Raft.
- **What it teaches for agents**: this is literally the "highly available PM" design: one primary agent, hot
  standbys that have seen every operation, and a numbered view so everyone knows which primary is current. The
  2012 paper also covers reconfiguration (adding and removing replicas), which maps to swapping agents in and out
  of a team without losing state.
- **Key sources**: canonical copies are on MIT's PMG site (`pmg.csail.mit.edu/papers/vr.pdf`,
  `pmg.csail.mit.edu/papers/vr-revisited.pdf`), which refused connections when checked. Mirrors that worked:
  [1988 paper](https://www.cs.princeton.edu/courses/archive/fall11/cos518/papers/viewstamped.pdf) (Princeton
  course page), [2012 paper](https://sands.kaust.edu.sa/classes/CS240/F21/papers/vr-revisited.pdf) (KAUST course
  page).
- **Length**: 1988 paper 10 pages; 2012 paper 14 pages.
- **Read first?**: the 2012 paper is a good alternative to Raft. Optional if you read Raft.

## Raft: the paper (2014) and Ongaro's thesis (2014)

- **What it is**: Diego Ongaro and John Ousterhout, "In Search of an Understandable Consensus Algorithm" (USENIX
  ATC 2014), and Ongaro's Stanford PhD thesis "Consensus: Bridging Theory and Practice". Raft splits consensus
  into leader election, log replication and safety, and was designed to be understood; the paper reports a user
  study with 43 students. ([Raft site](https://raft.github.io/), [paper PDF](https://raft.github.io/raft.pdf),
  [thesis PDF](https://web.stanford.edu/~ouster/cgi-bin/papers/OngaroPhD.pdf))
- **What it teaches for agents**:
  - Terms (section 5.1): a number that only goes up, one leader per term at most. A lead agent that wakes up and
    sees a higher term steps down at once.
  - Leader election with randomized timeouts (section 5.2): standby PMs wait a random time before claiming
    leadership, which avoids two standbys splitting the vote forever.
  - Log replication and safety (5.3, 5.4): an instruction is committed only once a majority holds it, and a new
    leader must already have every committed entry. For agents: a lead that took over must not have missed
    decisions its predecessor made.
  - Client interaction (section 8): clients tag each command with a serial number so a retried command is
    applied once. This is the classic answer to duplicated messages in rooms.
  - Membership changes (section 6) and log compaction (section 7): adding agents to a team and summarizing a long
    history without losing state.
- **Key sources**: the paper and thesis above, both from the authors. The Raft site links visualizations and many
  implementations.
- **Length**: paper 18 pages; thesis 258 pages.
- **Read first?**: yes. Read the Raft paper right after Lamport 1978 and FLP; it is the most useful single paper
  here. The thesis is reference material (chapters on membership, compaction and client interaction).

## Chandra and Toueg, "Unreliable Failure Detectors for Reliable Distributed Systems" (1996)

- **What it is**: Tushar Chandra and Sam Toueg, Journal of the ACM 43(2), 1996. Models a failure detector as a
  module that can be wrong (suspect live processes, miss dead ones), classifies detectors by how wrong they may
  be, and shows which classes are enough to solve consensus despite FLP.
  ([course-page PDF](https://www.cs.utexas.edu/~lorenzo/corsi/cs380d/papers/p225-chandra.pdf), University of Texas;
  the ACM page is [here](https://dl.acm.org/doi/10.1145/226643.226647))
- **What it teaches for agents**: "is this worker alive?" is an oracle that will sometimes lie, and you should
  name how it can be wrong. Heartbeats from an agent's harness are a failure detector; an agent busy in a long
  tool call is a false suspicion. The algorithms here are built to stay correct when suspicions are wrong, which
  is the property an agent supervisor needs.
- **Key sources**: the paper above.
- **Length**: 43 pages.
- **Read first?**: no. Read after Raft, for depth on liveness and supervision.

## Gray and Cheriton, "Leases" (1989)

- **What it is**: Cary Gray and David Cheriton, "Leases: An Efficient Fault-Tolerant Mechanism for Distributed
  File Cache Consistency", SOSP 1989. A lease is a right granted for a fixed time; when it runs out the holder must
  stop acting, so a crashed or cut-off holder blocks others for at most the lease term. It assumes clocks drift
  by a bounded amount.
- **What it teaches for agents**: give a lead or worker its authority for a bounded time ("you own this ticket
  for 10 minutes, renew it or lose it") instead of forever. A crashed lead then frees its work automatically. The
  catch, covered under fencing below, is that a holder paused past its lease (a long LLM call, a laptop asleep)
  may still believe it holds it.
- **Key sources**: [PDF](https://web.eecs.umich.edu/~mosharaf/Readings/Leases.pdf) (University of Michigan course
  page). The ACM page could not be read (Cloudflare check).
- **Length**: 9 pages.
- **Read first?**: yes, short. Read together with Kleppmann's fencing post.

## Fencing tokens: Kleppmann, "How to do distributed locking" (2016), and Chubby sequencers

- **What it is**: Martin Kleppmann's blog post (8 February 2016) critiquing Redis's Redlock. A lock or lease alone
  is unsafe because a client can pause (garbage collection, network delay) past its expiry and then act. The fix
  is a fencing token: a number that increases with every grant, sent with every write, and the resource rejects
  any write carrying a lower number than one it has seen.
  ([post](https://martin.kleppmann.com/2016/02/08/how-to-do-distributed-locking.html)) Chubby's "sequencer"
  (section 2.4 of the Chubby paper, below) is the same idea: an opaque string describing the lock state that
  servers check before acting.
- **What it teaches for agents**: this is the direct answer to "a stale lead must not be able to act". Every
  instruction a lead sends, and every write a worker makes on its behalf, carries the lead's term or lease number;
  the ticket store, git branch or room refuses anything older than the newest it has seen. Without this, a lead
  that was replaced while paused can wake up and overwrite its successor's decisions.
- **Key sources**: the post above (free); Chubby paper section 2.4 "Locks and sequencers"; DDIA 1st edition,
  chapter 8 ("The Trouble with Distributed Systems"), which covers fencing.
- **Read first?**: yes, right after Raft. Short and directly applicable.

## CAP: Brewer (2000, 2012) and Gilbert and Lynch (2002)

- **What it is**: Eric Brewer's PODC 2000 keynote "Towards Robust Distributed Systems" stated the CAP conjecture:
  during a network partition a system must choose between consistency and availability. Seth Gilbert and Nancy
  Lynch proved a formal version in "Brewer's Conjecture and the Feasibility of Consistent, Available,
  Partition-Tolerant Web Services" (SIGACT News, 2002). Brewer's "CAP Twelve Years Later: How the 'Rules' Have
  Changed" (IEEE Computer 2012, republished on InfoQ 30 May 2012) says the choice is made per operation and only
  during a partition. Kleppmann's "Please stop calling databases CP or AP" (11 May 2015) argues the labels mislead.
- **What it teaches for agents**: when the room server or the PM is unreachable, each agent must choose: stop and
  wait (consistent) or keep working on its own view (available) and reconcile later. Make that choice per kind of
  action: merging notes can stay available (CRDTs), but claiming a ticket or pushing to main should wait for the
  authority.
- **Key sources**: [Brewer keynote slides PDF](https://people.eecs.berkeley.edu/~brewer/cs262b-2004/PODC-keynote.pdf)
  (Brewer's Berkeley course page); the 2002 proof is in SIGACT News (no free copy checked); Gilbert and Lynch's
  later "Perspectives on the CAP Theorem" ([PDF from MIT's TDS group](https://groups.csail.mit.edu/tds/papers/Gilbert/Brewer2.pdf))
  restates the result and its trade-offs; [CAP Twelve Years Later on InfoQ](https://www.infoq.com/articles/cap-twelve-years-later-how-the-rules-have-changed/);
  [Kleppmann post](https://martin.kleppmann.com/2015/05/11/please-stop-calling-databases-cp-or-ap.html).
- **Length**: keynote 12 slides-pages; "Perspectives on the CAP Theorem" 10 pages; InfoQ lists the 2012 article as a 28-minute
  read.
- **Read first?**: read "CAP Twelve Years Later" and Kleppmann's post; skip the proof unless curious.

## Chubby (2006) and ZooKeeper (2010)

- **What it is**: Mike Burrows, "The Chubby lock service for loosely-coupled distributed systems" (OSDI 2006), a
  Paxos-backed lock and small-file service Google uses for leader election. Hunt, Konar, Junqueira and Reed,
  "ZooKeeper: Wait-free Coordination for Internet-scale Systems" (USENIX ATC 2010), an open coordination kernel
  with ephemeral nodes (deleted when the session dies), sequential nodes and watches, from which leader election,
  locks and group membership are built as recipes.
- **What it teaches for agents**: do not make every agent run consensus. Run one small, highly available
  coordination service and let agents use it for "who is the lead", "who holds this ticket" and "who is alive".
  Ephemeral nodes map to agent presence; sequential nodes to fair queues of standbys; watches to "tell me when the
  lead changes". Chubby's lock-delay and sequencers show the failure cases you will hit.
- **Key sources**: [Chubby on Google Research](https://research.google/pubs/the-chubby-lock-service-for-loosely-coupled-distributed-systems/)
  and [PDF](https://static.googleusercontent.com/media/research.google.com/en//archive/chubby-osdi06.pdf);
  [ZooKeeper on USENIX](https://www.usenix.org/conference/usenix-atc-10/zookeeper-wait-free-coordination-internet-scale-systems)
  (open access) and [PDF](https://www.usenix.org/legacy/event/atc10/tech/full_papers/Hunt.pdf).
- **Length**: Chubby 16 pages; ZooKeeper 14 pages.
- **Read first?**: yes, after Raft and fencing. These are the closest existing designs to an agent coordination
  service.

## Byzantine generals (1982) and PBFT (1999)

- **What it is**: Lamport, Shostak and Pease, "The Byzantine Generals Problem" (ACM TOPLAS 4(3), 1982, pages
  382-401): agreement when some participants send conflicting or false messages; with plain oral messages it
  needs more than two thirds of participants honest. Castro and Liskov, "Practical Byzantine Fault Tolerance"
  (OSDI 1999), made it fast enough to use, with 3f+1 replicas tolerating f faulty ones; a longer version with
  proactive recovery is in ACM TOCS 20(4), 2002.
- **What it teaches for agents**: crash faults assume an agent is either right or silent. LLM agents can be
  confidently wrong, hallucinate that work was done, or be prompt-injected into lying, which is closer to a
  Byzantine fault. The lessons: do not trust a single agent's report for an important decision; get independent
  agreement from several, signed so reports can't be forged; and know the price (3f+1) of tolerating f liars.
- **Key sources**: [Byzantine Generals PDF](https://lamport.azurewebsites.net/pubs/byz.pdf) (author's site; the
  [ACM page](https://dl.acm.org/doi/10.1145/357172.357176) marks it open access);
  [PBFT PDF](https://css.csail.mit.edu/6.824/2014/papers/castro-practicalbft.pdf) (MIT 6.824 course page);
  [PBFT and proactive recovery on ACM](https://dl.acm.org/doi/10.1145/571637.571640) (marked free access).
- **Length**: Byzantine Generals 20 pages; PBFT 14 pages.
- **Read first?**: Byzantine Generals yes (sections on oral and signed messages). PBFT optional.

## TLA+ and "Specifying Systems" (2002)

- **What it is**: Leslie Lamport's specification language for concurrent and distributed systems, with the TLC
  model checker. "Specifying Systems: The TLA+ Language and Tools for Hardware and Software Engineers" (Addison
  Wesley, 2002) may be downloaded for personal use from Lamport's site.
  ([TLA+ home](https://lamport.azurewebsites.net/tla/tla.html), [book page](https://lamport.azurewebsites.net/tla/book.html),
  [book PDF](https://lamport.azurewebsites.net/tla/book-02-08-08.pdf))
- **What it teaches for agents**: agent coordination rules (handoff, claim, step-down, retry) are exactly the kind
  of protocol where intuition fails. Write the handoff between PM and standby as a TLA+ spec and let TLC search
  every interleaving for a state where two leads act or a message is lost. Raft and Paxos both have published
  TLA+ specs to copy from.
- **Key sources**: the pages above.
- **Length**: the book page says 364 pages including a 17-page index, and that most people need only Part I
  (the first seven chapters, 83 pages). The PDF has 382 pages with front matter.
- **Read first?**: Part I yes, once the algorithms above make sense.

## Books

### Kleppmann (and Riccomini), "Designing Data-Intensive Applications"

- **What it is**: the first edition by Martin Kleppmann (O'Reilly, 2017) and a second edition by Martin
  Kleppmann and Chris Riccomini (O'Reilly, February 2026). The best practical book on replication, ordering,
  consensus and their failure modes. ([book site](https://dataintensive.net/),
  [2nd edition on O'Reilly](https://www.oreilly.com/library/view/designing-data-intensive-applications/9781098119058/))
- **What it teaches for agents**: the whole topic in engineering terms: leader-based replication, replication
  lag, "the trouble with distributed systems" (unreliable networks and clocks, process pauses, fencing tokens),
  linearizability, ordering and consensus.
- **Key sources**: in the 1st edition, chapters 5 (Replication), 8 (The Trouble with Distributed Systems) and 9
  (Consistency and Consensus). Chapter numbers in the 2nd edition were not checked. Legal copy: buy, library, or
  O'Reilly Learning.
- **Length**: O'Reilly lists the 2nd edition at 672 pages.
- **Read first?**: yes, chapters 8 and 9 alongside the papers. The single best book here for Shane.

### Van Steen and Tanenbaum, "Distributed Systems", 4th edition

- **What it is**: Maarten van Steen and Andrew Tanenbaum, distributed-systems.net, 2023; version 4.03 released
  January 2025. A full textbook with chapters on coordination (clocks, election, mutual exclusion) and fault
  tolerance (consensus, reliable group communication).
- **What it teaches for agents**: a gentler, broader textbook path through clocks, election algorithms and
  reliable multicast than the papers.
- **Key sources**: [book page](https://www.distributed-systems.net/index.php/books/ds4/). The authors offer a free
  personalized digital copy; a printed copy costs about $40 on Amazon per the same page.
- **Read first?**: optional; use it as the textbook if the papers feel too dense.

### Lynch, "Distributed Algorithms" (1996)

- **What it is**: Nancy Lynch, Morgan Kaufmann, 1996. The rigorous graduate text, organised by timing model
  (synchronous, asynchronous, partially synchronous) and communication (shared memory, message passing), with
  impossibility results.
- **What it teaches for agents**: the precise statements behind FLP, leader election and consensus, for when you
  need to know exactly what a timeout-based design can and cannot guarantee.
- **Key sources**: [MIT book page](https://groups.csail.mit.edu/tds/distalgs.html);
  [Elsevier](https://shop.elsevier.com/books/distributed-algorithms/lynch/978-1-55860-348-6). Legal copy: buy, or
  borrow (the Internet Archive lists a lending copy at archive.org/details/distributedalgor0000lync).
- **Read first?**: no. Reference only.

## Reading order

1. Lamport 1978, "Time, Clocks".
2. Mattern (or Fidge) on vector clocks.
3. FLP, for the result.
4. Raft paper.
5. Kleppmann, "How to do distributed locking", with Gray and Cheriton's leases.
6. DDIA chapters 8 and 9 (1st edition numbering).
7. Chubby, then ZooKeeper.
8. Paxos Made Simple, then Paxos Made Live.
9. CAP Twelve Years Later and "Please stop calling databases CP or AP".
10. Byzantine Generals.
11. Chandy-Lamport snapshots.
12. Chandra and Toueg on failure detectors.
13. Specifying Systems, Part I, and write a TLA+ spec of an agent handoff.
14. Reference: Viewstamped Replication Revisited, Ongaro's thesis, van Steen and Tanenbaum, Lynch.

## Problems this answers

- Highly available PM or lead: Raft leader election and terms; Viewstamped Replication views; Chubby or
  ZooKeeper as the election service.
- A stale lead must not act: fencing tokens (Kleppmann), Chubby sequencers, Raft terms, Paxos ballot numbers.
- A crashed lead must not hold work forever: leases (Gray and Cheriton), ZooKeeper ephemeral nodes.
- Telling a slow agent from a dead one: FLP (you can't, in general), Chandra and Toueg failure detectors.
- Ordering of messages in rooms: Lamport clocks for a total order, vector clocks to detect concurrent messages.
- Duplicated messages and retries: Raft client serial numbers (section 8).
- Lost decisions when a lead is replaced: Raft log safety (a new leader has every committed entry).
- Is the team done, or deadlocked: Chandy-Lamport snapshots.
- Agents that are wrong or lie: Byzantine generals, PBFT.
- Room server unreachable, keep working or wait: CAP, per operation.
- Checking a coordination protocol before building it: TLA+.

## Sources checked

- https://lamport.azurewebsites.net/pubs/pubs.html
- https://lamport.azurewebsites.net/pubs/time-clocks.pdf
- https://lamport.azurewebsites.net/pubs/lamport-paxos.pdf
- https://lamport.azurewebsites.net/pubs/paxos-simple.pdf
- https://lamport.azurewebsites.net/pubs/chandy.pdf
- https://lamport.azurewebsites.net/pubs/byz.pdf
- https://lamport.azurewebsites.net/tla/tla.html
- https://lamport.azurewebsites.net/tla/book.html
- https://lamport.azurewebsites.net/tla/book-02-08-08.pdf
- https://raft.github.io/
- https://raft.github.io/raft.pdf
- https://web.stanford.edu/~ouster/cgi-bin/papers/OngaroPhD.pdf
- https://groups.csail.mit.edu/tds/papers/Lynch/jacm85.pdf
- https://classpages.cselabs.umn.edu/Spring-2018/csci8980/Papers/Foundations/fidge.pdf
- https://www.vs.inf.ethz.ch/publ/papers/VirtTimeGlobStates.pdf
- https://www.cs.princeton.edu/courses/archive/fall11/cos518/papers/viewstamped.pdf
- https://sands.kaust.edu.sa/classes/CS240/F21/papers/vr-revisited.pdf
- https://pmg.csail.mit.edu/papers/vr.pdf (connection refused)
- https://pmg.csail.mit.edu/papers/vr-revisited.pdf (connection refused)
- https://pmg.csail.mit.edu/papers/osdi99.pdf (connection refused)
- https://css.csail.mit.edu/6.824/2014/papers/castro-practicalbft.pdf
- https://www.cs.utexas.edu/~lorenzo/corsi/cs380d/papers/p225-chandra.pdf
- https://www.cs.utexas.edu/users/lorenzo/corsi/cs380d/papers/paper2-1.pdf
- https://web.eecs.umich.edu/~mosharaf/Readings/Leases.pdf
- https://martin.kleppmann.com/2016/02/08/how-to-do-distributed-locking.html
- https://martin.kleppmann.com/2015/05/11/please-stop-calling-databases-cp-or-ap.html
- https://www.infoq.com/articles/cap-twelve-years-later-how-the-rules-have-changed/
- https://people.eecs.berkeley.edu/~brewer/cs262b-2004/PODC-keynote.pdf
- https://groups.csail.mit.edu/tds/papers/Gilbert/Brewer2.pdf
- https://research.google/pubs/the-chubby-lock-service-for-loosely-coupled-distributed-systems/
- https://static.googleusercontent.com/media/research.google.com/en//archive/chubby-osdi06.pdf
- https://www.usenix.org/conference/usenix-atc-10/zookeeper-wait-free-coordination-internet-scale-systems
- https://www.usenix.org/legacy/event/atc10/tech/full_papers/Hunt.pdf
- https://dl.acm.org/doi/10.1145/357172.357176
- https://dl.acm.org/doi/10.1145/571637.571640
- https://dl.acm.org/doi/10.1145/226643.226647 (Cloudflare check, not read)
- https://dataintensive.net/
- https://www.oreilly.com/library/view/designing-data-intensive-applications/9781098119058/
- https://www.distributed-systems.net/index.php/books/ds4/
- https://groups.csail.mit.edu/tds/distalgs.html
- https://shop.elsevier.com/books/distributed-algorithms/lynch/978-1-55860-348-6
