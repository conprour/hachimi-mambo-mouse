import AppKit
import ImageIO
import QuartzCore

struct Clip: Decodable {
    let files: [String]
    let delays: [Int]
    var duration: Int { delays.reduce(0,+) }
}

final class Pet: NSImageView {
    var clips: [String: Clip]
    var exits: [String:[String]]
    var originalSpeech = true
    var hovering = false
    var pictures = [String:NSImage]()
    var timer: DispatchSourceTimer?
    var activity: NSObjectProtocol?
    var state = "idle"
    var repeatDance = false
    var origin = NSPoint.zero
    var initialMouse = NSPoint.zero
    var dragging = false
    var current = ""
    var bridge = [String]()
    var index = 0
    var deadline = 0.0
    var testing = false
    var delay = 0
    var easeChange = false

    init(resources: URL) throws {
        let decoder = JSONDecoder()
        clips = try decoder.decode([String:Clip].self,from:Data(contentsOf:resources.appendingPathComponent("clips.json")))
        exits = try decoder.decode([String:[String]].self,from:Data(contentsOf:resources.appendingPathComponent("exits.json")))
        super.init(frame:NSRect(x:0,y:0,width:192,height:208))
        wantsLayer = true
        clips.removeValue(forKey: "dance")
        imageScaling = .scaleProportionallyUpOrDown
        let keys = Set(clips.values.flatMap { $0.files } + exits.values.flatMap { $0 })
        let offsets = [
            "orate":[0,3,-4,1,1,-2,1,0],
            "explain":[0,4,-5,-6,1,1,-2,-2],
            "beat":[0,0,1,1,1,0,-2,-2],
            "step":[0,3,-2,-1,0,-1,0,0]
        ]
        for key in keys {
            let flip = key.hasPrefix("~")
            let path = resources.appendingPathComponent(flip ? String(key.dropFirst()) : key)
            guard let source = CGImageSourceCreateWithURL(path as CFURL,nil),
                  let frame = CGImageSourceCreateImageAtIndex(source,0,nil),
                  frame.width == 192,frame.height == 208 else { throw CocoaError(.fileReadCorruptFile) }
            var sprite = frame
            let folder = path.deletingLastPathComponent().lastPathComponent
            let number = Int(path.deletingPathExtension().lastPathComponent)!
            let offset = CGFloat(offsets[folder]?[number] ?? 0)
            if flip || offset != 0 {
                let canvas = CGContext(data:nil,width:192,height:208,bitsPerComponent:8,bytesPerRow:768,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
                canvas.translateBy(x:flip ? 192-offset : offset,y:0)
                canvas.scaleBy(x:flip ? -1 : 1,y:1)
                canvas.draw(frame,in:CGRect(x:0,y:0,width:192,height:208))
                sprite = canvas.makeImage()!
            }
            pictures[key] = NSImage(cgImage:sprite,size:NSSize(width:192,height:208))
        }
        try loadDance(resources)
        try loadSpeech(resources)
        if CommandLine.arguments.contains("--preview") {
            for name in ["talk","dance","idle"] {
                try JSONEncoder().encode(clips[name]!.delays).write(to:URL(fileURLWithPath:"work/original/"+name+".json"))
            }
        }
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        for area in trackingAreas where area.owner === self { removeTrackingArea(area) }
        addTrackingArea(NSTrackingArea(rect:.zero,options:[.mouseEnteredAndExited,.activeAlways,.inVisibleRect,.enabledDuringMouseDrag],owner:self,userInfo:nil))
    }

    override func mouseEntered(with event: NSEvent) { setHover(true) }
    override func mouseExited(with event: NSEvent) { setHover(false) }

    func setHover(_ inside: Bool) {
        hovering = inside
        guard !dragging && state != "dance" else { return }
        if inside && state != "talk" { play("talk") }
        if !inside && state == "talk" { play("idle") }
    }

    var restingState: String { hovering ? "talk" : "idle" }

    required init?(coder: NSCoder) { return nil }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }


    func play(_ name: String) {
        timer?.cancel()
        if name != "idle" && activity == nil && !testing {
            activity = ProcessInfo.processInfo.beginActivity(options:[.userInitiatedAllowingIdleSystemSleep,.latencyCritical],reason:"播放鼠鼠互动动作")
        } else if name == "idle", let token = activity {
            ProcessInfo.processInfo.endActivity(token)
            activity = nil
        }
        bridge = dragging ? [] : exits[current] ?? []
        easeChange = !dragging && !current.isEmpty && ((state == "dance") != (name == "dance"))
        state = name
        index = 0
        deadline = ProcessInfo.processInfo.systemUptime
        if !bridge.isEmpty {
            schedule(45)
        } else {
            advance()
        }
    }

    func schedule(_ duration: Int) {
        delay = duration
        if testing { return }
        let now = ProcessInfo.processInfo.systemUptime
        deadline = max(now-0.01,deadline)+Double(duration)/1000
        let next = DispatchSource.makeTimerSource(flags:.strict,queue:.main)
        next.schedule(deadline:.now()+(deadline-now),leeway:.milliseconds(1))
        next.setEventHandler { [weak self] in self?.advance() }
        timer = next
        next.resume()
    }

    func advance() {
        if !bridge.isEmpty {
            current = bridge.removeFirst()
            image = pictures[current]
            schedule(72)
            return
        }
        let clip = clips[state]!
        if index == clip.files.count {
            let loops = state == "idle" || dragging || (state == "dance" && repeatDance) || (state == "talk" && hovering)
            if !loops {
                play(restingState)
                return
            }
            index = 0
        }
        current = clip.files[index]
        if easeChange {
            easeChange = false
            if window != nil {
                let transition = CATransition()
                transition.type = .fade
                transition.duration = 0.095
                transition.timingFunction = CAMediaTimingFunction(name:.easeInEaseOut)
                layer?.add(transition,forKey:"danceTransition")
            }
        }
        image = pictures[current]
        let duration = clip.delays[index]
        index += 1
        schedule(state == "idle" ? duration*3 : duration)
    }

    override func mouseDown(with event: NSEvent) {
        if event.modifierFlags.contains(.control) {
            rightMouseDown(with: event)
            return
        }
        initialMouse = NSEvent.mouseLocation
        origin = window!.frame.origin
        dragging = false
    }

    override func mouseDragged(with event: NSEvent) {
        let point = NSEvent.mouseLocation
        let delta = NSPoint(x: point.x-initialMouse.x, y: point.y-initialMouse.y)
        guard dragging || hypot(delta.x,delta.y) > 4 else { return }
        dragging = true
        let direction = delta.x >= 0 ? "running-right" : "running-left"
        if state != direction { play(direction) }
        window?.setFrameOrigin(NSPoint(x: origin.x+delta.x, y: origin.y+delta.y))
    }

    override func mouseUp(with event: NSEvent) {
        if event.modifierFlags.contains(.control) { return }
        finishInteraction()
    }

    func finishInteraction() {
        if dragging {
            dragging = false
            if let window, let screen = window.screen ?? NSScreen.main {
                let area = screen.visibleFrame
                let frame = window.frame
                window.setFrameOrigin(NSPoint(x: min(max(area.minX,frame.minX),area.maxX-frame.width), y: min(max(area.minY,frame.minY),area.maxY-frame.height)))
            }
            play(repeatDance ? "dance" : restingState)
        } else {
            repeatDance = false
            play(state == "dance" ? restingState : "dance")
        }
    }

    override func rightMouseDown(with event: NSEvent) {
        let menu = NSMenu()
        let choices = [("讲道理","talk"),("跳一支舞","dance"),("循环跳舞","loop"),("休息","idle"),("打招呼","waving"),("蹦一下","jumping"),("摊手","waiting"),("打拍子","running"),("仔细看","review"),("泄气","failed"),("原 GIF 讲解","original"),("5.0 讲解","classic"),("切换大小","resize"),("退出鼠鼠","quit")]
        for (label, action) in choices {
            if action == "original" || action == "resize" || action == "quit" { menu.addItem(.separator()) }
            let item = menu.addItem(withTitle: label, action: #selector(selectAction(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = action
            if action == "loop" && repeatDance { item.state = .on }
            if action == (originalSpeech ? "original":"classic") { item.state = .on }
        }
        NSMenu.popUpContextMenu(menu, with: event, for: self)
    }

    @objc func selectAction(_ sender: NSMenuItem) {
        guard let action = sender.representedObject as? String else { return }
        switch action {
        case "quit": NSApp.terminate(nil)
        case "original","classic":
            useSpeech(original:action == "original")
            repeatDance = false
            play("talk")
        case "resize":
            guard let window else { return }
            let factor: CGFloat = window.frame.width > 150 ? 0.66 : 1
            let frame = window.frame
            window.setFrame(NSRect(x: frame.midX-96*factor, y: frame.minY, width: 192*factor, height: 208*factor), display: true)
        case "loop":
            repeatDance.toggle()
            play(repeatDance ? "dance" : restingState)
        default:
            repeatDance = false
            play(action)
        }
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let pet = try Pet(resources: Bundle.main.resourceURL!)

if CommandLine.arguments.contains("--timing") {
    for name in ["talk","dance"] {
        let clip = pet.clips[name]!
        let start = ProcessInfo.processInfo.systemUptime
        pet.play(name)
        var seen = 0
        var expected = 0
        var latest = 0.0
        while pet.state == name {
            if pet.index != seen {
                precondition(pet.index == seen+1 && pet.current == clip.files[seen])
                let elapsed = (ProcessInfo.processInfo.systemUptime-start)*1000
                latest = max(latest,elapsed-Double(expected))
                expected += clip.delays[seen]
                seen += 1
            }
            precondition(ProcessInfo.processInfo.systemUptime-start < 25)
            RunLoop.main.run(until: Date(timeIntervalSinceNow:0.002))
        }
        precondition(seen == clip.files.count)
        print(name,seen,"frames, elapsed ms",Int((ProcessInfo.processInfo.systemUptime-start)*1000),"max lateness ms",latest)
    }
    exit(0)
}

if CommandLine.arguments.contains("--check") {
    pet.testing = true
    func settle() {
        for _ in 0..<5 where pet.index == 0 { pet.advance() }
        precondition(pet.index == 1 && pet.image != nil)
    }
    func reset() {
        pet.hovering = false
        pet.play("idle")
        settle()
    }
    for name in ["talk","dance"] {
        reset()
        pet.play(name)
        let clip = pet.clips[name]!
        let dest = URL(fileURLWithPath:"work/original/review/"+name)
        if CommandLine.arguments.contains("--preview") {
            try FileManager.default.createDirectory(at:dest,withIntermediateDirectories:true)
        }
        for (number,key) in clip.files.enumerated() {
            precondition(pet.current == key && pet.image === pet.pictures[key] && pet.delay == clip.delays[number])
            if CommandLine.arguments.contains("--preview") {
                let path = dest.appendingPathComponent(String(format:"%03d.png",number))
                let output = CGImageDestinationCreateWithURL(path as CFURL,"public.png" as CFString,1,nil)!
                CGImageDestinationAddImage(output,pet.image!.cgImage(forProposedRect:nil,context:nil,hints:nil)!,nil)
                precondition(CGImageDestinationFinalize(output))
            }
            pet.advance()
        }
        precondition(pet.state == "idle")
        print(name,clip.files.count,clip.duration)
        for number in clip.files.indices {
            reset()
            pet.setHover(true)
            if name == "dance" { pet.finishInteraction() }
            settle()
            for _ in 0..<number { pet.advance() }
            if name == "talk" { pet.setHover(false) } else { pet.finishInteraction() }
            settle()
            precondition(pet.state == (name == "talk" ? "idle" : "talk"))
        }
    }
    reset()
    pet.setHover(true)
    pet.finishInteraction()
    pet.setHover(false)
    pet.setHover(true)
    settle()
    for _ in pet.clips["dance"]!.files { pet.advance() }
    precondition(pet.state == "talk")
    let item = NSMenuItem()
    item.representedObject = "loop"
    pet.selectAction(item)
    settle()
    for _ in pet.clips["dance"]!.files { pet.advance() }
    precondition(pet.state == "dance" && pet.index == 1)
    pet.dragging = true
    pet.play("running-left")
    pet.finishInteraction()
    precondition(!pet.dragging && pet.state == "dance")
    pet.selectAction(item)
    precondition(!pet.repeatDance && pet.state == "talk")
    for style in ["original","classic","original"] {
        reset()
        pet.setHover(true)
        item.representedObject = style
        pet.selectAction(item)
        settle()
        let talk = pet.clips["talk"]!
        let idle = pet.clips["idle"]!
        precondition(talk.files.count == (style == "original" ? 107:118))
        precondition(talk.duration == 13400 && pet.clips["dance"]!.duration == 11140)
        if style == "original" {
            precondition(Set(talk.files).count == 107 && talk.delays.first == 720)
            precondition(talk.files.first == idle.files.first)
        }
        for _ in 0..<2 {
            for number in talk.files.indices {
                precondition(pet.current == talk.files[number] && pet.delay == talk.delays[number])
                pet.advance()
            }
        }
        precondition(pet.state == "talk" && pet.index == 1)
        pet.setHover(false)
        settle()
        precondition(pet.state == "idle" && pet.current == idle.files.first)
        for number in talk.files.indices {
            reset()
            pet.setHover(true)
            settle()
            for _ in 0..<number { pet.advance() }
            pet.finishInteraction()
            settle()
            precondition(pet.state == "dance" && pet.current == pet.clips["dance"]!.files.first)
            pet.finishInteraction()
            settle()
            precondition(pet.state == "talk" && pet.current == talk.files.first)
        }
        print(style,"hover loops, mode selection and dance from every gesture passed")
    }
    print("All interruptions, hover, click, drag, loop passed")
    exit(0)
}
let area = NSScreen.main!.visibleFrame
let panel = NSPanel(contentRect: NSRect(x: area.maxX-222, y: area.minY+20, width: 192, height: 208), styleMask: [.borderless,.nonactivatingPanel], backing: .buffered, defer: false)
panel.isOpaque = false
panel.backgroundColor = .clear
panel.hasShadow = false
panel.hidesOnDeactivate = false
panel.level = .floating
panel.collectionBehavior = [.canJoinAllSpaces,.fullScreenAuxiliary,.ignoresCycle]
panel.contentView = pet
if let position = CommandLine.arguments.firstIndex(of:"--placeFromTop"),
   CommandLine.arguments.count > position + 3,
   let left = Double(CommandLine.arguments[position+1]),
   let top = Double(CommandLine.arguments[position+2]),
   let width = Double(CommandLine.arguments[position+3]),
   let primary = NSScreen.screens.first {
    let factor = width > 150 ? 1.0 : 0.66
    let proposed = NSRect(x:left,y:primary.frame.maxY-top-208*factor,width:192*factor,height:208*factor)
    if NSScreen.screens.contains(where:{ $0.visibleFrame.intersects(proposed) }) {
        panel.setFrame(proposed,display:false)
    }
}
panel.orderFrontRegardless()
pet.play("idle")
app.run()
