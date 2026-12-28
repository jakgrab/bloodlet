# Adding a rule

A rule is a pure function. It gets a folder and says what is in it. The scanner does all the reading.

Copy `derived_data.blood` and `derived_data_tests.blood`. They are the example.

## What you touch

- Your one file, `rules/<scan>.blood`. Fill in its `rules()`. If the file doesn't exist yet, add it, and add its line to `rules.all()` in `rules.blood`.
- Your tests, `rules/<scan>_tests.blood`.

Apart from that line, you don't touch `rules.blood`. You don't touch `kind.blood`, `scan.blood` or anyone else's rule. A `Kind` already has its label, class, action and regrowth. If one is wrong, ask. Don't edit it in your change.

## What counts as proof

Proof is something you saw, not something you guessed. A name alone is never proof. Two good kinds:

- A file in the folder says what it is. Return `.Read("name")`, and the scanner calls you again with `.Text(...)`. It reads one small plain file, once.
- Where the folder is. `Folder.in_home()` gives the path inside the home folder.

To say that something is old, compare `Entry.modified` with `Folder.now`, which is when the scan began. A rule can't ask for the time itself, so its result depends only on what it is given.

When the proof can't be read, either pass or claim with `unsure: true`. Claim only if the place alone is strong. An unsure finding is never selected for you.

## What you return

- `.Pass`: not mine.
- `.Read(name)`: let me read this file first.
- `.Found(claims)`: each `Claim` says what is claimed (`.Folder` or `.Inside(name)`), its `kind`, and a `reason`. The reason is one plain sentence about what you saw. Add `last_used` and `project` when the proof tells you.

The scanner drops a claim on a missing target, a symlink, something already claimed, or a protected path. It never judges anything inside what you claim, so findings can't overlap. Rules run in order and the first claim wins.

## How to test

Build `Folder` values by hand and call your judge function. Cover every way to accept and every way to reject. Then scan a tree on `std.sys.MemFs` with `Disk.Memory`, as `scan_tests.blood` does. A file there uses its length rounded up to 4 KiB, so sizes are easy to work out by hand. `Disk.Flaky` makes folders that can't be read.

Never run a rule on your own files. Use `MemFs` or a temporary folder.

## What doesn't fit yet

A rule sees one folder and what is directly in it. These need more:

- Anything that needs a command, such as `simctl` or `docker`.
- Anything that compares the whole scan, such as duplicate files or the biggest files.
- Anything that needs a file other than one small plain file in the folder.
