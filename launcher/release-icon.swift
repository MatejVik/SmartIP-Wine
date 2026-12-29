// Draw our own speaker icon so the disk image needs no third-party artwork.
import CoreGraphics
import Foundation
import ImageIO

let rgb = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: 1024, height: 1024, bitsPerComponent: 8,
                    bytesPerRow: 0, space: rgb, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!

func color(_ hex: Int) -> CGColor {
    let channels = [16, 8, 0].map { CGFloat((hex >> $0) & 255) / 255 }
    return CGColor(colorSpace: rgb, components: channels + [1])!
}

func shade(_ path: CGPath, _ top: Int, _ bottom: Int) {
    let bounds = path.boundingBox
    let gradient = CGGradient(colorsSpace: rgb, colors: [color(top), color(bottom)] as CFArray, locations: nil)!
    ctx.saveGState()
    ctx.addPath(path)
    ctx.clip()
    ctx.drawLinearGradient(gradient, start: CGPoint(x: bounds.midX, y: bounds.maxY),
                           end: CGPoint(x: bounds.midX, y: bounds.minY), options: [])
    ctx.restoreGState()
}

func disc(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ top: Int, _ bottom: Int) {
    shade(CGPath(ellipseIn: CGRect(x: x-r, y: y-r, width: 2*r, height: 2*r), transform: nil), top, bottom)
}

let face = CGRect(x: 100, y: 100, width: 824, height: 824)
let outline = CGPath(roundedRect: face, cornerWidth: 186, cornerHeight: 186, transform: nil)
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 20, color: color(0x000000).copy(alpha: 0.32))
ctx.addPath(outline)
ctx.setFillColor(color(0x0b121e))
ctx.fillPath()
ctx.restoreGState()
shade(outline, 0x7e99ad, 0x0d1523)
shade(CGPath(roundedRect: face.insetBy(dx: 8, dy: 8), cornerWidth: 178, cornerHeight: 178,
             transform: nil), 0x35485f, 0x141d2a)

// Tweeter, status light and woofer.
disc(512, 737, 123, 0x090f17, 0x536479)
disc(512, 737, 115, 0x0b121f, 0x233145)
disc(512, 737, 78, 0x475e73, 0x101825)
disc(512, 737, 59, 0xb9faf7, 0x36aaa9)
disc(788, 760, 36, 0x0d1b25, 0x556b81)
disc(788, 760, 27, 0xc3ffda, 0x2def9c)
disc(512, 385, 252, 0x060c16, 0x55677d)
disc(512, 385, 243, 0x0a101a, 0x1b2a3c)
disc(512, 385, 225, 0x536a7f, 0x0a111d)
disc(512, 385, 194, 0x0a111c, 0x293d53)
disc(512, 385, 182, 0x075674, 0x64e4d4)
disc(512, 385, 90, 0x102034, 0x89f5ec)
disc(512, 385, 82, 0x39536a, 0x101c2a)

let url = URL(fileURLWithPath: CommandLine.arguments[1])
let file = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)!
CGImageDestinationAddImage(file, ctx.makeImage()!, nil)
guard CGImageDestinationFinalize(file) else { exit(1) }
