# Monswitch

> **This repository is entirely AI-generated.** All Swift source code, documentation, and the license text in this project were produced with the help of artificial intelligence (large language models). There was no traditional human-authored baseline for these files. Treat the code as **unreviewed**: verify behavior on your own hardware before relying on it, and assume bugs or macOS compatibility gaps may exist.

Monswitch is a minimal **macOS menu-bar utility** for people who run **two or more physically identical external monitors** (same EDID vendor / model / serial). It exposes a single command, **Switch Positions**, which advances their on-screen arrangement to the **next step** in a deterministic cycle, using only the **current** display layout (no saved preferences or state files).

## Requirements

- macOS **11** or later (Big Sur+)
- **Xcode Command Line Tools** (or full Xcode) so `swiftc` and `make` are available
- **External displays** (the built-in Mac display is ignored)

## What it does (behavior)

1. Enumerates all **non-built-in** displays.
2. Groups them by **vendor number, model number, and serial number** (as reported by CoreGraphics).
3. For every group with **at least two** displays:
   - Sorts monitors by **stable port key** (`stableKey`, derived from `CGDirectDisplayID`).
   - Sorts **seat positions** by `(x, y)` in desktop coordinates.
   - Infers which monitor currently occupies which seat (must be a perfect matching).
   - Computes the **next cyclic permutation** (first seat fixed; for exactly two monitors a simple swap is used because the general step would not advance).
4. Applies all resulting moves in **one** `CGBeginDisplayConfiguration` session using `CGConfigureDisplayOrigin`, finalized with `.forSession`.

Status messages (errors and success) are shown briefly via the **tooltip** of the menu-bar icon.

## Installation

### Build the binary

From the repository root:

```bash
make build
```

This produces `.build/monswitch`.

### Run from Terminal

Foreground (Terminal blocks until you quit the app):

```bash
make run
```

Or run the binary directly:

```bash
.build/monswitch
```

To return the shell immediately while the app keeps running:

```bash
.build/monswitch &
```

### Build and open the app bundle

```bash
make bundle
open Monswitch.app
```

### Install to `~/Applications`

```bash
make install
open ~/Applications/Monswitch.app
```

## Usage

1. Start Monswitch (see above). It runs as a **menu-bar-only** app (no Dock icon; `LSUIElement` is set in the bundled `Info.plist`).
2. Click the **display** icon in the menu bar.
3. Choose **Switch Positions**.

If nothing happens, hover the icon: the tooltip explains whether no externals were found, no duplicate hardware group exists, or the layout could not be interpreted unambiguously.

### Quitting

There is no **Quit** menu entry. Stop the process from **Activity Monitor** (search for `monswitch`), or press **Ctrl+C** if it is running in the foreground in a terminal.

## Development

| Path | Role |
|------|------|
| `Sources/monswitch/main.swift` | Entry point |
| `Sources/monswitch/AppDelegate.swift` | Menu bar item and **Switch Positions** action |
| `Sources/monswitch/DisplayManager.swift` | Grouping, permutation, CoreGraphics moves |
| `Sources/monswitch/CyclicPermutation.swift` | `getNextCyclicPermutation` |
| `Sources/monswitch/DisplayIdentifier.swift` | Display metadata helpers |
| `Makefile` | Compile flags, app bundle assembly |
| `Resources/Info.plist` | Bundle metadata for `.app` |

Clean build artifacts:

```bash
make clean
```

## Clone and publish (GitHub)

After cloning:

```bash
git clone https://github.com/YOUR_USER/monswitch.git
cd monswitch
make build
```

**First push** (create an **empty** repository on GitHub—no README or `.gitignore` template—then from your local tree):

```bash
git init
git add .
git commit -m "Initial commit: Monswitch menu-bar utility"
git branch -M main
git remote add origin https://github.com/YOUR_USER/monswitch.git
git push -u origin main
```

If this directory was already initialized and committed locally, skip `git init` / `git commit` and only add `remote` + `push`. Replace `YOUR_USER` and the repo URL with yours; SSH (`git@github.com:...`) works the same.

## Limitations

- **Identical serial numbers**: If EDID reports serial `0` or duplicate serials for distinct panels, they may be grouped together unintentionally.
- **Ambiguous geometry**: Overlapping or duplicate origins for monitors in the same group cause the action to abort for that session.
- **Permissions**: On some macOS versions, arranging displays may require appropriate **Screen Recording** / accessibility-related permissions depending on system policies; this project does not manage those prompts explicitly.

## License

See [LICENSE.md](LICENSE.md). The license **explicitly allows private use**, disclaims **all warranty**, and treats the **source** as freely usable under the terms given there.

---

*Disclaimer repeated for clarity: this project’s contents are **100% AI-generated**; use at your own risk.*
