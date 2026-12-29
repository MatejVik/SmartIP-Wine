// Offline verification for the single-item Sparkle feed produced by sign-release.sh.
// Run from the matching, trusted source checkout. No Keychain access is required.
import CryptoKit
import Foundation

func fail(_ reason: String) -> Never {
    FileHandle.standardError.write(Data(("Verification failed: " + reason + "\n").utf8))
    exit(1)
}

func verify() throws {
    guard CommandLine.arguments.count == 2 else {
        fail("Run swift launcher/VerifyRelease.swift /path/to/release-directory")
    }
    let folder = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
    let plist = try Data(contentsOf: URL(fileURLWithPath: "launcher/Info.plist"))
    guard let info = try PropertyListSerialization.propertyList(from: plist, format: nil) as? [String: Any],
          let encoded = info["SUPublicEDKey"] as? String, let data = Data(base64Encoded: encoded),
          let identifier = info["CFBundleIdentifier"] as? String,
          let version = info["CFBundleShortVersionString"] as? String,
          let build = info["CFBundleVersion"] as? String else { fail("Invalid launcher Info.plist") }
    let key = try Curve25519.Signing.PublicKey(rawRepresentation: data)
    let feed = try Data(contentsOf: folder.appendingPathComponent("appcast.xml"))
    guard let marker = feed.range(of: Data("<!-- sparkle-signatures:".utf8), options: .backwards),
          let footer = String(data: feed[marker.lowerBound...], encoding: .utf8) else { fail("Missing signature") }
    let lines = footer.split(separator: "\n")
    guard lines.count == 4, lines[0] == "<!-- sparkle-signatures:", lines[3] == "-->",
          lines[1].hasPrefix("edSignature: "), lines[2] == "length: \(marker.lowerBound)",
          let signature = Data(base64Encoded: String(lines[1].dropFirst("edSignature: ".count))),
          key.isValidSignature(signature, for: feed.prefix(marker.lowerBound)) else { fail("Feed signature") }

    let xml = try XMLDocument(data: feed, options: .nodeLoadExternalEntitiesNever)
    let name = "SmartIP-Launcher-\(version)-macOS-x86_64.dmg"
    let download = "https://github.com/MatejVik/SmartIP-Wine/releases/download/v\(version)/\(name)"
    guard let channel = xml.rootElement()?.elements(forName: "channel").first,
          channel.elements(forName: "sparkle:bundleIdentifier").first?.stringValue == identifier,
          channel.elements(forName: "item").count == 1,
          let item = channel.elements(forName: "item").first,
          item.elements(forName: "sparkle:version").first?.stringValue == build,
          item.elements(forName: "sparkle:shortVersionString").first?.stringValue == version,
          let asset = item.elements(forName: "enclosure").first,
          asset.attribute(forName: "url")?.stringValue == download,
          let encodedSignature = asset.attribute(forName: "sparkle:edSignature")?.stringValue,
          let dmgSignature = Data(base64Encoded: encodedSignature) else { fail("Feed metadata") }
    let dmg = try Data(contentsOf: folder.appendingPathComponent(name))
    guard asset.attribute(forName: "length")?.stringValue == String(dmg.count),
          key.isValidSignature(dmgSignature, for: dmg) else { fail("DMG size or signature") }
    print("Verified signed feed and DMG for \(identifier) \(version) (\(build))")
}

do { try verify() } catch { fail(error.localizedDescription) }
