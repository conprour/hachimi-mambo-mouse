import AppKit
import ImageIO

private struct SpeechRenderer {
    let size = NSSize(width:192,height:208)
    let lowerBody: CGImage
    let dissolve: CGGradient
    let start = CGPoint(x:0,y:51)
    let end = CGPoint(x:0,y:35)
    let options: CGGradientDrawingOptions = [.drawsBeforeStartLocation,.drawsAfterEndLocation]

    static func surface() throws -> CGContext {
        guard let context = CGContext(data:nil,width:384,height:416,bitsPerComponent:8,bytesPerRow:1536,
                                      space:CGColorSpace(name:CGColorSpace.sRGB)!,
                                      bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)
        else { throw CocoaError(.fileReadCorruptFile) }
        context.scaleBy(x:2,y:2)
        context.interpolationQuality = .high
        return context
    }

    init(standing: NSImage) throws {
        let base = try Self.surface()
        guard let image = standing.cgImage(forProposedRect:nil,context:nil,hints:nil),
              let gradient = CGGradient(colorsSpace:CGColorSpaceCreateDeviceGray(),
                                        colors:[CGColor(gray:0,alpha:0),CGColor(gray:0,alpha:0.16),
                                                CGColor(gray:0,alpha:0.84),CGColor(gray:0,alpha:1)] as CFArray,
                                        locations:[0,0.25,0.75,1])
        else { throw CocoaError(.fileReadCorruptFile) }
        dissolve = gradient
        let bounds = CGRect(origin:.zero,size:size)
        base.draw(image,in:bounds)
        base.setBlendMode(.sourceAtop)
        base.setFillColor(red:0.05,green:0.04,blue:0.03,alpha:0.16)
        base.fill(bounds)
        base.setBlendMode(.destinationIn)
        base.drawLinearGradient(dissolve,start:start,end:end,options:options)
        guard let rendered = base.makeImage() else { throw CocoaError(.fileReadCorruptFile) }
        lowerBody = rendered
    }

    func render(frame: CGImage, mask: CGImage) throws -> NSImage {
        let canvas = try Self.surface()
        let scale:CGFloat = 0.60
        let height = CGFloat(frame.height)*scale
        let original = CGRect(x:2,y:size.height+1-height,width:CGFloat(frame.width)*scale,height:height)
        canvas.saveGState()
        canvas.clip(to:original,mask:mask)
        canvas.draw(frame,in:original)
        canvas.restoreGState()
        canvas.setBlendMode(.destinationOut)
        canvas.drawLinearGradient(dissolve,start:start,end:end,options:options)
        canvas.setBlendMode(.plusLighter)
        canvas.draw(lowerBody,in:CGRect(origin:.zero,size:size))
        unifyWaistEdges(in:canvas)
        guard let rendered = canvas.makeImage() else { throw CocoaError(.fileReadCorruptFile) }
        return NSImage(cgImage:rendered,size:size)
    }

    private func unifyWaistEdges(in canvas: CGContext) {
        guard let data = canvas.data else { return }
        let first = canvas.height - Int(start.y*2)
        let last = canvas.height - Int(end.y*2)
        for row in first..<last {
            let pixels = data.advanced(by:row*canvas.bytesPerRow).assumingMemoryBound(to:UInt8.self)
            let phase = Double(row-first)/Double(last-first)
            let strength = min(1,min(phase,1-phase)*8)
            for side in [96..<126,255..<282] {
                let coverage = side.reduce(0.0) { $0 + Double(pixels[4*$1+3])/255 }
                for column in side {
                    let offset = column * 4
                    let alpha = Double(pixels[offset+3])
                    guard alpha > 0 else { continue }
                    let distance = side.lowerBound < 192 ? side.upperBound-column : column-side.lowerBound+1
                    let edge = min(1,max(0,0.5 + (coverage-Double(distance)+0.5)/3.2))
                    let opacity = alpha + (255*edge-alpha)*strength
                    for channel in 0..<3 {
                        let value = Double(pixels[offset+channel]) * opacity / alpha
                        pixels[offset+channel] = UInt8(min(value,opacity).rounded())
                    }
                    pixels[offset+3] = UInt8(opacity.rounded())
                }
            }
        }
    }
}

extension Pet {
    func loadSpeech(_ resources: URL) throws {
        let url = resources.appendingPathComponent("talk.gif")
        guard let source = CGImageSourceCreateWithURL(url as CFURL,nil),
              CGImageSourceGetCount(source) == 107,
              let standing = pictures["idle/00.png"] else { throw CocoaError(.fileReadCorruptFile) }
        let renderer = try SpeechRenderer(standing:standing)
        var names = [String]()
        var delays = [Int]()
        for index in 0..<CGImageSourceGetCount(source) {
            try autoreleasepool {
                let key = "talk-masks/" + String(index) + ".png"
                let maskURL = resources.appendingPathComponent(key)
                guard let maskSource = CGImageSourceCreateWithURL(maskURL as CFURL,nil),
                      let mask = CGImageSourceCreateImageAtIndex(maskSource,0,nil),
                      let frame = CGImageSourceCreateImageAtIndex(source,index,nil),
                      frame.width == 300,frame.height == 301,mask.width == frame.width,mask.height == frame.height,
                      let properties = CGImageSourceCopyPropertiesAtIndex(source,index,nil) as? [CFString:Any],
                      let gif = properties[kCGImagePropertyGIFDictionary] as? [CFString:Any],
                      let seconds = (gif[kCGImagePropertyGIFUnclampedDelayTime] ?? gif[kCGImagePropertyGIFDelayTime]) as? Double,
                      seconds > 0 else { throw CocoaError(.fileReadCorruptFile) }
                let duration = Int((seconds*1000).rounded())
                pictures[key] = try renderer.render(frame:frame,mask:mask)
                names.append(key)
                delays.append(duration)
            }
        }
        clips["originalSpeech"] = Clip(files:names,delays:delays)
        clips["originalIdle"] = Clip(files:[0,53,55,56,57,58,104,105,106].map { names[$0] },
                                     delays:[710,200,80,35,32,36,74,116,380])
        clips["classicSpeech"] = clips["talk"]
        clips["classicIdle"] = clips["idle"]
        useSpeech(original:true)
        for number in names.indices {
            let release:[Int]
            switch number {
            case 1...6: release = [7,8]
            case 17...31,63...64: release = [16,15]
            case 32...47: release = [48,49]
            case 48,75: release = [49]
            case 59...62,76...100: release = [101,102]
            case 65...74: release = [75,49]
            case 101: release = [102]
            default: continue
            }
            exits[names[number]] = release.map { names[$0] }
        }
    }

    func useSpeech(original: Bool) {
        originalSpeech = original
        clips["talk"] = clips[original ? "originalSpeech":"classicSpeech"]
        clips["idle"] = clips[original ? "originalIdle":"classicIdle"]
    }
}
