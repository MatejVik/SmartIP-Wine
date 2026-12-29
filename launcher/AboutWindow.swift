import AppKit
import CryptoKit

// The tested Manager reports 1.0.43 at startup but its Windows file metadata
// still says 1.0.37. Only label exact matches. Show other builds by fingerprint.
private func identify(_ file: URL, sha256: String, version: String) -> String {
    guard let data = try? Data(contentsOf: file, options: .mappedIfSafe) else { return "Unavailable" }
    let digest = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    return digest == sha256 ? version : "Unknown · \(digest.prefix(10))"
}

func makeAboutWindow(base: URL) -> NSWindow {
    let info = Bundle.main.infoDictionary ?? [:]
    let version = info["CFBundleShortVersionString"] as? String ?? "—"
    let build = info["CFBundleVersion"] as? String ?? "—"
    let runtime = base.appendingPathComponent("Runtime/Wine Stable.app")
    let wine = Bundle(url: runtime)?.infoDictionary?["CFBundleShortVersionString"] as? String
    let folder = base.appendingPathComponent("Prefix/drive_c/SmartIP-Display")
    let manager = identify(folder.appendingPathComponent("SmartIP.exe"),
        sha256: "7c6da601a69da69bae968d933bdfd7a1c693df4a8a67593592cd587fc0582602",
        version: "1.0.43")
    let display = identify(folder.appendingPathComponent("dxgi.dll"),
        sha256: "c956587e2d667345e21edde864f5ccc7fa2bb32dc6dddd4132a3bddca1dac289",
        version: "1.2 · c956587e")
    let os = ProcessInfo.processInfo.operatingSystemVersion
    let rows = [
        ("hifispeaker", "Smart IP Manager", manager),
        ("shippingbox", "Wine Stable", wine ?? "Unavailable"),
        ("display", "DXGI display fix", display),
        ("desktopcomputer", "macOS", "\(os.majorVersion).\(os.minorVersion).\(os.patchVersion)")
    ]

    let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 440, height: 410),
                          styleMask: [.titled, .closable, .miniaturizable],
                          backing: .buffered, defer: false)
    window.title = "About Smart IP Launcher"
    window.isReleasedWhenClosed = false
    guard let content = window.contentView else { return window }

    func label(_ text: String, y: CGFloat, size: CGFloat, weight: NSFont.Weight = .regular,
               color: NSColor = .labelColor) -> NSTextField {
        let field = NSTextField(labelWithString: text)
        field.font = .systemFont(ofSize: size, weight: weight)
        field.alignment = .center
        field.textColor = color
        field.frame = NSRect(x: 12, y: y, width: 416, height: ceil(field.intrinsicContentSize.height))
        content.addSubview(field)
        return field
    }

    let icon = NSImageView(image: NSApp.applicationIconImage)
    icon.frame = NSRect(x: 176, y: 312, width: 88, height: 88)
    icon.imageScaling = .scaleProportionallyUpOrDown
    content.addSubview(icon)
    _ = label("Smart IP Launcher", y: 282, size: 23, weight: .semibold)
    _ = label("Version \(version)  ·  Build \(build)", y: 259, size: 13, color: .secondaryLabelColor)

    let panel = NSBox(frame: NSRect(x: 24, y: 83, width: 392, height: 156))
    panel.boxType = .custom
    panel.fillColor = .controlBackgroundColor
    panel.borderColor = .separatorColor
    panel.cornerRadius = 11
    content.addSubview(panel)
    for (index, row) in rows.enumerated() {
        let y = CGFloat(211 - 38 * index)
        let symbol = NSImageView(frame: NSRect(x: 40, y: y, width: 20, height: 18))
        symbol.image = NSImage(systemSymbolName: row.0, accessibilityDescription: nil)
        symbol.contentTintColor = .secondaryLabelColor
        content.addSubview(symbol)
        let key = label(row.1, y: y, size: 13)
        key.frame = NSRect(x: 68, y: y, width: 147, height: 18)
        key.alignment = .left
        let value = label(row.2, y: y, size: 13, weight: .medium)
        value.frame = NSRect(x: 216, y: y, width: 184, height: 18)
        value.alignment = .right
        value.isSelectable = true
        if index > 0 {
            let divider = NSBox(frame: NSRect(x: 40, y: y + 27, width: 360, height: 1))
            divider.boxType = .separator
            content.addSubview(divider)
        }
    }

    let project = label("MatejVik / SmartIP-Wine on GitHub ↗", y: 47, size: 13, weight: .medium)
    project.isSelectable = true
    project.allowsEditingTextAttributes = true
    let link = NSMutableAttributedString(attributedString: project.attributedStringValue)
    link.addAttributes([.link: "https://github.com/MatejVik/SmartIP-Wine", .foregroundColor: NSColor.linkColor],
                       range: NSRange(location: 0, length: link.length))
    project.attributedStringValue = link
    _ = label("SmartIP-Wine Community License 1.0", y: 25, size: 12, color: .secondaryLabelColor)
    window.center()
    return window
}
