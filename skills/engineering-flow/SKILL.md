---
name: engineering-flow
description: Mandatory gateway for every software-engineering session. Classifies the work, selects a proportional path through the installed engineering skills, and enforces verification, review, and learning gates without expanding the user's authorization.
---

# Engineering Flow

Load this skill before planning, changing, debugging, reviewing, or designing code. It is a routing gate, not a replacement for the specialist skills already installed.

## Start every engineering session

1. Inspect the repository and its instructions before asking questions that the codebase can answer.
2. Classify the work using [references/routes.md](references/routes.md).
3. State the selected route briefly, including any intentionally skipped stages and why they are disproportionate.
4. Invoke each selected specialist skill through the harness's skill mechanism. Do not imitate an unloaded skill from memory.
5. Keep existing repository and personal skills active alongside this flow when they apply.
6. Follow [references/token-budget.md](references/token-budget.md): one ticket per thread (open a new thread automatically with a short handoff when the next ticket starts), debug GUI automation from text before images, quiet output, and few messages.

The gateway does not authorize commits, pushes, issue changes, pull requests, deployments, external messages, destructive operations, or broader refactors. Obtain any authorization those actions require at the point of action.

## Required closing gates

- Verify the requested behavior with the narrowest meaningful checks, then broaden in proportion to risk.
- Review in proportion to size and risk: run `code-review` (with its sub-agents) for large or risky changes; for small and medium changes, perform a concise diff review against the request and repository standards and rely on CI for the full test suite. See [references/token-budget.md](references/token-budget.md).
- Run `retro` when the session exposed a repeatable process, tooling, navigation, or standards failure. A smooth trivial change may skip it with a one-line reason.
- Report the route taken, verification performed, review outcome, and any remaining risk.

If a required skill is unavailable or cannot run, stop that stage and report the missing dependency instead of silently bypassing it.
