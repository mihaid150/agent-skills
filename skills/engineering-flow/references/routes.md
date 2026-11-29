# Engineering routing policy

Choose the smallest route that preserves intent, evidence, and review.

## Trivial change

Use for a localized, low-risk change whose intent and implementation are already clear.

`brief intent -> implement -> verify -> proportional review`

Do not manufacture a spec, tickets, or retro. Escalate the route if exploration reveals ambiguity, cross-cutting behavior, migration risk, or a weak test seam.

## Bug

`diagnosing-bugs -> tdd or red-green-proof -> implement -> verify -> code-review -> conditional retro`

Use `diagnosing-bugs` for hard, intermittent, performance, or initially unexplained failures. Use `red-green-proof` when the suspected cause must be demonstrated against reality. Preserve a regression test.

## Ordinary feature

`grill-with-docs -> to-spec -> implement with tdd -> verify -> code-review -> conditional retro`

Use `grill-me` instead of `grill-with-docs` only when there is no working repository in which to maintain domain documents.

## Large or multi-ticket feature

`grill-with-docs -> to-spec -> to-tickets -> implement-spec -> code-review -> retro`

Use `implement` ticket-by-ticket when the user wants direct control. Use `implement-spec` when the ticket dependency graph and harness support coordinated worktrees and subagents.

## Shaping and architecture detours

Before the build chain, invoke only what resolves the current uncertainty:

- `research` for cited primary-source investigation.
- `prototype` for a runnable or visual design question.
- `wayfinder` for work too large or foggy for one session.
- `domain-modeling` for ambiguous or overloaded domain language.
- `codebase-design` for module boundaries, interfaces, and seams.
- `improve-codebase-architecture` to discover structural opportunities before selecting one for the main flow.

Return discoveries to `grill-with-docs` or `to-spec`; do not jump from unresolved shaping directly to implementation.

## Other routes

- Use `triage` for raw incoming issues, not tickets already produced by `to-tickets`.
- Use `wait-what` when an explanation did not land.
- Use `teach` in its own learning workspace when the user needs durable learning rather than a build artifact.
- Use `wizard` for human-only setup, credential, dashboard, migration, or cutover steps.
- Use `ask-matt` when the correct route remains unclear.
- Use `handoff` only when context must move to another harness, directory, agent, or person.
- Use `pr` when preparing a pull-request description.

## Repository setup

When a selected upstream skill requires tracker or domain configuration and the repository lacks `docs/agents/issue-tracker.md`, run `setup-matt-pocock-skills` before continuing. Prefer the local Markdown tracker when no hosted tracker was requested.
