# Bloodlet

A disk cleaner for macOS that treats your Mac as a body. It's written in [Blood](https://github.com/anomalyco/blood), and it knows what programmers leave behind.

![Concept of the main screen: a beating heart shows the disk's used space, surrounded by organs for Docker, node_modules, DerivedData and other categories. Selected organs are filled with blood. A side panel lists Docker's contents.](assets/concept.jpg)

> **Bloodlet doesn't clean anything yet.** The picture is from a design prototype with made-up data. The window shows what a scan really found, which today is Xcode's DerivedData, package caches and project folders such as `node_modules` and `target`. You can select things, but nothing can remove a file.

## The idea

Your disk is the heart. Each big thing it finds is an organ, with its own name, sized by the space it takes. Select an organ and it fills with blood. Confirm, and it's cut open and drained.

Bloodlet is meant to:

- **Explain every item:** what made it, what happens if you remove it, and how it comes back.
- **Show the real gain:** measured free space, not the sum of file sizes.
- **Know your projects:** which repository a folder belongs to and when you last worked on it.

## What it will look for

- Xcode data, simulators and Android images
- `node_modules`, build folders and package caches
- Docker images, volumes and build cache
- AI models, and what coding agents leave behind
- Old language versions and test browsers
- App caches, installers, large old files, duplicates and leftovers from removed apps

It should also answer "I need 40 GB" with the least painful way to get there, and put idle projects to sleep until you need them again.

## Safety

These are requirements, not goals:

- Scanning never changes your disk.
- Nothing is removed without a selection, a review of every path and a confirmation.
- Files go to the Trash by default. Anything that can't be undone has its own clearly worded step.
- Bloodlet never offers system files, uncommitted work, keychains, or photo and mail libraries.
- Failures and folders it couldn't read are always reported.

## Build it

You need a Mac and Blood 0.0.23. Blood is pre-alpha, so other versions may not work.

```sh
blood test                              # run the tests
blood run                               # open the window and scan your home folder
blood run -- open ~/Library/Developer   # open the window and scan one folder
blood run -- scan ~/Library/Developer   # scan a folder and print what it finds
blood run -- forget                     # forget where the organs were
```

Scanning only reads. Where the organs hang is remembered in `~/Library/Application Support/Bloodlet/organs.json` after a scan of the whole home folder. Folders Bloodlet could not read are listed under "Not scanned".

Planned work is in the [issues](https://github.com/jakgrab/bloodlet/issues). `AGENTS.md` holds the instructions for coding agents. The detailed planning docs it mentions aren't published.

## Licence

Bloodlet is under the [MIT licence](LICENSE).

Some bundled files have their own licences:

- **Fonts:** Libre Caslon Condensed and OpenMono use the SIL Open Font License. The licence files are in [`assets/fonts`](assets/fonts).
- **Blood skill and editor extension:** copyright Anomaly, under the [MIT licence](.claude/skills/blood/LICENSE).

Bloodlet isn't affiliated with Anomaly, the makers of Blood.
