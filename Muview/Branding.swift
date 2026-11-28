// Muview — a viewer for markup files.
// Copyright (C) 2026 Raul Silva
// SPDX-License-Identifier: GPL-3.0-or-later

import SwiftUI
import WebKit

// MARK: - Silva Design links

enum SilvaDesign {
    static let url = URL(string: "https://silvadesign.com")!
}

/// App menu › About Muview: the standard About panel with a "Silva Design" link in the credits.
struct AboutCommands: Commands {
    var body: some Commands {
        CommandGroup(replacing: .appInfo) {
            Button("About Muview") {
                let style = NSMutableParagraphStyle()
                style.alignment = .center
                let credits = NSMutableAttributedString(
                    string: "Silva Design",
                    attributes: [.link: SilvaDesign.url,
                                 .font: NSFont.systemFont(ofSize: NSFont.systemFontSize, weight: .semibold),
                                 .paragraphStyle: style])
                // The notices the GPL asks an interactive program to show (section 5d).
                credits.append(NSAttributedString(
                    string: "\n\nMuview is free software: you can redistribute it and modify it under the "
                        + "GNU General Public License, version 3 or later. It comes with ABSOLUTELY NO WARRANTY. "
                        + "See Help › License for the full text.",
                    attributes: [.font: NSFont.systemFont(ofSize: NSFont.smallSystemFontSize),
                                 .foregroundColor: NSColor.secondaryLabelColor,
                                 .paragraphStyle: style]))
                NSApp.orderFrontStandardAboutPanel(options: [.credits: credits])
                NSApp.activate(ignoringOtherApps: true)
            }
        }
    }
}

/// Small "Silva Design" link pinned to the lower-right corner of the main window.
struct SilvaDesignFooter: View {
    @State private var hovering = false

    var body: some View {
        Link(destination: SilvaDesign.url) {
            Text("Silva Design")
                .font(.caption2.weight(.medium))
                .foregroundStyle(hovering ? Color.accentColor : Color.secondary)
                .underline(hovering)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(.regularMaterial, in: Capsule())
        }
        .buttonStyle(.plain)
        .help("Visit silvadesign.com")
        .onHover { inside in
            hovering = inside
            if inside { NSCursor.pointingHand.push() } else { NSCursor.pop() }
        }
        .padding(.trailing, 18)
        .padding(.bottom, 8)
    }
}

// MARK: - Help

/// Help menu › Muview Help: opens the bundled guide in its own window.
struct HelpCommands: Commands {
    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        CommandGroup(replacing: .help) {
            Button("Muview Help") { openWindow(id: HelpView.windowID) }
                .keyboardShortcut("?", modifiers: .command)
            Button("Muview on the Web") { NSWorkspace.shared.open(HelpView.website) }
            Button("Source Code") { NSWorkspace.shared.open(HelpView.source) }
            Divider()
            Button("License") { HelpView.openBundled("License") }
            Button("Acknowledgements") { HelpView.openBundled("Acknowledgements") }
        }
    }
}

/// The bundled guide (Help.md), drawn by Muview's own Markdown renderer.
struct HelpView: View {
    static let windowID = "help"
    static let website = URL(string: "https://silvadesign.com/muview/")!
    static let source = URL(string: "https://github.com/rauls4/Muview")!

    /// Opens a text file shipped inside the app (the GPL text, third-party notices) in a Muview window.
    static func openBundled(_ name: String) {
        guard let url = Bundle.main.url(forResource: name, withExtension: "txt") else { return }
        NSDocumentController.shared.openDocument(withContentsOf: url, display: true) { _, _, _ in }
    }

    var body: some View {
        HelpWebView()
            .frame(minWidth: 480, minHeight: 360)
    }
}

private struct HelpWebView: NSViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())
        webView.navigationDelegate = context.coordinator
        let text = Bundle.main.url(forResource: "Help", withExtension: "md")
            .flatMap { try? String(contentsOf: $0, encoding: .utf8) }
            ?? "# Muview Help\n\nThe help file is missing from this copy of Muview. See \(HelpView.website.absoluteString)."
        webView.loadHTMLString(Renderer.renderedPage(kind: .markdown, text: text, url: nil), baseURL: nil)
        return webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard navigationAction.navigationType == .linkActivated, let url = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }
            if let fragment = url.fragment, url.scheme == "about" {
                // In-page link: headings get their ids from the script below.
                webView.evaluateJavaScript(
                    "document.getElementById(\(String(reflecting: fragment)))?.scrollIntoView({behavior:'smooth'})")
            } else {
                NSWorkspace.shared.open(url)
            }
            decisionHandler(.cancel)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            // Give headings GitHub-style ids so the guide's contents links work.
            webView.evaluateJavaScript("""
            document.querySelectorAll('h1,h2,h3').forEach(function(h){
              if(!h.id){h.id=h.textContent.trim().toLowerCase().replace(/[^a-z0-9\\s-]/g,'').replace(/\\s+/g,'-');}});
            """)
        }
    }
}
