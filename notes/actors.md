# The actor model: Hewitt, Greif, Baker, Clinger, Agha

The theory under everything else in this project. An actor is a thing with an address that, on receiving a
message, can send messages to addresses it knows, create new actors, and decide how it will handle the next
message (Hewitt, arXiv 1008.1459 v38, first page). That is close to a literal description of an LLM agent with a
mailbox, which is why this line of work matters here.

## Hewitt, Bishop, Steiger 1973: "A Universal Modular ACTOR Formalism for Artificial Intelligence"

- **What it is**: the founding paper, by Carl Hewitt, Peter Bishop and Richard Steiger, IJCAI 1973 (Session 8,
  "Formalisms for Artificial Intelligence"). It came out of the PLANNER AI-language project at MIT and proposes
  one kind of object, the actor, from which data structures, functions, processes, monitors and databases are all
  built. "All of the modes of behavior can be defined in terms of one kind of behavior: sending messages to
  actors" (abstract and first page).
- **What it teaches for agents**:
  - It was written for AI. Hewitt describes an actor as "an active agent which plays a role on cue according to
    a script" (first page). The agent framing is the original one, not a later analogy.
  - The paper rejects goto, interrupts and semaphores (abstract). An agent system that coordinates by messages
    instead of shared files, locks or a shared scratchpad is following this design.
  - Every actor has an "intention", which the paper calls "the CONTRACT that the actor has with the outside
    world. How an actor fulfills its contract is its own business" (first page). For agents: describe a worker
    by the messages it accepts and what it promises in reply, and leave its internals (model, prompt, tools) to
    it.
  - Representation is hidden: "it is impossible to determine whether a given object is 'really' represented as a
    list, a vector, a hash table, a function, or a process" (abstract). Callers of an agent should not depend on
    whether it is one model call, a team, or a script.
- **Key sources**: IJCAI 1973 proceedings, free from IJCAI: https://www.ijcai.org/Proceedings/73/Papers/027B.pdf
  (redirects to https://ijcai.org/proceedings/1973/0031.pdf).
- **Length**: 11 pages (checked, PDF).
- **Read first?**: yes, second, after the first few pages of Hewitt's arXiv overview below. It is short but dated
  in style; skim the PLANNER parts.

## Hewitt 1977: "Viewing Control Structures as Patterns of Passing Messages"

- **What it is**: Carl Hewitt, Artificial Intelligence journal vol. 8, 1977, pp. 323 to 364; first issued as MIT
  AI Memo 410, December 1976 (citations in the search results: Springer "Open Systems" chapter references and
  IJCAI 1977 reference list). It shows that control structures (recursion, iteration, coroutines) are patterns of
  message passing.
- **What it teaches for agents**: workflows between agents (delegate and wait, fan out and join, pipeline) are
  patterns of messages, not special machinery. The MIT DSpace abstract frames it as "modelling intelligence in
  terms of a society of communicating knowledge-based problem-solving experts", which is a multi-agent system in
  1976 wording.
- **Key sources**: MIT DSpace record (AI Memo 410, free):
  https://dspace.mit.edu/entities/publication/34ba8366-9432-4238-b2fb-d7fa50124bf7 ; journal version at
  ScienceDirect https://www.sciencedirect.com/science/article/pii/0004370277900339 (paywalled).
- **Read first?**: no. Optional, after the 1973 paper.

## Greif 1975: "Semantics of Communicating Parallel Processes"

- **What it is**: Irene Greif's MIT PhD thesis, issued as MIT Project MAC Technical Report 154, September 1975
  (as cited in Clinger 1981 and in Agha, Mason, Smith, Talcott 1997). It gave the first abstract model of actors
  in terms of events and their causal order ("Irene Greif (Greif, 1975) developed an abstract model of actors in
  terms of ..." per the Agha et al. snippet).
- **What it teaches for agents**: describe an agent system by its history of events (message sent, message
  received) and the order they must happen in, not by a global state. This is the root of thinking about agent
  runs as event logs.
- **Key sources**: no free copy found. Look in MIT DSpace or a library under "MIT LCS TR-154". Greif later
  founded the field of computer-supported cooperative work (Wikipedia: https://en.wikipedia.org/wiki/Irene_Greif,
  search snippet only).
- **Read first?**: no. Read only if you go deep on semantics. Clinger summarises it.

## Hewitt and Baker 1977: "Laws for Communicating Parallel Processes"

- **What it is**: Henry Baker and Carl Hewitt, MIT AI Lab Working Paper WP-134A, May 1977. States laws that any
  physically possible concurrent computation must obey, and models a computation as a partial order of events
  rather than a sequence of states (DSpace abstract).
- **What it teaches for agents**: there is no single global order of what happened across agents. "The causal
  relations among the events in a parallel computation do not specify a total order on events" (abstract). Two
  workers reporting at "the same time" are unordered unless one caused the other. Logs and dashboards that pretend
  otherwise mislead.
- **Key sources**: MIT DSpace, free: https://dspace.mit.edu/handle/1721.1/41962
- **Read first?**: no. Optional theory.

## Clinger 1981: "Foundations of Actor Semantics"

- **What it is**: William Clinger's MIT PhD thesis, MIT AI Lab Technical Report AITR-633, May 1981. It unifies the
  work of Hewitt, Greif, Baker and Attardi and gives actors a denotational semantics with power domains (DSpace
  abstract).
- **What it teaches for agents**:
  - Nondeterminism is fundamental: "nondeterministic concurrency is more fundamental than deterministic
    sequential computation" (abstract). Arrival order of messages from several agents is not something you can
    assume.
  - The thesis gives a fixed-point semantics for languages "in which a fair merge can be written" (abstract), and
    Hewitt credits it with the Computational Representation Theorem (arXiv 1008.1459). Hewitt defines unbounded
    nondeterminism as delay in servicing a request that "can become unbounded ... while providing a guarantee
    that the request will be serviced" (arXiv 1008.1459). For agents: "eventually handled" and "handled within a
    deadline" are different promises. Steering and stop messages need the second, so they need timeouts.
- **Key sources**: MIT DSpace, free PDF: https://dspace.mit.edu/handle/1721.1/6935
- **Read first?**: no. Read the abstract and introduction only, unless you want the mathematics.

## Agha 1985/1986: "Actors: A Model of Concurrent Computation in Distributed Systems"

- **What it is**: Gul Agha's MIT PhD thesis (AITR-844, June 1985), published as a book by MIT Press, December 17,
  1986 (MIT Press page). It gives the actor model a clean syntax and a model, and covers deadlock, divergence and
  composition (MIT Press contents: Introduction, General Design Decisions, Computation in ACTOR Systems, A More
  Expressive Language, A Model for ACTOR Systems, Concurrency Issues, Abstraction and Compositionality,
  Conclusions).
- **What it teaches for agents**:
  - The three primitives (send, create, become) are the minimum an agent runtime needs. "Concurrency is spawned
    in actors using asynchronous message-passing, pipelining, and the dynamic creation of actors" (thesis
    abstract).
  - Actors "are dynamically reconfigurable and can model shared resources with changing local state" (abstract):
    a lead can spawn workers at run time and hand out their addresses.
  - "Actors permit dynamic deadlock detection and removal" (abstract). Two agents each waiting on the other is a
    deadlock; the book discusses detecting it, which in practice means call timeouts and a watcher.
  - Composition: the chapter "Abstraction and Compositionality" covers building actor systems out of smaller
    ones (MIT Press contents). A team of agents behind one address is the practical form of that question.
- **Key sources**: thesis free on MIT DSpace: https://dspace.mit.edu/handle/1721.1/6952 ; book from MIT Press:
  https://mitpress.mit.edu/9780262511414/actors/ ; ACM DL record https://dl.acm.org/doi/10.5555/7929
- **Length**: book 190 pages (MIT Press page). Thesis PDF length not checked.
- **Read first?**: yes, third. Chapters 1 to 3 give the model without the heavy semantics.

## Agha, Mason, Smith, Talcott 1997: "A Foundation for Actor Computation"

- **What it is**: Journal of Functional Programming 7(1), pages 1 to 72, January 1997. An operational semantics
  for actors as an extension of a functional language, with tools for proving two actor systems equivalent from
  the outside (first page of the author PDF).
- **What it teaches for agents**: the formal notion of an open system that interacts with an environment it does
  not control, and of two systems being interchangeable if no outside observer can tell them apart. That is the
  test for swapping one agent implementation for another behind the same address.
- **Key sources**: author PDF from Agha's lab, free:
  https://osl.cs.illinois.edu/media/papers/agha-1997-jfp-a_foundation_for_actor_computation.pdf ; also a copy on
  Stanford's Formal Reasoning Group site https://www-formal.stanford.edu/MT/96jfp.pdf (search result, not
  opened).
- **Length**: 72 pages (checked, PDF).
- **Read first?**: no. For formal methods work only.

## Hewitt 2010 to 2015: "Actor Model of Computation: Scalable Robust Information Systems"

- **What it is**: Carl Hewitt's long survey on arXiv (1008.1459), submitted August 9, 2010 and revised to v38 on
  January 21, 2015 (arXiv abstract page). It retells the history, lists influences (Lisp, Simula 67, Smalltalk-72,
  Petri nets, capability systems, packet switching) and argues for actors as the universal model.
- **What it teaches for agents**:
  - The clearest one-page definition of an actor, quoted at the top of this file.
  - Addresses are "unforgeable" (first page): you can only send to an agent whose address you were given. This is
    the capability idea; who can steer or stop an agent is decided by who holds its address.
  - It lists information-system principles including persistence and "sponsorship: sponsors provide resources
    for computation" (abstract). Sponsorship maps to budgets: whoever starts an agent pays for, and can cut off,
    its compute.
  - Its examples (email accounts as actors, web service endpoints as actor addresses) are a good bridge from
    actors to agent rooms and mailboxes.
- **Key sources**: arXiv, free: https://arxiv.org/abs/1008.1459
- **Length**: 75 pages (checked, PDF of v38).
- **Read first?**: yes, first, but only the first few pages and the history sections. The later parts on logic
  and inconsistency robustness are Hewitt's personal programme and are disputed; treat them as opinion.

## Reading order

1. Hewitt, arXiv 1008.1459, first pages (the definition and examples).
2. Hewitt, Bishop, Steiger 1973 (11 pages).
3. Agha 1986, chapters 1 to 3.
4. Then move to Erlang (`notes/erlang-otp.md`), which turns the model into practice.
5. Optional theory: Hewitt and Baker 1977, Clinger 1981 introduction, Agha et al. 1997, Greif 1975.

## Problems this answers

- **Agent identity and addressing**: an agent is an address plus behaviour; messages go to addresses (Hewitt
  arXiv; Hewitt 1973).
- **Who may steer or stop an agent**: only holders of its unforgeable address (Hewitt arXiv). Capability security
  starts here; see Armstrong's "name distribution problem" in `notes/erlang-otp.md`.
- **Single-threaded agent state**: an actor handles one message at a time and decides its next behaviour (Agha
  1986 "become").
- **Spawning and delegation**: actors create actors and pass addresses (Agha 1986).
- **No global clock across agents**: events form a partial order (Hewitt and Baker 1977; Greif 1975).
- **Arrival order and deadlines**: message order is nondeterministic and service has no time bound unless you add
  one (Clinger 1981; Hewitt arXiv on unbounded nondeterminism).
- **Deadlock between agents waiting on each other**: Agha 1986, "Concurrency Issues".
- **Budgets**: sponsorship (Hewitt arXiv).
- **Swapping an agent's implementation**: observational equivalence (Agha et al. 1997).

## Sources checked

- https://www.ijcai.org/Proceedings/73/Papers/027B.pdf (downloaded and read)
- https://arxiv.org/abs/1008.1459 and https://arxiv.org/pdf/1008.1459
- https://dspace.mit.edu/handle/1721.1/6935
- https://dspace.mit.edu/handle/1721.1/6952
- https://dspace.mit.edu/handle/1721.1/41962
- https://mitpress.mit.edu/9780262511414/actors/
- https://osl.cs.illinois.edu/media/papers/agha-1997-jfp-a_foundation_for_actor_computation.pdf
- Search results only (snippets, pages not opened): Greif thesis citations (Wikipedia, Stanford 96jfp.pdf, Clinger
  thesis), Hewitt 1977 citations (ScienceDirect, DSpace AI Memo 410 record, Springer), ACM DL 10.5555/7929.
