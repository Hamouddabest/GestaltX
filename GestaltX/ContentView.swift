import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var plistText = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<plist version=\"1.0\">\n<dict>\n</dict>\n</plist>"
    @State private var showingImporter = false
    @State private var showingExporter = false
    @State private var exportDocument = PlistDocument(text: "")
    @State private var log: [String] = ["GestaltX initialized.", "All operations stay within the app's permitted iOS access."]
    @State private var alertMessage: String?

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.035, green: 0.04, blue: 0.075).ignoresSafeArea()
                VStack(spacing: 0) {
                    header
                    Picker("Section", selection: $selectedTab) {
                        Text("Overview").tag(0)
                        Text("Plist Editor").tag(1)
                        Text("Console").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .padding(.bottom, 14)

                    Group {
                        switch selectedTab {
                        case 0: overview
                        case 1: editor
                        default: console
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.propertyList, .xml, .data], allowsMultipleSelection: false, onCompletion: importResult)
            .fileExporter(isPresented: $showingExporter, document: exportDocument, contentType: .propertyList, defaultFilename: "GestaltX-Export", onCompletion: exportResult)
            .alert("GestaltX", isPresented: Binding(get: { alertMessage != nil }, set: { if !$0 { alertMessage = nil } })) {
                Button("OK", role: .cancel) { alertMessage = nil }
            } message: {
                Text(alertMessage ?? "")
            }
        }
        .tint(Color.cyan)
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 14).fill(LinearGradient(colors: [.purple, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing))
                Image(systemName: "g.circle.fill").font(.system(size: 28, weight: .bold)).foregroundStyle(.white)
            }
            .frame(width: 48, height: 48)
            VStack(alignment: .leading, spacing: 2) {
                Text("GestaltX").font(.system(size: 25, weight: .bold, design: .rounded))
                Text("DEVICE DIAGNOSTICS").font(.system(size: 10, weight: .bold, design: .monospaced)).tracking(2).foregroundStyle(.cyan)
            }
            Spacer()
            Circle().fill(.green).frame(width: 8, height: 8)
            Text("READY").font(.system(size: 10, weight: .bold, design: .monospaced)).foregroundStyle(.green)
        }
        .padding(.horizontal)
        .padding(.top, 18)
        .padding(.bottom, 18)
    }

    private var overview: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                panel(title: "DEVICE", icon: "iphone") {
                    infoRow("Model", UIDevice.current.model)
                    infoRow("System", UIDevice.current.systemName)
                    infoRow("Version", UIDevice.current.systemVersion)
                    infoRow("Device name", UIDevice.current.name)
                }
                panel(title: "ACCESS STATUS", icon: "lock.shield") {
                    Label("App container access only", systemImage: "checkmark.shield.fill").foregroundStyle(.green)
                    Text("iOS restricts access to protected system files and private MobileGestalt settings. GestaltX does not bypass those protections.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                panel(title: "TOOLS", icon: "wrench.and.screwdriver") {
                    Button { selectedTab = 1 } label: {
                        Label("Open Property List Editor", systemImage: "doc.text").frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Divider().overlay(Color.white.opacity(0.1))
                    Button { selectedTab = 2 } label: {
                        Label("View Activity Console", systemImage: "terminal").frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 24)
        }
    }

    private var editor: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("PROPERTY LIST").font(.system(size: 11, weight: .bold, design: .monospaced)).tracking(1.5).foregroundStyle(.cyan)
                Spacer()
                Button("Import") { showingImporter = true }
                Button("Export") { validateAndExport() }
            }
            Text("Edit a plist file you own or have permission to modify.").font(.footnote).foregroundStyle(.secondary)
            TextEditor(text: $plistText)
                .font(.system(size: 12, design: .monospaced))
                .scrollContentBackground(.hidden)
                .padding(8)
                .background(Color.black.opacity(0.35))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.cyan.opacity(0.25)))
            HStack {
                Button { validatePlist() } label: { Label("Validate", systemImage: "checkmark.circle") }
                Spacer()
                Button(role: .destructive) {
                    plistText = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<plist version=\"1.0\">\n<dict>\n</dict>\n</plist>"
                    addLog("Editor reset.")
                } label: { Label("Reset", systemImage: "arrow.counterclockwise") }
            }
            .buttonStyle(.bordered)
        }
        .padding(.horizontal)
        .padding(.bottom, 14)
    }

    private var console: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("LIVE CONSOLE").font(.system(size: 11, weight: .bold, design: .monospaced)).tracking(1.5).foregroundStyle(.cyan)
                Spacer()
                Button("Clear") { log.removeAll() }.font(.footnote)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(log.enumerated()), id: \.offset) { entry in
                        Text("> " + entry.element)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundStyle(.green.opacity(0.9))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(12)
            }
            .background(Color.black.opacity(0.35))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .padding(.horizontal)
        .padding(.bottom, 14)
    }

    private func panel<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon).font(.system(size: 11, weight: .bold, design: .monospaced)).tracking(1.4).foregroundStyle(.cyan)
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.055))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.08)))
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(.secondary)
            Spacer()
            Text(value).fontWeight(.medium).multilineTextAlignment(.trailing)
        }.font(.subheadline)
    }

    private func validatePlist() {
        guard let data = plistText.data(using: .utf8) else {
            alertMessage = "Text could not be encoded."
            return
        }
        do {
            _ = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
            addLog("Property list validation succeeded.")
            alertMessage = "Valid property list."
        } catch {
            addLog("Validation failed: \(error.localizedDescription)")
            alertMessage = "Invalid plist: \(error.localizedDescription)"
        }
    }

    private func validateAndExport() {
        guard let data = plistText.data(using: .utf8) else { alertMessage = "Could not encode text."; return }
        do {
            _ = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
            exportDocument = PlistDocument(text: plistText)
            showingExporter = true
            addLog("Export prepared.")
        } catch {
            alertMessage = "Fix the plist before exporting: \(error.localizedDescription)"
        }
    }

    private func importResult(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            let accessed = url.startAccessingSecurityScopedResource()
            defer { if accessed { url.stopAccessingSecurityScopedResource() } }
            do {
                let data = try Data(contentsOf: url)
                let object = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
                let formatted = try PropertyListSerialization.data(fromPropertyList: object, format: .xml, options: 0)
                plistText = String(decoding: formatted, as: UTF8.self)
                addLog("Imported \(url.lastPathComponent).")
                selectedTab = 1
            } catch {
                alertMessage = "Import failed: \(error.localizedDescription)"
                addLog("Import failed.")
            }
        case .failure(let error):
            alertMessage = error.localizedDescription
        }
    }

    private func exportResult(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url): addLog("Exported \(url.lastPathComponent).")
        case .failure(let error): alertMessage = error.localizedDescription
        }
    }

    private func addLog(_ message: String) {
        log.append(message)
        if log.count > 150 { log.removeFirst(log.count - 150) }
    }
}

struct PlistDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.propertyList] }
    var text: String

    init(text: String) { self.text = text }
    init(configuration: ReadConfiguration) throws {
        text = String(decoding: configuration.file.regularFileContents ?? Data(), as: UTF8.self)
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        return FileWrapper(regularFileWithContents: Data(text.utf8))
    }
}
