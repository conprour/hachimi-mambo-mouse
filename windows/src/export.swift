// Appended to the shared Mac renderer at build time.
let app = NSApplication.shared
let pet = try Pet(resources: URL(fileURLWithPath: CommandLine.arguments[1]))
let output = URL(fileURLWithPath: CommandLine.arguments[2], isDirectory: true)
let keys = pet.pictures.keys.sorted()
var pngData = Data()
var header = """
// Derived from the Mac 5.1 renderer. All delays are in milliseconds.
typedef struct { int offset, length, count, bridge[3]; } Picture;
typedef struct { int frame, delay; } Step;
typedef struct { int count; const Step *steps; } Clip;
static const Picture pictures[] = {

"""
for key in keys {
    try autoreleasepool {
        let image = pet.pictures[key]!.cgImage(forProposedRect:nil,context:nil,hints:nil)!
        let png = NSMutableData()
        let dest = CGImageDestinationCreateWithData(png,"public.png" as CFString,1,nil)!
        CGImageDestinationAddImage(dest,image,nil)
        guard CGImageDestinationFinalize(dest) else { throw CocoaError(.fileWriteUnknown) }
        var bridge = (pet.exits[key] ?? []).map { keys.firstIndex(of:$0)! }
        precondition(bridge.count <= 3)
        let count = bridge.count
        bridge += Array(repeating:0,count:3-count)
        header += "    {\(pngData.count), \(png.length), \(count), {\(bridge[0]), \(bridge[1]), \(bridge[2])}}, // \(key)\n"
        pngData.append(png as Data)
        if key == pet.clips["originalIdle"]!.files.first! {
            try png.write(to:output.appendingPathComponent("idle.png"))
        }
    }
}
header += "};\n"
let names = ["originalIdle","originalSpeech","classicIdle","classicSpeech","dance",
             "running-left","running-right","waving","jumping","waiting","running","review","failed"]
let symbols = names.map { $0.uppercased().replacingOccurrences(of:"-",with:"_") }
header += "enum Action { " + symbols.joined(separator:", ") + ", ACTION_COUNT };\n"
var table = "static const Clip clips[] = {\n"
for (name,symbol) in zip(names,symbols) {
    let clip = pet.clips[name]!
    precondition(!clip.files.isEmpty && clip.files.count == clip.delays.count)
    header += "static const Step steps_\(symbol)[] = {\n"
    for (file,ms) in zip(clip.files,clip.delays) {
        precondition(ms > 0)
        header += "    {\(keys.firstIndex(of:file)!), \(ms)},\n"
    }
    header += "};\n"
    table += "    {\(clip.files.count), steps_\(symbol)},\n"
    print(name, clip.files.count, clip.duration)
}
try (header + table + "};\n").write(to:output.appendingPathComponent("frames.h"),atomically:true,encoding:.utf8)
try pngData.write(to:output.appendingPathComponent("frames.bin"))
print(keys.count, "sprites,", pngData.count, "bytes")
