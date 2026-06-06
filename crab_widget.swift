#!/usr/bin/swift
import AppKit
import Foundation

let mode = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "done"
let isApproval = mode == "notification" || mode == "approval"

let labelText = isApproval ? "承認待ち" : "完了"
let duration: CGFloat = isApproval ? 15.0 : 6.0
let soundName = isApproval ? "Submarine" : "Glass"

NSSound(named: NSSound.Name(soundName))?.play()

let imgPath = isApproval
    ? NSHomeDirectory() + "/.claude/pikachu.png"
    : NSHomeDirectory() + "/.claude/gyarados.png"
guard let image = NSImage(contentsOfFile: imgPath) else { exit(1) }

let imgSize: CGFloat = 180

class DragonView: NSView {
    let image: NSImage
    var dragonX: CGFloat = 0
    var dragonY: CGFloat = 0
    let size: CGFloat
    var openOnClick = false

    init(image: NSImage, size: CGFloat, startX: CGFloat, frame: NSRect) {
        self.image = image
        self.size = size
        self.dragonX = startX
        super.init(frame: frame)
        wantsLayer = true
        layer?.isOpaque = false
        layer?.backgroundColor = CGColor.clear
    }
    required init?(coder: NSCoder) { fatalError() }

    override var isOpaque: Bool { false }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.clear.setFill()
        NSBezierPath(rect: bounds).fill()
        let dst = NSRect(x: dragonX, y: dragonY, width: size, height: size)
        image.draw(in: dst, from: .zero, operation: .sourceOver, fraction: 1.0)
    }

    override func mouseDown(with event: NSEvent) {
        guard openOnClick else { return }
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        task.arguments = ["-a", "Claude"]
        try? task.run()
        NSApplication.shared.terminate(nil)
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)

let screen = NSScreen.main!
let sf = screen.visibleFrame
let winW: CGFloat = imgSize + 20
let winH: CGFloat = imgSize + 50
let winFrame = NSRect(x: sf.maxX - winW + 10, y: sf.minY + 40, width: winW, height: winH)

let window = NSWindow(
    contentRect: winFrame,
    styleMask: .borderless,
    backing: .buffered,
    defer: false
)
window.isOpaque = false
window.backgroundColor = .clear
window.hasShadow = false
window.level = .screenSaver
window.ignoresMouseEvents = isApproval  // 承認待ちは操作を通過させる
window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

let content = NSView(frame: NSRect(x: 0, y: 0, width: winW, height: winH))
content.wantsLayer = true
content.layer?.backgroundColor = NSColor.clear.cgColor

let dv = DragonView(image: image, size: imgSize, startX: 10,
                    frame: NSRect(x: 0, y: 30, width: winW, height: imgSize))
dv.dragonY = 0
dv.openOnClick = !isApproval
content.addSubview(dv)

let lbl = NSTextField(frame: NSRect(x: 0, y: 6, width: winW, height: 22))
lbl.stringValue = labelText
lbl.alignment = .center
lbl.font = NSFont.boldSystemFont(ofSize: 12)
lbl.textColor = NSColor(red: 0.4, green: 0.7, blue: 1.0, alpha: 1.0)
lbl.backgroundColor = .clear
lbl.isBordered = false
lbl.isEditable = false
lbl.isSelectable = false
content.addSubview(lbl)

window.contentView = content
window.makeKeyAndOrderFront(nil)

var bobPhase: CGFloat = 0
var elapsed: CGFloat  = 0
let dt: CGFloat = 0.033
let baseX: CGFloat = 10
let baseY: CGFloat = 0

let flyTimer = Timer.scheduledTimer(withTimeInterval: Double(dt), repeats: true) { _ in
    bobPhase += 0.055
    elapsed  += dt

    dv.dragonY = baseY + sin(bobPhase) * 14 + sin(bobPhase * 1.9) * 6
    dv.dragonX = baseX + sin(bobPhase * 0.7) * 6
    dv.setNeedsDisplay(dv.bounds)

    if elapsed >= duration - 0.8 {
        let alpha = max(0, 1 - (elapsed - (duration - 0.8)) / 0.8)
        window.alphaValue = alpha
        if elapsed >= duration { app.terminate(nil) }
    }
}

RunLoop.main.add(flyTimer, forMode: .common)
app.run()
