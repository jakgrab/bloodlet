# Bloodlet

A native macOS disk cleaner written in Blood, with an edge for programmers. It should look stunning, slick, a bit gory and a bit unsettling.

This is a Blood package (`package.blood` + `.blood` files). `bloodlet scan <path>` works in the terminal and finds Xcode DerivedData. There is no window yet, and nothing can remove a file. The docs below are the plan.

## Work on an issue

Tasks are [GitHub issues](https://github.com/jakgrab/bloodlet/issues), and the [board](https://github.com/users/jakgrab/projects/1) shows which can start. When you are told "Do issue #N":

1. Read it with `gh issue view N --comments`. List what blocks it with `gh api repos/jakgrab/bloodlet/issues/N/dependencies/blocked_by --jq '.[] | "#\(.number) \(.state) \(.title)"'`. If a blocker is still open, stop and tell the owner.
2. If it has the `needs owner` label, get the owner's agreement before you run anything.
3. Move it to **In progress** on the board.
4. Fetch, then make a worktree and a branch from `origin/main`. Leave the main checkout alone, because the owner may have uncommitted work there.
5. Read the docs below from the main checkout, which is the first line of `git worktree list`. An issue may name a planning note, such as `scan-ml` or `product`. It is the file with that name in `.claude/docs/` or `.claude/docs/features/`.
6. Do what "Done when" says, and nothing from "Out of scope".
7. Open a pull request with `Closes #N` in its body, and move the issue to **Review**. Only the owner merges.

After a merge, move each issue that has no open blocker left from **Blocked** to **Ready**. GitHub doesn't do this by itself.

The repository is public. Keep private notes, local paths and reference images out of issues and pull requests.

## Read first

| Before you | Read |
|---|---|
| Write any `.blood` code | `.claude/skills/blood/SKILL.md` |
| Add or change a feature | `.claude/docs/product.md` |
| Touch anything visible | `.claude/docs/design.md`, and look at the stills in `.claude/docs/reference/` |
| Add a module or dependency | `.claude/docs/architecture.md` |
| Add a rule | `rules/README.md` |
| Pick the next task | The **Ready** column of the [board](https://github.com/users/jakgrab/projects/1) |
| Set up VS Code or debug | `.claude/docs/vscode.md` |

`.claude/docs/` is private and ignored by Git, so a fresh clone or worktree doesn't have it. If you are the owner's agent and it is missing, ask for it. Otherwise use `README.md` for the goals and safety rules.

Lines marked "Proposed" can change. Ask the owner before changing a "Decided" line or a safety rule. Update the doc when the code changes. Edit it in the main checkout, because a copy in a worktree is lost with the worktree.

## Never

- Never run removal code on real user files. Use `std.sys.MemFs` or a temporary folder.
- Never weaken a safety rule in `product.md` to make something work.
- Never add a symlink to this folder. Blood then refuses to check, test or build.
- Never ship the images in `.claude/docs/reference/`. They belong to Anomaly.

## Commands

If `blood` isn't found, run `export PATH="$HOME/.blood/bin:$PATH"`.

| Command | Use |
|---|---|
| `blood test` | After each edit |
| `blood check && blood lint && blood test && blood build` | Before you call work done |
| `blood run` | Print how to use it. There is no window yet |
| `blood run -- scan <path>` | Scan a folder. It only reads |
| `blood build --dev --symbols` | Build for the debugger |
| `blood guide list` | Offline docs. Start with `blood guide`, `blood guide std` and `blood guide ui` |

`blood check` and `blood test` pick up edits from disk by themselves.

Blood is pre-alpha and newer than most models' training data. Don't guess syntax or APIs. Look them up in the skill, in `blood guide`, or with `blood map --sig 'std.sys.*'`. The compiler is pinned to 0.0.23 and the skill matches it. Upgrade both together.
