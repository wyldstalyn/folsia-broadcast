import AppKit
let app = NSApplication.shared
app.setActivationPolicy(.regular)
let window = NSWindow(contentRect: NSRect(x: 100,y: 100,width: 1440,height: 950),styleMask: [.titled,.closable,.resizable,.miniaturizable],backing: .buffered,defer: false)
window.title = "fOlsia Broadcast Preview — DEMO DATA"
let saver = FolsiaScreenSaverView(frame: window.contentView!.bounds,isPreview: true)!
saver.autoresizingMask = [.width,.height]
window.contentView = saver
window.makeKeyAndOrderFront(nil)
app.activate(ignoringOtherApps: true)
let timer = Timer.scheduledTimer(withTimeInterval: 1,repeats: true) { _ in saver.animateOneFrame() }
// An explicit capture mode exercises the same native drawing at test sizes.
if CommandLine.arguments.contains("--capture") {
 let out = CommandLine.arguments.last!
 try FileManager.default.createDirectory(atPath: out,withIntermediateDirectories: true)
 for (name,w,h) in [("wall",1920,1080),("desktop",1440,950),("phone",393,852),("pocket",160,144)] {
  saver.setFrameSize(NSSize(width:w,height:h))
  let bitmap = saver.bitmapImageRepForCachingDisplay(in:saver.bounds)!
  saver.cacheDisplay(in:saver.bounds,to:bitmap)
  try bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:out+"/"+name+".png"))
 }
 exit(0)
}
app.run()
