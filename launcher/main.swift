import AppKit
import Darwin

// Stejný prefix a pracovní adresář jako při ověřeném ručním spuštění.
let files = FileManager.default
let base = files.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/SmartIP-Wine")
let bin = base.appendingPathComponent("Runtime/Wine Stable.app/Contents/Resources/wine/bin")
let prefix = base.appendingPathComponent("Prefix")
let app = prefix.appendingPathComponent("drive_c/Program Files (x86)/Genelec/SmartIP")
let wine = bin.appendingPathComponent("wine").path

func stop(_ detail: String) -> Never {
    _ = NSApplication.shared
    let alert = NSAlert()
    alert.messageText = "Smart IP Manager nelze spustit"
    alert.informativeText = detail
    alert.runModal()
    exit(1)
}

guard files.isExecutableFile(atPath: wine),
      files.isReadableFile(atPath: app.appendingPathComponent("SmartIP.exe").path),
      files.changeCurrentDirectoryPath(app.path) else {
    stop("Zkontroluj instalaci Wine a Smart IP Manageru ve složce " + base.path)
}
umask(0o077)
let log = base.appendingPathComponent("Logs/launcher.log")
let fd = open(log.path, O_WRONLY | O_CREAT | O_TRUNC | O_NOFOLLOW, 0o600)
guard fd >= 0 else { stop("Nelze otevřít " + log.path) }
dup2(fd, STDOUT_FILENO)
dup2(fd, STDERR_FILENO)
if fd > STDERR_FILENO { close(fd) }

setenv("WINEPREFIX", prefix.path, 1)
setenv("WINEARCH", "win64", 1)
setenv("WINEDLLOVERRIDES", "winemenubuilder.exe,mscoree,mshtml=d", 1)
setenv("WINEDEBUG", "fixme-all", 1)
setenv("MVK_CONFIG_LOG_LEVEL", "0", 1)
setenv("PATH", bin.path + ":/usr/bin:/bin:/usr/sbin:/sbin", 1)

// Spustit pouze tuto lokální aplikaci. Spouštěč nepřebírá soubory ani argumenty z Finderu.
var args: [UnsafeMutablePointer<CChar>?] = [strdup(wine), strdup("./SmartIP.exe"), nil]
execv(wine, &args)
stop(String(cString: strerror(errno)))
