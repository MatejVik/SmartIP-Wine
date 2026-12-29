import AppKit
import Sparkle

// Scheduled checks only mark the menu. Sparkle presents the install UI on demand.
final class LauncherUpdates: NSObject, SPUStandardUserDriverDelegate, SPUUpdaterDelegate {
    private lazy var controller = SPUStandardUpdaterController(
        startingUpdater: false, updaterDelegate: self, userDriverDelegate: self)
    private let isManagerRunning: () -> Bool
    private weak var status: NSStatusItem?
    private weak var checkItem: NSMenuItem?
    private var resumeInstallation: (() -> Void)?
    private(set) var relaunching = false
    private var notice: NSAlert?

    init(isManagerRunning: @escaping () -> Bool) {
        self.isManagerRunning = isManagerRunning
    }

    func addMenuItems(to menu: NSMenu, status: NSStatusItem) {
        self.status = status
        let check = menu.addItem(withTitle: "Check for Updates…",
                                 action: #selector(SPUStandardUpdaterController.checkForUpdates(_:)),
                                 keyEquivalent: "")
        check.target = controller
        checkItem = check
        let daily = menu.addItem(withTitle: "Check Daily for Updates",
                                 action: #selector(toggleDaily(_:)), keyEquivalent: "")
        daily.target = self
        controller.startUpdater()
        daily.state = controller.updater.automaticallyChecksForUpdates ? .on : .off
    }

    @objc private func toggleDaily(_ sender: NSMenuItem) {
        let updater = controller.updater
        updater.automaticallyChecksForUpdates.toggle()
        sender.state = updater.automaticallyChecksForUpdates ? .on : .off
    }

    var supportsGentleScheduledUpdateReminders: Bool { true }

    func standardUserDriverShouldHandleShowingScheduledUpdate(_ update: SUAppcastItem,
                                                             andInImmediateFocus immediateFocus: Bool) -> Bool {
        false
    }

    func standardUserDriverWillHandleShowingUpdate(_ handleShowingUpdate: Bool,
                                                  forUpdate update: SUAppcastItem, state: SPUUserUpdateState) {
        guard !handleShowingUpdate else { return }
        status?.button?.title = "Smart IP •"
        checkItem?.title = "Update Available…"
    }

    func standardUserDriverWillFinishUpdateSession() {
        status?.button?.title = "Smart IP"
        checkItem?.title = "Check for Updates…"
    }

    // Let the user save and exit in Wine before handing the app back to Sparkle.
    func updater(_ updater: SPUUpdater, shouldPostponeRelaunchForUpdate item: SUAppcastItem,
                 untilInvokingBlock installHandler: @escaping () -> Void) -> Bool {
        guard isManagerRunning() else { return false }
        resumeInstallation = installHandler
        let alert = NSAlert()
        alert.messageText = "Ready to update Smart IP Launcher"
        alert.informativeText = "Save your work and choose File → Exit in Smart IP Manager when convenient. The launcher will then finish the update and reopen Manager."
        alert.addButton(withTitle: "OK")
        notice = alert
        alert.window.center()
        alert.window.makeKeyAndOrderFront(nil)
        alert.buttons.first?.target = self
        alert.buttons.first?.action = #selector(hideNotice)
        return true
    }

    @objc private func hideNotice() {
        notice?.window.orderOut(nil)
        notice = nil
    }

    func updaterWillRelaunchApplication(_ updater: SPUUpdater) {
        relaunching = true
    }

    func updater(_ updater: SPUUpdater, didAbortWithError error: Error) {
        resumeInstallation = nil
        relaunching = false
        hideNotice()
        if !isManagerRunning() { NSApp.terminate(nil) }
    }

    func finishPendingInstallation() -> Bool {
        guard let install = resumeInstallation else { return false }
        resumeInstallation = nil
        hideNotice()
        install()
        return true
    }
}
