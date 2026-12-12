# Multi-agent systems research: BDI, speech acts, contract net, blackboards, KQML and FIPA

Ticket am-563z. The multi-agent systems (MAS) field spent decades (Smith's contract net is from 1980, the FIPA standards from 2002) on the exact questions LLM agent
builders now face: what an agent is, how agents talk, how one hands work to another, how a shared workspace
works, how an agent keeps or drops a goal, and how a platform stops an agent. Most of it was built before
anyone could make the "reasoning" part work, so the reasoning theory aged badly while the coordination
protocols aged well. This note covers the coordination side in depth and the reasoning side only where it
teaches something about steering and stopping.

One link to the rest of the project, in the field's own words: Wooldridge and Jennings (1995) say that in
mainstream computer science "the notion of an agent as a self-contained, concurrently executing software
process, that encapsulates some state and is able to communicate with other agents via message passing, is
seen as a natural development of the object-based concurrent programming paradigm (Agha, 1986 ...)". That is
the actor model (see notes/actors.md). MAS research is what people built on top of actors when they wanted
the actors to negotiate.

## Smith, "The Contract Net Protocol" (1980)

- **What it is**: Reid G. Smith's protocol for handing out tasks in a distributed problem solver, IEEE
  Transactions on Computers, vol. C-29, no. 12, December 1980 (header of the PDF). A node with a task
  (the **manager**) broadcasts a **task announcement**; nodes that can do it send **bids**; the manager
  **awards** the contract; the winner (the **contractor**) does the work and sends **reports**. "Individual
  nodes are not designated a priori as managers or contractors; these are only roles", and a contractor "may
  further partition a task and award contracts to other nodes. It is then the manager for those contracts.
  This leads to the hierarchical control structure that is typical of task-sharing."
- **What it teaches for agents**: this is the PM, lead and worker pattern, written down in 1980 with the
  details LLM frameworks still leave out:
  - Task announcements carry an **eligibility specification** (who may bid) and an **expiration time**
    ("a deadline for receiving bids"). A delegation request that says who may take it and when the offer
    lapses stops two workers grabbing one task and stops a task waiting forever.
  - Contractors send **interim reports** as well as final ones, so a manager can watch progress.
  - **Stop a whole tree**: "The manager can also terminate contracts with a termination message. The
    contractor receiving such a message terminates execution of the contract indicated in the message and
    all of its outstanding subcontracts." Cancellation that cascades down the delegation tree is part of the
    original protocol, which is exactly Shane's S5 and Lesse's kill-switch problem (17) at the scale of one
    task.
  - **Node available** messages let idle workers advertise themselves, the reverse direction (pull instead
    of push), and **directed awards** skip bidding when the manager already knows who should do it.
  - The manager stays responsible for "monitoring the execution of a task and processing the results", so
    responsibility for a task never floats free of a named node.
- **Key sources**:
  - Smith 1980, author's copy: https://www.reidgsmith.com/The_Contract_Net_Protocol_Dec-1980.pdf (IEEE page:
    https://ieeexplore.ieee.org/document/1675516/).
  - Shoham and Leyton-Brown, Multiagent Systems, section 2.3.1 "From contract nets to auction-like
    optimization" (free book, see below), for how contract nets turned into auction theory.
  - FIPA Contract Net Interaction Protocol, FIPA spec SC00029H (the standard version; see the FIPA section).
- **Length**: 10 pages (PDF checked).
- **Read first?**: yes, first in this topic. It is short, concrete, and maps one to one onto agent
  delegation.

## Davis and Smith, "Negotiation as a Metaphor for Distributed Problem Solving" (1983)

- **What it is**: Randall Davis and Reid Smith's follow-up paper in Artificial Intelligence (Elsevier,
  https://www.sciencedirect.com/science/article/pii/0004370283900152; found through search, not opened). It
  argues for negotiation (announce, bid, award) as the general way loosely coupled problem solvers share
  tasks, and contrasts task sharing with result sharing.
- **What it teaches for agents**: the framing that delegation is a negotiation between parties that each
  know something the other does not (the worker knows its load and skills, the manager knows the task), not
  a function call. An orchestrator that just assigns work throws away the worker's knowledge of whether it
  can do the job now.
- **Key sources**: ScienceDirect page above. Not checked for a free copy; read Smith 1980 instead if no
  library access.
- **Read first?**: no, optional after Smith 1980.

## Hearsay-II (Erman, Hayes-Roth, Lesser, Reddy 1980) and the blackboard model (Nii 1986)

- **What it is**: Hearsay-II was a speech-understanding system. Its paper, "The Hearsay-II
  Speech-Understanding System: Integrating Knowledge to Resolve Uncertainty", appeared in ACM Computing
  Surveys 12(2), 1980 (DOI 10.1145/356810.356816, cited in https://en.wikipedia.org/wiki/Blackboard_system).
  It made the **blackboard architecture** famous: independent specialist modules (**knowledge sources**)
  read and write a shared structured workspace (the **blackboard**), and a **control** component decides
  which knowledge source runs next. Wikipedia's summary: the control shell exists because, like "eager
  human specialists", knowledge sources "need a moderator to prevent them from trampling each other in a mad
  dash to grab the chalk". H. Penny Nii's two-part survey in AI Magazine (1986) is the standard
  explanation: "Blackboard Systems, Part One: The Blackboard Model of Problem Solving and the Evolution of
  Blackboard Architectures" (DOI 10.1609/aimag.v7i2.537) and "Part Two: Blackboard Application Systems ..."
  (https://ojs.aaai.org/index.php/aimagazine/article/view/550). BB1 later applied the blackboard model to
  its own control decisions (Wikipedia, same page).
- **What it teaches for agents**:
  - A shared workspace plus a scheduler is an alternative to agents messaging each other. Shane's rooms
    (S2) and every "shared scratchpad" or "shared task list" multi-agent design are blackboards. The
    blackboard literature says the hard part is the **control** component: who gets to act on the board
    next, and how to stop specialists overwriting each other. LLM group chats that let "the next speaker"
    be chosen by a model are blackboards with an untested control policy.
  - Contributions on the board are partial hypotheses with ratings, not facts. That matters for Lesse's
    poisoned memory problem (12): a shared store needs provenance and confidence on each entry, which the
    blackboard systems had and most agent memories lack.
  - Opportunistic problem solving (whatever specialist can make progress now, acts) fits agents that idle
    a lot (Lesse 2): nothing waits on a fixed pipeline.
- **Key sources**:
  - Erman et al. 1980, ACM Digital Library: https://dl.acm.org/doi/10.1145/356810.356816 (the ACM library
    has been open access since January 2026, per notes/capabilities.md). Not opened here.
  - Nii 1986 part one: https://ojs.aaai.org/aimagazine/index.php/aimagazine/article/view/537 (AAAI's open
    journal site; the page did not load through the reader, the DOI came from search).
  - Nii 1986 part two: https://ojs.aaai.org/index.php/aimagazine/article/view/550.
- **Read first?**: yes, Nii part one is step 4 in this topic. Hearsay-II itself is optional history.

## Speech act theory: Austin (1962) and Searle (1969)

- **What it is**: philosophy of language. J. L. Austin's "How to Do Things with Words" (published
  posthumously in 1962, per https://en.wikipedia.org/wiki/Speech_act) argued that many utterances do
  something rather than describe something ("I promise", "I order you"), and split an utterance into the
  locutionary act (what is said), the illocutionary act (what is done in saying it: asking, ordering,
  promising) and the perlocutionary act (the effect on the hearer). John Searle's "Speech Acts" (Cambridge
  University Press, 1969, as cited in the FIPA Communicative Act Library) refined this, with what Wikipedia
  calls a "psychological interpretation (based on beliefs, intentions, etc.)".
- **What it teaches for agents**: this is the root of every typed agent message. KQML's spec says "A KQML
  message is called a performative, in that the message is intended to perform some action by virtue of
  being sent. (The term is from speech act theory.)" FIPA's act library cites Searle 1969 directly. The
  lesson for LLM agents: separate the **force** of a message (request, inform, propose, refuse, cancel) from
  its **content**. An agent message that is only free text ("could you look at X?") leaves the receiver to
  guess whether it was an order, a question or a suggestion, which is how injected text gets treated as an
  instruction (Lesse 11). A typed envelope with an explicit act lets the receiver apply rules by act
  ("requests from unknown senders are refused", "informs never trigger tool calls").
- **Key sources**: Austin 1962 and Searle 1969 are books in print (library or bookshop). Shoham and
  Leyton-Brown, Multiagent Systems, section 8.3 "'Doing by talking' II: speech-act theory" is a free, short
  computer-science treatment and the better first read.
- **Read first?**: read the Shoham and Leyton-Brown section, not the books.

## KQML (Finin et al., draft spec 1993)

- **What it is**: the Knowledge Query and Manipulation Language, from the DARPA Knowledge Sharing
  Initiative. The draft spec is dated June 15, 1993, by the External Interfaces Working Group (Tim Finin
  and Jay Weber co-chairs; Wiederhold, Genesereth, Fritzson, McKay and others). A KQML message is a
  **performative** wrapped around content in any content language. The spec defines performatives such as
  `tell`, `untell`, `deny`, `ask-if`, `ask-all`, `achieve`, `advertise`, `subscribe`, `forward`,
  `broker-one`, `recruit-one`, `sorry` and `error` (all found in the spec text). It also defines
  **facilitators**: agents that route, broker and recruit on behalf of others ("broker-one ... the recruited
  agent will forward its response directly to the original sender"). Finin, Fritzson, McKay and McEntire's
  CIKM 1994 paper "KQML as an agent communication language" (http://dl.acm.org/citation.cfm?id=191322,
  from search, not opened) is the usual citation. Labrou and Finin later gave KQML a formal semantics and conversation
  policies ("Semantics and Conversations for an Agent Communication Language",
  https://arxiv.org/abs/cs/9809034).
- **What it teaches for agents**:
  - The envelope / content split: KQML does not care what language the content is in, only what act is
    being performed. MCP and A2A both repeat this (a JSON-RPC method plus free-form parts).
  - `advertise` plus facilitators is service discovery for agents: an agent says what it can do, a broker
    matches requests to it. A2A's Agent Cards are the same idea (see notes/agent-frameworks.md).
  - `sorry` and `error` as first-class replies: an agent that cannot help says so in a typed way rather
    than going silent, which is what makes timeouts and lost messages (S3) detectable.
  - The semantics argument that followed (what exactly does `tell` commit the sender to?) is a warning:
    nobody agreed, and the mentalistic semantics were never checkable from outside the agent.
- **Key sources**:
  - KQML draft spec, UMBC: http://www.csee.umbc.edu/~finin/papers/kqmlspec.pdf (author's site).
  - Labrou and Finin, arXiv cs/9809034 (free).
  - Wikipedia overview: https://en.wikipedia.org/wiki/Knowledge_Query_and_Manipulation_Language.
- **Length**: draft spec 34 pages; Labrou and Finin 8 pages (both PDFs checked).
- **Read first?**: skim the spec's performative list; FIPA ACL superseded it.

## FIPA ACL, interaction protocols and agent management (FIPA standards, 2002; JADE)

- **What it is**: the Foundation for Intelligent Physical Agents standardised agent communication. The
  standard documents that matter, each with status "Standard" dated 2002/12/03 in its header:
  - **FIPA Communicative Act Library** (SC00037J): 22 communicative acts, from Accept Proposal, Agree,
    Cancel, Call for Proposal, Confirm, Disconfirm, Failure, Inform, through Not Understood, Propagate,
    Propose, Proxy, Query If, Query Ref, Refuse, Reject Proposal, Request, Request When, Request Whenever
    and Subscribe (table of contents, sections 3.1 to 3.22). Each act has a feasibility precondition and a
    rational effect in a modal logic that the spec says "is similar in many aspects to that of [Cohen90]",
    meaning Cohen and Levesque's theory of intention.
  - **FIPA ACL Message Structure** (SC00061G): the envelope. Besides sender, receiver and content it has
    "control of conversation" fields: `protocol`, `conversation-id` ("used to identify the ongoing sequence
    of communicative acts that together form a conversation"), `reply-with`, `in-reply-to` and `reply-by`
    ("the latest time by which the sending agent would like to receive a reply").
  - **Interaction protocols**: FIPA Request (SC00026H: request, then agree or refuse, then inform-done,
    inform-result or failure) and FIPA Contract Net (SC00029H, Smith's protocol with cfp, propose, refuse,
    accept-proposal, reject-proposal).
  - **FIPA Agent Management** (SC00023K): every agent platform has one mandatory **Agent Management System
    (AMS)**. "Each agent must register with an AMS in order to get a valid AID" (agent identifier), the AMS
    "exerts supervisory control", and it "can request that an agent performs a specific management function,
    such as quit (that is, terminate all execution on its AP) and has the authority to forcibly enforce the
    function if such a request is ignored." The spec defines an agent life cycle with states Initiated,
    Active, Suspended, Waiting, Transit and Unknown, and transitions including suspend, resume, wait, wake
    up, quit and destroy (Figure 3). A **Directory Facilitator (DF)** is the yellow pages.
  - **JADE** (Java Agent DEvelopment Framework) was the main open-source FIPA platform
    (https://jade.tilab.com/; the site blocked the reader). The book is Bellifemine, Caire and Greenwood,
    "Developing Multi-Agent Systems with JADE" (Wiley); not checked further.
- **What it teaches for agents**: FIPA is the most complete answer to "what should an agent message look
  like", and most of it maps straight onto today's problems:
  - `conversation-id` plus `in-reply-to` is how you thread replies across many parallel dialogues, which
    LLM agent rooms usually reconstruct from free text.
  - `reply-by` is a deadline in the message itself, so the sender knows when to stop waiting and the
    receiver knows when the answer is useless (lost messages, S3).
  - **Agree** versus **Refuse** before the work, then **Inform** or **Failure** after: the receiver commits
    or declines explicitly, so a manager never has to guess whether a worker took the job. A2A's task states
    (`REJECTED`, `WORKING`, `FAILED`, `COMPLETED`) are the same shape (notes/agent-frameworks.md).
  - **Not Understood** as a reply type: the receiver can say "I could not parse that" instead of improvising.
  - **Cancel** is its own act. **Proxy** and **Propagate** model delegation of a message through a
    middleman, which is where Lesse's agent-to-agent trust (9) bites.
  - The AMS is a platform-level supervisor with forced quit and suspend/resume over every registered agent,
    plus an identity issued at registration. That is Lesse's kill switch (17) and agent identity (4), and
    Shane's stop (S5) and steer-by-suspend (S4), specified in 2002. What FIPA did not specify is
    restart-on-failure (that is Erlang's supervisor, notes/erlang-otp.md) or durable mailboxes.
  - What failed: the logic-based semantics of each act (the "rational effect") could not be verified from
    outside an agent, so in practice JADE programs used the act names as message types and ignored the
    semantics. Keep the envelope and protocols; skip the modal logic.
- **Key sources**:
  - FIPA specs, official: http://www.fipa.org/repository/standardspecs.html (the site showed a bot-check
    page to the reader; the PDFs were fetched from the Internet Archive, e.g.
    https://web.archive.org/web/2023id_/http://www.fipa.org/specs/fipa00061/SC00061G.pdf). FIPA specs are
    freely published.
  - FIPA Request protocol via the Internet Archive:
    https://web.archive.org/web/2019id_/http://www.fipa.org/specs/fipa00026/SC00026H.pdf.
  - FIPA Agent Management via the Internet Archive:
    https://web.archive.org/web/2019id_/http://www.fipa.org/specs/fipa00023/SC00023K.pdf.
  - Overview: https://en.wikipedia.org/wiki/Agent_Communications_Language.
- **Length**: ACL Message Structure 11 pages; Communicative Act Library 45 pages; Request protocol 8 pages;
  Agent Management 40 pages (all PDFs checked). The Contract Net protocol PDF did not download.
- **Read first?**: yes. ACL Message Structure (step 2) and the Agent Management life cycle section (step 3)
  are the two most useful documents in this topic for an agent platform builder.

## Bratman, "Intention, Plans, and Practical Reason" (1987)

- **What it is**: Michael Bratman's philosophy book (first published 1987; CSLI Publications reissue 1999, per
  https://en.wikipedia.org/wiki/Michael_Bratman), arguing that "intention is a distinctive practical
  attitude marked by its pivotal role in planning for the future." Intentions are commitments to partial
  plans that resist reconsideration and constrain what other options an agent even considers.
- **What it teaches for agents**: the reason BDI exists. An agent that re-plans from scratch every time new
  information arrives never finishes anything; one that never reconsiders runs into walls. Commitment is a
  resource that has to be managed. This is the theory behind steering (S4): a steering message is new
  information that should cause reconsideration of some intentions and not others.
- **Key sources**: the book (library; in print from CSLI). The BDI papers below summarise the parts that
  matter for software.
- **Read first?**: no. Read Rao and Georgeff 1995 instead.

## Rao and Georgeff: BDI logic (1991) and "BDI Agents: From Theory to Practice" (1995)

- **What it is**: Anand Rao and Michael Georgeff (Australian Artificial Intelligence Institute) turned
  Bratman's theory into a logic and an architecture. "Modeling Rational Agents within a BDI-Architecture"
  (Australian AI Institute Technical Note 14, February 1991; also in a conference proceedings, ACM
  DL 10.5555/3087158.3087205) models beliefs, desires (goals) and intentions as separate
  modal operators and defines three **commitment strategies**: a **blindly committed** agent "maintains her
  intentions until she actually believes that she has achieved them"; a **single-minded** agent "maintains
  her intentions as long as she believes that they are still options"; an **open-minded** agent "maintains
  her intentions as long as these intentions are still her goals". "BDI Agents: From Theory to Practice"
  (ICMAS-95) connects the logic to the PRS and dMARS systems and explains why reconsideration must be
  bounded: "it is possible to limit the frequency of reconsideration and thus achieve an appropriate
  balance between too much reconsideration and" too little.
- **What it teaches for agents**:
  - The three commitment strategies are three stop semantics. Blind: the agent keeps going until it thinks
    it is done (today's default LLM agent loop, and the source of Lesse's "well-intentioned persistence"
    problem, 18). Single-minded: it drops the goal once it believes the goal is impossible. Open-minded: it
    drops the goal when its principal no longer wants it, which is what a steering or cancel message
    should cause. Being explicit about which one an agent runs answers "will it stop when I tell it to?"
  - Separating beliefs (what the agent thinks is true) from desires (what it was asked for) from
    intentions (what it is currently committed to) gives a vocabulary for steering: update a belief, add or
    withdraw a desire, or force reconsideration of an intention.
  - BDI agents run an event loop over a plan library with triggering events. That is close to an actor's
    receive loop with a behaviour, which is why BDI platforms run naturally on actor runtimes.
- **Key sources**:
  - Rao and Georgeff 1995, AAAI open proceedings: https://cdn.aaai.org/ICMAS/1995/ICMAS95-042.pdf.
  - Rao and Georgeff 1991, technical note copy hosted by Jose M. Vidal:
    https://jmvidal.cse.sc.edu/library/rao91a.pdf (ACM page: https://dl.acm.org/doi/10.5555/3087158.3087205).
  - Overview: https://en.wikipedia.org/wiki/Belief%E2%80%93desire%E2%80%93intention_software_model.
- **Length**: 1995 paper, 8 pages (PDF checked).
- **Read first?**: yes, the 1995 paper is step 5. The 1991 paper only for the commitment strategies section.

## Cohen and Levesque, "Intention is Choice with Commitment" (1990)

- **What it is**: Philip Cohen and Hector Levesque, Artificial Intelligence 42(2-3), March 1990, pages
  213-261 (ScienceDirect, marked "Open archive":
  https://www.sciencedirect.com/science/article/pii/0004370290900555). A logic of intention as a
  persistent goal: an agent keeps a goal until it believes the goal is achieved, impossible, or no longer
  relevant. FIPA built its act semantics on it (FIPA SC00037J cites [Cohen90]).
- **What it teaches for agents**: the precise conditions under which an agent should drop a goal, which is
  the formal version of "when should my agent stop?". Their later work on joint intentions (teams that
  must tell each other when a shared goal is achieved or impossible) is the basis for "tell the team when
  you give up", not covered here.
- **Key sources**: ScienceDirect open archive (free).
- **Length**: 49 pages (from the page range above).
- **Read first?**: no; reference for the theory behind FIPA and BDI.

## Wooldridge and Jennings, "Intelligent Agents: Theory and Practice" (1995)

- **What it is**: Michael Wooldridge and Nicholas Jennings' survey in the Knowledge Engineering Review
  (1995), the paper that fixed the field's definition of an agent. Their **weak notion of agency**: autonomy,
  **social ability** ("agents interact with other agents (and possibly humans) via some kind of
  agent-communication language"), **reactivity** and **pro-activeness** ("goal-directed behaviour by taking
  the initiative"). They suggest thinking of an agent "as a kind of UNIX-like software process" with those
  properties, and tie it explicitly to Agha's actors (quoted at the top of this note). The survey then
  covers agent theories (BDI logics), architectures (deliberative, reactive, hybrid) and languages.
- **What it teaches for agents**: the clean statement that an agent is a process with state that talks by
  messages, so the engineering questions are process questions (identity, lifecycle, messaging,
  supervision) before they are reasoning questions. A good antidote to frameworks that model agents as
  prompts.
- **Key sources**: author's copy, Oxford: https://www.cs.ox.ac.uk/people/michael.wooldridge/pubs/ker95.pdf
  (scanned, no text layer); a text copy of the preprint is hosted at CMU:
  https://www.cs.cmu.edu/~motionplanning/papers/sbp_papers/integrated1/woodridge_intelligent_agents.pdf.
- **Length**: Oxford copy 38 pages; CMU preprint 62 pages (both PDFs checked; different layouts).
- **Read first?**: read section 1 (what an agent is) only; the rest is a 1995 survey.

## Shoham, agent-oriented programming (1990, 1993) and Shoham and Leyton-Brown, "Multiagent Systems" (2009)

- **What it is**:
  - Yoav Shoham introduced **agent-oriented programming** in a 1990 Stanford technical report
    (STAN-CS-90-1335) and the paper "Agent-Oriented Programming", Artificial Intelligence 60(1):51-92, 1993
    (both per https://en.wikipedia.org/wiki/Agent-oriented_programming). Agents have a mental state made of
    beliefs, **commitments** and capabilities, and his language AGENT0 makes messages speech acts that
    change those states.
  - Shoham and Kevin Leyton-Brown's textbook "Multiagent Systems: Algorithmic, Game-Theoretic, and Logical
    Foundations" (Cambridge University Press, 2009). The authors give away an electronic copy: "You are
    invited to use it without restriction for screen viewing", and they ask readers to link to
    http://www.masfoundations.org rather than to the PDF itself (https://www.masfoundations.org/download.html).
    Chapters that matter here: 1 and 2 (distributed constraint satisfaction and distributed optimisation,
    including 2.3.1 on contract nets), 8 (Communication, including 8.3 on speech acts), 9 to 11 (voting,
    mechanism design, auctions), 13 and 14 (logics of knowledge, belief and intention, including 13.4
    "Common knowledge, and an application to distributed systems").
- **What it teaches for agents**: AOP is the first "agents are programs whose state is commitments and whose
  messages are speech acts". The textbook is the best free source for the game-theory side: what happens
  when agents are self-interested or can lie, which matters once agents from different owners talk (A2A
  between companies, Lesse 9). Section 13.4 links common knowledge to the coordinated attack problem, the
  same impossibility result that sits under consensus (notes/consensus.md).
- **Key sources**: book page and free PDF via http://www.masfoundations.org (follow "eBook Download");
  Shoham 1993 via the ScienceDirect DOI 10.1016/0004-3702(93)90034-9 (not opened).
- **Length**: the free PDF (revision 1.1) is 532 pages (checked); its page numbers differ from the print
  book.
- **Read first?**: chapter 8 section 8.3 yes (with speech acts); section 2.3.1 with contract nets; the rest
  as reference.

## Wooldridge, "An Introduction to MultiAgent Systems" (2nd edition, 2009)

- **What it is**: Michael Wooldridge's undergraduate textbook, second edition published May 2009 by John
  Wiley & Sons, ISBN 978-0470519462 (https://www.cs.ox.ac.uk/people/michael.wooldridge/pubs/imas/IMAS2e.html).
  The page says the first edition "became the standard undergraduate reference work for the field" and
  that the second adds chapters on ontologies, voting, auctions, bargaining, coalition formation and
  argumentation. The author's page links free lecture slides and videos.
- **What it teaches for agents**: the most readable single tour of the field: agent architectures,
  communication (speech acts, KQML, FIPA), cooperation (contract net, blackboard), and negotiation.
- **Key sources**: the book (Wiley; libraries). No free copy found; the author's site has free slides
  (same page). The first edition's legacy site is linked from that page.
- **Read first?**: use as the backbone if you want one book. The free alternative is Shoham and
  Leyton-Brown plus the original papers above.

## AgentSpeak(L) (Rao 1996) and Jason (Bordini, Hübner, Wooldridge 2007)

- **What it is**: Anand Rao's 1996 AgentSpeak(L), "BDI Agents Speak Out in a Logical Computable Language"
  (MAAMAW-96, per https://en.wikipedia.org/wiki/AgentSpeak), is a programming language for BDI agents:
  plans triggered by events, with beliefs as facts. **Jason** "is an interpreter for an extended version of
  AgentSpeak. It implements the operational semantics of that language, and provides a platform for the
  development of multi-agent systems" (https://jason-lang.github.io/). The book is Bordini, Hübner and
  Wooldridge, "Programming Multi-Agent Systems in AgentSpeak using Jason", Wiley, November 2007, 304 pages,
  ISBN 978-0-470-02900-8 (Wiley product page).
- **What it teaches for agents**: what a BDI agent looks like as running code: a reasoning cycle that takes
  one event, picks an applicable plan, and pushes it onto an intention stack, with speech-act messages
  (tell, achieve, askOne) between agents. The reasoning cycle is the closest classical ancestor of an LLM
  agent loop, and it has explicit points where new messages are read and intentions can be suspended or
  dropped, which is what a steerable agent loop needs (S4).
- **Key sources**: Jason site (free software); the book (Wiley; libraries); Rao 1996 via Springer LNCS
  (DOI 10.1007/BFb0031845, found through search, not opened).
- **Length**: book 304 pages (publisher page).
- **Read first?**: no. Optional, for someone who wants to see a BDI loop in code.

## Minsky, "The Society of Mind" (1986)

- **What it is**: Marvin Minsky's book (Simon & Schuster, 1986), which "constructs a model of human
  intelligence step by step, built up from the interactions of simple parts called agents, which are
  themselves mindless" (https://en.wikipedia.org/wiki/Society_of_Mind).
- **What it teaches for agents**: the popular source of the idea that intelligence can come from many small
  cooperating agents. It is an inspiration, not an engineering text: nothing in it addresses identity,
  failure, or stopping. Useful mostly to recognise where "society of agents" marketing language comes from.
- **Key sources**: the book (libraries, in print).
- **Read first?**: no.

## Electronic institutions and normative multi-agent systems

- **What it is**: a line of work (associated with Noriega, Sierra, Esteva and Rodríguez-Aguilar at the
  IIIA-CSIC in Barcelona; authorship and dates not verified here) that treats an open multi-agent system like an institution: the
  platform defines roles, "scenes" (structured conversations with allowed moves), and norms (obligations,
  permissions, prohibitions), and checks every message against them. Normative MAS generalises this to
  norms with sanctions. Not checked in depth here: the Wikipedia page did not load and the searches for
  Esteva et al. returned nothing useful; the IIIA's "Graded BDI Models" report
  (https://www.iiia.csic.es/media/filer_public/b4/91/b491a43b-4761-434f-aeaa-531df742e8d9/iiia-2005-994.pdf)
  came up but was not read.
- **What it teaches for agents**: the platform, not each agent, enforces who may say what to whom in which
  conversation. That is Lesse's authorization problem (5, 8) and injection spreading between agents (11)
  handled outside the agents' heads: an agent that has been talked into something still cannot send a
  message its role does not permit. Rooms with per-role allowed message types would be an electronic
  institution.
- **Key sources**: gap; needs a follow-up with library access (Esteva et al. 2001 "On the formal
  specification of electronic institutions"; Noriega's 1997 thesis).
- **Read first?**: no, until the gap is filled.

## Trust and reputation models

- **What it is**: computational models for an agent to decide how much to rely on another, from direct
  experience and from what third parties report. The standard survey is Jordi Sabater and Carles Sierra,
  "Review on Computational Trust and Reputation Models", Artificial Intelligence Review 24, pages 33-60,
  September 2005 (https://link.springer.com/article/10.1007/s10462-004-0041-5). A later survey is
  "Computational trust and reputation models for open multi-agent systems: a review" (Artificial
  Intelligence Review, DOI 10.1007/s10462-011-9277-z; found through search, not opened).
- **What it teaches for agents**: Lesse's question 9, "how does an agent trust another agent that asked it
  for something?", has a 20-year literature. The main lesson: trust is per task and per context, built from
  a record of outcomes, and reputation passed on by others is itself a claim that can be poisoned. The
  capability answer (notes/capabilities.md) is complementary: capabilities bound what a trusted-but-wrong
  agent can do, trust models decide whom to ask in the first place.
- **Key sources**: Sabater and Sierra 2005 on Springer (paywalled; libraries).
- **Length**: 28 pages (from the page range above).
- **Read first?**: no; reference when building agent-to-agent trust.

## Hewitt's critique: from "mental agents" to ORGs

- **What it is**: Carl Hewitt (who created the actor model, notes/actors.md) wrote "Perfect Disruption:
  Causing the Paradigm Shift from Mental Agents to ORGs" for the "Peering" column of IEEE Internet Computing
  (IEEE Xplore document 4747637; preprint at
  http://www-cdr.stanford.edu/~petrie/online/peer2peer/w6peerXgal-08.pdf). He grants that "The Mental Agent
  paradigm has had some success in modeling and simulating human-like behavior" but argues large systems
  should be built as ORGs, "Organizations of Restricted Generality", which "formalize existing practices to
  provide a framework for addressing issues of authority, accountability, scalability, and robustness using
  methods that are analogous to human organizations." ORGs "are structured around organizational
  commitments defined as information pledged", contracts between them "will often be inconsistent", and
  ORGs "can be implemented by actors". He also argues that requiring a consistent shared ontology is a
  mistake because "A single inconsistency can allow anything and everything to be inferred."
- **What it teaches for agents**: the strongest version of this project's thesis from inside the field.
  Do not model agents by their supposed beliefs and intentions; model the organisation: who has authority,
  who is accountable, what each party has pledged, and how disagreements are negotiated. For LLM agents
  this means roles, commitments and audit trails beat prompts that describe an agent's "personality", and
  the system must tolerate agents holding contradictory information rather than assuming one shared truth.
- **Key sources**: Stanford preprint (free); IEEE Xplore for the published version.
- **Length**: preprint 4 pages (checked).
- **Read first?**: yes, step 6, as the critical counterweight to BDI.

## Reading order

1. Smith 1980, "The Contract Net Protocol" (10 pages). Delegation, deadlines, interim reports, cascading
   termination.
2. FIPA ACL Message Structure, SC00061G (11 pages). The envelope: conversation-id, in-reply-to, reply-by.
3. FIPA Agent Management, SC00023K, sections on the AMS and the agent life cycle. Platform supervision,
   identity at registration, suspend, resume, forced quit.
4. Nii 1986, "Blackboard Systems, Part One". Shared workspace plus control.
5. Rao and Georgeff 1995, "BDI Agents: From Theory to Practice" (8 pages), plus the commitment strategies
   section of Rao and Georgeff 1991. Stop semantics.
6. Hewitt, "Perfect Disruption" (4 pages). The critique.
7. Shoham and Leyton-Brown, Multiagent Systems, section 8.3 (speech acts) and section 2.3.1 (contract nets to
   auctions).
8. Skim: FIPA Communicative Act Library act list and the Request protocol; the KQML performative list.
9. Optional: Wooldridge and Jennings 1995 section 1; Cohen and Levesque 1990; Wooldridge's textbook as a
   backbone; Jason for a BDI loop in code; Sabater and Sierra 2005 for trust.

## Problems this answers

| Agent problem | MAS answer | Source above |
| --- | --- | --- |
| Handing work from a PM or lead to workers (S1) | Announce, bid, award; roles not fixed; contractors subcontract | Contract Net (Smith 1980; FIPA SC00029H) |
| Two workers grab the same task; task waits forever | Eligibility spec and bid expiration time on the announcement | Contract Net |
| Stopping an agent and everything it delegated (S5, Lesse 17) | Termination message that ends the contract and all outstanding subcontracts | Contract Net |
| Platform-wide kill switch and suspend (S5, S4, Lesse 17) | AMS with forced quit, suspend and resume over every registered agent | FIPA Agent Management |
| Agent identity (Lesse 4) | Agent identifier issued by the platform at registration | FIPA Agent Management (AID) |
| Lost or unanswered messages (S3) | `reply-by` deadline in the envelope; explicit agree/refuse, failure, not-understood replies | FIPA ACL; FIPA Request protocol |
| Threading replies across many parallel conversations (S2) | `conversation-id`, `reply-with`, `in-reply-to` | FIPA ACL |
| Treating any text as an instruction (Lesse 11) | Typed message force (request versus inform) separate from content | Speech acts; KQML; FIPA ACL |
| Finding an agent that can do X | Advertise plus facilitator or directory | KQML; FIPA Directory Facilitator |
| Rooms and shared scratchpads (S2) | Blackboard with an explicit control component and rated, attributed entries | Hearsay-II; Nii 1986 |
| Poisoned shared memory (Lesse 12) | Entries as rated hypotheses with source, not facts | Blackboard model |
| Steering a running agent (S4) | Separate beliefs, goals and intentions; bounded reconsideration on new input | Bratman; Rao and Georgeff |
| Agent that will not stop trying (Lesse 18) | Choose the commitment strategy: blind, single-minded or open-minded | Rao and Georgeff 1991 |
| Who may say what to whom (Lesse 5, 8, 11) | Platform-enforced roles, scenes and norms | Electronic institutions (gap) |
| Agent-to-agent trust (Lesse 9) | Trust from outcome history; reputation as a poisonable claim | Sabater and Sierra 2005 |
| Agents holding contradictory information | Organisations with pledged commitments and negotiation, paraconsistent reasoning | Hewitt, Perfect Disruption |

## Sources checked

- https://www.reidgsmith.com/The_Contract_Net_Protocol_Dec-1980.pdf (downloaded; 10 pages)
- https://cdn.aaai.org/ICMAS/1995/ICMAS95-042.pdf (downloaded; 8 pages)
- https://jmvidal.cse.sc.edu/library/rao91a.pdf (downloaded)
- https://www.cs.ox.ac.uk/people/michael.wooldridge/pubs/ker95.pdf (downloaded; 38 pages, scanned)
- https://www.cs.cmu.edu/~motionplanning/papers/sbp_papers/integrated1/woodridge_intelligent_agents.pdf
  (downloaded; 62 pages)
- https://www.masfoundations.org/ and https://www.masfoundations.org/download.html
- http://www.masfoundations.org/mas.pdf (downloaded; 532 pages; not to be linked directly, per the authors)
- https://www.cs.ox.ac.uk/people/michael.wooldridge/pubs/imas/IMAS2e.html
- https://web.archive.org/web/2023id_/http://www.fipa.org/specs/fipa00061/SC00061G.pdf (downloaded; 11 pages)
- https://web.archive.org/web/2023id_/http://www.fipa.org/specs/fipa00037/SC00037J.pdf (downloaded; 45 pages)
- https://web.archive.org/web/2019id_/http://www.fipa.org/specs/fipa00026/SC00026H.pdf (downloaded; 8 pages)
- https://web.archive.org/web/2019id_/http://www.fipa.org/specs/fipa00023/SC00023K.pdf (downloaded; 40 pages)
- http://www.fipa.org/repository/standardspecs.html (blocked by a bot check)
- http://www.csee.umbc.edu/~finin/papers/kqmlspec.pdf (downloaded; 34 pages)
- https://arxiv.org/pdf/cs/9809034v1 (downloaded; 8 pages)
- http://www-cdr.stanford.edu/~petrie/online/peer2peer/w6peerXgal-08.pdf (downloaded; 4 pages)
- https://www.sciencedirect.com/science/article/pii/0004370290900555
- https://link.springer.com/article/10.1007/s10462-004-0041-5
- https://www.wiley.com/en-us/Programming+Multi-Agent+Systems+in+AgentSpeak+using+Jason-p-9780470029008
- https://jason-lang.github.io/
- https://jade.tilab.com/ (did not load)
- https://ojs.aaai.org/aimagazine/index.php/aimagazine/article/view/537 (did not load)
- https://en.wikipedia.org/wiki/Belief%E2%80%93desire%E2%80%93intention_software_model
- https://en.wikipedia.org/wiki/Contract_Net_Protocol
- https://en.wikipedia.org/wiki/Blackboard_system
- https://en.wikipedia.org/wiki/Knowledge_Query_and_Manipulation_Language
- https://en.wikipedia.org/wiki/Agent_Communications_Language
- https://en.wikipedia.org/wiki/AgentSpeak
- https://en.wikipedia.org/wiki/Society_of_Mind
- https://en.wikipedia.org/wiki/Speech_act
- https://en.wikipedia.org/wiki/Michael_Bratman
- https://en.wikipedia.org/wiki/Agent-oriented_programming
