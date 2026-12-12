# Sagas, event sourcing, CQRS, outbox and idempotency

The database and messaging world solved "a long job that spans many systems, where any step can fail and any
message can arrive twice" decades before agents. For agents the same shape shows up as: a lead hands a multi-step
task to workers, a worker crashes halfway, a room message is lost or delivered twice, a tool call is retried.
This note covers the lines of work that answer those problems.

## Sagas (Garcia-Molina and Salem, 1987)

- **What it is**: Hector Garcia-Molina and Kenneth Salem's paper proposing the saga: a long-lived transaction
  written as a sequence of smaller transactions that can interleave with others, where "either all the
  transactions in a saga are successfully completed or compensating transactions are run to amend a partial
  execution" (abstract, Princeton tech report CS-TR-070-87, January 1987; published at SIGMOD 1987).
- **What it teaches for agents**: a multi-step agent task (book the venue, then order catering, then email
  guests) cannot hold a lock across all steps, so each step commits on its own and each step that has an
  outside effect needs a named undo. When a worker half-fails, the lead does not "roll back"; it runs the
  compensations for the steps that did happen, in reverse order. The paper's key point for agent design is that
  compensation is a design-time job: you write the undo next to the do, before anything fails.
- **Key sources**:
  - Tech report PDF (author institution, free): https://www.cs.princeton.edu/techreports/1987/070.pdf
  - Course copy of the SIGMOD version: https://www.cs.cornell.edu/andru/cs711/2002fa/reading/sagas.pdf
  - ACM Digital Library record: https://dl.acm.org/doi/10.1145/38713.38742
- **Length**: the Princeton tech report PDF is 20 pages (checked with pdfinfo).
- **Read first?**: yes, first in this topic. Short and readable.

## Distributed Sagas talk (Caitie McCaffrey, 2017)

- **What it is**: a talk proposing sagas as a protocol for coordinating microservices instead of two-phase
  commit or ad hoc "feral concurrency control" (talk abstract, J On The Beach 2017,
  https://www.youtube.com/watch?v=0UTOLRTwOX0, slides on Speaker Deck).
- **What it teaches for agents**: it restates the 1987 idea for services that talk over an unreliable network,
  where each request and each compensation must be safe to retry. That is exactly the situation of agents
  calling tools and other agents. A good bridge from the paper to modern systems.
- **Key sources**:
  - Video (free, YouTube, J On The Beach channel): https://www.youtube.com/watch?v=0UTOLRTwOX0
  - Slides (free): https://speakerdeck.com/caitiem20/distributed-sagas-a-protocol-for-coordinating-microservices
- **Length**: 45 minutes (2674 seconds per the video metadata).
- **Read first?**: yes, second, right after the paper.

## Saga pattern: orchestration and choreography (Chris Richardson, microservices.io)

- **What it is**: a pattern page describing a saga as "a reliably coordinated sequence of local transactions",
  coordinated either by choreography (each step publishes events that trigger the next) or orchestration (an
  orchestrator tells participants what to do), with the drawbacks spelled out: no automatic rollback and no
  isolation between concurrent sagas (https://microservices.io/patterns/data/saga.html).
- **What it teaches for agents**: the orchestration versus choreography choice is the "lead agent versus agents
  reacting to each other in a room" choice. Orchestration puts the plan and the compensations in one place you can
  inspect and stop; choreography spreads them across participants. The "lack of isolation" drawback is the agent
  problem of two tasks touching the same resource halfway through.
- **Key sources**: https://microservices.io/patterns/data/saga.html (free). The book is Richardson's
  *Microservices Patterns* (Manning), named on the page.
- **Read first?**: yes, third. Ten minutes and very concrete.

## Transaction Processing: Concepts and Techniques (Gray and Reuter, 1992)

- **What it is**: Jim Gray and Andreas Reuter's reference book on how to make large distributed systems work
  reliably "using transactions as a unifying conceptual framework" (publisher description, Elsevier/Morgan
  Kaufmann, 1st edition 1992, https://shop.elsevier.com/books/transaction-processing/gray/978-0-08-051955-5).
- **What it teaches for agents**: the background for everything else here: logs, recovery, queues as durable
  storage, what "committed" means, and why retries must be safe. Read it as a reference when a later source
  assumes the vocabulary, not cover to cover.
- **Key sources**:
  - Publisher: https://shop.elsevier.com/books/transaction-processing/gray/978-0-08-051955-5
  - O'Reilly online library (subscription): https://www.oreilly.com/library/view/transaction-processing/9780080519555/
  - Internet Archive lending library (borrow): https://archive.org/details/transactionproce0000gray
- **Read first?**: no. Reference, dip in after the shorter pieces.

## Life beyond Distributed Transactions (Pat Helland, 2007 and 2016)

- **What it is**: Pat Helland's position paper arguing that systems which scale almost without limit must give up
  distributed transactions. Business logic works on an "entity" with a unique key, which lives on one machine at a
  time and is the only scope of a transaction; entities talk by messages that are delivered at least once, so
  receivers must ignore duplicates; each entity keeps per-partner state ("activities") to track what it has seen
  from each other entity (CIDR 2007 paper; revised in ACM Queue vol 14 no 5, 2016).
- **What it teaches for agents**: this is the design rule for agent state. Each agent (or each task) is an entity
  with a stable id; nothing is atomic across two agents; every message between agents may arrive more than once;
  and each agent should remember, per sender, which messages it already handled. Helland's "activities" are the
  per-peer bookkeeping a lead needs for each worker. This paper is also the bridge to actors: an entity addressed
  by key that processes messages is what Effect Cluster, Orleans, Restate virtual objects and Durable Entities
  build (see `notes/durable-workflows.md`).
- **Key sources**:
  - CIDR 2007 PDF (free, conference site): https://www.cidrdb.org/cidr2007/papers/cidr07p15.pdf
  - ACM Queue 2016 version (free to read): https://queue.acm.org/doi/10.1145/3012426.3025012
  - Communications of the ACM reprint: https://dl.acm.org/doi/10.1145/3009826
- **Length**: the CIDR 2007 PDF is 10 pages (checked with pdfinfo).
- **Read first?**: yes. Read it right after the saga material; it is the single most useful paper in this note.

## Idempotence Is Not a Medical Condition (Pat Helland, 2012)

- **What it is**: an ACM Queue article (vol 10 no 4, April 2012) on why, in a world where "messages ... can get
  lost, and so, after a timeout, they are retried", idempotence is "an essential property for reliable systems"
  (https://queue.acm.org/detail.cfm?id=2187821, abstract).
- **What it teaches for agents**: lost messages are fixed by retrying, and retrying is only safe if handling a
  message twice has the same effect as handling it once. For agents: every room message, tool call and
  handoff needs an id the receiver can check, and "already did that" must be a normal outcome, not an error.
- **Key sources**: ACM Queue (free to read): https://queue.acm.org/detail.cfm?id=2187821
- **Read first?**: yes, right after "Life beyond".

## Idempotency keys in APIs (Brandur Leach, Stripe, 2017)

- **What it is**: a Stripe engineering post explaining idempotency keys: the client generates a unique id for one
  operation and sends it with the request; the server remembers the id so a retry after an ambiguous failure does
  not repeat the effect (https://stripe.com/blog/idempotency, February 2017).
- **What it teaches for agents**: the practical form of Helland's rule for tool calls with side effects (payments,
  emails, tickets, merges). An agent that retries a tool call after a timeout must send the same key; the tool
  must store the key with the result. Durable workflow engines derive these keys for you (Effect's
  `Activity.idempotencyKey`, see `notes/durable-workflows.md`).
- **Key sources**: https://stripe.com/blog/idempotency (free).
- **Read first?**: optional, short.

## Event sourcing (Martin Fowler)

- **What it is**: Fowler's article defining event sourcing: "all changes to application state are stored as a
  sequence of events", so the event log can rebuild state from scratch, answer what the state was at any past
  time, and replay corrected events (https://martinfowler.com/eaaDev/EventSourcing.html).
- **What it teaches for agents**: an agent's state should be a fold over what happened to it (messages received,
  tool results, decisions), not a mutable blob. Then a crashed agent is rebuilt by replay, you can ask "what did
  the agent know when it made that call", and a supervisor can audit a run. This is the same mechanism durable
  workflow engines use for workflow state (Temporal event history, Durable Functions orchestrations; see
  `notes/durable-workflows.md`).
- **Key sources**: https://martinfowler.com/eaaDev/EventSourcing.html (free).
- **Read first?**: yes, first among the event sourcing pieces.

## CQRS (Greg Young; Fowler's summary)

- **What it is**: Command Query Responsibility Segregation, "a different model to update information than the
  model you use to read information", a pattern Fowler first heard from Greg Young
  (https://martinfowler.com/bliki/CQRS.html). Young's own *CQRS Documents* walk from a typical layered
  architecture to task-based UIs, commands, the query side, events as the storage mechanism, rolling snapshots,
  and "event storage as a queue" (table of contents of the PDF).
- **What it teaches for agents**: commands (do this) and queries (what is the state) are different messages with
  different guarantees. Steering an agent is a command and must be durable and acknowledged; checking on an agent
  is a query and must not change it. Temporal makes the same split with updates and signals versus queries
  (see `notes/durable-workflows.md`). Fowler warns CQRS "can add significant complexity" and suits a minority of
  domains, so use the idea, not necessarily separate read databases.
- **Key sources**:
  - Fowler's summary (free): https://martinfowler.com/bliki/CQRS.html
  - *CQRS Documents* by Greg Young, PDF on his blog's file host (free):
    https://cqrs.files.wordpress.com/2010/11/cqrs_documents.pdf
  - *Exploring CQRS and Event Sourcing* (the "CQRS Journey"), Microsoft patterns & practices, 2012, by Dominic
    Betts, Grigori Melnik, Fernando Simonazzi, Mani Subramanian and others, free from Microsoft:
    https://www.microsoft.com/en-us/download/details.aspx?id=34774 . It covers process managers (the saga
    coordinator) at length.
- **Length**: *CQRS Documents* PDF is 56 pages; the CQRS Journey PDF is 376 pages (both checked with pdfinfo).
- **Read first?**: Fowler's page yes; Young's documents second; the CQRS Journey only as a worked example.

## Domain-Driven Design (Evans, 2003) and Implementing DDD (Vernon, 2013)

- **What it is**: Eric Evans' *Domain-Driven Design: Tackling Complexity in the Heart of Software*
  (Addison-Wesley, 2003) introduced aggregates (a cluster of objects changed together under one consistency
  boundary), bounded contexts and the ubiquitous language. Vaughn Vernon's *Implementing Domain-Driven Design*
  (Addison-Wesley, 2013) applies it with domain events, event sourcing and eventual consistency between
  aggregates. (Publication details from InformIT pages.)
- **What it teaches for agents**: an aggregate is Helland's entity seen from the modelling side: the boundary
  inside which a change is atomic. Draw agent and task boundaries the same way: one agent owns one aggregate's
  state; anything spanning two agents is a message plus eventual consistency, often a saga. Bounded contexts
  match teams of agents that keep their own vocabulary and translate at the edges.
- **Key sources**:
  - Evans, publisher page: https://www.informit.com/store/domain-driven-design-tackling-complexity-in-the-heart-9780321125217
  - Vernon, publisher page: https://www.informit.com/store/implementing-domain-driven-design-9780321834577
  - Both are also in the O'Reilly online library and most public libraries.
- **Length**: Evans 560 pages; Vernon 656 pages (InformIT listings).
- **Read first?**: no. Read Vernon's chapters on aggregates and domain events when designing agent state; Evans
  for the background.

## Enterprise Integration Patterns (Hohpe and Woolf, 2003)

- **What it is**: Gregor Hohpe and Bobby Woolf's catalogue of messaging patterns (Addison-Wesley, 2003). Three
  matter most here:
  - **Guaranteed Delivery**: "make messages persistent so that they are not lost even if the messaging system
    crashes"; a message is not deleted from one store until it is safely stored in the next
    (https://www.enterpriseintegrationpatterns.com/patterns/messaging/GuaranteedMessaging.html).
  - **Idempotent Receiver**: a receiver "that can safely receive the same message multiple times", by explicit
    de-duplication or by message semantics that are naturally idempotent
    (https://www.enterpriseintegrationpatterns.com/patterns/messaging/IdempotentReceiver.html).
  - **Dead Letter Channel**: where the messaging system puts a message it cannot or should not deliver, recording
    where it was meant to go (https://www.enterpriseintegrationpatterns.com/patterns/messaging/DeadLetterChannel.html).
  The book also names the Process Manager, the central coordinator of a multi-step flow (pattern list on the site).
- **What it teaches for agents**: the full answer to "agents lose messages" is these three together: store the
  message before acknowledging the send, de-duplicate on receipt, and park undeliverable messages somewhere a
  person or supervisor will look instead of dropping them. A room that silently drops a message to an agent that
  is gone has no dead letter channel.
- **Key sources**:
  - Pattern summaries (free): https://www.enterpriseintegrationpatterns.com/
  - Book, publisher page: https://www.informit.com/store/enterprise-integration-patterns-designing-building-9780321200686
- **Length**: 736 pages (InformIT listing). The online pattern summaries are a page each.
- **Read first?**: read the three pattern pages early; the book is a reference.

## Transactional outbox and inbox (idempotent consumer)

- **What it is**: two patterns, described by Chris Richardson.
  - **Outbox**: to update the database and send a message without two-phase commit, write the message into an
    outbox table in the same transaction as the business change; a separate relay sends it. Messages are sent "if
    and only if the database transaction commits", in order, but the relay "might publish a message more than
    once", so consumers must be idempotent
    (https://microservices.io/patterns/data/transactional-outbox.html).
  - **Inbox / idempotent consumer**: the consumer records processed message ids in its own database, inside the
    same transaction as its handling, so a duplicate fails the insert and is ignored
    (https://microservices.io/patterns/communication-style/idempotent-consumer.html).
- **What it teaches for agents**: this is the concrete build for "nothing an agent sends is ever lost": the agent
  writes "I decided X and must tell Y" into its own durable store in one step, and a courier delivers it with
  retries. The receiving agent keeps an inbox table of message ids. Together they give effectively-once handling
  over at-least-once delivery. Shane's rooms courier is the relay in this picture.
- **Key sources**: the two microservices.io pages above (free).
- **Read first?**: yes, early. Short.

## The Log (Jay Kreps, 2013) and exactly-once versus effectively-once

- **What it is**: Kreps' LinkedIn engineering essay (December 16, 2013) arguing the append-only log is the
  unifying idea behind databases, replication and data integration, built on the "State Machine Replication
  Principle": "If two identical, deterministic processes begin in the same state and get the same inputs in the
  same order, they will produce the same output and end in the same state"
  (https://www.linkedin.com/blog/engineering/distributed-systems/log-what-every-software-engineer-should-know-about-real-time-datas-unifying).
  Expanded into the short O'Reilly book *I Heart Logs*. Neha Narkhede's Confluent post explains how Kafka gets
  "exactly-once semantics": the producer send is made idempotent with per-batch sequence numbers the broker uses
  to drop duplicates, plus transactions for atomic writes across partitions
  (https://www.confluent.io/blog/exactly-once-semantics-are-possible-heres-how-apache-kafka-does-it/).
- **What it teaches for agents**: two lessons. First, if an agent is a deterministic function of its input log,
  the log is the agent: replay it to recover, copy it to fail over. Model outputs are not deterministic, so record
  them in the log as inputs rather than recomputing them (exactly what durable workflow engines do with activity
  results). Second, "exactly once" in practice means at-least-once delivery plus de-duplication by id, sometimes
  called effectively-once. Kafka's sequence numbers, Helland's idempotence and the inbox table are the same
  trick. Do not trust any agent framework that claims exactly-once delivery without saying where the
  de-duplication happens.
- **Key sources**:
  - Kreps essay (free): https://www.linkedin.com/blog/engineering/distributed-systems/log-what-every-software-engineer-should-know-about-real-time-datas-unifying
  - *I Heart Logs* (O'Reilly): https://www.oreilly.com/library/view/i-heart-logs/9781491909379/
  - Narkhede, Kafka exactly-once (free): https://www.confluent.io/blog/exactly-once-semantics-are-possible-heres-how-apache-kafka-does-it/
- **Length**: *I Heart Logs* is 60 pages (O'Reilly listing).
- **Read first?**: the Kreps essay yes, after Helland. The Kafka post when you get to delivery guarantees.

## Reading order

1. Garcia-Molina and Salem, "Sagas" (tech report, 20 pages).
2. McCaffrey, "Distributed Sagas" talk (45 minutes).
3. Richardson, saga pattern page.
4. Helland, "Life beyond Distributed Transactions" (10 pages).
5. Helland, "Idempotence Is Not a Medical Condition".
6. Richardson, transactional outbox and idempotent consumer pages.
7. Hohpe and Woolf pattern pages: Guaranteed Delivery, Idempotent Receiver, Dead Letter Channel.
8. Fowler, "Event Sourcing", then Fowler's CQRS page.
9. Kreps, "The Log".
10. Young, *CQRS Documents* (56 pages).
11. Narkhede, Kafka exactly-once post; Leach, Stripe idempotency post.
12. Reference books as needed: Vernon (aggregates, domain events), Evans, Hohpe and Woolf, Gray and Reuter.

## Problems this answers

| Agent problem | Classic answer | Source above |
| --- | --- | --- |
| A multi-step agent task half-fails | Saga with a compensation per step, run in reverse | Garcia-Molina and Salem; McCaffrey; Richardson |
| Lead agent versus agents reacting to each other | Saga orchestration versus choreography | Richardson saga page |
| Lost messages between agents | Guaranteed delivery: persist before acknowledging the send | Hohpe and Woolf |
| An agent decides something but the message never goes out | Transactional outbox plus a relay (courier) | Richardson outbox |
| Duplicate messages or retried tool calls | Idempotent receiver, inbox table, idempotency keys | Helland 2012; Richardson; Leach; Hohpe and Woolf |
| Message to an agent that is gone or keeps failing | Dead letter channel someone watches | Hohpe and Woolf |
| Agent state lost on crash; "what did it know then?" | Event sourcing: state is a fold over the event log | Fowler; Kreps |
| Checking on an agent must not disturb it; steering must be reliable | CQRS: separate commands from queries | Young; Fowler |
| What may be atomic, and what needs messages | Entity / aggregate as the only transaction scope | Helland 2007; Evans; Vernon |
| Per-worker bookkeeping in a lead | Helland's per-partner "activities" | Helland 2007 |
| "Exactly once" claims | At-least-once delivery plus de-duplication (effectively-once) | Narkhede; Helland 2012 |

## Sources checked

- https://www.cs.princeton.edu/techreports/1987/070.pdf (downloaded; title and abstract pages read as images; 20 pages)
- https://dl.acm.org/doi/10.1145/38713.38742 (blocked by a browser check; record only)
- https://queue.acm.org/doi/10.1145/3012426.3025012
- https://www.cidrdb.org/cidr2007/papers/cidr07p15.pdf (downloaded; 10 pages)
- https://queue.acm.org/detail.cfm?id=2187821
- https://martinfowler.com/eaaDev/EventSourcing.html
- https://martinfowler.com/bliki/CQRS.html
- https://cqrs.files.wordpress.com/2010/11/cqrs_documents.pdf (downloaded; 56 pages)
- https://www.microsoft.com/en-us/download/details.aspx?id=34774
- https://download.microsoft.com/download/e/a/8/ea8c6e1f-01d8-43ba-992b-35cfcaa4fae3/cqrs_journey_guide.pdf (downloaded; 376 pages)
- https://www.linkedin.com/blog/engineering/distributed-systems/log-what-every-software-engineer-should-know-about-real-time-datas-unifying
- https://www.oreilly.com/library/view/i-heart-logs/9781491909379/
- https://www.enterpriseintegrationpatterns.com/patterns/messaging/IdempotentReceiver.html
- https://www.enterpriseintegrationpatterns.com/patterns/messaging/GuaranteedMessaging.html
- https://www.enterpriseintegrationpatterns.com/patterns/messaging/DeadLetterChannel.html
- https://microservices.io/patterns/data/transactional-outbox.html
- https://microservices.io/patterns/data/saga.html
- https://microservices.io/patterns/communication-style/idempotent-consumer.html
- https://www.confluent.io/blog/exactly-once-semantics-are-possible-heres-how-apache-kafka-does-it/
- https://stripe.com/blog/idempotency
- https://shop.elsevier.com/books/transaction-processing/gray/978-0-08-051955-5
- https://www.informit.com/store/implementing-domain-driven-design-9780321834577
- https://www.informit.com/store/domain-driven-design-tackling-complexity-in-the-heart-9780321125217
- https://www.informit.com/store/enterprise-integration-patterns-designing-building-9780321200686
- https://speakerdeck.com/caitiem20/distributed-sagas-a-protocol-for-coordinating-microservices
- https://www.youtube.com/watch?v=0UTOLRTwOX0 (video metadata via sth-ingest video_info)
