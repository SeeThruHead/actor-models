# Capabilities: object capabilities, delegation tokens and agent identity

Ticket am-qclg. The question for agents: when one agent asks another (or a tool) to do something, whose
authority is used, how small can that authority be, how is it handed on, and how is it taken back? The
object-capability (ocap) line answers this with one rule: a reference is the permission. Holding a reference
to an object is the only way to use it, and references move only by being passed in messages. The modern
identity world (SPIFFE, OAuth Token Exchange, macaroons, UCAN, Biscuit) rebuilds pieces of that rule for
networks of services that were designed around identity and access lists instead.

A short glossary used below:

- **Authority**: what a piece of code can cause, directly or through others. **Permission** is only the
  direct part (Miller 2006, chapter 8 "Permission and Authority").
- **POLA**: principle of least authority. Give each part only the authority its job needs (Miller 2006,
  chapter 21).
- **Attenuation**: handing on a weaker version of what you hold (read-only, one folder, expires Friday).
- **Confused deputy**: a program with its own authority, acting for a client, is tricked into using its
  own authority for the client's purpose (Hardy 1988).

## Dennis and Van Horn, "Programming Semantics for Multiprogrammed Computations" (1966)

- **What it is**: Jack Dennis and Earl Van Horn's MIT paper that introduced the word "capability" for a
  protected pointer that both names an object and carries the rights to use it, held in a per-process
  "C-list". Miller's thesis cites the 1965 MIT technical report version, MIT/LCS/TR-23 (Miller 2006,
  bibliography entry [DH65]); the journal version is in Communications of the ACM, 1966
  (DOI 10.1145/365230.365252). Miller and Shapiro's "Paradigm Regained" (2003) works entirely inside "Dennis
  and van Horn's original capability model" and shows it can express revocation and confinement.
- **What it teaches for agents**: the root idea. An agent should not hold an ambient identity that lets it do
  anything its user can do; it should hold a list of specific things it may use, each one a handle that
  says both "what" and "how". Every later item in this note is a variation on that list.
- **Key sources**:
  - Dennis and Van Horn, CACM 1966, https://dl.acm.org/doi/10.1145/365230.365252. The ACM Digital Library
    has been fully open access since 1 January 2026
    (https://www.acm.org/articles/bulletins/2026/january/acm-open-access), so the ACM copy is the legal free
    one. (The page sat behind a Cloudflare check when I tried it, so I did not open the paper itself.)
  - Miller and Shapiro, "Paradigm Regained: Abstraction Mechanisms for Access Control" (2003), MIT course
    copy https://pdos.csail.mit.edu/6.828/2004/readings/miller03paradigm.pdf. A better first read than the
    1966 paper, because it explains the model and answers the classic objections.
- **Length**: Paradigm Regained, 20 pages (PDF checked).
- **Read first?**: Paradigm Regained yes (step 3). The 1966 paper is optional history.

## Hardy, "The Confused Deputy (or why capabilities might have been invented)" (1988)

- **What it is**: Norm Hardy's short paper in ACM SIGOPS Operating Systems Review, October 1988 (Miller 2006,
  bibliography [Har88a]). The example: a compiler on a commercial timesharing service could write to the
  directory SYSX so it could record usage statistics in (SYSX)STAT. The billing file (SYSX)BILL lived in the
  same directory. A user named (SYSX)BILL as the compiler's debug output file; the compiler's open succeeded
  on the compiler's own rights, and the billing data was overwritten (retold in
  https://en.wikipedia.org/wiki/Confused_deputy_problem, which cites the paper). Miller calls it "the anomaly of identity-based access control that will always
  reappear": by the time the deputy acts, "it does not know why it has which permission", and it "cannot
  choose which permissions will determine if the action is allowed"
  (https://erights.medium.com/norm-hardys-place-in-history-cecf191df641).
- **What it teaches for agents**: this is the central bug of tool-calling agents. An agent with a user's
  OAuth token, or a server with its own service account, receives a request built from untrusted text (an
  email, a web page, another agent's message) that names a resource. If the check is "is this agent allowed
  to touch that resource?", the answer is yes, and the attacker wins. The fix is to make the requester pass
  the authority along with the request (a capability or a narrowly scoped token), so the deputy only ever
  uses what it was handed for this job. The Model Context Protocol's own security guide names the
  confused deputy twice: MCP proxy servers using one static OAuth client ID for many clients, and "token
  passthrough", where a server forwards a token not issued to it and the downstream API "may incorrectly
  trust the token as if it came from the MCP server"
  (https://modelcontextprotocol.io/specification/draft/basic/security_best_practices).
- **Key sources**:
  - Hardy 1988, https://dl.acm.org/doi/10.1145/54289.871709 (ACM open access since January 2026). Norm
    Hardy's own copy at cap-lore.com was blocked from the reading browser, so I have not opened it.
  - Mark S. Miller, "Norm Hardy's Place in History", Medium, https://erights.medium.com/norm-hardys-place-in-history-cecf191df641
    (free). Explains the confused deputy and KeyKOS in plain language.
- **Read first?**: yes, step 1 (with the Miller essay).

## KeyKOS (Gnosis), EROS, and seL4: capability operating systems

- **What it is**: KeyKOS, by Norm Hardy and colleagues at Tymshare and later Key Logic, started as Gnosis in
  the 1970s and was "a capability-based object-oriented operating system that has been in production use
  since 1983" (Bomberger et al., "The KeyKOS Nanokernel Architecture"). Its "keys" are capabilities, and its
  processes are persistent: Miller writes that "KeyKOS processes are immortal; they survive the destruction
  of the hardware they run on" through orthogonal persistence
  (https://erights.medium.com/norm-hardys-place-in-history-cecf191df641). EROS (Shapiro, Smith and Farber,
  "EROS: A Fast Capability System", SOSP 1999; Miller 2006, bibliography [SSF99]) continues the KeyKOS line:
  Jonathan Shapiro is a co-author of the KeyKOS nanokernel paper, and Miller treats the EROS Constructor as
  the counterpart of the KeyKOS Factory for confinement (Miller 2006, chapter 11). seL4 is a modern capability microkernel with a machine-checked proof chain (seL4 whitepaper,
  section 3). In seL4 "a capability is a unique, unforgeable token that constitutes a permission to access
  an entity or object", and the kernel offers Copy, Mint (copy with fewer rights) and Revoke on them
  (https://docs.sel4.systems/Tutorials/capabilities.html).
- **What it teaches for agents**:
  - Long idle state: KeyKOS treated "the process sleeps for weeks, the machine reboots, the process
    continues with exactly its old keys" as normal. Agents that idle for days need the same thing: their
    granted authority persisted with them, not re-derived from a login at wake-up.
  - Mint and Revoke as kernel primitives: delegation with fewer rights, and taking back everything derived
    from one grant, are first-class operations, not policy bolted on later.
  - Isolation with proof: seL4 is the strongest available base for "strongly isolated sandboxed execution
    environments", which Lesse calls for after a compromised agent passes injected instructions on.
- **Key sources**:
  - Bomberger, Hardy, Frantz, Landau, Frantz, Shapiro, Hardy, "The KeyKOS Nanokernel Architecture", MIT
    6.858 course copy https://css.csail.mit.edu/6.858/2014/readings/keykos.pdf.
  - Hardy, "KeyKOS Architecture", SIGOPS Operating Systems Review 19(4), 1985 (Miller 2006, bibliography
    [Har85]). ACM DL, open access. Miller warns it "defines everything mutually recursively" and took him
    several readings.
  - Shapiro, Smith, Farber, "EROS: A Fast Capability System", SOSP 1999, ACM DL (open access). A course copy
    at flint.cs.yale.edu exists but failed TLS checks when I tried it.
  - Heiser, "The seL4 Microkernel: An Introduction", seL4 Foundation whitepaper, revision 1.4.1,
    https://sel4.systems/About/seL4-whitepaper.pdf (free).
  - seL4 capabilities tutorial, https://docs.sel4.systems/Tutorials/capabilities.html (free).
- **Length**: KeyKOS nanokernel paper 18 pages; seL4 whitepaper 37 pages (both PDFs checked).
- **Read first?**: no. Read after the language-level material, step 9, for the persistence and kernel view.

## Mark S. Miller, "Robust Composition" (PhD thesis, Johns Hopkins, 2006) and the E language

- **What it is**: the central work of this topic. Miller's dissertation, "Robust Composition: Towards a
  Unified Approach to Access Control and Concurrency Control" (May 2006), argues that the same discipline,
  objects that can only affect the world through references they hold, solves both security (who can do
  what) and concurrency (what can interleave with what). It presents E, "a distributed, persistent, secure
  programming language", and CapDesk, "a virus-safe desktop built in E"
  (https://papers.agoric.com/papers/robust-composition/abstract/). E's runtime is a set of "vats": each vat
  is a single-threaded event loop of objects, vats talk only by asynchronous messages and promises, and
  remote references are capabilities over the network (thesis chapters 7, 14, 16).
- **What it teaches for agents**: almost every agent coordination problem has a chapter here.
  - Excess authority as the root of abuse (chapter 3.1) and POLA at every scale: person, application,
    module, object (chapter 21). A lead agent spawning a worker should hand it exactly the references the
    task needs, not its own login.
  - How references spread (chapter 9.2): only by initial conditions, parenthood (you made it), endowment
    (your creator gave it to you) or introduction (someone who has both sent you one). "Only connectivity
    begets connectivity." This is an audit model for which agent can reach which tool.
  - Revocation (chapter 9.3, Redell's caretaker): instead of handing Bob `carol`, Alice hands him a
    forwarding proxy `carol2` and keeps a gate; `carol2Gate.disable()` cuts Bob off later. This is the
    template for "stop this agent now": every grant goes through a revocable forwarder the supervisor
    holds.
  - Defensive consistency (chapter 5): an object should stay correct for its well-behaved clients even when
    other clients misbehave. A shared service in a room of agents needs this, because one compromised agent
    must not corrupt it for the rest.
  - Promise pipelining and partial failure (chapters 16 and 17): send messages to the result of a call
    before it arrives, and have broken promises spread as errors ("broken promise contagion"). Directly
    useful for agent call chains with slow model inference.
  - E-ORDER message delivery (chapter 19): FIFO between pairs is too weak, causal order too strong; E-ORDER
    sits between and is what capability passing needs.
  - "From Objects to Actors and Back Again" (chapter 23) ties this work to Hewitt's actors, the rest of this
    project.
- **Key sources**:
  - Thesis abstract page, https://papers.agoric.com/papers/robust-composition/abstract/, and full PDF
    https://papers.agoric.com/assets/pdf/papers/robust-composition.pdf (free from Agoric; the PDF carries
    the author's copyright notice).
  - erights.org (the E language site) and its thesis page http://www.erights.org/talks/thesis/ are the
    traditional home, but both were blocked by the reading browser, so I have not opened them; the Agoric
    copy is the one I checked.
- **Length**: 229 pages (PDF checked). Chapters are short; parts II (access control, chapters 8 to 12) and
  III (concurrency control, chapters 13 to 19) are the core.
- **Read first?**: yes, step 4, but read chapters 2, 3, 8, 9 and 21 first and the rest as needed.

## "Capability Myths Demolished" (Miller, Yee, Shapiro, 2003)

- **What it is**: a paper that addresses "three common misconceptions about capability-based systems: the
  Equivalence Myth (access control list systems and capability systems are formally equivalent), the
  Confinement Myth (capability systems cannot enforce confinement), and the Irrevocability Myth
  (capability-based access cannot be revoked)". It compares three models of what "capability" means and
  defines seven security properties that separate them (paper abstract).
- **What it teaches for agents**: it is the answer to the usual objections when proposing capabilities for
  agents. "We already have RBAC, it's the same thing" is the Equivalence Myth: ACLs cannot express
  per-request designation, which is exactly why the confused deputy happens. "You can't revoke a capability
  once it's handed out" is the Irrevocability Myth: forwarders (the caretaker) revoke. "An agent can leak
  its capability anywhere" is the Confinement Myth: a confined agent is one launched with no references
  outward.
- **Key sources**: Agoric copy https://papers.agoric.com/assets/pdf/papers/capability-myths-demolished.pdf
  (free). The older Johns Hopkins SRL host no longer resolves.
- **Length**: 15 pages (PDF checked).
- **Read first?**: yes, step 2. Short and clears the ground.

## Joe-E, Caja, SES / Hardened JavaScript, Agoric and Endo: ocap subsets of mainstream languages

- **What it is**: work showing an existing language can be cut down to an object-capability language.
  - Joe-E (Mettler, Wagner, Close, NDSS 2010) is "a subset of Java" where "a relatively small number of
    simple restrictions suffice to define a subset of Java that provides the security properties of an
    object-capability language" (paper abstract), for example that all static fields are final and hold
    only immutable data (Miller 2006, section 26.5 as cited in chapter 9).
  - Caja (Miller, Samuel, Laurie, Awad, Stay, Google, 2008 draft) did the same for JavaScript to safely run
    third-party content inside web pages ("Caja: Safe active content in sanitized JavaScript").
  - Hardened JavaScript (SES) is "a standards track mode for the JavaScript language for safe plugin systems
    and supply chain attack resistance", with three features: `lockdown()` freezes the shared built-ins,
    `harden(obj)` freezes an object graph so it is "safe to share with multiple parties", and
    `new Compartment({ globals })` is "a sandbox in which a program (a plugin or dependency) can execute but
    not escape", given only the globals you pass in (https://hardenedjs.org/). Agoric built its smart
    contract platform on it, and Endo is the framework that packages SES, compartments and OCapN for
    JavaScript (https://github.com/endojs/endo).
- **What it teaches for agents**: code an agent writes or downloads (a tool, a plugin, a generated script)
  can run in a compartment that is given only the capabilities the task needs: no filesystem, no network,
  just a `print` and one storage handle. This is a much lighter isolation than a VM and is the right size
  for "run this snippet the model wrote". It also teaches the discipline for tool APIs: pass handles, not
  names.
- **Key sources**:
  - Joe-E paper, author copy https://people.eecs.berkeley.edu/~daw/papers/joe-e-ndss10.pdf (free); NDSS
    page https://www.ndss-symposium.org/ndss2010/joe-e-security-oriented-subset-java/.
  - Caja spec draft (2008-06-07), Google Code archive
    https://storage.googleapis.com/google-code-archive-downloads/v2/code.google.com/google-caja/caja-spec-2008-06-07.pdf
    (free; it is an unfinished draft with a TODO list on page 1).
  - Hardened JavaScript, https://hardenedjs.org/ (free docs); Agoric guide
    https://docs.agoric.com/guides/js-programming/hardened-js; Endo, https://github.com/endojs/endo.
- **Length**: Joe-E paper 18 pages; Caja spec draft 30 pages (PDFs checked).
- **Read first?**: Hardened JavaScript docs yes (step 6, short and practical). Joe-E and Caja are optional.

## Spritely Goblins and OCapN / CapTP

- **What it is**: Spritely Goblins is a distributed object programming environment (Guile and Racket) with
  "an intuitive security model, automatic local transactions for locally synchronous operations, and an
  easy to use and efficient asynchronous programming interface for encapsulated objects which can live
  anywhere on the network" (https://spritely.institute/goblins/). OCapN ("Object Capability Network") is the
  protocol group (Agoric, Spritely, Cap'n Proto and others) standardising CapTP, the Capability Transport
  Protocol, plus "3rd party handoffs" so peers can "securely hand off references to actors/objects on other
  peers", pluggable netlayers (Tor onion services, libp2p and more), and a URI form for objects
  (https://ocapn.org/). Implementations: Goblins (Guile, Racket), Endo (JavaScript), DObjects (Dart).
- **What it teaches for agents**: this is the closest existing thing to "capability-secure actors over the
  network", which is what a multi-machine agent mesh is. CapTP gives promise pipelining, "secure
  third-party handoffs, even when CapTP messages are not kept secret", and session abort semantics (CapTP
  draft spec). The Spritely whitepaper's examples include `spawn-logged-revocable-proxy-pair`: hand a user
  a proxy that logs every use under their name and can be revoked, which is accountability plus kill switch
  in one pattern (The Heart of Spritely, chapter 3 example using `spawn-logged-revocable-proxy-pair`).
  Goblins' "automatic local transactions" are covered in the whitepaper's section 3.2.5, "Transactions make
  errors survivable", which matters for agents that crash mid-step.
- **Key sources**:
  - Lemmer-Webber, Farmer, Sims, "The Heart of Spritely: Distributed Objects and Capability Security"
    (whitepaper, dated May 21, 2025), https://files.spritely.institute/papers/spritely-core.pdf (free).
    Chapter 2 "Capability security as ordinary programming" is the best gentle introduction in this note.
  - OCapN, https://ocapn.org/, and the CapTP draft spec
    https://github.com/ocapn/ocapn/blob/main/draft-specifications/CapTP%20Specification.md (free).
- **Length**: The Heart of Spritely, 98 pages (PDF checked), much of it code; chapter 2 runs from page 2 to
  page 8 by its table of contents.
- **Read first?**: yes, its chapter 2 is step 5.

## Pony reference capabilities: Clebsch et al., "Deny Capabilities for Safe, Fast Actors" (2015)

- **What it is**: Sylvan Clebsch, Sophia Drossopoulou, Sebastian Blessing and Andy McNeil's paper on the type
  system of Pony, an actor language. Instead of saying what a reference may do, each "reference capability"
  says what other aliases are denied by its existence; from a matrix of deny properties they derive
  isolation, mutability and immutability, giving data-race freedom with shared memory between actors
  (paper abstract and introduction). The Pony tutorial lists the capabilities: `iso` (isolated, only one
  reference), `trn`, `ref`, `val` (immutable, shareable), `box` (read-only to you) and `tag` ("used only for
  identification. You cannot read or write data using a tag variable" but you can send it to other actors)
  (https://tutorial.ponylang.io/reference-capabilities/reference-capabilities.html). Pony also uses object
  capabilities in the ocap sense for things like network and file access (tutorial, "Object Capabilities").
- **What it teaches for agents**: two lessons. First, messages between actors should carry either immutable
  data (`val`) or ownership transfer (`iso`), never shared mutable state; agent messages and shared memory
  stores need the same rule, or two agents edit one plan at once. Second, `tag` is the right type for "I can
  message this agent but not read its state", which is how agent addresses in rooms should behave.
- **Key sources**: author PDF https://www.ponylang.io/media/papers/fast-cheap.pdf (free); ACM DOI
  10.1145/2824815.2824816 (open access, page behind a browser check when I tried it); Pony tutorial (free).
- **Length**: 12 pages (PDF checked).
- **Read first?**: no, optional step 11, for people who want the type-system view.

## WASI and the WebAssembly component model

- **What it is**: WebAssembly has "no syscall instructions or built-in I/O facilities", so a module can only
  touch the outside world through capabilities it is given. WASI has two kinds: link-time capabilities
  (imported functions, chosen when the component is instantiated, which can be swapped for a component that
  attenuates or virtualises them) and runtime capabilities (handles that are "first-class, so they can flow
  anywhere at runtime, and they're unforgeable")
  (https://github.com/WebAssembly/WASI/blob/main/docs/Capabilities.md). The component model is the
  packaging layer (https://component-model.bytecodealliance.org/).
- **What it teaches for agents**: a practical sandbox for tools an agent runs, where the default is no
  authority and every power (one directory, one HTTP host, a clock) is an explicit import. Attenuation by
  wrapping a component is the WASI version of the caretaker.
- **Key sources**: WASI Capabilities doc (free, GitHub); component model book (free).
- **Read first?**: no, step 10, when choosing a sandbox.

## Cap'n Proto RPC and promise pipelining

- **What it is**: Cap'n Proto RPC is a capability-based RPC system where object references
  are capabilities. Its headline feature is promise pipelining ("time travel"): a call returns a promise at
  once, and "a pipelined promise can be used in the parameters to another call without waiting", so a chain
  of dependent calls costs one network round trip. The page argues that a distributed object protocol
  without promise pipelining cannot succeed, and blames the failure of CORBA and DCOM on its absence. It defines levels: 1 object
  references and pipelining, 2 persistent capabilities (save a capability as a token and restore it on a new
  connection), 3 three-party handoff (Alice on A gives Bob on B a reference to Carol on C and B connects to C
  directly), 4 reference equality for escrow-style patterns (https://capnproto.org/rpc.html).
- **What it teaches for agents**: pipelining is how a lead agent can say "spawn a worker, give it this
  repo, start this task" without waiting three times. Level 2 persistent capabilities are the answer for
  grants that must outlive a connection (an agent that sleeps for a week). Level 3 handoff is how a lead
  introduces two workers so they talk directly instead of relaying everything through the lead.
- **Key sources**: https://capnproto.org/rpc.html (free); Miller 2006 chapter 16 for the origin of the idea
  (and chapter 23.5 on promise pipelining in Udanax Gold).
- **Read first?**: yes, step 7 (short web page).

## SPIFFE and SPIRE: workload identity with short-lived certificates

- **What it is**: SPIFFE is a CNCF specification for workload identity. Each workload gets a SPIFFE ID (a URI)
  and an SVID, an identity document as either an X.509 certificate or a JWT. Through the Workload API a
  workload gets its key, its SVID and a trust bundle "without any knowledge of its own identity, or possess
  any authentication token", and "all private keys (and corresponding certificates) are short lived,
  rotated frequently and automatically" (https://spiffe.io/docs/latest/spiffe-about/spiffe-concepts/). SPIRE
  is the reference implementation; it issues identities after node attestation (proving which machine) and
  workload attestation (proving which process, via plugins for Kubernetes, Unix and others)
  (https://spiffe.io/docs/latest/spire-about/spire-concepts/).
- **What it teaches for agents**: this is what Lesse means by "workload identity with short-lived certs
  rather than static keys". It answers authentication (which agent is this?) without putting a secret in the
  agent's prompt or environment. The IETF WIMSE agent draft requires each agent to have "exactly one WIMSE
  identifier, which MAY be a SPIFFE ID", says the identifier outlives its credentials and is never
  reassigned after the agent is retired, and treats short-lived credentials as "an alternative to explicit
  revocation mechanisms" (draft-ietf-wimse-aims-01, sections on identifiers and credentials). Identity is
  not authority, though: SPIFFE tells you who is calling, and the confused deputy still applies if access is
  decided by identity alone.
- **Key sources**: SPIFFE concepts and SPIRE concepts pages (free); X.509-SVID standard
  https://github.com/spiffe/spiffe/blob/main/standards/X509-SVID.md (free).
- **Read first?**: yes, step 12 (identity track).

## OAuth 2.0 Token Exchange, RFC 8693 (2020): delegation vs impersonation, the act claim

- **What it is**: an IETF Proposed Standard (Jones, Nadalin, Campbell, Bradley, Mortimore, January 2020) that
  lets a client trade one token for another at a Security Token Service. It defines the two semantics
  precisely. Impersonation: "A is B within the context of the rights authorized by the token." Delegation:
  "principal A still has its own identity separate from B, and it is explicitly understood that while B may
  have delegated some of its rights to A, any actions taken are being taken by A representing B. In a sense,
  A is an agent for B." The request carries a `subject_token` (on whose behalf) and an `actor_token` (who
  acts). The `act` claim names the current actor; nesting `act` inside `act` records the chain of prior
  actors, but "prior actors identified by any nested act claims are informational only and are not to be
  considered in access control decisions". The `may_act` claim says who is allowed to act for the subject
  (RFC 8693 sections 1.1, 2.1, 4.1, 4.4).
- **What it teaches for agents**: Lesse's first OBO problem, "identifying that it was the agent and not the
  actual human who took an action", is solved by using delegation tokens (`sub` = human, `act` = agent)
  instead of handing the agent the human's token (impersonation). The nested `act` chain gives an audit
  trail for user to PM agent to lead to worker, but note the RFC's rule: only the current actor counts for
  access decisions, so each hop must be checked on its own, and each hop's token should be narrower than
  the last. Unlike capability tokens below, every exchange is an online call to an authorization server,
  which gives central revocation and policy but costs a round trip per hop.
- **Key sources**: RFC Editor, https://www.rfc-editor.org/rfc/rfc8693.html (free, also plain text and PDF).
- **Read first?**: yes, step 13 (sections 1.1 and 4.1 are enough).

## OAuth work for agents in the IETF and OpenID (status as of December 2026)

- **What it is**: there is active work, all still drafts.
  - **draft-ietf-wimse-aims** ("AI Identity Management System", WIMSE working group, -01 published
    2 November 2026; authors from Defakto, AWS, Zscaler, Ping, OpenAI, Okta). It replaced the individual
    draft-klrc-aiagent-auth and "rather than defining new protocols" describes how SPIFFE/WIMSE identity,
    OAuth 2.0, Token Exchange, Transaction Tokens, identity chaining, CIBA and the OpenID Shared Signals
    Framework fit agents (https://www.ietf.org/archive/id/draft-ietf-wimse-aims-01.html;
    https://datatracker.ietf.org/doc/draft-klrc-aiagent-auth/). Its human-in-the-loop section is the most
    useful thing in it for consent: a tool-approval click in an agent UI "does not by themselves constitute
    authorization and MUST be bound to a verifiable authorization grant issued by the authorization server",
    and it admits that CIBA "doesn't map well to cases that envision the need for User confirmation to occur
    mid-execution" (section 10.8).
  - **OAuth Transaction Tokens** (draft-ietf-oauth-transaction-tokens, -11 when read): short-lived tokens
    that "maintain and propagate user identity, workload identity and authorization context throughout the
    Call Chain within a trusted domain", so internal services don't pass the user's access token around
    (https://datatracker.ietf.org/doc/draft-ietf-oauth-transaction-tokens/).
  - **OAuth Identity and Authorization Chaining Across Domains** (draft-ietf-oauth-identity-chaining, -17)
    for carrying the user context across trust domains
    (https://datatracker.ietf.org/doc/draft-ietf-oauth-identity-chaining/).
  - **draft-oauth-ai-agents-on-behalf-of-user** (individual draft, expired): adds `requested_actor` and
    `actor_token` to the authorization code flow so the user consents to a specific agent, and puts the
    delegation chain into the access token
    (https://datatracker.ietf.org/doc/draft-oauth-ai-agents-on-behalf-of-user/).
  - **AAuth Protocol 1.0, draft 00** (OpenID Foundation AAuth working group, published 6 December 2026, editor
    D. Hardt): agent tokens signed with HTTP Message Signatures, several access modes, and "missions": "a
    Markdown description of what the agent intends to accomplish, proposed by the agent and approved by the
    person", identified by a hash of the approved text, with a mission log and a completion step
    (https://openid.net/specs/aauth-protocol-1_0.html, sections 4.5.1 and 8).
- **What it teaches for agents**: the standards bodies are converging on "workload identity for the agent,
  delegation tokens for the user, short-lived tokens per hop". The unsolved part, which Lesse names ("if
  multiagent systems are working for weeks, how does the human meaningfully approve what their agent can
  do?"), is long-lived consent. AAuth's mission is the first concrete attempt at consent scoped to a goal
  rather than a scope string; the WIMSE draft says mid-task approval needs more design work.
- **Key sources**: as linked above, all free (IETF Datatracker, IETF archive, OpenID).
- **Read first?**: skim the WIMSE draft section 10 at step 14; the rest is reference.

## Macaroons (Birgisson et al., NDSS 2014)

- **What it is**: "flexible authorization credentials for Cloud services that support decentralized
  delegation between principals", built from "nested, chained MACs (e.g., HMACs)". They are bearer tokens
  like cookies, but they "embed caveats that attenuate and contextually confine when, where, by who, and for
  what purpose a target service should authorize requests" (paper abstract,
  https://research.google/pubs/macaroons-cookies-with-contextual-caveats-for-decentralized-authorization-in-the-cloud/).
  Anyone holding a macaroon can add a caveat without asking the issuer, and nobody can remove one. Third-party
  caveats require a "discharge" macaroon from another service (for example "the bearer is logged in at the
  identity service" or "a human approved this") before the request is honoured.
- **What it teaches for agents**: offline attenuation is exactly delegation down an agent tree. A lead holds a
  macaroon for the repo, adds "path = services/foo, expires in 2 hours, read only" and hands it to a worker,
  who can narrow it further for a sub-worker, with no call to an auth server. Third-party caveats model
  consent: "valid only with a discharge from the user's approval service", which the user can stop issuing
  at any time. Caveats with short expiry plus a discharge that must be refreshed give revocation without a
  revocation list.
- **Key sources**: Google Research PDF https://research.google.com/pubs/archive/41892.pdf (free).
- **Length**: 16 pages (PDF checked).
- **Read first?**: yes, step 8.

## UCAN (User Controlled Authorization Networks)

- **What it is**: a spec for capability tokens signed by DIDs (public keys), where each token carries
  "proofs": "cryptographically verifiable chains showing that the UCAN issuer either claims to directly own a
  resource, or that it was delegated to" them. "There is no Authorization Server (AS) that sits between
  requestors and resources." Every delegated capability "MUST have equal or narrower capabilities from their
  delegator", tokens have `nbf`/`exp` time bounds and expiry is RECOMMENDED "following the principle of least
  authority" (https://github.com/ucan-wg/spec). Revocation is a signed message from a previous delegator that
  invalidates one delegation in a chain; the spec says expiry "SHOULD be preferred" and that revocation
  "cannot undo irreversible mutations" (https://github.com/ucan-wg/revocation, v1.0.0-rc.1).
- **What it teaches for agents**: agent-to-agent trust without a central server ("how does an agent trust
  another agent that asked it for something?" in Lesse's words): the asking agent presents the whole proof
  chain back to a root the receiver already trusts, so the receiver checks the authority, not the asker's
  identity. Separate delegation (handing on) from invocation (using), which maps to "PM grants, worker uses".
  The revocation spec is honest about limits: revoking cannot undo actions already taken, so destructive
  actions need a check at execution time.
- **Key sources**: UCAN spec, delegation and revocation specs on GitHub (free).
- **Read first?**: no, step 15 if building delegation across machines without a central auth server.

## Biscuit (Eclipse Biscuit)

- **What it is**: a public-key signed bearer token (any service with the public key can verify it) whose first
  block, the authority block, is written by the issuer, and later blocks "can be freely added by
  intermediate parties (offline attenuation)". "The token can only be restricted, it will never gain more
  rights." Rules and checks are written in a Datalog-derived logic language, and a token can carry checks
  such as an expiry date or "read only" (https://doc.biscuitsec.org/getting-started/introduction.html).
- **What it teaches for agents**: macaroon-style attenuation without a shared secret, so any agent can verify
  a token another agent hands it. The page's own example fits agents directly: a token "carried along with a
  series of requests between microservices, with the token reducing its rights as it goes deeper in the
  system". Datalog checks let a lead write "only files under this path, only until this time, only these
  operations" as data a worker cannot strip.
- **Key sources**: Biscuit docs (free), https://www.biscuitsec.org/.
- **Read first?**: no, reference when choosing a token format (with UCAN, step 15).

## ZCAP-LD (Authorization Capabilities for Linked Data)

- **What it is**: a W3C Credentials Community Group draft for object capabilities as signed linked-data
  documents, with delegation by chaining capability documents and caveats that restrict use. It "is not a
  W3C Standard nor is it on the W3C Standards Track" (https://w3c-ccg.github.io/zcap-spec/).
- **What it teaches for agents**: same ideas as UCAN in the verifiable-credentials world, with explicit
  invocation proofs over HTTP signatures. Relevant only if an agent system is already built on DIDs and
  verifiable credentials.
- **Key sources**: the draft spec (free).
- **Read first?**: no, optional.

## mTLS with short-lived certificates and proof-of-possession tokens

- **What it is**: mutual TLS, where both ends present X.509 certificates, is "the most common mechanism used by
  agents" for transport-layer authentication, per the WIMSE agent draft, which pairs it with short-lived
  workload certificates (WICs) and Workload Proof Tokens for application-level proof
  (draft-ietf-wimse-aims-01). For OAuth, DPoP (RFC 9449) binds an access token to a key the client holds, so
  a stolen token alone is useless (https://www.rfc-editor.org/rfc/rfc9449.html). Rich Authorization Requests
  (RFC 9396) let a client ask for structured, fine-grained permissions instead of scope strings
  (https://www.rfc-editor.org/rfc/rfc9396.html).
- **What it teaches for agents**: bearer tokens leaked through a prompt or a log are a real risk for agents;
  binding tokens to a key the agent's runtime holds (mTLS, DPoP) means a token copied into a model's context
  or an attacker's message cannot be replayed. RAR is the closest OAuth gets to capability-shaped grants.
- **Key sources**: RFC 9449 and RFC 9396 at the RFC Editor (free); WIMSE draft as above.
- **Read first?**: no, reference.

## Bridge to agents: CaMeL, "Defeating Prompt Injections by Design" (Debenedetti et al., 2025)

- **What it is**: a Google, Google DeepMind and ETH Zurich paper. CaMeL "explicitly extracts the control and
  data flows from the (trusted) query; therefore, the untrusted data retrieved by the LLM can never impact the
  program flow", and "uses a notion of a capability to prevent the exfiltration of private data over
  unauthorized data flows by enforcing security policies when tools are called". It solved "77% of tasks with
  provable security (compared to 84% with an undefended system) in AgentDojo" (arXiv 2503.18813v2 abstract).
- **What it teaches for agents**: the clearest published bridge from the capability tradition to LLM agents:
  treat the model reading untrusted text as a confused deputy, keep authority decisions out of the model, and
  attach capabilities (provenance and allowed readers) to every value so tool calls are checked against them.
  Note that "capability" here means data labels carried with values, closer to information-flow control than
  to ocap references.
- **Key sources**: arXiv https://arxiv.org/abs/2503.18813 (free).
- **Length**: 125 pages in the v2 PDF (checked), most of it appendices; the main paper is the front part.
- **Read first?**: yes, step 16, as the bridge from the classics to today.

## Reading order

1. Hardy, "The Confused Deputy" (1988), with Miller's "Norm Hardy's Place in History".
2. Miller, Yee, Shapiro, "Capability Myths Demolished" (15 pages).
3. Miller and Shapiro, "Paradigm Regained" (20 pages).
4. Miller, "Robust Composition", chapters 2, 3, 8, 9, 21 first, then 13 to 19 for concurrency (229 pages total).
5. "The Heart of Spritely", chapter 2 (pages 2 to 8).
6. Hardened JavaScript docs (hardenedjs.org).
7. Cap'n Proto RPC page (promise pipelining, capability levels).
8. Macaroons (16 pages).
9. KeyKOS nanokernel paper (18 pages), then the seL4 whitepaper (37 pages) if the kernel view interests you.
10. WASI Capabilities doc.
11. Optional: Pony "Deny Capabilities" (12 pages); Joe-E (18 pages).
12. SPIFFE and SPIRE concepts pages.
13. RFC 8693 sections 1.1 and 4.1.
14. draft-ietf-wimse-aims section 10 (agents, OAuth, human in the loop); AAuth missions (sections 4.5.1, 8).
15. UCAN and Biscuit, when choosing a delegation token.
16. CaMeL (main paper).

## Problems this answers

| Agent problem | Classic answer | Where |
|---|---|---|
| Agent tricked by injected text into using its own or its user's authority (tool-calling confused deputy) | Pass authority with the request; designate with capabilities, not names checked against an ACL; never forward tokens not issued to you | Hardy 1988; Miller 2006 ch. 3, 9; MCP security best practices (token passthrough, proxy consent); CaMeL |
| A worker agent gets more power than its task needs | POLA at every scale; attenuate before handing on | Miller 2006 ch. 8, 21; macaroon caveats; Biscuit blocks; UCAN "equal or narrower" |
| Lead delegates to worker, worker to sub-worker, without a central server | Offline attenuated delegation chains | Macaroons; Biscuit; UCAN proofs; ZCAP-LD |
| Stop one agent now, or cut off a whole branch of agents | Revocable forwarder (caretaker) held by the supervisor; kernel Revoke on everything minted from a grant; short expiry so stopping renewal is revocation | Miller 2006 ch. 9.3; Spritely logged revocable proxy; seL4 Revoke; WIMSE draft on short-lived credentials; UCAN revocation |
| Kill switch that "cuts off its creds" (Lesse) | Make every credential short-lived and renewed through one place, then stop renewing; revocable proxies for live references | SPIFFE rotation; WIMSE draft deprovisioning; caretaker pattern |
| Proving it was the agent, not the human, who acted | Delegation (not impersonation) tokens with `sub` = human and `act` = agent; nested `act` as audit chain | RFC 8693 sections 1.1, 4.1; OBO agent draft |
| Identifying an agent without static keys | Attested workload identity with short-lived certs, one identifier per agent, never reused | SPIFFE/SPIRE; draft-ietf-wimse-aims |
| Consent that lasts weeks | Consent scoped to a goal and logged (missions); third-party caveats that need a fresh discharge from the user's approval service; UI approvals bound to a real grant | AAuth missions; Macaroons third-party caveats; WIMSE draft section 10.8 (open problem) |
| Agent-to-agent trust ("how does an agent trust another agent that asked it for something?") | Check the authority presented (proof chain to a trusted root), not the asker's identity; introductions through a party that holds both references | UCAN; Miller 2006 ch. 9.2 (connectivity by introduction); OCapN third-party handoff; Cap'n Proto level 3 |
| Agent sleeps for days and must resume with exactly its old grants | Persistent capabilities and orthogonal persistence | KeyKOS; Cap'n Proto level 2 persistent capabilities; Miller 2006 ch. 17.3 to 17.4 |
| Running code an agent wrote or downloaded | Confinement: start it with no references except those passed in | Hardened JavaScript compartments; WASI capabilities; seL4; Myths paper (Confinement Myth) |
| One compromised agent corrupting a shared service for others | Defensive consistency; deny shared mutable state between actors | Miller 2006 ch. 5; Pony `iso`/`val`/`tag` |
| Slow multi-hop agent call chains | Promise pipelining; broken-promise contagion for failures | Cap'n Proto RPC; Miller 2006 ch. 16, 17; CapTP |
| Stolen bearer token replayed from a prompt or log | Proof-of-possession: bind tokens to a key (mTLS, DPoP) | RFC 9449; WIMSE draft |

## Gaps

- I could not open the Dennis and Van Horn and Hardy papers themselves (ACM page behind a Cloudflare check,
  cap-lore.com and erights.org blocked from the reading browser). Their content above is cited through
  Miller's thesis, "Paradigm Regained" and Miller's essay, and no page counts are given for them.
- RFC 8693 length not checked.
- The ACM DOI for the Pony paper was not opened; the author PDF was.

## Sources checked

Pages read through `sth-mcp ingest read_page`:

- https://x.com/katelyn_lesse/status/2114542280535318557 (Lesse, "The new set of problems for engineers to solve")
- https://papers.agoric.com/papers/robust-composition/abstract/
- https://erights.medium.com/norm-hardys-place-in-history-cecf191df641
- https://www.acm.org/articles/bulletins/2026/january/acm-open-access
- https://www.ndss-symposium.org/ndss2010/joe-e-security-oriented-subset-java/
- https://hardenedjs.org/
- https://github.com/endojs/endo and https://github.com/endojs/endo/tree/master/packages/ses
- https://docs.agoric.com/guides/js-programming/hardened-js
- https://spritely.institute/goblins/
- https://ocapn.org/
- https://github.com/ocapn/ocapn/blob/main/draft-specifications/CapTP%20Specification.md
- https://tutorial.ponylang.io/reference-capabilities/reference-capabilities.html
- https://github.com/WebAssembly/WASI/blob/main/docs/Capabilities.md
- https://component-model.bytecodealliance.org/
- https://capnproto.org/rpc.html
- https://capnproto.org/news/2013-12-12-capnproto-0.4-time-travel.html
- https://docs.sel4.systems/Tutorials/capabilities.html
- https://spiffe.io/docs/latest/spiffe-about/spiffe-concepts/
- https://spiffe.io/docs/latest/spire-about/spire-concepts/
- https://github.com/spiffe/spiffe/blob/main/standards/X509-SVID.md
- https://www.rfc-editor.org/rfc/rfc8693.html and https://www.rfc-editor.org/rfc/rfc8693.txt
- https://www.rfc-editor.org/rfc/rfc9449.html
- https://www.rfc-editor.org/rfc/rfc9396.html
- https://www.ietf.org/archive/id/draft-ietf-wimse-aims-01.html
- https://datatracker.ietf.org/doc/charter-ietf-wimse/
- https://datatracker.ietf.org/doc/draft-klrc-aiagent-auth/
- https://datatracker.ietf.org/doc/draft-ietf-oauth-transaction-tokens/
- https://datatracker.ietf.org/doc/draft-ietf-oauth-identity-chaining/
- https://datatracker.ietf.org/doc/draft-oauth-ai-agents-on-behalf-of-user/
- https://oauth.net/specs/
- https://openid.net/specs/aauth-protocol-1_0.html
- https://modelcontextprotocol.io/specification/draft/basic/security_best_practices
- https://modelcontextprotocol.io/specification/draft/basic/authorization
- https://research.google/pubs/macaroons-cookies-with-contextual-caveats-for-decentralized-authorization-in-the-cloud/
- https://github.com/ucan-wg/spec
- https://github.com/ucan-wg/delegation
- https://github.com/ucan-wg/revocation
- https://doc.biscuitsec.org/getting-started/introduction.html (reached from https://www.biscuitsec.org/docs/getting-started/introduction/)
- https://w3c-ccg.github.io/zcap-spec/
- https://arxiv.org/abs/2503.18813
- https://en.wikipedia.org/wiki/Confused_deputy_problem (for the details of Hardy's example)

PDFs downloaded and read (page counts from `pdfinfo`):

- https://papers.agoric.com/assets/pdf/papers/robust-composition.pdf (229 pages)
- https://papers.agoric.com/assets/pdf/papers/capability-myths-demolished.pdf (15)
- https://pdos.csail.mit.edu/6.828/2004/readings/miller03paradigm.pdf (20)
- https://research.google.com/pubs/archive/41892.pdf (macaroons, 16)
- https://www.ponylang.io/media/papers/fast-cheap.pdf (12)
- https://people.eecs.berkeley.edu/~daw/papers/joe-e-ndss10.pdf (18)
- https://storage.googleapis.com/google-code-archive-downloads/v2/code.google.com/google-caja/caja-spec-2008-06-07.pdf (30)
- https://sel4.systems/About/seL4-whitepaper.pdf (37)
- https://css.csail.mit.edu/6.858/2014/readings/keykos.pdf (18)
- https://files.spritely.institute/papers/spritely-core.pdf (98)
- https://arxiv.org/pdf/2503.18813 (125)

Tried and failed (blocked, Cloudflare check, dead host or TLS error): dl.acm.org DOIs for Dennis and Van Horn,
EROS and Pony; cap-lore.com (Confused Deputy, KeyKOS); erights.org; srl.cs.jhu.edu; flint.cs.yale.edu EROS PDF;
the Princeton copy of Dennis and Van Horn; the research.google Caja page (404).
