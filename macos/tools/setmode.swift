import CoreGraphics
import Foundation

// 切换显示器分辨率的小工具（Resolume 界面字号固定，只能靠缩放屏幕放大 UI）
// 用法： setmode <宽> <高> [显示器序号，默认主显示器]

let args = CommandLine.arguments
guard args.count >= 3, let w = Int(args[1]), let h = Int(args[2]) else {
    print("usage: setmode <width> <height> [displayIndex]")
    exit(2)
}

let display: CGDirectDisplayID
if args.count >= 4, let idx = Int(args[3]) {
    var count: UInt32 = 0
    var ids = [CGDirectDisplayID](repeating: 0, count: 16)
    CGGetActiveDisplayList(16, &ids, &count)
    guard idx >= 0, idx < Int(count) else { print("no such display"); exit(3) }
    display = ids[idx]
} else {
    display = CGMainDisplayID()
}

guard let modes = CGDisplayCopyAllDisplayModes(display, nil) as? [CGDisplayMode] else {
    print("cannot enumerate modes"); exit(4)
}
guard let mode = modes.first(where: { $0.width == w && $0.height == h }) else {
    print("mode \(w)x\(h) not available"); exit(5)
}
let err = CGDisplaySetDisplayMode(display, mode, nil)
if err == .success {
    print("switched to \(w)x\(h)")
} else {
    print("failed: \(err.rawValue)")
    exit(6)
}
