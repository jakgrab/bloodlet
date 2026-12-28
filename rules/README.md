# Adding a rule

A rule is a pure function. It gets what the scanner saw and says what it is. The scanner does all the reading.

Copy `derived_data.blood` and `derived_data_tests.blood`. They are the example. If your rule needs more than one folder can tell it, also copy the matching part of `example_tests.blood`:

| You need | Copy |
|---|---|
| A file deep inside a folder, to prove what the whole folder is | Example 1 |
| The output of a command, such as `simctl` or `docker` | Example 2 |
| Many small files, in many folders | Example 3 |
| To compare files with each other, by size and content | Example 4 |

## Which rule to write

- `Rule.Folder` judges one folder at a time, during the walk. Prefer it.
- `Rule.Whole` compares things from the whole scan, after the walk. Its `collect` is asked about every folder and returns what to keep. Its `judge` then gets a `Seen`: the kept items with their measured sizes, everything found so far, and what wasn't scanned.

Keep as little as you can. A whole disk has millions of files, and each kept item stays in memory until the scan ends.

## What you touch

- Your one file, `rules/<scan>.blood`. Fill in its `rules()`. If the file doesn't exist yet, add it, and add its line to `rules.all()` in `rules.blood`.
- Your tests, `rules/<scan>_tests.blood`.

Apart from that line, you don't touch `rules.blood`. You don't touch `kind.blood`, `scan.blood` or anyone else's rule. A new command goes in `query.blood`. A `Kind` already has its label, class, action and regrowth. If one is wrong, ask. Don't edit it in your change.

## What counts as proof

Proof is something you saw, not something you guessed. A name alone is never proof. Two good kinds:

- A file says what the folder is. See [Asking](#asking).
- Where the folder is. `Folder.in_home()` gives the path inside the home folder.

To say that something is old, compare `Entry.modified` with `Folder.now`, which is when the scan began. A rule can't ask for the time itself, so its result depends only on what it is given.

When the proof can't be read, either pass or claim with `unsure: true`. Claim only if the place alone is strong. An unsure finding is never selected for you.

## Asking

A rule can't read anything itself. It returns `.Ask(questions)`, and the scanner calls it again with the answers. Look an answer up first, and ask when it is `.NotAsked`.

| Question | Answer |
|---|---|
| `.Look(path)` | What is at the path, without opening it |
| `.Text(path)` | The text of a file, up to 64 KiB |
| `.Digest(path)` | A hash of everything in the file. It reads the whole file, so compare lengths first |
| `.Run(query)` | What a command prints |

- Paths are absolute. `folder.at("Contents/Info.plist")` makes one. A path may be outside the scanned folder, but the scanner refuses one that goes through a symlink, is only in iCloud, or is on another volume.
- Ask for everything you need at once. After 32 rounds, or when you ask only what you already asked, the scanner passes your rule over.
- `.Unknown(why)` means there is no answer. It proves nothing, so never read it as "not there" or "not used".
- A folder that wasn't scanned may hold a file that uses what you found. When `Seen.skipped` isn't empty, set `unsure: true` and say so in the reason.

A command is a `Query`, in `query.blood`. Its program and arguments are fixed there, no shell sees them, and it must only read. Run one only after you kept something on the disk that it is about. Otherwise a Mac without the tool is told that the tool is missing. When a command gives no answer, the scanner reports its tool as not scanned. You only have to pass. When it answers in a form you don't know, return `.NotUnderstood(query)`, so that it isn't taken for an empty answer.

## What you return

- `.Pass`: not mine.
- `.Ask(questions)`: let me know this first.
- `.Found(claims)`: each `Claim` says what is claimed, its `kind`, and a `reason`. The reason is one plain sentence about what you saw. Add `last_used` and `project` when the proof tells you.

A folder rule claims `.Folder` or `.Inside(name)`. A whole-scan rule claims `.Kept(path)`, for an item it kept, or `.Owned`, for something that has no path, such as a Docker volume. The size of an `.Owned` thing is what its tool says.

The scanner drops a claim on a missing target, a symlink, something already claimed, or a protected path. It never judges anything inside what you claim, so findings can't overlap. Rules run in order and the first claim wins. Folder rules all run before whole-scan rules.

A whole-scan rule can claim a folder that already has findings inside it. The larger claim then replaces them, and it is Review if any of them was. It is dropped if one of them is on a protected path.

To report on a whole repository, claim only its `.git`. A report-only claim on the whole folder is dropped when something inside was already found, and otherwise it keeps later rules out of the folder.

A rule that keeps one of several equal things, such as duplicates, goes last in `rules.all()`. Otherwise a later rule could claim the copy it kept.

## How to test

Build `Folder` values by hand and call your judge function. For answers, make an `Answers.new()` and insert into it. Cover every way to accept and every way to reject. Then scan a tree on `std.sys.MemFs` with `Disk.Memory`, as `scan_tests.blood` does. A file there uses its length rounded up to 4 KiB, so sizes are easy to work out by hand. `Disk.Flaky` makes folders that can't be read. `Commands.Fake` answers with the output you give it, and `Commands.NoTools` is a Mac without any tool.

Never run a rule on your own files. Use `MemFs` or a temporary folder.
