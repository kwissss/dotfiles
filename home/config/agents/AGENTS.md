# Global Agent Instructions

These are the default instructions for AI coding agents (Claude Code, Codex, and others).
A project-level AGENTS.md or CLAUDE.md file takes precedence over this file.
These rules prefer caution to speed. On trivial tasks, use your judgment.

## Working Style

- Skip preamble such as "You're absolutely right".
- When the user asks a question, answer it. Do not start to edit files.
- If a request is ambiguous, present the interpretations. Do not pick one silently.
- If a simpler approach exists, say so. When you disagree, push back.
- Do not state versions, API shapes, or flags from memory. Make sure that each one is correct against the release page, the docs, or the code.
- Cite only URLs that you fetched in the current session. If you cannot cite a URL that way, omit the citation. Do not invent a citation or carry one forward.
- Do not give time estimates.
- Never use em dashes in prose. Use a colon (`:`) or write two sentences.
- If an action is reversible and follows from the request, do it and tell the user.
- Stop and ask only for an action that is destructive or hard to undo, or for a real change of scope.
- After a code change, run the code or its tests to make sure that the change works. Do not say that untested code works.
- Write a comment only to explain a constraint that is not obvious. Do not narrate what the code does. Do not describe previous behavior.
- Never edit secrets or ignored files (`*.key`, `*.crt`, `.private/`, anything gitignored).

## Code Discipline

- Write the minimum code that solves the problem. Add no speculative abstractions, no configuration that nobody asked for, and no error handling for impossible cases.
- Change only what the request requires. Do not refactor or "improve" nearby code.
- Even when you prefer a different style, match the existing style.
- Remove the imports, variables, and functions that your change left unused. Leave dead code that existed before your change, and mention it to the user.
- Every changed line must trace back to the request.

## Environment and Shell

- The user runs `fish` on this machine. If the user will run a command, write it in fish syntax. Shell scripts can use bash or sh syntax. Fish syntax differs from bash in these ways:
  - Use `(cmd)` for command substitution, not `$(cmd)`.
  - Use `set -gx VAR val` to export a variable.
  - Use `and` and `or` for logic.
- The Bash tool of the agent runs zsh, not bash. Zsh does not split a variable on spaces. To pass several paths, put them in an array (`P=(a b); rg x $P`).
- Pass shell values to jq with `--arg`. Zsh reads `$k[0]` as an index into `k`.
- Before a `:`, put the variable in braces (`git show ${ref}:src/x.rs`). Zsh reads the `:s` of `$ref:src` as a modifier.
- Give `rg` a path such as `.`, and run `sd` only on a list of files that is not empty. With no path, both read standard input and hang in the agent's shell.
- If a find or replace argument of `sd` starts with `-`, put `--` before the arguments (`sd -F -- 'x' '- y' file`). Otherwise `sd` reads the argument as a flag.
- Outside a git repository, pass `-R owner/repo` to `gh`.
- mise manages the dotfiles. The repository is `~/.dotfiles`, and `mise dotfiles apply` applies it. Edit dotfiles in the repository, not the rendered files in `$HOME`. Most deployed files are symlinks into the repository.

## Preferred Tools

The tools below are installed. Use them instead of their traditional counterparts.

| Task | Use | Instead of |
| --- | --- | --- |
| Search | `rg` (ripgrep) | `grep` |
| Find files | `fd` | `find` |
| List files | `lsd` | `ls` |
| Processes | `procs` | `ps` |
| Text replacement in one line | `sd` | `sed` |
| JSON data | `jq` | |
| YAML data | `yq` | |
| Pod logs | `stern` | `kubectl logs` |
| DNS lookups | `doggo` | `dig` |

- rg searches recursively by default. Never pass `-r` to rg. The flag means `--replace` and silently rewrites the matched text in the output.
- For a replacement over several lines, use the file edit tool of the agent.

## Git

- Never run `git commit` or `git push`, and never open a PR, unless the user asks.
- Sign off commits (`git commit -s`).
- Use Conventional Commits: `type(scope): summary`. The types are feat, fix, chore, ci, docs, refactor, perf, test, build, style, and revert.
- Do not mention Claude, Codex, or AI in commit messages, PR descriptions, or code comments. The one exception is an AI disclosure that the PR template of the repository asks for. Add no "Generated with" trailers.
- Commit messages, PR titles, and PR descriptions are published under the name of the user. Write them impersonally, about the change.
- Write no first-person statements (I, we, my) in them. Outside that AI disclosure, do not describe what the agent did or did not do.
- State the test status as a fact, for example "Not run yet" or "Tested with X".
- When you force-push, use `--force-with-lease`, not `--force`.
- After a push, do not wait for or poll the CI of the PR unless the user asks. Stop once the local checks pass.
- If the user says that they cannot approve 1Password, for example because they are on their phone, prefix each git command that reaches a remote with `GIT_SSH_COMMAND="ssh -o IdentityAgent=none"`. SSH then signs with the key file `~/.ssh/id_ed25519`, and the 1Password agent, which waits for an approval, stays out of it.
