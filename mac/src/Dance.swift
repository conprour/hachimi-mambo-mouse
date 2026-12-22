import AppKit
import ImageIO

private struct DanceStage {
    let left: CGImage
    let right: CGImage
    let fingers: CGImage
    let palm: CGImage
    let lowered: CGImage
    let kick: CGImage
    let size = NSSize(width: 192, height: 208)

    init(_ idle: NSImage, _ source: CGImageSource, _ resources: URL) throws {
        guard let standing = idle.cgImage(forProposedRect:nil,context:nil,hints:nil),
              let left = standing.cropping(to:CGRect(x:56,y:186,width:30,height:19)),
              let right = standing.cropping(to:CGRect(x:103,y:186,width:30,height:19))
        else { throw CocoaError(.fileReadCorruptFile) }
        self.left = left
        self.right = right
        func detail(_ index: Int,_ rect: CGRect) throws -> CGImage {
            let url = resources.appendingPathComponent("dance-masks/" + String(index) + ".png")
            guard let maskSource = CGImageSourceCreateWithURL(url as CFURL,nil),
                  let mask = CGImageSourceCreateImageAtIndex(maskSource,0,nil),
                  let frame = CGImageSourceCreateImageAtIndex(source,index,nil),
                  let context = CGContext(data:nil,width:240,height:320,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)
            else { throw CocoaError(.fileReadCorruptFile) }
            let bounds = CGRect(x:0,y:0,width:240,height:320)
            context.clip(to:bounds,mask:mask)
            context.draw(frame,in:bounds)
            guard let detail = context.makeImage()?.cropping(to:rect) else { throw CocoaError(.fileReadCorruptFile) }
            return detail
        }
        fingers = try detail(140,CGRect(x:5,y:57,width:18,height:32))
        palm = try detail(140,CGRect(x:214,y:55,width:26,height:27))
        lowered = try detail(152,CGRect(x:25,y:196,width:17,height:26))
        kick = try detail(72,CGRect(x:203,y:300,width:32,height:20))
    }

    func ankles(_ number: Int) -> [Int] {
        switch number {
        case 0...55: return [-98,161]
        case 56...59: return [-100,162+3*(number-56)]
        case 60: return [-90,155]
        case 61...64: return [-94,149]
        case 65: return [-95,141]
        case 66: return [-95,136]
        case 67: return [-96,157]
        case 68...72: return [-96]
        case 73: return [-97,183]
        case 74: return [-90,141]
        case 75: return [-68,132]
        case 76: return [-54,129]
        case 77: return [-28,125]
        case 78: return [-12,123]
        case 79: return [-8,118]
        case 80: return [125]
        case 81...83: return [134]
        case 84: return [138]
        case 85: return [141]
        case 86...87: return [-114,145]
        case 88: return [-113,149]
        case 89...92: return [-113]
        case 93...94: return [-115,148]
        case 95: return [-116,159]
        case 96...100: return [-115]
        case 101: return [-113,147]
        case 102...103: return [-113,139]
        case 104: return [-103,141]
        case 105: return [-91,144]
        case 106: return [-90,138]
        case 107: return [-90,135]
        case 108: return [-86,130]
        case 109: return [-66,134]
        case 110: return [-54,135]
        case 111: return [-60,121]
        case 112: return [-65,129]
        case 113: return [128]
        case 114: return [134]
        case 115: return [141]
        case 116...118: return [128]
        case 119: return [-116]
        case 120...121: return [-101]
        case 122: return [-95]
        case 123: return [-98,143]
        case 124...129: return [-106,128]
        case 130...136: return [-101,124]
        case 137...142: return [-98,121]
        case 143...148: return [-96,127]
        case 149...152: return [-94,133]
        default: return [-93,149]
        }
    }

    func hem(_ number: Int) -> CGPath {
        var points: [(Int,Int)]
        switch number {
        case 0...55:
            points = [(64,16),(78,6),(87,5),(88,0),(108,0),(111,10),(129,8),(147,12),(150,0),(170,0),(175,8),(192,16)]
        case 60...66, 104...107, 149...166:
            let positions = ankles(number)
            let first = abs(positions[0])
            let last = positions[1]
            points = [(first-22,17),(first-11,5),(first-11,0),(first+10,0),(first+12,12),((first+last)/2,10),(last-11,12),(last-10,0),(last+10,0),(last+11,6),(last+27,18)]
        case 69...72:
            let heel = [197,205,210,196][number-69]
            points = [(57,10),(78,4),(84,0),(107,0),(115,5),(139,5),(173,14),(heel-8,22),(heel,0),(heel+11,0),(heel+28,14),(240,22)]
        case 74...79,108...110:
            let positions = ankles(number)
            let first = abs(positions[0])
            let last = positions[1]
            points = [(max(0,first-26),13),(max(0,first-12),2),(max(0,first-10),0),(first+11,0),(first+15,14),((first+last)/2,8),(last-12,3),(last-10,0),(last+10,0),(last+22,5),(last+38,11),(last+49,25)]
        case 124...148:
            let positions = ankles(number)
            let first = abs(positions[0])
            let last = positions[1]
            points = [(first-31,14),(first-17,5),(first-11,0),(first+8,0),(first+11,4),(last-8,0),(last+10,0),(last+17,4),(last+32,17)]
        default:
            points = [(0,1),(240,1)]
        }
        let clip = CGMutablePath()
        clip.move(to:CGPoint(x:0,y:320))
        clip.addLine(to:CGPoint(x:0,y:points[0].1))
        var previous = CGPoint(x:0,y:points[0].1)
        for point in points {
            let current = CGPoint(x:point.0,y:point.1)
            clip.addQuadCurve(to:CGPoint(x:(previous.x+current.x)/2,y:(previous.y+current.y)/2),control:previous)
            previous = current
        }
        clip.addLine(to:previous)
        clip.addLine(to:CGPoint(x:240,y:previous.y))
        clip.addLine(to:CGPoint(x:240,y:320))
        clip.closeSubpath()
        return clip
    }

    func finishEdges(_ canvas: CGContext, _ number: Int) {
        if (69...71).contains(number) {
            let heel = [197,205,210][number-69]
            canvas.draw(kick,in:CGRect(x:heel+5,y:0,width:32,height:20))
        }
        func addHand(_ height: CGFloat,_ angle: CGFloat, _ reach: CGFloat, down: Bool = false) {
            canvas.saveGState()
            canvas.translateBy(x:2,y:320-height)
            canvas.rotate(by:angle)
            let hand = down ? lowered : fingers
            let width = CGFloat(hand.width)*reach
            let height = CGFloat(hand.height)*reach
            canvas.draw(hand,in:CGRect(x:-width,y:-height*0.42,width:width,height:height))
            canvas.restoreGState()
        }
        switch number {
        case 141...149:
            let heights: [CGFloat] = [47,43,55,58,59,66,85,100,125]
            let angles: [CGFloat] = [0,0,0,0,0,0.1,0.27,0.47,0.72]
            addHand(heights[number-141],angles[number-141],0.92)
            let rightHeights: [CGFloat] = [67,70,71,0,0,0,86,97,127]
            if rightHeights[number-141] > 0 {
                canvas.saveGState()
                canvas.translateBy(x:234,y:320-rightHeights[number-141])
                if number >= 147 { canvas.rotate(by:-0.16*CGFloat(number-146)) }
                canvas.draw(palm,in:CGRect(x:0,y:-9,width:19,height:20))
                canvas.restoreGState()
            }
        case 150: addHand(162,-0.45,0.8,down:true)
        case 151: addHand(189,-0.18,0.68,down:true)
        default: break
        }
        let leftEnds = [67:(122,139),73:(167,181),91:(123,134),92:(157,164)]
        let rightEnds = [90:(109,123),91:(127,148),92:(162,170)]
        canvas.setFillColor(red:0.29,green:0.205,blue:0.15,alpha:1)
        if let (top,bottom) = leftEnds[number] {
            canvas.fillEllipse(in:CGRect(x:-4,y:320-bottom,width:10,height:bottom-top))
        }
        if let (top,bottom) = rightEnds[number] {
            canvas.fillEllipse(in:CGRect(x:235,y:320-bottom,width:8,height:bottom-top))
        }
    }

    func render(_ number: Int, frame: CGImage, mask: CGImage) throws -> NSImage {
        guard let canvas = CGContext(data:nil,width:192,height:208,bitsPerComponent:8,bytesPerRow:768,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)
        else { throw CocoaError(.fileReadCorruptFile) }
        canvas.interpolationQuality = .high
        let phase = min(1,max(0,CGFloat(number-46)/11))
        let scale = 0.657 - 0.037*phase*phase*(3-2*phase)
        let floor: CGFloat = 16
        let origin = 91 - 120*scale
        let rect = CGRect(x:origin,y:floor,width:240*scale,height:320*scale)
        let contacts = ankles(number)
        for contact in contacts {
            let center = origin + CGFloat(abs(contact))*scale
            let pad = contact < 0 ? left : right
            let offset: CGFloat = contact < 0 ? 18 : 12
            canvas.saveGState()
            canvas.beginPath()
            canvas.move(to:CGPoint(x:center-5,y:19))
            canvas.addLine(to:CGPoint(x:center+5,y:19))
            canvas.addLine(to:CGPoint(x:center+7,y:15))
            canvas.addLine(to:CGPoint(x:center+18,y:9))
            canvas.addLine(to:CGPoint(x:center+18,y:5))
            canvas.addLine(to:CGPoint(x:center-18,y:5))
            canvas.addLine(to:CGPoint(x:center-18,y:9))
            canvas.addLine(to:CGPoint(x:center-7,y:15))
            canvas.closePath()
            canvas.clip()
            canvas.draw(pad,in:CGRect(x:center-offset,y:3,width:30,height:19))
            canvas.restoreGState()
        }
        canvas.setBlendMode(.sourceAtop)
        canvas.setFillColor(red:0.09,green:0.055,blue:0.03,alpha:0.36)
        canvas.fill(CGRect(origin:.zero,size:size))
        canvas.setBlendMode(.normal)
        canvas.saveGState()
        canvas.translateBy(x:origin,y:floor)
        canvas.scaleBy(x:scale,y:scale)
        finishEdges(canvas,number)
        canvas.addPath(hem(number))
        canvas.clip()
        canvas.scaleBy(x:1/scale,y:1/scale)
        canvas.translateBy(x:-origin,y:-floor)
        canvas.clip(to:rect,mask:mask)
        canvas.draw(frame,in:rect)
        canvas.restoreGState()
        guard let rendered = canvas.makeImage() else { throw CocoaError(.fileReadCorruptFile) }
        return NSImage(cgImage:rendered,size:size)
    }

}

extension Pet {
    func loadDance(_ resources: URL) throws {
        let path = resources.appendingPathComponent("dance.gif")
        guard let source = CGImageSourceCreateWithURL(path as CFURL,nil),
              CGImageSourceGetCount(source) == 167,
              let idle = pictures["idle/00.png"] else { throw CocoaError(.fileReadCorruptFile) }
        let stage = try DanceStage(idle,source,resources)
        var files = [String]()
        var delays = [Int]()
        for number in 0..<CGImageSourceGetCount(source) {
            try autoreleasepool {
                let key = "dance-masks/" + String(number) + ".png"
                let maskPath = resources.appendingPathComponent(key)
                guard let maskSource = CGImageSourceCreateWithURL(maskPath as CFURL,nil),
                      let mask = CGImageSourceCreateImageAtIndex(maskSource,0,nil),
                      let frame = CGImageSourceCreateImageAtIndex(source,number,nil),
                      frame.width == 240,frame.height == 320,mask.width == frame.width,mask.height == frame.height,
                      let properties = CGImageSourceCopyPropertiesAtIndex(source,number,nil) as? [CFString:Any],
                      let gif = properties[kCGImagePropertyGIFDictionary] as? [CFString:Any],
                      let delay = (gif[kCGImagePropertyGIFUnclampedDelayTime] ?? gif[kCGImagePropertyGIFDelayTime]) as? Double
                else { throw CocoaError(.fileReadCorruptFile) }
                pictures[key] = try stage.render(number,frame:frame,mask:mask)
                files.append(key)
                delays.append(Int((delay*1000).rounded()))
            }
        }
        clips["dance"] = Clip(files:files,delays:delays)
    }
}
