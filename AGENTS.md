# Bloodlet

A native macOS disk cleaner written in Blood, with an edge for programmers. It should look stunning, slick, a bit gory and a bit unsettling.

This is a Blood package (`package.blood` + `.blood` files). `bloodlet` opens a window that scans your home folder and shows what it found, and `bloodlet scan <path>` does the same in the terminal. Nothing can remove a file yet. The docs below are the plan.

## Work on an issue

Tasks are [GitHub issues](https://github.com/jakgrab/bloodlet/issues).

- Before you start one, check what blocks it with `gh api repos/jakgrab/bloodlet/issues/N/dependencies/blocked_by --jq '.[] | "#\(.number) \(.state) \(.title)"'`. Don't start while a blocker is open.
- Do what "Done when" says, and nothing from "Out of scope".
- Put `Closes #N` in the body of the pull request.

### Branches and commits

- Name a branch `feature/<issue>-<slug>`, or `fix/<issue>-<slug>` for a bug: `feature/7-package-caches`. Keep the slug to a few lowercase words joined by hyphens.
- For other work, use the commit type as the prefix: `docs/`, `refactor/`, `test/`, `perf/`, `build/`, `ci/` or `chore/`. Leave the number out if there is no issue: `docs/sandbox-guide`.
- Write commits and pull request titles as [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/): `feat(rules): find package caches`. The branch prefix is `feature/`, but the commit type is `feat`.
- The scope is optional. Use the part you changed, such as `rules`, `scan`, `gore` or `app`.

The repository is public. Keep private notes, local paths and reference images out of issues and pull requests.

## Read first

| Before you | Read |
|---|---|
| Write any `.blood` code | `.claude/skills/blood/SKILL.md` |
| Add or change a feature | `.claude/docs/product.md` |
| Touch anything visible | `.claude/docs/design.md`, and look at the stills in `.claude/docs/reference/` |
| Add a module or dependency | `.claude/docs/architecture.md` |
| Add a rule | `rules/README.md` |
| Set up VS Code or debug | `.claude/docs/vscode.md` |
| Try removal code, or see "Operation not permitted" | `.claude/docs/sandbox.md` |

`.claude/docs/` is private and ignored by Git, so a fresh clone or worktree doesn't have it. If you are the owner's agent and it is missing, ask for it. Otherwise use `README.md` for the goals and safety rules.

Lines marked "Proposed" can change. Ask the owner before changing a "Decided" line or a safety rule. Update the doc when the code changes. Edit it in the main checkout, because a copy in a worktree is lost with the worktree.

## Comments

Write a comment only for a fact that macOS or another tool sets, or for a public contract the signature can't show. Otherwise rename something, use a type, or put the reason in the name of a test. This holds for `//` and `///`, and for shaders and scripts.

## Never

- Never open the window on your own home folder in an agent run. Build a made-up one with `tools/fake_home.py` and set `HOME` to it.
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
| `blood run` | Open the window and scan your home folder. It only reads |
| `blood run -- open <path>` | Open the window on one folder |
| `blood run -- scan <path>` | Scan a folder and print what it finds |
| `blood run -- forget` | Forget where the organs were |
| `tools/measure_app.sh OUT_DIR` | Frame times of the window on a made-up home. It covers the screen for 30 seconds a run, so ask first |
| `blood build --dev --symbols` | Build for the debugger |
| `blood guide list` | Offline docs. Start with `blood guide`, `blood guide std` and `blood guide ui` |

`blood check` and `blood test` pick up edits from disk by themselves.

Blood is pre-alpha and newer than most models' training data. Don't guess syntax or APIs. Look them up in the skill, in `blood guide`, or with `blood map --sig 'std.sys.*'`. The compiler is pinned to 0.0.23 and the skill matches it. Upgrade both together.
