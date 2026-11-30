# Token budget rules

Long contexts, images, full logs and duplicated checks are what exhaust Claude and Codex limits. Apply these rules in every engineering session. If a rule cannot be followed (for example the text summary cannot show the problem and more images are needed), say so to the user in one line and proceed with the minimum needed, or stop and report.

## One ticket per thread (or session)

- Each ticket (issue, PR, or one coherent debugging task) runs in its own thread or session. The planning thread keeps only the plan, the ticket order and decisions.
- When the next ticket starts and the harness has a coordinator or thread tool (for example `message_coordinator`), ask it to open a new thread automatically. Do not ask the user first; the user approved this rule.
- Without such a tool, finish the ticket, then tell the user to start a fresh session and give them the handoff below.
- Start the new thread with a short handoff (under ~300 words):
  - ticket: issue number, title, acceptance criterion;
  - repo, branch, open PR (if any);
  - decisions already taken and why (one line each);
  - current state and the next concrete step;
  - files or commands to start from.
- Never paste the whole history. Link the issue, PR or doc instead.

## Debug from text, not images (GUI automation, e.g. IRIS)

- Recorders and probes write a text summary first: window titles, dialog titles and texts, control states, processes, files created or changed, and the last ~30 lines of the application log.
- Read that summary. Take or read a screenshot only when the text cannot answer the question, and then only one: cropped to the relevant window, at reduced resolution.
- Never read a whole series of periodic screenshots. If a recorder saves them, pick the one or two around the event found in the text log.
- Read logs with `tail`, `Select-String` or `grep` for the relevant markers, not whole files.

## Proportional review

- Large or risky change (roughly over ~300 changed lines, cross-cutting, schema or numerical-core changes): run `code-review` with its sub-agents.
- Small or medium change: review the diff directly against the request and repository standards; do not spawn review sub-agents.
- Re-run the targeted tests locally. When CI runs the full suite on the PR, rely on CI for the full suite instead of running it again.

## Few, meaningful messages

- Update the progress checklist when a stage changes (implementation done, PR opened, waiting on the user), not after every small step.
- Do not send a separate "starting now" message, except when the user must keep hands off the screen or device.
- Every message in a project thread also wakes the coordinator: merge status, result and next ask into one message.

## Output hygiene

- Quiet test output (`pytest -q`, `--tb=short`), summaries instead of full logs, `git diff --stat` before reading the full diff.
- Do not re-read large files already in context; append to progress logs without reading them whole.
- Use a smaller model for read-only sub-tasks (log scanning, search) when the harness allows choosing one.
