# Muview Help

Muview is a viewer for markup files. It shows a file the way it is meant to be read, keeps it up to date while you edit it in another app, and never changes your files.

- [Opening files](#opening-files)
- [What each file type looks like](#what-each-file-type-looks-like)
- [Rendered and Source views](#rendered-and-source-views)
- [The outline](#the-outline)
- [Live reload](#live-reload)
- [Finding, zooming and printing](#finding-zooming-and-printing)
- [Links](#links)
- [Images and folder access](#images-and-folder-access)
- [Making Muview the default app](#making-muview-the-default-app)
- [Keyboard shortcuts](#keyboard-shortcuts)
- [Privacy](#privacy)
- [License](#license)

## Opening files

- Choose **File › Open…** (<kbd>⌘O</kbd>) and pick a file.
- Drag a file onto the Muview icon in the Dock or in Finder.
- In Finder, right-click a file and choose **Open With › Muview**.
- **File › Open Recent** lists the files you opened lately.
- **File › Open Sample Document** opens a short Markdown file that shows what Muview can do.

Each file opens in its own window. You can merge windows into tabs with **Window › Merge All Windows**.

## What each file type looks like

| File type | Extensions | Shown as |
|-----------|------------|----------|
| Markdown | `.md` `.markdown` `.mdown` `.mkd` | A formatted page |
| HTML | `.html` `.htm` `.xhtml` | The web page itself |
| SVG | `.svg` | The drawing, on a checkered background |
| XML and property lists | `.xml` `.plist` `.rss` `.atom` and more | Coloured source with line numbers |
| Other text | `.json` `.yaml` `.txt` and more | Plain source with line numbers |

Markdown follows the GitHub flavour: tables, task lists, ~~strikethrough~~, automatic links, footnotes and inline HTML all work. A block of YAML front matter at the top of a file is folded into a small **Front matter** box you can click to open.

Code blocks are shown in a monospaced font but are not syntax-coloured.

## Rendered and Source views

Markdown, HTML and SVG files have two views. Use the **Rendered / Source** switch in the toolbar, or press <kbd>⌘U</kbd>, to move between the formatted page and the raw text.

File types that have no formatted view, such as XML, always show their source, and the switch is dimmed.

## The outline

When a Markdown or HTML file has headings, a sidebar lists them. Click a heading to jump to it. Hide or show the sidebar with the button at the left of the toolbar or **View › Hide Sidebar**.

## Live reload

Keep a file open in Muview while you edit it in any other app. Every time the file is saved, Muview updates the page and stays at the same scroll position. Press <kbd>⌘R</kbd> to reload by hand.

## Finding, zooming and printing

- **Find:** press <kbd>⌘F</kbd>, type in the search field and press Return. Press Return again for the next match.
- **Zoom:** <kbd>⌘+</kbd> and <kbd>⌘−</kbd> change the size; <kbd>⌘0</kbd> returns to actual size. The toolbar shows the current zoom. Muview remembers your zoom.
- **Print or save as PDF:** press <kbd>⌘P</kbd>. To make a PDF, use the **PDF** button in the print dialog.

## Links

- Links to web pages open in your browser.
- Links to other Markdown, HTML, XML or SVG files open in a new Muview window.
- Links to a heading in the same document scroll to it.

## Images and folder access

Documents often show pictures stored next to them. The copy of Muview from the Mac App Store may only read the file you opened, so those pictures can be blank at first. When that happens, a bar appears at the top of the window: click **Allow Access…** and confirm the folder. Muview remembers the folder, so you are asked once.

The copy of Muview downloaded from silvadesign.com does not need this step.

Pictures loaded from the web appear in both versions as long as you are online.

## Making Muview the default app

1. In Finder, select a file of the type you want, for example a `.md` file.
2. Choose **File › Get Info**.
3. Under **Open with**, choose **Muview**, then click **Change All…**.

Files of that type then open in Muview when double-clicked and show the Muview document icon.

## Keyboard shortcuts

| Shortcut | Action |
|----------|--------|
| <kbd>⌘O</kbd> | Open a file |
| <kbd>⌘U</kbd> | Switch between Rendered and Source |
| <kbd>⌘R</kbd> | Reload from disk |
| <kbd>⌘F</kbd> | Find |
| <kbd>⌘+</kbd> / <kbd>⌘−</kbd> / <kbd>⌘0</kbd> | Zoom in / out / actual size |
| <kbd>⌘P</kbd> | Print or save as PDF |
| <kbd>⌘?</kbd> | Open this help |

## Privacy

Muview collects nothing. It has no accounts, analytics or ads. It only uses the network when a document you open refers to something on the web, such as an image.

## License

Muview is made by [Silva Design](https://silvadesign.com). Copyright © 2026 Raul Silva.

Muview is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.

Muview is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

- **Help › License** shows the full text of the License.
- **Help › Acknowledgements** lists the third-party software Muview includes.
- The complete source code is at [github.com/rauls4/Muview](https://github.com/rauls4/Muview).
