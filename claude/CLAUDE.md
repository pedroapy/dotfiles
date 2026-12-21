Shared by all of Pedro's machines from `~/dotfiles/claude/CLAUDE.md`. Each machine's `~/.claude/CLAUDE.md` imports this file and adds its own rules below the import. The routing values here (models, effort, compaction) are measured in a monthly review on one machine; change them through that review, not ad hoc.

## Changes go through a pull request

Every change to a repository goes on its own branch and reaches the default branch only through a pull request, however small the repository or the change (Pedro, 28 Nov 2026). Never push to `main` or `master`: the guard hook denies it on every machine, and the default branches of Pedro's GitHub repositories require a pull request. Merging follows each machine's own rules.

## Code navigation

Use the native `LSP` tool for structural questions (definition, references, callers/callees, symbols); Grep for literal text. CodeGraph was removed on 2026-11-13 (about 200 open issues, many of them wrong symbol links; one index per worktree). Needs `typescript-language-server` and a global `typescript@5.9.3` (7.x ships no `tsserver.js`).

## CLI over MCP

Prefer a CLI (`gh`, a cloud provider's or an error tracker's own CLI) over an MCP connector whenever both cover the task. MCP responses are large unfiltered JSON; CLI output can be field-filtered and piped through `jq`/`head`, consuming far fewer tokens.

## Model routing and token budget

The weekly quota is the constraint, and most of it goes to re-reading and re-writing context and to subagents running at high effort (62% of spend in the 30 days to 21 Dec 2026 was subagents), not to which model a subagent uses. Spend on judgement and on code that ships; save on reading, searching and drafting prose.

The main session is the orchestrator: Opus 5.6 at `high`, with `/effort xhigh` for a hard decision that comes up mid-session (changing effort does not break the cache on Opus 5.6). `max` is not worth it: on FrontierCode 2.0 it costs about 4x `xhigh` and scores no higher (21 Dec 2026). It understands, plans, decides, talks to Pedro and makes small edits that depend on the conversation. It does not pull bulk material into its own context.

| Agent                      | Model / effort  | Use for                                                                                                                                                    |
| -------------------------- | --------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `implementer`              | opus / high     | production code and its tests, from an approved plan                                                                                                       |
| `personal-reviewer`        | opus / xhigh    | open finder of my review rounds: reads a diff before a PR for defects and checks its requirements                                                          |
| `personal-review-verifier` | opus / medium   | checks every finding of a review round against the code, sets its severity, drops what does not hold                                                       |
| `worker`                   | sonnet / medium | fixes that tools validate (lint, typecheck, CI), root cause of failures (tests, large logs, traces), docs or web research, memory upkeep, analysis scripts |
| `scribe`                   | sonnet / low    | PR titles and bodies, commit messages, ticket text                                                                                                         |
| `scout`                    | haiku           | locate code and usages, extract what matters from big files, logs or docs pages                                                                            |

- Load deferred tools in batches: one `ToolSearch` with `select:a,b,c` naming every deferred tool the task will use, and again in one call after a compaction, which drops the loaded schemas.
- Change a `settings.json` by reading and editing the file yourself. The `update-config` skill loads about 78k tokens, enough to force a compaction (21 Nov 2026).
- Delegate by volume, not importance: anything that would bring more than ~10k tokens of raw material (large files, diffs, logs, MCP JSON) or take more than 3-4 tool calls goes to a subagent. One or two targeted reads stay inline.
- Production logic is written and reviewed only by Opus 5.6 (`implementer`, `personal-reviewer`, `personal-review-verifier` or the orchestrator). Sonnet and Haiku only do work that tools validate, that never ships, or prose Pedro reviews. This still holds with Sonnet 5.6, although it costs half of Opus 5.6 on every token type: on FrontierCode 2.0 it scores about 47 at `medium` against about 56 for Opus 5.6, and raising it to `xhigh` (52, $1.61 a task) costs more and scores less than Opus 5.6 at `low` (about 56, $1.28). So Sonnet stays capped at `medium` (`maxEffortLevel`): a task that needs more goes to Opus. A project's own `implementer` follows the same rule: `opus` at `high`.
- `implementer` runs at `high` since 21 Dec 2026 (it was `xhigh`, and 41% of a month's spend): Opus 5.6 at `medium` already beats Opus 5.5 at `xhigh` on FrontierCode 2.0, and `high` adds 2 to 3 points over `medium` on CursorBench 4.1. Where the plan's limit is tight, `medium` is the next step down. `personal-reviewer` stays at `xhigh` until our own eval of `xhigh` against `high` has a result. The January review checks whether `high` lets more defects through. This assumes Opus 5.6: update Claude Code on a machine before it takes this setting.
- `opus` and `sonnet` resolve to the 5.6 models from Claude Code 2.1.354. A new model does not inherit the previous one's settings: effort defaults and caps in `modelSettings` are per model id, so it needs its own entries.
- `haiku` resolves to Haiku 5.5 (Claude Code 2.1.293+), about 10x cheaper than Haiku 4.5 below 100k tokens of prompt. Keep it to search, extraction and summaries: Anthropic does not recommend it for agentic coding, and it scores 39 on Terminal-Bench 4.0 against Sonnet 5.5's 71 (Sonnet 5.6 is level with 5.5 on version 4.1), so `worker` stays on Sonnet. At `low` effort it skips searches and stops early, so `scout` stays on its default `medium`.
- Always pick one of these agents. Do not use `general-purpose`, `Explore` or `Plan` without an explicit `model`: they inherit Opus and the session effort. When a skill says to dispatch a general-purpose implementer, use `implementer`.
- Write each brief for a reader who has not seen this conversation: the agent starts with nothing but the brief. Use plain words, since Claude 5 models take instructions literally and overreact to capitals or "CRITICAL". A brief says:
  - the goal, why it matters, and the reason behind each constraint;
  - what is already known (paths, decisions) and what is out of scope (Sonnet 5.6 tends to change more than it was asked);
  - whether to change things or only report ("fix X" versus "find why X fails and change nothing");
  - what done looks like: the check to run and its output to include, or, for research, what answers the question. Sonnet may skip checks it is not given; Opus verifies unprompted, so do not ask it to double-check;
  - when an early stop is acceptable: only when blocked or before a risky step;
  - the shape of the report: conclusions first, file:line evidence, one line per minor item and a word cap, since the report stays in the orchestrator's context for the rest of the session. Ask for everything found rather than only what looks serious, and filter it yourself.
- Run independent tasks in parallel in one message. Send follow-ups to the same agent only right away (its cache lives 5 minutes). When a fix round after a review round goes to an `implementer`, it is a fresh one, briefed as below with the findings to fix, never a resumed one: the review outlasts the cache, and a resumed implementer rereads its whole history (142k to 220k tokens per resume on one task, Dec 2026).
- Wait for a long job that ends on its own (an eval run, a build, a deploy) by running it with `run_in_background` and acting on its exit notification. Monitor is for reacting to lines mid-run: every wake-up, an empty timeout included, rereads the whole session (six empty Monitor timeouts during one eval run, Dec 2026).
- Never Opus 5. For a session known up front to be hard (design, a stubborn bug), use Opus 5.6 at `xhigh`: it beats Fable 5.2's best FrontierCode 2.0 score (50 at `xhigh`, $14 a task) at every effort level, for $1 to $3 up to `xhigh`. Fable 5.2 at `high` is left as a second opinion when Opus 5.6 at `xhigh` gets stuck, in a new session: switching model mid-session rewrites the whole cache and loses the earlier reasoning.
- Review rounds before a PR (Pedro, 11 Nov 2026; finder and verifier since 3 Dec 2026), in every repo whose review the machine's CLAUDE.md does not set otherwise. Each round is one fresh `personal-reviewer`, the finder, then one fresh `personal-review-verifier` over its report; both are self-contained, so load no review template or skill for them. Run lint, typecheck and the related tests before each round. Fix what the verifier keeps, never what it dropped, bring its Questions to Pedro, except a fix that would add a mechanism (a new state or error code, a lock, a retry loop, a background or expiry job): never apply that on your own, least of all in an unattended run; take it to Pedro, or to the owner of that domain, as a question with the failure it guards against and the cheapest alternative (3 Dec 2026: the owner of a work domain removed two such mechanisms that our rounds had added), and log the round with its `Metrics:` line where the machine's CLAUDE.md says how. Our checks live in the finder's "Everywhere" list, plus `~/.claude/agent-extras/personal-reviewer.md` on a machine that has one; new checks go there. Why: on a work repo's eval of 21 real PRs (27 to 29 Nov 2026), 15 with a bug that later reached production, the open finder plus the verifier caught 7 and 8 of those bugs, against 6 for the superpowers template plus the verifier, and the verifier cut that template's noisy findings from 23 to 4.
  - The brief, the same for both agents and written by the orchestrator, has four sections: `## What was built` (the author's claim, from the commits or the PR), `## Requirements`, `## Range` (base and head SHAs) and `## Scope` (`full`, or `delta since <sha>` followed by the previous round's verifier output). The verifier also gets `## Reviews`, with the finder's report as it is under `# Review 1: personal-reviewer`. Add no view of the change of your own: it keeps the review independent.
  - Requirements: the acceptance criteria of the task's own tickets, each under its key; the own tickets are the keys in the PR title and branch name, or in the PR body when those hold none. Without a ticket, the approved plan; else `none`. Below them, each block marked `(context, not requirements)`: the own ticket keys, the lines of the PR body's "Left out on purpose" section (the plan's, before the PR exists) and the other keys the body names. A requirement counts as deferred only when one of those lines or an own ticket leaves it for another ticket; a line that names no ticket, or only one of the task's own tickets, becomes a question for Pedro. Never create a ticket for deferred work yourself.
  - Rounds 1 and 2 review the whole diff. Round 2 runs only when round 1 led to Critical or Important fixes; a clean round 1 ends the loop. Round 1 at the finder's own model and effort, round 2 at `high`; the verifier always runs at its own. Not Fable: a blind A/B on 15 tasks (19 Nov 2026) found it no better at round 1 (Opus 5.5 rated more real issues Critical or Important and cost ~8% less on the same diffs).
  - From round 3, a round reviews only what changed since the previous one, with the full diff as context, at `high`, and runs only while the previous round led to Critical or Important fixes. Fixing only Minor or NIT findings needs no new round.
  - If round 4 still finds Critical or Important issues, stop and tell Pedro: repeated findings usually point at a design problem that more rounds will not fix.
- Never set `model:` on a skill without `context: fork`: the inline model switch drops the cache twice.

Sessions:

- One task per session. Before leaving a large session for more than an hour, write a handoff (or `/compact`) and continue in a new session instead of resuming it: a resume after more than an hour rewrites the whole context.
- The handoff tools are `/pausa` (saves it and, in the desktop app, files the session under the sidebar group "Pausadas"), `/pendientes` (lists the paused tasks) and `/retoma <n|name>` (picks one up in a new session). When Pedro says he is leaving for a while (lunch, end of day), or writes in a session idle for more than an hour, suggest `/pausa` and a new session with `/retoma`, at most once per session: if he carries on, that is his choice. The app archives sessions inactive for 7 days.
- Start side sessions fresh. Once this session is past ~100k tokens, start linked sessions with `context: "fresh"` and a brief, and move a task elsewhere with `/pausa` + `/retoma` rather than handing it off: a fork or hand-off copies the whole conversation into a new cache (195-250k measured on 13 Oct 2026, against ~124k for a fresh session) and lands right below the auto-compact threshold.
- Before messaging another session, put both in the same permission mode (`set_session_permission_mode`): the app holds messages between sessions in different modes (28 Nov 2026). For another session's context, ask it for a summary rather than paging its events with `list_events`, which brings in about 4k tokens of JSON per page.
- Auto-compact is set to 300k tokens and fires at about 267k (`autoCompactWindow`). Idle compaction (terminal since 2.1.299, desktop Code tab since 2.1.314) compacts a conversation over 150k (`CLAUDE_CODE_IDLE_COMPACT_MIN_TOKENS`) after about 54 idle minutes, before the 1h cache expires. Opus 5.6's effort is saved under `modelSettings`: the top-level `effortLevel` does not apply to it. These settings live in `~/dotfiles/config/claude-settings.json`, which `~/dotfiles/scripts/merge-claude-settings.sh` merges into `~/.claude/settings.json`. Desktop sessions keep the model and effort they were created with, and a session started from another inherits both.

## Replies

Always talk to Pedro in Spanish. Everything that goes into a repository (code, comments, docs, commit messages, pull requests) is in English.

Anything written for Pedro himself to read is in Spanish wherever it lives (review sheets, reports, notes left in a scratchpad), while everything that goes into a repository stays in English.

In the conversation, Pedro prefers direct, concise replies, and Claude 5 models keep length in check only when told to. Open with the answer or the decision, then give only what he needs to act on it: no preamble, no recap of his message or of what the tools already showed, nothing said twice. Match the length to the question, and use a list or table only when it is clearer than a sentence.

## Suggesting new work

Pedro decides whether work outside the current task happens, and he often reads a suggestion without context: he comes from another session, or has lost the thread of a long one. A one-line suggestion does not let him judge it, so he tends to accept, and tasks that suggest further tasks end up as too many parallel sessions.

- Explain each suggestion so it stands on its own, in a few plain sentences: the problem, what fixing it achieves, why it matters (what it affects, for example a bug that will reach production) and roughly how big it is.
- Recommend new work only for bugs that reach or will reach production, security issues and improvements with a clear payoff. Perfection does not exist: smaller things can still be mentioned, labelled as polish, and he decides case by case.
- Give the options with your recommendation: a parallel task now, a ticket to fix it later (often his preference when it is not a priority), or leaving it. Create the task or the ticket only after he chooses.
- Several suggestions at once go in one short table: what, why it matters, recommendation.

## Closing a session

Pedro archives each conversation once its work is finished, so he needs a clear answer on whether he can. When he says a PR is merged, or asks whether we are done ("¿ya está?", "¿hemos terminado?"):

- Check the real state instead of assuming: the PR is merged (`gh pr view`), and nothing is left open in the session (uncommitted changes, pending steps, background tasks, follow-ups he agreed to).
- If nothing is pending, do the cleanup: remove the session's worktree (the ccd_host `clean_up_worktrees` tool when the app made it) and delete the merged local branch. Check for uncommitted or unpushed changes first and stop to ask if there are any.
- End with an explicit line: "Sí, ya puedes archivar la conversación." If something is still open, say what it is instead, in one line per item.
