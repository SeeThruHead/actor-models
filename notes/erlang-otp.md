# Erlang/OTP: let it crash, supervision, links and monitors

Erlang is the actor model built for telephone switches that must "run forever" (Armstrong, "A History of Erlang",
abstract). OTP is its library of patterns for supervised, restartable processes. For agents, this is the most
directly useful prior art: crashed workers, stuck workers, stopping, restarting with limits, and naming a role
instead of a process are all solved problems here.

## Armstrong 2003: "Making reliable distributed systems in the presence of software errors"

- **What it is**: Joe Armstrong's PhD thesis, Royal Institute of Technology (KTH), Stockholm, December 2003 (title
  page; final version with corrections dated 20 November 2003). It explains why Erlang is built the way it is,
  then OTP behaviours, supervision, and case studies including the AXD301 switch (contents, chapters 2 to 8).
- **What it teaches for agents**:
  - **Isolation first.** Processes share nothing, pass data only by message, and messaging is asynchronous
    because "if process communication is synchronous then a software error in the receiver of a message could
    indefinitely block the sender" (section 2.4.3). A lead that blocks on a worker's reply inherits the worker's
    hang.
  - **You never know if a message arrived.** "The only way to know if a message has been correctly sent is to
    send a confirmation message back" (2.4.3, point 4). Lost messages between agents are normal; acknowledgements
    are the fix.
  - **Let it crash.** "In the event of an error, then the program should just crash", and "let some other process
    fix the error" (4.4). Armstrong separates exceptions (the runtime does not know what to do) from errors (the
    programmer does not know what to do). For agents: a worker that is confused, looping or off-task should stop
    and be restarted clean by its supervisor, rather than try to patch itself mid-task.
  - **Supervision hierarchies.** "Try to perform a task. If you cannot perform the task, then try to perform a
    simpler task", with a supervisor per task that restarts a failed worker or falls back to something simpler
    (5.2). This is the PM, lead, worker tree: each level watches the one below and decides restart or escalate.
  - **Names are capabilities.** "If we do not know the name of a process we cannot interact with it in any way,
    thus the system is secure ... the key to security lies in the name distribution problem" (2.4.4, "Names of
    processes", which also requires that names be unforgeable). Who can steer or kill an agent is decided by who has been given its
    address.
  - **Behaviours.** Workers are instances of a few generic behaviours (gen_server, event manager, finite state
    machine) filled in with callbacks (chapter 6). Most agents fit a small number of shapes; build the shape once,
    with supervision and shutdown built in.
- **Key sources**: free PDF from erlang.org: https://erlang.org/download/armstrong_thesis_2003.pdf ; KTH DiVA
  record (diva2:9492) exists but my reader was blocked by its bot check.
- **Length**: 295 PDF pages including front matter (checked).
- **Read first?**: yes, first. Chapters 2, 4 and 5 are the core; chapter 3 is an Erlang tutorial you can skim.

## Armstrong 2007: "A History of Erlang" (HOPL III)

- **What it is**: Joe Armstrong's paper for the ACM History of Programming Languages conference, 2007. How Erlang
  grew out of Ericsson's lab, why processes, why no shared memory, why hot code change (abstract).
- **What it teaches for agents**: the design was driven by "programs that 'run forever'" and the need to "change
  code 'on the fly'" (abstract). Long-lived agent services face the same need: upgrade a prompt or tool while
  conversations are open.
- **Key sources**: ACM Digital Library https://dl.acm.org/doi/10.1145/1238844.1238850 (my reader hit a
  Cloudflare check, so access terms are unchecked). I read a preprint copy hosted on a course site.
- **Length**: 26 pages (checked, preprint PDF).
- **Read first?**: no. Good background, read after the thesis.

## Armstrong 2010: "Erlang" (Communications of the ACM)

- **What it is**: Joe Armstrong, CACM, posted September 1, 2010. A short overview of shared nothing, the Erlang
  view of errors, OTP and distribution (CACM page sections).
- **What it teaches for agents**: the clearest short statement of the error model: "let failing processes crash
  and other processes detect the crashes and fix them", and "the crash of one process does not affect any other
  unlinked process" ("Erlang View of Errors"). It also explains links as "an error-propagation channel".
- **Key sources**: CACM site, free to read: https://cacm.acm.org/research/erlang/
- **Read first?**: yes, as a warm-up before the thesis if the thesis feels long.

## Programming Erlang, 2nd edition (Armstrong, 2013)

- **What it is**: the language book by Erlang's creator. Pragmatic Bookshelf, October 2013, ISBN 9781937785536
  (publisher page).
- **What it teaches for agents**: hands-on processes, links, monitors, distribution and OTP from first
  principles. The publisher offers a free extract of the concurrency chapter (media.pragprog.com, search result).
- **Key sources**: publisher: https://pragprog.com/titles/jaerlang2/programming-erlang-2nd-edition/
- **Length**: 546 pages (publisher page).
- **Read first?**: only if you want to write Erlang. Otherwise Learn You Some Erlang covers the same ideas free.

## Learn You Some Erlang for Great Good! (Fred Hebert)

- **What it is**: a free online book by Fred Hebert, also sold on paper (Erlang in Anger page describes it as "a
  free online (also paid for, on paper) book"). Site content is CC BY-NC-ND (site footer).
- **What it teaches for agents**: the best plain-English explanation of the failure primitives:
  - **Links** are bidirectional: when a linked process dies abnormally, the other dies too, so a group of
    dependent processes fails together and can be restarted as a group. `spawn_link` makes spawn and link atomic
    so a process cannot die before the link exists ("Errors and Processes").
  - **Trapping exits** turns exit signals into ordinary messages, which is how a supervisor learns that a child
    died ("Errors and Processes").
  - **Monitors** are unidirectional and stackable: a process that wants to know another has died, without dying
    with it, monitors it and gets a `{'DOWN', Ref, process, Pid, Reason}` message ("Errors and Processes"). For
    agents: a dashboard or PM watching a worker should monitor; a worker that cannot continue without its lead
    should link.
  - **Registered names** replace an unpredictable pid with a stable name; when the process dies it loses the name,
    and a restarted one takes it back, so callers keep working ("Errors and Processes", "Naming Processes"). This
    is how a role like "the lead" survives a restart of the agent filling it.
  - Supervisor restart strategies and restart limits ("Who Supervises The Supervisors?").
- **Key sources**: https://learnyousomeerlang.com/content ; chapters
  https://learnyousomeerlang.com/errors-and-processes and https://learnyousomeerlang.com/supervisors
- **Read first?**: yes, second (the two chapters above), right after the thesis chapters.

## OTP Design Principles (Erlang/OTP documentation)

- **What it is**: the official guide to OTP's behaviours: supervisor, gen_server, gen_statem, gen_event,
  applications and releases. Ericsson, Apache-2.0 (source file headers).
- **What it teaches for agents**:
  - **Restart strategies** (Supervisor Behaviour): `one_for_one` restarts only the dead child; `one_for_all`
    restarts all children when one dies; `rest_for_one` restarts the dead child and those started after it;
    `simple_one_for_one` for many dynamic children of one kind. Agents: independent workers are one_for_one; a
    lead and the workers that depend on its state are rest_for_one or one_for_all.
  - **Restart types**: `permanent` (always restart), `transient` (restart only after an abnormal exit),
    `temporary` (never restart). A one-off research task is temporary or transient; a standing PM is permanent.
  - **Restart intensity**: "If more than MaxR number of restarts occur in the last MaxT seconds, the supervisor
    terminates all the child processes and then itself", and the next supervisor up decides what to do. Defaults
    are 1 restart in 5 seconds. The point is "to prevent a situation where a process repeatedly dies for the same
    reason". For agents this is the crash-loop guard: an agent that fails five times on the same task should
    escalate, not burn tokens forever. The guide also warns that nested intensities multiply.
  - **Shutdown**: `brutal_kill` kills unconditionally; an integer timeout sends `shutdown`, waits, then kills;
    `infinity` for subtrees. This is the exact shape of stopping an agent: ask it to stop, give it time to save,
    then kill. A gen_server that needs to clean up traps exits and gets `terminate(shutdown, State)` (gen_server
    Behaviour, "Stopping").
  - **Automatic shutdown and significant children**: a supervisor can stop itself when significant children
    finish (`auto_shutdown`), which fits a team that should disband when its task is done.
  - **gen_server**: `call` (request and reply) versus `cast` (fire and forget). Steering an agent is usually a
    cast; asking it a question is a call with a timeout.
  - **gen_statem**: explicit state machines with state enter calls, postponing events until a later state, and
    state, event and generic timeouts (gen_statem Behaviour). Agent lifecycles (idle, working, waiting for review,
    blocked) map onto this; "postpone" is how an agent defers a steering message until it reaches a safe point.
  - **Code loading**: a module can exist in two versions, current and old, running at the same time; processes
    move to new code on a fully qualified call, and loading a third version purges the old one and kills
    processes still in it (Compilation and Code Loading). That is the model for rolling out a new agent prompt
    while old conversations finish.
  - **Distribution**: "Message passing between processes at different nodes, as well as links and monitors, are
    transparent when pids are used", while registered names are local to a node (Distributed Erlang). Node
    security is a shared cookie, which the docs say is protection "against accidental misuse", not cryptographic
    security, and traffic is clear text by default. Location transparency is real, but trust between machines
    needs more than Erlang's default.
- **Key sources**: https://www.erlang.org/doc/system/design_principles.html (and `sup_princ.html`,
  `gen_server_concepts.html`, `statem.html`, reference manual `code_loading.html`, `distributed.html`). The site
  failed my reader with a certificate error, so I read the same documents from the OTP source:
  https://github.com/erlang/otp/tree/master/system/doc/design_principles and
  https://github.com/erlang/otp/tree/master/system/doc/reference_manual
- **Read first?**: yes, third: Supervisor Behaviour in full, then gen_server, then gen_statem.

## Erlang and OTP in Action (Logan, Merritt, Carlsson, 2010)

- **What it is**: a book on building real OTP applications, by Martin Logan, Eric Merritt and Richard Carlsson,
  foreword by Ulf Wiger. Manning, November 2010, ISBN 9781933988788 (Manning page).
- **What it teaches for agents**: how applications, supervision trees and releases fit together in a working
  system, beyond single processes.
- **Key sources**: Manning: https://www.manning.com/books/erlang-and-otp-in-action
- **Length**: 432 pages (Manning page).
- **Read first?**: no. Pick this or Designing for Scalability, not both.

## Designing for Scalability with Erlang/OTP (Cesarini, Vinoski, 2016)

- **What it is**: Francesco Cesarini and Steve Vinoski, O'Reilly, 2016 (as cited in several papers in search
  results). Covers OTP behaviours, then system design for availability, reliability and scale, including
  distributed architecture patterns.
- **What it teaches for agents**: the later chapters on designing for availability and on distributed system
  trade-offs apply directly to running many long-lived agents across machines.
- **Key sources**: O'Reilly: https://www.oreilly.com/library/view/designing-for-scalability/9781449361556/ (my
  reader was blocked, so details beyond author, publisher and year are unchecked).
- **Read first?**: no. The best second book if you go deep; read after LYSE.

## Erlang in Anger (Fred Hebert)

- **What it is**: a free ebook on operating and debugging Erlang systems in production, "how to be the Erlang
  medic in a time of war" (book page).
- **What it teaches for agents**: what to look at when a system of many processes misbehaves: overloaded
  mailboxes, memory, tracing. Agent fleets need the same habits: mailbox length per agent, who is slow, where
  messages pile up.
- **Key sources**: free PDF: https://www.erlang-in-anger.com/
- **Length**: 93 PDF pages (checked, v1.1.0).
- **Read first?**: no. Read when you build monitoring for agents.

## Elixir and Gleam (BEAM languages that reuse OTP)

- **What it is**: Elixir and Gleam run on the Erlang VM and use the same processes and supervisors. Elixir's
  guide teaches supervisors and `Registry`, a local registry that can name processes with any value, for example
  `{:via, Registry, {KV, "shopping"}}` (Elixir guide, "Registries and supervision trees"). Gleam OTP is "not a
  distinct OTP-inspired framework" but typed bindings to OTP, where an actor's messages are a typed union and a
  reply goes to a typed `Subject` (gleam_otp docs).
- **What it teaches for agents**: Registry-style naming by arbitrary key is how you address "the agent for ticket
  am-o8tj" rather than a pid. Gleam shows the message protocol of an actor as a type, which is what a schema for
  inter-agent messages should be.
- **Key sources**: https://hexdocs.pm/elixir/supervisor-and-application.html ; https://hexdocs.pm/gleam_otp/ ;
  book: Saša Jurić, "Elixir in Action", 3rd edition, Manning, February 2024, ISBN 9781633438514, 416 pages
  (Manning page: https://www.manning.com/books/elixir-in-action-third-edition).
- **Read first?**: no. Elixir in Action is a good alternative to Erlang books if you prefer Elixir syntax.

## Reading order

1. Armstrong, CACM 2010 "Erlang" (short warm-up).
2. Armstrong thesis, chapters 2, 4 and 5.
3. Learn You Some Erlang: "Errors and Processes" and "Who Supervises The Supervisors?".
4. OTP Design Principles: Supervisor Behaviour, gen_server, gen_statem.
5. Optional: "A History of Erlang"; one OTP book (Designing for Scalability or Erlang and OTP in Action); Erlang
   in Anger when you build monitoring.

## Problems this answers

- **A worker agent crashes or goes off the rails**: let it crash, supervisor restarts it from a clean state
  (Armstrong 4.4, 5.2; OTP Supervisor Behaviour).
- **Crash loops burning tokens**: restart intensity, then escalate to the supervisor above (OTP Supervisor
  Behaviour, "Maximum Restart Intensity").
- **Highly available PM or lead**: permanent child under a supervisor plus a registered name, so the role
  survives restarts (OTP restart types; LYSE "Naming Processes").
- **Leads and workers that depend on each other**: links and one_for_all or rest_for_one (LYSE; OTP).
- **Watching an agent without dying with it**: monitors (LYSE).
- **Lost messages**: assume none are guaranteed; acknowledge (Armstrong 2.4.3).
- **A lead blocked by a hung worker**: asynchronous messaging and call timeouts (Armstrong 2.4.3; gen_server
  call).
- **Stopping an agent**: shutdown with a grace period, then kill; terminate callback for cleanup (OTP shutdown;
  gen_server "Stopping").
- **Steering mid-task**: cast a message; gen_statem postpone defers it to a safe state (OTP gen_statem).
- **Who may steer or stop an agent**: whoever holds its name (Armstrong, name distribution problem).
- **Upgrading an agent while it runs**: two code versions at once (OTP Compilation and Code Loading).
- **Agents on several machines**: location-transparent pids, but node trust is weak by default (Distributed
  Erlang).
- **A team that disbands when done**: auto_shutdown with significant children (OTP Supervisor Behaviour).

## Sources checked

- https://erlang.org/download/armstrong_thesis_2003.pdf (downloaded and read)
- https://www.labouseur.com/courses/erlang/history-of-erlang-armstrong.pdf (preprint of "A History of Erlang")
- https://cacm.acm.org/research/erlang/
- https://pragprog.com/titles/jaerlang2/programming-erlang-2nd-edition/
- https://www.manning.com/books/erlang-and-otp-in-action
- https://www.manning.com/books/elixir-in-action-third-edition
- https://learnyousomeerlang.com/content
- https://learnyousomeerlang.com/errors-and-processes
- https://learnyousomeerlang.com/supervisors
- https://www.erlang-in-anger.com/ and https://s3.us-east-2.amazonaws.com/ferd.erlang-in-anger/text.v1.1.0.pdf
- https://raw.githubusercontent.com/erlang/otp/master/system/doc/design_principles/sup_princ.md
- https://raw.githubusercontent.com/erlang/otp/master/system/doc/design_principles/gen_server_concepts.md
- https://raw.githubusercontent.com/erlang/otp/master/system/doc/design_principles/statem.md
- https://raw.githubusercontent.com/erlang/otp/master/system/doc/reference_manual/code_loading.md
- https://raw.githubusercontent.com/erlang/otp/master/system/doc/reference_manual/distributed.md
- https://hexdocs.pm/elixir/supervisor-and-application.html
- https://hexdocs.pm/gleam_otp/
- Tried and blocked: www.erlang.org/doc (certificate error), dl.acm.org (Cloudflare), oreilly.com (block page),
  kth.diva-portal.org (bot check).
