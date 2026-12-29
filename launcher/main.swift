import AppKit
import Darwin

// The native launcher runs only as long as its Wine child process.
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
    private lazy var aboutWindow = makeAboutWindow(base: base)
    private lazy var licenseWindow = makeLicenseWindow()
    private lazy var updates = LauncherUpdates { [weak self] in self?.child.isRunning == true }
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
        // Only Manager uses the timing workaround. Tools such as taskkill use the default DXGI implementation.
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
            showError("Wine or Smart IP Manager is missing from " + base.path)
            return
        }
        // Guard against launching an outdated copy after a vendor update.
        guard files.contentsEqual(atPath: original.appendingPathComponent("SmartIP.exe").path,
                                  andPath: folder.appendingPathComponent("SmartIP.exe").path) else {
            showError("The installed version of Smart IP Manager has changed. Follow the instructions in the SmartIP-Wine repository to refresh the runtime copy.")
            return
        }
        let log = base.appendingPathComponent("Logs/launcher.log")
        let fd = open(log.path, O_WRONLY | O_CREAT | O_TRUNC | O_NOFOLLOW, 0o600)
        guard fd >= 0 else { showError("Unable to open " + log.path); return }
        let output = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        configure(child, ["./SmartIP.exe"])
        child.standardOutput = output
        child.standardError = output
        child.terminationHandler = { [weak self] task in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.readyToExit = true
                if self.updates.finishPendingInstallation() { return }
                if task.terminationStatus != 0 && !self.forced {
                    self.showError("Wine exited with code \(task.terminationStatus). For details, see " + log.path)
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
        menu.addItem(withTitle: "About Smart IP Launcher", action: #selector(showAbout), keyEquivalent: "").target = self
        updates.addMenuItems(to: menu, status: status)
        menu.addItem(.separator())
        menu.addItem(withTitle: "Open Projects Folder", action: #selector(projects), keyEquivalent: "").target = self
        menu.addItem(withTitle: "License…", action: #selector(showLicense), keyEquivalent: "").target = self
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Smart IP Manager…", action: #selector(requestExit), keyEquivalent: "q").target = self
        status.menu = menu
        item = status
    }

    @objc private func showAbout() {
        NSApp.activate(ignoringOtherApps: true)
        if aboutWindow.isMiniaturized { aboutWindow.deminiaturize(nil) }
        aboutWindow.makeKeyAndOrderFront(nil)
    }

    @objc private func projects() {
        let directory = prefix.appendingPathComponent("drive_c/users/" + NSUserName() + "/Documents")
        NSWorkspace.shared.open(directory)
    }

    @objc private func showLicense() {
        NSApp.activate(ignoringOtherApps: true)
        guard let window = licenseWindow else {
            let alert = NSAlert()
            alert.messageText = "Unable to read the launcher license"
            alert.informativeText = "Open LICENSE.txt on the Smart IP Launcher disk image for the full terms."
            alert.runModal()
            return
        }
        if window.isMiniaturized { window.deminiaturize(nil) }
        window.makeKeyAndOrderFront(nil)
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        if readyToExit || !child.isRunning { return .terminateNow }
        if updates.relaunching { return .terminateCancel }
        requestExit()
        return .terminateCancel
    }

    @objc private func requestExit() {
        guard child.isRunning, !waiting else { return }
        waiting = true
        item?.button?.title = "Smart IP…"
        // Omit /F so the app has a chance to save pending changes.
        let close = Process()
        configure(close, ["taskkill", "/IM", "SmartIP.exe"])
        try? close.run()
        DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [weak self] in
            guard let self = self, self.child.isRunning else { return }
            self.item?.button?.title = "Smart IP"
            let alert = NSAlert()
            alert.messageText = "Smart IP Manager is still running"
            alert.informativeText = "Check whether the app is waiting for you to confirm an action or save a project. Force quitting may discard unsaved changes."
            alert.addButton(withTitle: "Keep Running")
            alert.addButton(withTitle: "Force Quit")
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
