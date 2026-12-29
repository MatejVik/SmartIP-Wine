import AppKit
import Darwin

// Nativní spouštěč žije jen tak dlouho jako jeho vlastní potomek ve Wine.
final class Manager: NSObject, NSApplicationDelegate {
    private let files = FileManager.default
    private let base = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Application Support/SmartIP-Wine")
    private lazy var bin = base.appendingPathComponent("Runtime/Wine Stable.app/Contents/Resources/wine/bin")
    private lazy var prefix = base.appendingPathComponent("Prefix")
    private lazy var original = prefix.appendingPathComponent("drive_c/Program Files (x86)/Genelec/SmartIP")
    private lazy var folder = prefix.appendingPathComponent("drive_c/SmartIP-Display")
    private let child = Process()
    private var item: NSStatusItem?
    private var waiting = false
    private var forced = false
    private var readyToExit = false

    private func showError(_ message: String) {
        let alert = NSAlert()
        alert.messageText = "Smart IP Manager"
        alert.informativeText = message
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
        readyToExit = true
        NSApp.terminate(nil)
    }

    private func configure(_ process: Process, _ arguments: [String]) {
        process.executableURL = bin.appendingPathComponent("wine")
        process.arguments = arguments
        let manager = arguments.first == "./SmartIP.exe"
        process.currentDirectoryURL = manager ? folder : prefix.appendingPathComponent("drive_c")
        var env = ProcessInfo.processInfo.environment
        env["WINEPREFIX"] = prefix.path
        env["WINEARCH"] = "win64"
        env["WINEDLLOVERRIDES"] = "winemenubuilder.exe,mscoree,mshtml=d"
        // Časování je určeno pouze pro Manager. Nástroje jako taskkill používají výchozí DXGI.
        if manager {
            env["WINEDLLOVERRIDES"] = "winemenubuilder.exe,mscoree,mshtml=d;d2d1=d;dxgi=n"
        }
        env["WINEDEBUG"] = "fixme-all"
        env["MVK_CONFIG_LOG_LEVEL"] = "0"
        env["PATH"] = bin.path + ":/usr/bin:/bin:/usr/sbin:/sbin"
        process.environment = env
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        umask(0o077)
        guard files.isExecutableFile(atPath: bin.appendingPathComponent("wine").path),
              files.isReadableFile(atPath: folder.appendingPathComponent("dxgi.dll").path),
              files.isReadableFile(atPath: folder.appendingPathComponent("SmartIP.exe").path) else {
            showError("Chybí Wine nebo Smart IP Manager ve složce " + base.path)
            return
        }
        // Po případné aktualizaci výrobce nespouštět beze zprávy zastaralou kopii.
        guard files.contentsEqual(atPath: original.appendingPathComponent("SmartIP.exe").path,
                                  andPath: folder.appendingPathComponent("SmartIP.exe").path) else {
            showError("Verze Manageru se změnila. Obnov běhovou kopii podle návodu v repozitáři SmartIP-Wine.")
            return
        }
        let log = base.appendingPathComponent("Logs/launcher.log")
        let fd = open(log.path, O_WRONLY | O_CREAT | O_TRUNC | O_NOFOLLOW, 0o600)
        guard fd >= 0 else { showError("Nelze otevřít " + log.path); return }
        let output = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        configure(child, ["./SmartIP.exe"])
        child.standardOutput = output
        child.standardError = output
        child.terminationHandler = { [weak self] task in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.readyToExit = true
                if task.terminationStatus != 0 && !self.forced {
                    self.showError("Wine skončilo s kódem \(task.terminationStatus). Podrobnosti jsou v " + log.path)
                } else {
                    NSApp.terminate(nil)
                }
            }
        }
        do { try child.run() } catch { showError(error.localizedDescription); return }
        let status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        status.button?.title = "Smart IP"
        status.button?.toolTip = "Genelec Smart IP Manager • Wine"
        let menu = NSMenu()
        let info = menu.addItem(withTitle: "Genelec Smart IP Manager", action: nil, keyEquivalent: "")
        info.isEnabled = false
        menu.addItem(withTitle: "Otevřít složku projektů", action: #selector(projects), keyEquivalent: "").target = self
        menu.addItem(.separator())
        menu.addItem(withTitle: "Ukončit Smart IP Manager…", action: #selector(requestExit), keyEquivalent: "q").target = self
        status.menu = menu
        item = status
    }

    @objc private func projects() {
        let directory = prefix.appendingPathComponent("drive_c/users/" + NSUserName() + "/Documents")
        NSWorkspace.shared.open(directory)
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        if readyToExit || !child.isRunning { return .terminateNow }
        requestExit()
        return .terminateCancel
    }

    @objc private func requestExit() {
        guard child.isRunning, !waiting else { return }
        waiting = true
        item?.button?.title = "Smart IP…"
        // Bez přepínače /F dostane aplikace možnost uložit rozpracované změny.
        let close = Process()
        configure(close, ["taskkill", "/IM", "SmartIP.exe"])
        try? close.run()
        DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [weak self] in
            guard let self = self, self.child.isRunning else { return }
            self.item?.button?.title = "Smart IP"
            let alert = NSAlert()
            alert.messageText = "Smart IP Manager stále běží"
            alert.informativeText = "Zkontroluj, zda aplikace čeká na potvrzení nebo uložení projektu. Vynucené ukončení může zahodit neuložené změny."
            alert.addButton(withTitle: "Nechat běžet")
            alert.addButton(withTitle: "Vynutit ukončení")
            NSApp.activate(ignoringOtherApps: true)
            let choice = alert.runModal()
            self.waiting = false
            if choice == .alertSecondButtonReturn && self.child.isRunning {
                self.forced = true
                self.child.terminate()
            }
        }
    }
}

let app = NSApplication.shared
let manager = Manager()
app.delegate = manager
app.setActivationPolicy(.accessory)
app.run()
