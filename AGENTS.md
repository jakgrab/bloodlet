# Bloodlet

A native macOS disk cleaner written in Blood, with an edge for programmers. It should look stunning, slick, a bit gory and a bit unsettling.

This is a Blood package (`package.blood` + `.blood` files). The code is still the starter template. The docs below are the plan.

## Read first

| Before you | Read |
|---|---|
| Write any `.blood` code | `.claude/skills/blood/SKILL.md` |
| Add or change a feature | `.claude/docs/product.md` |
| Touch anything visible | `.claude/docs/design.md`, and look at the stills in `.claude/docs/reference/` |
| Add a module or dependency | `.claude/docs/architecture.md` |
| Pick the next task | `.claude/docs/roadmap.md`, then `.claude/docs/features/README.md` |
| Set up VS Code or debug | `.claude/docs/vscode.md` |

`.claude/docs/` is private and ignored by Git, so a fresh clone or worktree doesn't have it. If you are the owner's agent and it is missing, ask for it. Otherwise use `README.md` for the goals and safety rules.

Lines marked "Proposed" can change. Ask the owner before changing a "Decided" line or a safety rule. Update the doc in the same change as the code.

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
| `blood run` | Run the app |
| `blood build --dev --symbols` | Build for the debugger |
| `blood guide list` | Offline docs. Start with `blood guide`, `blood guide std` and `blood guide ui` |

`blood check` and `blood test` pick up edits from disk by themselves.

Blood is pre-alpha and newer than most models' training data. Don't guess syntax or APIs. Look them up in the skill, in `blood guide`, or with `blood map --sig 'std.sys.*'`. The compiler is pinned to 0.0.23 and the skill matches it. Upgrade both together.
