<p align="center"><img src="docs/icon.png" width="128" alt="Muview icon"></p>

# Muview

A small, fast, native macOS viewer for markup files. Open a file, read it, and it stays up to date while you edit it elsewhere. Muview never writes to your files.

![Muview showing a Markdown document with its outline](docs/screenshot.png)

## What it does

- **Markdown** rendered as GitHub-flavoured Markdown: tables, task lists, strikethrough, autolinks, footnotes, inline HTML, and YAML front matter tucked into a collapsible block.
- **HTML** shown as the page itself, with its own styles, images and scripts.
- **SVG** shown as an image on a checkered background.
- **XML, plist and other text** shown as syntax-coloured source with line numbers.
- **Rendered / Source** toggle (⌘U) for Markdown, HTML and SVG.
- **Outline sidebar** built from the document's headings; click to jump.
- **Live reload** when the file changes on disk, keeping your scroll position.
- Find (⌘F), zoom (⌘+ / ⌘− / ⌘0), reload (⌘R), print or save as PDF (⌘P).
- Links to other markup files open in Muview; web links open in your browser.
- Light and dark appearance.
- Built-in help (⌘?).

## Download

A signed and notarized build is at [silvadesign.com/muview](https://silvadesign.com/muview/).

Code blocks are not syntax-highlighted yet.

## Build

Requires macOS 14 or later, Xcode, and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
xcodegen generate
```

```bash
xcodebuild -project Muview.xcodeproj -scheme Muview -configuration Release -derivedDataPath build build
```

The app lands in `build/Build/Products/Release/Muview.app`. The project signs with the Silva Design team; to build under your own, change `DEVELOPMENT_TEAM` and `PRODUCT_BUNDLE_IDENTIFIER` in `project.yml`.

Release builds:

| Script | Result |
|--------|--------|
| `NOTARY_PROFILE=<profile> scripts/build-dmg.sh` | `dist/Muview-<version>.dmg`: universal, Developer ID signed, notarized. Not sandboxed. |
| `scripts/build-appstore.sh [--upload]` | Sandboxed Mac App Store package, using `Muview/MuviewAppStore.entitlements`. |

In the sandboxed build Muview can only read the file you open, so it asks once per folder before showing images stored next to a document.

The icons are drawn by a script; to regenerate the app icon master image:

```bash
swift Tools/make-icon.swift app icon.png
```

## Layout

| Path | Purpose |
|------|---------|
| `Muview/MuviewApp.swift` | App entry, read-only document type, menu commands |
| `Muview/ViewerView.swift` | Window UI: outline, toolbar, web view host |
| `Muview/ViewerModel.swift` | Loading, live reload, link handling, zoom, find, print, local file access |
| `Muview/Branding.swift` | About panel, Silva Design link, Help window |
| `Muview/Help.md` | The built-in help guide |
| `Muview/Renderer.swift` | Markdown to HTML, source highlighting, page template |
| `Muview/Style.swift` | Stylesheet for rendered and source views |
| `project.yml` | XcodeGen project definition |

## License

Copyright (C) 2026 Raul Silva

Muview is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.

Muview is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See [LICENSE](LICENSE) for the full text.

### Binaries and source

Every released build corresponds to a tag in this repository (for example `v1.0`), and the app carries the License and third-party notices under its Help menu. The download at silvadesign.com and the Mac App Store copy are built from the same source by the copyright holder.

### Mac App Store

The Mac App Store adds usage terms of its own that the GPL does not allow a licensee to impose. The copyright holder publishes Muview there in his own right, and the same source stays available here under the GPL. So that others are not blocked, the following applies to Muview's own code:

> Additional permission under GNU GPL version 3 section 7: you may convey Muview, or a work based on it, through an application store whose terms restrict use or redistribution of the copy obtained there, provided that you also make the Corresponding Source of that exact version available to the public under this License, at no charge, and say where in the store listing.

### Contributions

Contributions are accepted under the same terms: GPL-3.0-or-later together with the additional permission above.

### Third-party software

Markdown parsing uses [swift-cmark](https://github.com/swiftlang/swift-cmark), under BSD 2-Clause and MIT licenses that are compatible with the GPL. Its notices are in [THIRD-PARTY-NOTICES.txt](THIRD-PARTY-NOTICES.txt) and in the app under Help › Acknowledgements.
