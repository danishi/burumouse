# BuruMouse

macOS menu bar mouse jiggler. Swift + AppKit, no dependencies, macOS 13+.

- Build: `./scripts/build.sh` (Command Line Tools only, no Xcode project). Install and run: `./scripts/install.sh`.
- `Sources/Jiggler.swift`: idle timing and cursor nudge. One timer aimed at the next due time; do not add polling.
- `Sources/CursorIcon.swift`: icon drawing and shake animation. The shake runs only when the cursor is nudged.
- `Sources/AppDelegate.swift`: status item, menu, login item, lock/wake handling.
- Moving the cursor needs Accessibility permission. Ad hoc signing pins it to one build (cdhash), so `install.sh` resets it when the build changes.
- UI text goes through `L(ja, en)`. Keep the English and Japanese parts of README.md in sync.
- `Resources/AppIcon.icns` and `docs/*` are drawn by `scripts/images/main.swift`. Run `./scripts/make-images.sh` when the artwork changes, and commit the result.
