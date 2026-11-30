import AppKit
import SwiftUI

private let historyDateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.locale = .current
    formatter.dateStyle = .medium
    formatter.timeStyle = .short
    return formatter
}()

/// Finestra della cronologia: non modale e ridimensionabile, così i percorsi dei file
/// si leggono. Segue il pattern della finestra della guida (NSWindow + hosting view).
@MainActor
final class HistoryWindowController {
    static let shared = HistoryWindowController()

    private var window: NSWindow?

    func show() {
        if window == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 900, height: 600),
                styleMask: [.titled, .closable, .miniaturizable, .resizable],
                backing: .buffered,
                defer: false
            )
            window.title = L("history.title")
            window.contentView = NSHostingView(rootView: HistoryView())
            window.isReleasedWhenClosed = false
            window.minSize = NSSize(width: 640, height: 400)
            window.center()
            self.window = window
        }
        SchedulerModel.shared.loadHistory()
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate()
    }
}

struct HistoryView: View {
    @ObservedObject private var model = SchedulerModel.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if model.runHistory.isEmpty {
                Text("history.empty")
                    .foregroundStyle(.secondary)
                Spacer()
            } else {
                HStack(alignment: .top, spacing: 12) {
                    List(model.runHistory, selection: selection) { run in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(historyDateFormatter.string(from: run.date))
                                .font(.callout)
                            Text(summary(run))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .tag(run.id)
                    }
                    .frame(minWidth: 240, idealWidth: 300)
                    detail
                }
            }
        }
        .padding(16)
        .frame(minWidth: 640, minHeight: 400, alignment: .leading)
        .onAppear { model.loadHistory() }
    }

    private var selection: Binding<Date?> {
        Binding(
            get: { model.historySelection?.id },
            set: { id in
                guard let id, let run = model.runHistory.first(where: { $0.id == id }) else { return }
                model.selectRun(run)
            }
        )
    }

    @ViewBuilder
    private var detail: some View {
        if let run = model.historySelection {
            VStack(alignment: .leading, spacing: 8) {
                Text(summary(run))
                    .font(.callout)
                    .textSelection(.enabled)
                if let excluded = run.excluded, !excluded.isEmpty {
                    Text("history.skipped").font(.caption.bold())
                    ForEach(excluded, id: \.self) { path in
                        Text(path)
                            .font(.system(size: 10, design: .monospaced))
                            .textSelection(.enabled)
                    }
                }
                Divider()
                if let tree = model.historyTree {
                    // Albero chiuso all'apertura: una riga col totale, poi l'utente naviga.
                    List([tree], children: \.children) { node in
                        HStack(spacing: 8) {
                            Text(node.name)
                                .lineLimit(1)
                                .truncationMode(.middle)
                                .help(node.path)
                            Spacer()
                            Text(byteText(node.size))
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                        }
                        .font(.system(size: 11, design: .monospaced))
                    }
                } else {
                    Text("history.files.empty")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        } else {
            Text("history.select")
                .foregroundStyle(.secondary)
        }
    }

    private func summary(_ run: RunRecord) -> String {
        var text = L(run.result == "success" ? "lastRun.success" : "lastRun.failed")
        if let duration = run.durationSeconds {
            text += duration >= 60 ? L("lastRun.minutes", duration / 60) : L("lastRun.seconds", duration)
        }
        if let bytes = run.bytesCopied {
            text += " · " + byteText(bytes)
        }
        if let files = run.filesCopied {
            text += " · " + L("history.files", files)
        }
        if run.limited == true, let count = run.excluded?.count {
            text += " · " + L("history.limited", count)
        }
        return text
    }

    private func byteText(_ bytes: Int) -> String {
        ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .file)
    }
}
