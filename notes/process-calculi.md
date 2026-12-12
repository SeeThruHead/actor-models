# Process calculi and typed protocols

Mathematical models of processes that talk over channels, and the type systems built on them that check a
protocol is followed. For agents this is about describing a conversation between agents (PM asks, lead
answers, worker reports) precisely enough to check it: no agent waits forever for a reply that never comes, no
agent sends a message the other side does not expect, and a team's protocol can be written once and split into
each agent's part.

Lengths are PDF page counts checked with `pdfinfo` on the copy linked, unless the note says otherwise.

## Hoare, "Communicating Sequential Processes" (paper 1978, book 1985)

- **What it is**: C. A. R. Hoare. The 1978 paper (Communications of the ACM 21(8)) proposes input and output as
  basic programming primitives and parallel composition of sequential processes that communicate by synchronous
  message passing. The 1985 book (Prentice Hall International) turns this into an algebra of processes with
  traces, refusals and deadlock, and laws for reasoning about them.
- **What it teaches for agents**: a process is described entirely by the events it will take part in, so an
  agent's contract is "the messages it will accept and send, in what order". CSP gives you deadlock as a precise
  property: a state where every agent is waiting for an event nobody will offer. Two agents each waiting for the
  other to speak first is a CSP deadlock, and it can be found mechanically (see FDR below) before you run them.
  Synchronous rendezvous is also a useful contrast with the asynchronous mailboxes of actors and rooms.
- **Key sources**: the 1985 book is free for non-commercial use in an electronic edition dated 21 June 2004,
  edited by Jim Davies. The usual address `usingcsp.com` did not resolve when checked; a copy is on Oxford's site:
  [hoarebook.pdf](https://www.cs.ox.ac.uk/ucs/hoarebook.pdf). Its licence page says it "may be copied, printed,
  and distributed free of charge", with conditions (no commercial gain, no modification). 1978 paper:
  [PDF](https://www.cs.cmu.edu/~crary/819-f09/Hoare78.pdf) (Carnegie Mellon course page).
- **Length**: 1978 paper 12 pages; book PDF 260 pages.
- **Read first?**: yes. The 1978 paper first in this topic, then book chapters 1 to 3.

## Roscoe, "The Theory and Practice of Concurrency" (1997) and the FDR refinement checker

- **What it is**: A. W. Roscoe, Prentice Hall 1997, revised to 2005. The standard modern CSP textbook, including
  how to model and check systems with the FDR tool. FDR4 checks CSPM (CSP plus a functional language) for
  deadlock, livelock and refinement.
- **What it teaches for agents**: the practical route from "here is our agent handoff protocol" to "a tool has
  checked every interleaving for deadlock and livelock". Refinement ("the implementation does nothing the spec
  forbids") is the right notion for checking a real agent against its protocol.
- **Key sources**: [book PDF from Roscoe's Oxford page](https://www.cs.ox.ac.uk/people/bill.roscoe/publications/68b.pdf),
  which says it is made available for personal reference only; [FDR4](https://cocotec.io/fdr/) (current release
  4.2.7 when checked).
- **Length**: book PDF 605 pages.
- **Read first?**: no. Reference, and for when you want to model-check a protocol in CSP rather than TLA+.

## Milner, CCS (1980)

- **What it is**: Robin Milner, "A Calculus of Communicating Systems", Lecture Notes in Computer Science 92,
  Springer, 1980. A process calculus with a small set of operators and bisimulation: two processes are equal if
  each can match the other's every step.
- **What it teaches for agents**: bisimulation is a precise answer to "can I swap this agent for that one without
  anyone noticing?". If a replacement worker is bisimilar to the old one on the messages the team sees, the swap
  is safe. CCS is also the base the pi-calculus extends.
- **Key sources**: [Springer page](https://link.springer.com/book/10.1007/3-540-10235-3) (subscription; library).
- **Read first?**: no. Read about it through Milner's 1999 book instead.

## The pi-calculus: Milner, Parrow and Walker (1989/1992) and Milner's book (1999)

- **What it is**: Robin Milner, Joachim Parrow and David Walker, "A Calculus of Mobile Processes", Edinburgh LFCS
  report ECS-LFCS-89-85 (1989), later in Information and Computation (1992). It extends CCS so that channel names
  can be sent over channels, which lets the shape of the network change as it runs. Milner's "Communicating and
  Mobile Systems: the Pi-Calculus" (Cambridge University Press, 1999) is the textbook.
- **What it teaches for agents**: in the pi-calculus, passing a channel is passing a capability. A PM that hands a
  worker a private reply channel has given that worker, and only that worker, the right to answer. This is the
  formal model for delegating authority by handing over a reference (see capability notes), for spawning a
  sub-agent with its own private line back, and for rooms whose membership changes at run time.
- **Key sources**: [LFCS report page](https://www.lfcs.inf.ed.ac.uk/reports/89/ECS-LFCS-89-85/) (Edinburgh, free);
  Milner 1999, Cambridge University Press, ISBN 978-0-521-65869-0 (buy or library; the Cambridge page could not
  be read through a Cloudflare check, details from the [ACM Turing Award bibliography](https://amturing.acm.org/bib/milner_1569367.cfm)
  search result and DBLP).
- **Read first?**: yes, Milner's 1999 book, after the CSP paper. It is short and readable.

## Session types: Honda (1993) and Honda, Vasconcelos and Kubo (1998)

- **What it is**: Kohei Honda, "Types for dyadic interaction", CONCUR 1993 (LNCS 715), and Kohei Honda, Vasco
  Vasconcelos and Makoto Kubo, "Language primitives and type discipline for structured communication-based
  programming", ESOP 1998 (LNCS 1381). A session type describes a whole two-party conversation: send a string,
  then receive either "ok" with a number or "error", then end. The two ends must have dual types, so a
  well-typed program cannot send the wrong message or wait for one that will never come.
- **What it teaches for agents**: an agent-to-agent protocol can be a type, not a prose prompt. "Lead sends task;
  worker replies accepted or declined; if accepted, worker sends progress zero or more times then done or failed"
  is a session type, and both sides can be checked against it. Duality catches the classic bug where both sides
  wait for the other to speak.
- **Key sources**: [Honda 1993 on Springer](https://link.springer.com/chapter/10.1007/3-540-57208-2_35);
  [HVK 1998 on Springer](https://link.springer.com/chapter/10.1007/BFb0053567) (both subscription; library).
- **Read first?**: no, read the gentle introduction below first.

## Multiparty session types: Honda, Yoshida and Carbone (2008, 2016)

- **What it is**: Kohei Honda, Nobuko Yoshida and Marco Carbone, "Multiparty Asynchronous Session Types", POPL
  2008; journal version in the Journal of the ACM, 2016. Extends session types to many parties: you write one
  global type for the whole conversation, project it onto a local type for each participant, and each
  participant checked against its local type makes the whole system free of communication errors and deadlock.
  It works with asynchronous (buffered) messages. Scribble is the protocol language that came out of this work.
- **What it teaches for agents**: this is the closest existing theory to "typed protocols between agents". Write
  the PM, lead and worker conversation once as a global protocol, generate each agent's part, and check (or
  monitor at run time) that each agent sticks to its part. Asynchrony matches rooms and mailboxes. Runtime
  monitoring matters for LLM agents, whose output can't be type-checked ahead of time but can be checked message
  by message.
- **Key sources**: [POPL 2008 PDF](https://www.doc.ic.ac.uk/~yoshida/multiparty/multiparty.pdf) (Yoshida's
  Imperial page); [JACM 2016 on ACM](https://dl.acm.org/doi/10.1145/2827695) (could not be read, Cloudflare
  check); Nobuko Yoshida and Lorenzo Gheri, "A Very Gentle Introduction to Multiparty Session Types"
  ([PDF](https://mrg.cs.ox.ac.uk/publications/a-very-gentle-introduction-to-multiparty-session-types/corrected.pdf),
  Oxford group page), which says the theory grew out of the Scribble protocol language;
  [Scribble overview on PLS Lab](https://www.pls-lab.org/scribble-mpsts) (scribble.org could not be loaded).
- **Length**: POPL 2008 paper 12 pages; gentle introduction 22 pages.
- **Read first?**: yes, the gentle introduction, right after the CSP paper. The POPL paper is optional.

## Choreographies: Carbone and Montesi (2013), Montesi's book (2023), Choral

- **What it is**: choreographic programming writes a multi-party protocol as one program ("Alice sends the order
  to Bob; Bob sends the invoice to Alice") and compiles it into one program per role, so the parts can't
  disagree. Marco Carbone and Fabrizio Montesi, "Deadlock-freedom-by-design: multiparty asynchronous global
  programming", POPL 2013 (pages 263-274 per DBLP); Fabrizio Montesi, "Introduction to Choreographies",
  Cambridge University Press, May 2023; Choral, a choreographic language on the JVM.
- **What it teaches for agents**: instead of prompting each agent separately and hoping they fit, describe the
  team's workflow once and derive each agent's role from it. Deadlock freedom comes from the construction, not
  from testing. Montesi's "knowledge of choice" principle (every party affected by a branch must be told which
  branch was taken) is a concrete rule for steering: when a PM changes plan, everyone whose next step depends on
  it must be told.
- **Key sources**: [Montesi's book page](https://www.fabriziomontesi.com/introduction-to-choreographies/) (buy,
  Cambridge Core institutional access, or library); [Choral](https://www.choral-lang.org/); POPL 2013 paper on
  [ACM](https://dl.acm.org/doi/abs/10.1145/2480359.2429101).
- **Length**: the University of Southern Denmark research portal lists the book at 253 pages (search result, not
  opened).
- **Read first?**: Montesi's book yes, after multiparty session types, if typed protocols are the direction.

## Go channels and "share memory by communicating"

- **What it is**: Go's goroutines and channels are a practical descendant of CSP. The Go blog's "Share Memory By
  Communicating" (Andrew Gerrand, 13 July 2010) and the Concurrency section of Effective Go give the rule "do not
  communicate by sharing memory; instead, share memory by communicating". Rob Pike's talks "Concurrency is not
  Parallelism" (Go blog post, 16 January 2013) and "Go Concurrency Patterns" (Google I/O, June 2012) show
  patterns: generators, fan-in, select with timeouts, quit channels.
- **What it teaches for agents**: the everyday version of the theory. Give each piece of state one owner and send
  it messages instead of letting agents edit shared files. `select` with a timeout is the pattern for "wait for
  the worker, give up after N minutes"; a quit channel is the pattern for stopping an agent cleanly; fan-in is
  merging many workers' reports into one stream for the lead.
- **Key sources**: [Share Memory By Communicating](https://go.dev/blog/codelab-share);
  [Effective Go](https://go.dev/doc/effective_go); [Concurrency is not parallelism](https://go.dev/blog/waza-talk);
  [Go Concurrency Patterns slides](https://go.dev/talks/2012/concurrency.slide). All free.
- **Read first?**: yes, Pike's "Go Concurrency Patterns" is a good hands-on start before the theory.

## Reading order

1. Pike, "Go Concurrency Patterns", and "Share Memory By Communicating".
2. Hoare 1978 CSP paper.
3. Hoare's CSP book, chapters 1 to 3.
4. Milner, "Communicating and Mobile Systems: the Pi-Calculus".
5. Yoshida and Gheri, "A Very Gentle Introduction to Multiparty Session Types".
6. Honda, Yoshida and Carbone, POPL 2008 (optional).
7. Montesi, "Introduction to Choreographies".
8. Reference: Roscoe and FDR4 for model checking; Milner's CCS; Honda 1993 and HVK 1998 for history.

## Problems this answers

- Typing the protocol between agents: session types; multiparty session types for PM, lead and worker.
- Two agents each waiting for the other: CSP deadlock, checked with FDR; duality in session types.
- Writing a team workflow once and deriving each agent's role: choreographies, MPST projection.
- Steering a team mid-task: choreographies' knowledge of choice (tell everyone whose next step depends on the
  change).
- Delegating authority to a sub-agent by handing it a reply channel: pi-calculus name passing.
- Swapping one agent for another safely: bisimulation (CCS), refinement (CSP).
- Checking an LLM agent whose output can't be type-checked ahead of time: run-time monitoring of each message
  against its MPST local type.
- Stopping an agent and timeouts on replies: Go quit channels and `select` with a timeout.

## Sources checked

- https://www.cs.ox.ac.uk/ucs/hoarebook.pdf
- http://www.usingcsp.com/ (did not resolve)
- https://www.cs.cmu.edu/~crary/819-f09/Hoare78.pdf
- https://www.cs.ox.ac.uk/people/bill.roscoe/publications/68b.pdf
- https://cocotec.io/fdr/
- https://link.springer.com/book/10.1007/3-540-10235-3
- https://www.lfcs.inf.ed.ac.uk/reports/89/ECS-LFCS-89-85/
- https://link.springer.com/chapter/10.1007/3-540-57208-2_35
- https://link.springer.com/chapter/10.1007/BFb0053567
- https://www.doc.ic.ac.uk/~yoshida/multiparty/multiparty.pdf
- https://mrg.cs.ox.ac.uk/publications/a-very-gentle-introduction-to-multiparty-session-types/corrected.pdf
- https://www.pls-lab.org/scribble-mpsts
- http://www.scribble.org/ (blocked)
- https://dl.acm.org/doi/10.1145/2827695 (Cloudflare check, not read)
- https://www.fabriziomontesi.com/introduction-to-choreographies/
- https://www.choral-lang.org/
- https://go.dev/blog/codelab-share
- https://go.dev/doc/effective_go
- https://go.dev/blog/waza-talk
- https://go.dev/talks/2012/concurrency.slide
