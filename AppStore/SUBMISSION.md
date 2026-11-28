# Muview: Mac App Store submission

**Status (2026-11-28):** version 1.0, build 3 submitted for App Review, state WAITING_FOR_REVIEW.
App Store Connect app ID 6840457184, name "Muview", SKU `muview`, free in 175 territories, age rating all
None/No, privacy "Data Not Collected" published, China security-assessment and AIGC questions answered No,
release set to automatic after approval. Listing text, screenshots, review notes and price were set through
the App Store Connect API; the app record, privacy answer and China questions in the browser.
When approved: listing is https://apps.apple.com/app/id6840457184. In the site repo set `APP_STORE_LIVE = True`
and `APP_STORE_URL` in `tools/make_muview.py`, then redeploy.

Everything App Store Connect asks for, in order. Build with `scripts/build-appstore.sh --upload`
(bump `CURRENT_PROJECT_VERSION` in `project.yml` first for every upload).

## 1. App record (appstoreconnect.apple.com › Apps › +  › New App)

| Field | Value |
|-------|-------|
| Platform | macOS |
| Name | Muview (if taken: `Muview: Markup Viewer`) |
| Primary language | English (U.S.) |
| Bundle ID | com.silvadesign.muview |
| SKU | muview |
| User access | Full access |

## 2. Pricing and availability

Free (USD 0.00), all countries and regions.

## 3. App information

| Field | Value |
|-------|-------|
| Subtitle | Markdown, HTML and XML viewer |
| Primary category | Developer Tools |
| Secondary category | Productivity |
| Content rights | Does not contain third-party content |
| Age rating | All answers None / No (4+) |
| Privacy policy URL | https://silvadesign.com/muview/#privacy |
| License agreement | Apple's standard EULA (see the note below) |

**GPL note.** The App Store copy is supplied under Apple's standard EULA by the copyright holder; the same
source is public under GPL-3.0-or-later, and the README carries a GPL section 7 additional permission that
covers app-store distribution. The description must keep the sentence saying where the source is. Do not add
GPL-only code from anyone else (no such permission) without their agreement; swift-cmark is BSD/MIT and fine.

## 4. App privacy

Data collection: **No, we do not collect data from this app.**

## 5. Version 1.0

**Promotional text**

A fast, native viewer for Markdown, HTML, SVG and XML. Read files as finished pages, with live reload while you edit elsewhere.

**Description**

Muview shows markup files the way they are meant to be read.

Open a Markdown file and get a clean, formatted page instead of a wall of symbols. Open an HTML file and see the web page. Open an SVG and see the drawing. Open XML or a property list and get tidy, coloured source with line numbers.

Muview is a viewer, not an editor. It opens instantly, stays out of the way, and never changes your files.

MARKDOWN, THE GITHUB WAY
• Tables, task lists, strikethrough, automatic links, footnotes and inline HTML
• YAML front matter folded neatly out of the way
• Images shown inline

ALWAYS UP TO DATE
Keep a file open in Muview while you write it in your favourite editor. Every time you save, the page updates and keeps your place.

FIND YOUR WAY AROUND
• An outline of the document's headings in the sidebar; click to jump
• Find in page
• Zoom in and out; Muview remembers your zoom
• Switch between the rendered page and the raw source with one click

MADE FOR THE MAC
• Native and lightweight
• Light and dark appearance
• Print or save as PDF
• Its own document icon for files you choose to open in Muview
• A complete help guide built in

PRIVATE
Muview collects nothing. No account, no ads, no tracking.

Muview is free software. Its complete source code is available under the GNU General Public License, version 3 or later, at github.com/rauls4/Muview. Muview comes with no warranty.

**Keywords**

markdown,viewer,md,html,xml,svg,plist,preview,reader,readme,markup,render,live,outline

**Support URL** https://silvadesign.com/muview/#support
**Marketing URL** https://silvadesign.com/muview/
**Copyright** 2026 Raul Silva
**Screenshots** `AppStore/screenshots/` (2560×1600): 1-rendered, 2-source, 3-xml

## 6. App Review information

Sign-in required: No.

**Notes**

No account, sign-in or setup is needed.

To test: launch the app and choose File > Open Sample Document. A bundled Markdown file opens as a formatted page with an outline of its headings in the sidebar. Click a heading to jump to it. Use the Rendered / Source switch in the toolbar (or Command-U) to see the raw text. Command-F finds text, Command-plus and Command-minus zoom, and Help > Muview Help opens the built-in guide.

Any Markdown, HTML, SVG, XML or text file can be opened with File > Open or by dragging it onto the app. Muview is read-only and never writes to the user's files.

Entitlements:
- files.user-selected.read-only: to read the documents the user opens.
- files.bookmarks.app-scope: a document often refers to images stored next to it. When those cannot be read, a bar offers "Allow Access…", which shows an open panel for that folder; the choice is saved as a security-scoped bookmark so the user is asked once.
- network.client: documents are drawn in a WKWebView, and a document may refer to images on the web. The app makes no other network requests and collects no data.
- print: for File > Print.

## 7. Export compliance

Uses no encryption (`ITSAppUsesNonExemptEncryption` is false in Info.plist).
