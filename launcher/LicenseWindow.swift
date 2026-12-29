import AppKit

// Display the signed, offline copy. Closing this window leaves Manager running.
func makeLicenseWindow() -> NSWindow? {
    guard let url = Bundle.main.url(forResource: "LICENSE", withExtension: "txt"),
          let text = try? String(contentsOf: url, encoding: .utf8), !text.isEmpty else { return nil }
    let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 660, height: 560),
                          styleMask: [.titled, .closable, .miniaturizable, .resizable],
                          backing: .buffered, defer: false)
    window.title = "SmartIP-Wine License"
    window.isReleasedWhenClosed = false
    window.contentMinSize = NSSize(width: 380, height: 240)
    let scroll = NSTextView.scrollableTextView()
    guard let view = scroll.documentView as? NSTextView else { return nil }
    window.contentView = scroll
    view.isEditable = false
    view.isSelectable = true
    view.textContainerInset = NSSize(width: 24, height: 22)
    view.textContainer?.widthTracksTextView = true

    // The license uses only headings, paragraphs and single-level lists.
    let contents = NSMutableAttributedString()
    for line in text.split(separator: "\n") {
        let title = line.hasPrefix("# ")
        let section = line.hasPrefix("## ")
        let bullet = line.hasPrefix("- ")
        let prefix = section ? 3 : (title || bullet ? 2 : 0)
        let body = (bullet ? "•  " : "") + String(line.dropFirst(prefix))
        let style = NSMutableParagraphStyle()
        style.paragraphSpacingBefore = section ? 10 : 0
        style.paragraphSpacing = 9
        style.lineSpacing = 2
        style.headIndent = bullet ? 15 : 0
        let size: CGFloat = title ? 22 : (section ? 16 : 14)
        contents.append(NSAttributedString(string: body + "\n", attributes: [
            .font: NSFont.systemFont(ofSize: size, weight: title || section ? .semibold : .regular),
            .foregroundColor: NSColor.labelColor,
            .paragraphStyle: style
        ]))
    }
    view.textStorage?.setAttributedString(contents)
    view.setSelectedRange(NSRange(location: 0, length: 0))
    window.center()
    return window
}
