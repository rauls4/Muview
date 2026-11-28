// Muview — a viewer for markup files.
// Copyright (C) 2026 Raul Silva
// SPDX-License-Identifier: GPL-3.0-or-later

import AppKit
import SwiftUI
import UniformTypeIdentifiers
import WebKit

struct OutlineItem: Identifiable, Equatable {
    let id: String
    let level: Int
    let title: String
}

enum ViewMode: String, CaseIterable, Identifiable {
    case rendered = "Rendered"
    case source = "Source"
    var id: String { rawValue }
}

@MainActor
final class ViewerModel: NSObject, ObservableObject, WKNavigationDelegate {
    @Published private(set) var mode: ViewMode
    @Published private(set) var outline: [OutlineItem] = []
    @Published private(set) var zoom: Double
    /// True when the sandbox kept the page from reading images or files next to the document.
    @Published private(set) var needsFolderAccess = false

    let url: URL?
    let kind: MarkupKind
    let webView: WKWebView
    var canRender: Bool { kind.canRender }

    private var text: String
    private var watcher: FileWatcher?
    private let files = LocalFileSchemeHandler()
    private var pendingScroll: Double = 0
    private var samePagePaths: Set<String> = []

    private static let zoomKey = "pageZoom"

    init(text: String, url: URL?) {
        self.text = text
        self.url = url
        let kind = MarkupKind(url: url, text: text)
        self.kind = kind
        self.mode = kind.canRender ? .rendered : .source
        let saved = UserDefaults.standard.double(forKey: Self.zoomKey)
        self.zoom = saved > 0 ? saved : 1
        let config = WKWebViewConfiguration()
        config.setURLSchemeHandler(files, forURLScheme: LocalFileSchemeHandler.scheme)
        self.webView = WKWebView(frame: .zero, configuration: config)
        super.init()

        webView.navigationDelegate = self
        webView.allowsMagnification = true
        webView.pageZoom = zoom
        files.onDenied = { [weak self] in
            guard let self, FolderAccess.isSandboxed, !self.needsFolderAccess else { return }
            self.needsFolderAccess = true
        }

        if let url {
            FolderAccess.restore(for: url.deletingLastPathComponent())
            watcher = FileWatcher(url: url) { [weak self] in
                Task { @MainActor in self?.reloadFromDisk() }
            }
        }
        load()
    }

    // MARK: Actions

    func setMode(_ newMode: ViewMode) {
        guard canRender, newMode != mode else { return }
        mode = newMode
        pendingScroll = 0
        load()
    }

    func toggleMode() { setMode(mode == .rendered ? .source : .rendered) }

    func reloadFromDisk() {
        if let url, let data = try? Data(contentsOf: url) {
            text = MarkupDocument.decode(data)
        }
        webView.evaluateJavaScript("window.scrollY") { [weak self] value, _ in
            guard let self else { return }
            self.pendingScroll = (value as? Double) ?? 0
            self.load()
        }
    }

    /// Asks for read access to the document's folder so its images and linked files can be shown.
    func grantFolderAccess() {
        guard let dir = url?.deletingLastPathComponent() else { return }
        if FolderAccess.request(for: dir) { reloadFromDisk() }
    }

    func zoomIn() { setZoom(zoom + 0.1) }
    func zoomOut() { setZoom(zoom - 0.1) }
    func zoomReset() { setZoom(1) }

    private func setZoom(_ value: Double) {
        zoom = min(3, max(0.5, (value * 10).rounded() / 10))
        webView.pageZoom = zoom
        UserDefaults.standard.set(zoom, forKey: Self.zoomKey)
    }

    func scroll(to id: String) {
        guard let data = try? JSONEncoder().encode(id), let literal = String(data: data, encoding: .utf8) else { return }
        let js = """
        (function(){var id=\(literal);var e=document.getElementById(id)||document.getElementsByName(id)[0];
        if(e){e.scrollIntoView({behavior:'smooth',block:'start'});}})()
        """
        webView.evaluateJavaScript(js, completionHandler: nil)
    }

    func find(_ query: String, backwards: Bool = false) {
        guard !query.isEmpty else { return }
        let config = WKFindConfiguration()
        config.backwards = backwards
        config.wraps = true
        config.caseSensitive = false
        webView.find(query, configuration: config) { result in
            if !result.matchFound { NSSound.beep() }
        }
    }

    func printDocument() {
        guard let window = webView.window else { return }
        let info = NSPrintInfo.shared.copy() as! NSPrintInfo
        info.horizontalPagination = .fit
        info.isVerticallyCentered = false
        let op = webView.printOperation(with: info)
        op.view?.frame = webView.bounds
        op.runModal(for: window, delegate: nil, didRun: nil, contextInfo: nil)
    }

    // MARK: Loading

    private func load() {
        needsFolderAccess = false
        var paths: Set<String> = []
        if let url {
            paths.insert(url.standardizedFileURL.path)
            paths.insert(url.deletingLastPathComponent().standardizedFileURL.path)
        }
        samePagePaths = paths

        // HTML documents are shown by WebKit directly so their own resources and scripts work.
        if showsOwnHTML, let url {
            webView.load(URLRequest(url: LocalFileSchemeHandler.url(for: url)))
            return
        }

        let html = mode == .rendered
            ? Renderer.renderedPage(kind: kind, text: text, url: url)
            : Renderer.sourcePage(kind: kind, text: text, url: url)
        // The base URL makes relative images and links resolve next to the document.
        let base = url.map { LocalFileSchemeHandler.url(for: $0.deletingLastPathComponent(), directory: true) }
        webView.loadHTMLString(html, baseURL: mode == .rendered ? base : nil)
    }

    private var showsOwnHTML: Bool { kind == .html && mode == .rendered }

    private static let outlineJS = """
    (function(){var used={},out=[];
    document.querySelectorAll('h1,h2,h3,h4,h5,h6').forEach(function(h){
      var text=(h.textContent||'').trim(); if(!text){return;}
      if(!h.id){var b=text.toLowerCase().replace(/[^\\p{L}\\p{N}\\s_-]/gu,'').trim().replace(/\\s+/g,'-')||'section';
        var n=used[b]||0; used[b]=n+1; var id=n?b+'-'+n:b;
        while(document.getElementById(id)){n++; used[b]=n+1; id=b+'-'+n;}
        h.id=id;}
      out.push({level:parseInt(h.tagName.substring(1)),title:text,id:h.id});});
    return out;})()
    """

    // MARK: WKNavigationDelegate

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        webView.pageZoom = zoom
        if pendingScroll > 0 {
            webView.evaluateJavaScript("window.scrollTo(0, \(pendingScroll))", completionHandler: nil)
            pendingScroll = 0
        }
        guard mode == .rendered, kind == .markdown || kind == .html else {
            outline = []
            return
        }
        webView.evaluateJavaScript(Self.outlineJS) { [weak self] value, _ in
            guard let self else { return }
            let items = (value as? [[String: Any]] ?? []).compactMap { dict -> OutlineItem? in
                guard let id = dict["id"] as? String, let title = dict["title"] as? String else { return nil }
                let level = (dict["level"] as? Int) ?? Int((dict["level"] as? Double) ?? 1)
                return OutlineItem(id: id, level: level, title: title)
            }
            if items != self.outline { self.outline = items }
        }
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        preferences: WKWebpagePreferences,
        decisionHandler: @escaping (WKNavigationActionPolicy, WKWebpagePreferences) -> Void
    ) {
        // Page scripts only run for HTML documents the user opened; Markdown and source views stay inert.
        preferences.allowsContentJavaScript = showsOwnHTML

        guard navigationAction.navigationType == .linkActivated, let target = navigationAction.request.url else {
            decisionHandler(.allow, preferences)
            return
        }

        if let fileURL = LocalFileSchemeHandler.fileURL(from: target) {
            let path = fileURL.standardizedFileURL.path
            if let fragment = target.fragment, samePagePaths.contains(path) {
                // In-page anchor.
                if showsOwnHTML {
                    decisionHandler(.allow, preferences)
                } else {
                    scroll(to: fragment.removingPercentEncoding ?? fragment)
                    decisionHandler(.cancel, preferences)
                }
                return
            }
            if FileManager.default.isReadableFile(atPath: path) {
                if MarkupKind.opensInMuview(fileURL) {
                    NSDocumentController.shared.openDocument(withContentsOf: fileURL, display: true) { _, _, _ in }
                } else {
                    NSWorkspace.shared.open(fileURL)
                }
            } else if FolderAccess.isSandboxed, !FileManager.default.fileExists(atPath: path) {
                // Either missing or outside what the sandbox lets us see: offer folder access.
                needsFolderAccess = true
            } else {
                NSSound.beep()
            }
            decisionHandler(.cancel, preferences)
            return
        }

        NSWorkspace.shared.open(target)
        decisionHandler(.cancel, preferences)
    }
}

/// Serves local files to the web view through a private URL scheme. The app reads the bytes
/// itself, so pages see exactly what Muview is allowed to read and nothing more.
final class LocalFileSchemeHandler: NSObject, WKURLSchemeHandler {
    static let scheme = "muview-local"
    /// Called when a file exists in a place the sandbox will not let the app read.
    var onDenied: (() -> Void)?

    static func url(for fileURL: URL, directory: Bool = false) -> URL {
        var components = URLComponents()
        components.scheme = scheme
        components.host = ""
        var path = fileURL.standardizedFileURL.path
        if directory, !path.hasSuffix("/") { path += "/" }
        components.path = path
        return components.url ?? fileURL
    }

    /// The file a link points at, for `file:` and Muview's own scheme; nil for anything else.
    static func fileURL(from url: URL) -> URL? {
        if url.isFileURL { return URL(fileURLWithPath: url.path) }
        if url.scheme == scheme { return URL(fileURLWithPath: url.path) }
        return nil
    }

    func webView(_ webView: WKWebView, start task: WKURLSchemeTask) {
        guard let requestURL = task.request.url else {
            task.didFailWithError(URLError(.badURL))
            return
        }
        let fileURL = URL(fileURLWithPath: requestURL.path)
        do {
            let data = try Data(contentsOf: fileURL, options: .mappedIfSafe)
            let mime = UTType(filenameExtension: fileURL.pathExtension)?.preferredMIMEType ?? "application/octet-stream"
            let response = HTTPURLResponse(
                url: requestURL, statusCode: 200, httpVersion: "HTTP/1.1",
                headerFields: [
                    "Content-Type": mime.hasPrefix("text/") ? "\(mime); charset=utf-8" : mime,
                    "Content-Length": "\(data.count)",
                    "Cache-Control": "no-store",
                ])!
            task.didReceive(response)
            task.didReceive(data)
            task.didFinish()
        } catch {
            let cocoa = error as NSError
            if cocoa.domain == NSCocoaErrorDomain, cocoa.code == NSFileReadNoPermissionError {
                onDenied?()
            }
            task.didFailWithError(error)
        }
    }

    func webView(_ webView: WKWebView, stop task: WKURLSchemeTask) {}
}

/// Remembers folders the user has allowed Muview to read. Only matters in the sandboxed
/// (Mac App Store) build; the direct-download build can already read the user's files.
enum FolderAccess {
    private static let key = "folderBookmarks"
    private static var active: Set<String> = []

    static var isSandboxed: Bool {
        ProcessInfo.processInfo.environment["APP_SANDBOX_CONTAINER_ID"] != nil
    }

    /// Re-activates a saved grant covering `dir` (the folder itself or any parent).
    @discardableResult
    static func restore(for dir: URL) -> Bool {
        guard isSandboxed else { return true }
        let target = dir.standardizedFileURL.path
        if active.contains(where: { covers($0, target) }) { return true }
        let saved = UserDefaults.standard.dictionary(forKey: key) as? [String: Data] ?? [:]
        for (path, bookmark) in saved where covers(path, target) {
            var stale = false
            guard let url = try? URL(resolvingBookmarkData: bookmark, options: [.withSecurityScope],
                                     relativeTo: nil, bookmarkDataIsStale: &stale),
                  url.startAccessingSecurityScopedResource() else { continue }
            active.insert(path)
            return true
        }
        return false
    }

    /// Shows an open panel on the document's folder; saving the choice makes it stick.
    static func request(for dir: URL) -> Bool {
        let panel = NSOpenPanel()
        panel.directoryURL = dir
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.prompt = "Allow"
        panel.message = "Allow Muview to read this folder so it can show the document's images and linked files."
        guard panel.runModal() == .OK, let chosen = panel.url else { return false }
        let path = chosen.standardizedFileURL.path
        if let bookmark = try? chosen.bookmarkData(
            options: [.withSecurityScope, .securityScopeAllowOnlyReadAccess],
            includingResourceValuesForKeys: nil, relativeTo: nil) {
            var saved = UserDefaults.standard.dictionary(forKey: key) as? [String: Data] ?? [:]
            saved[path] = bookmark
            UserDefaults.standard.set(saved, forKey: key)
        }
        _ = chosen.startAccessingSecurityScopedResource()
        active.insert(path)
        return covers(path, dir.standardizedFileURL.path)
    }

    private static func covers(_ granted: String, _ target: String) -> Bool {
        target == granted || target.hasPrefix(granted.hasSuffix("/") ? granted : granted + "/")
    }
}

/// Watches one file for edits, including editors that save by replacing the file.
final class FileWatcher {
    private let url: URL
    private let onChange: () -> Void
    private var source: DispatchSourceFileSystemObject?
    private var pending: DispatchWorkItem?
    private var retries = 0

    init(url: URL, onChange: @escaping () -> Void) {
        self.url = url
        self.onChange = onChange
        start()
    }

    deinit {
        pending?.cancel()
        source?.cancel()
    }

    private func start() {
        let fd = open(url.path, O_EVTONLY)
        guard fd >= 0 else {
            // File is mid-replace; try again shortly.
            guard retries < 20 else { return }
            retries += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in self?.start() }
            return
        }
        retries = 0
        let src = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: fd, eventMask: [.write, .extend, .delete, .rename], queue: .main)
        src.setEventHandler { [weak self, weak src] in
            guard let self, let src else { return }
            let events = src.data
            if events.contains(.delete) || events.contains(.rename) {
                src.cancel()
                self.source = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in self?.start() }
            }
            self.notify()
        }
        src.setCancelHandler { close(fd) }
        source = src
        src.resume()
    }

    private func notify() {
        pending?.cancel()
        let item = DispatchWorkItem { [weak self] in self?.onChange() }
        pending = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2, execute: item)
    }
}
