import AppKit
import ScreenSaver

struct Snapshot: Decodable { let mode: String; let projects: [Business] }
struct Business: Decodable {
    let id: String, name: String, summary: String, lifecycle: String
    let update: Update?
    let verification: Verification
    let attention: Attention
    struct Update: Decodable { let revision: String, headline: String, work_status: String, deployment_claim: String; let source: Source }
    struct Source: Decodable { let occurred_at: String? }
    struct Verification: Decodable { let state: String; let revision: String?; let checked_at: String? }
    struct Attention: Decodable { let count: Int; let next_action: String? }
    var evidence: String {
        guard let u = update else { return "NO ACTIVITY DATA" }
        if verification.revision == u.revision && verification.checked_at != nil {
            if verification.state == "live" { return "OWNER VERIFIED · \(u.revision)" }
            if verification.state == "not_live" { return "CHECKED · NOT LIVE" }
        }
        if u.deployment_claim == "claimed" { return "SHIPPED CLAIM · UNVERIFIED" }
        if u.deployment_claim == "ready" { return "READY TO DEPLOY · NOT VERIFIED" }
        return "WORK \(u.work_status.replacingOccurrences(of: "_", with: " ").uppercased())"
    }
}

@objc(FolsiaScreenSaverView)
final class FolsiaScreenSaverView: ScreenSaverView {
    private var businesses: [Business] = []
    private let started = Date()
    private let ink = NSColor(calibratedRed: 0.91, green: 0.93, blue: 0.83, alpha: 1)
    private let muted = NSColor(calibratedRed: 0.72, green: 0.77, blue: 0.64, alpha: 1)
    private let olive = NSColor(calibratedRed: 0.23, green: 0.28, blue: 0.18, alpha: 1)
    private let acid = NSColor(calibratedRed: 0.79, green: 0.86, blue: 0.55, alpha: 1)
    private let amber = NSColor(calibratedRed: 0.95, green: 0.76, blue: 0.40, alpha: 1)
    override var isFlipped: Bool { true }
    override init?(frame: NSRect, isPreview: Bool) { super.init(frame: frame, isPreview: isPreview); prepare() }
    required init?(coder: NSCoder) { super.init(coder: coder); prepare() }
    private func prepare() {
        animationTimeInterval = 1
        let bundle = Bundle(for: FolsiaScreenSaverView.self)
        if let url = bundle.url(forResource: "demo.snapshot", withExtension: "json"),
           let data = try? Data(contentsOf: url), let s = try? JSONDecoder().decode(Snapshot.self, from: data), s.mode == "demo" {
            businesses = s.projects
        }
    }
    override func animateOneFrame() { needsDisplay = true }
    private func fill(_ r: NSRect, _ c: NSColor) { c.setFill(); r.fill() }
    private func text(_ s: String, _ r: NSRect, _ size: CGFloat, _ color: NSColor? = nil, bold: Bool = false, mono: Bool = false) {
        let paragraph = NSMutableParagraphStyle(); paragraph.lineBreakMode = .byTruncatingTail
        let font = mono ? NSFont.monospacedSystemFont(ofSize: size, weight: bold ? .bold : .regular) : NSFont.systemFont(ofSize: size, weight: bold ? .semibold : .regular)
        (s as NSString).draw(with: r, options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], attributes: [.font: font, .foregroundColor: color ?? ink, .paragraphStyle: paragraph])
    }
    override func draw(_ dirtyRect: NSRect) {
        fill(bounds, NSColor(calibratedRed: 0.065, green: 0.085, blue: 0.065, alpha: 1))
        guard !businesses.isEmpty else { text("fOlsia / DEMO FIXTURE UNAVAILABLE", bounds.insetBy(dx: 16, dy: 16), 16); return }
        let w = bounds.width, h = bounds.height
        // Small system-preferences previews retain a legible one-business unit.
        if w < 500 || h < 350 { drawPocket(in: bounds.insetBy(dx: 8, dy: 8)); return }
        let margin: CGFloat = max(20, min(44, w * 0.022))
        let seconds = Int(Date().timeIntervalSince(started))
        let active = (seconds / 60) % businesses.count
        let focus = (seconds / 60) % 4 == 3
        let clock = DateFormatter(); clock.dateFormat = "HH:mm"
        text("fOlsia", NSRect(x: margin, y: margin, width: 160, height: 44), 36, acid, bold: true, mono: true)
        text("OPERATIONS / 95     DEMO DATA · OFFLINE", NSRect(x: margin + 170, y: margin + 13, width: w - 400, height: 28), 15, muted, mono: true)
        text(clock.string(from: Date()), NSRect(x: w-margin-110, y: margin+6, width: 110, height: 40), 30, acid, mono: true)
        let count = businesses.reduce(0) { $0 + $1.attention.count }
        text("\(businesses.count) BUSINESSES     \(count) DECISIONS     BUSINESS THAT NEVER SLEEPS", NSRect(x: margin, y: margin+58, width: w-2*margin, height: 30), 16, muted, mono: true)
        let region = NSRect(x: margin, y: margin+103, width: w-2*margin, height: h-margin*2-149)
        let cols = focus ? 1 : (w >= 1200 ? 3 : 2)
        let rows = focus ? 1 : (h >= 850 ? 3 : 2)
        let visible = focus ? [businesses[active]] : Array((0..<min(cols*rows, businesses.count)).map { businesses[($0+active) % businesses.count] })
        let cw = (region.width-CGFloat(cols-1)*12)/CGFloat(cols), ch = (region.height-CGFloat(rows-1)*12)/CGFloat(rows)
        for (i,p) in visible.enumerated() {
            let r = NSRect(x: region.minX+CGFloat(i%cols)*(cw+12), y: region.minY+CGFloat(i/cols)*(ch+12), width: cw, height: ch)
            drawBusiness(p, in: r, large: focus)
        }
        text("\(focus ? "ONE BUSINESS" : "GOD'S EYE") / NEXT IN \(60-seconds%60)s", NSRect(x: margin, y: h-margin-27, width: w/2, height: 26), 14, muted, mono: true)
        text("LOCAL SYNTHETIC FIXTURE / NO ACCOUNT CONNECTED", NSRect(x: w/2, y: h-margin-27, width: w/2-margin, height: 26), 13, amber, mono: true)
    }
    private func drawBusiness(_ p: Business, in r: NSRect, large: Bool) {
        fill(r, NSColor(calibratedRed: 0.12, green: 0.15, blue: 0.11, alpha: 1))
        fill(NSRect(x: r.minX, y: r.minY, width: r.width, height: 37), olive)
        muted.setStroke(); let border = NSBezierPath(rect: r); border.lineWidth=1; border.stroke()
        text(p.name, NSRect(x:r.minX+12,y:r.minY+8,width:r.width-96,height:25), 18, bold:true)
        text(p.lifecycle.uppercased(), NSRect(x:r.maxX-80,y:r.minY+11,width:74,height:21), 11, amber, mono:true)
        let fs: CGFloat = large ? min(48, r.width/20) : (r.height > 235 ? 24 : 19)
        text(p.summary, NSRect(x:r.minX+12,y:r.minY+49,width:r.width-24,height:23), 13, muted)
        text(p.update?.headline ?? "No activity received", NSRect(x:r.minX+12,y:r.minY+80,width:r.width-24,height:max(46,r.height-180)), fs, bold:true)
        text(p.evidence, NSRect(x:r.minX+12,y:r.maxY-92,width:r.width-24,height:28), 12, amber, bold:true, mono:true)
        text(p.attention.next_action ?? "No decision queued", NSRect(x:r.minX+12,y:r.maxY-60,width:r.width-24,height:27), 14)
        let source = p.update == nil ? "NO DATA" : (p.update?.source.occurred_at == nil ? "SOURCE TIME UNKNOWN" : "FIXED DEMO SOURCE · 03 DEC 2026")
        text(source, NSRect(x:r.minX+12,y:r.maxY-26,width:r.width-24,height:20), 11, muted, mono:true)
    }
    private func drawPocket(in r: NSRect) {
        let index = Int(Date().timeIntervalSince(started)/60) % businesses.count, p = businesses[index]
        fill(r, olive)
        let fs = max(9, min(18, r.width/16))
        text("fOlsia / DEMO", NSRect(x:r.minX+8,y:r.minY+7,width:r.width-16,height:fs*1.5),fs,acid,bold:true,mono:true)
        text(p.name, NSRect(x:r.minX+8,y:r.minY+fs*2.4,width:r.width-16,height:fs*2),fs*1.25,bold:true)
        text(p.update?.headline ?? "No activity data", NSRect(x:r.minX+8,y:r.minY+fs*4.5,width:r.width-16,height:max(26,r.height-fs*8)),fs)
        text(p.evidence, NSRect(x:r.minX+8,y:r.maxY-fs*2.5,width:r.width-16,height:fs*2.2),max(8,fs*0.7),amber,mono:true)
    }
}
