#!/usr/bin/swift
import AppKit
import Foundation

struct ImageStats {
    let stddev: Double
    let meanLuminance: Double
}

func stats(for url: URL) -> ImageStats? {
    guard let image = NSImage(contentsOf: url),
          let rep = image.representations.first as? NSBitmapImageRep ?? image.bestRepresentation(for: NSRect(x: 0, y: 0, width: image.size.width, height: image.size.height), context: nil, hints: nil) as? NSBitmapImageRep else {
        return nil
    }
    guard let data = rep.bitmapData else { return nil }
    let w = rep.pixelsWide
    let h = rep.pixelsHigh
    let bpp = rep.bitsPerPixel / 8
    guard bpp >= 3, w > 0, h > 0 else { return nil }

    var sum = 0.0
    var sumSq = 0.0
    let count = w * h
    let stride = rep.bytesPerRow

    for y in 0 ..< h {
        let row = y * stride
        for x in 0 ..< w {
            let offset = row + x * bpp
            let r = Double(data[offset])
            let g = Double(data[offset + 1])
            let b = Double(data[offset + 2])
            let lum = 0.299 * r + 0.587 * g + 0.114 * b
            sum += lum
            sumSq += lum * lum
        }
    }

    let mean = sum / Double(count)
    let variance = max(0, sumSq / Double(count) - mean * mean)
    return ImageStats(stddev: sqrt(variance), meanLuminance: mean)
}

let minStddev = 12.0
let darkMaxLuminance = 110.0
let lightMinLuminance = 130.0

guard CommandLine.arguments.count >= 2 else {
    fputs("usage: validate-ui-screenshots.swift <directory>\n", stderr)
    exit(2)
}

let dir = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let files = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil))?
    .filter { $0.pathExtension.lowercased() == "png" }
    .sorted { $0.lastPathComponent < $1.lastPathComponent } ?? []

guard !files.isEmpty else {
    fputs("no PNG files in \(dir.path)\n", stderr)
    exit(1)
}

var failures: [String] = []

for file in files {
    let name = file.lastPathComponent
    guard let s = stats(for: file) else {
        failures.append("\(name): could not read pixels")
        continue
    }
  print(String(format: "%@: stddev=%.2f mean_lum=%.2f", name, s.stddev, s.meanLuminance))

    if s.stddev < minStddev {
        failures.append("\(name): near-uniform image (stddev \(String(format: "%.2f", s.stddev)) < \(minStddev))")
    }
    if name.contains("-dark") && s.meanLuminance > darkMaxLuminance {
        failures.append("\(name): not dark enough (mean lum \(String(format: "%.2f", s.meanLuminance)) > \(darkMaxLuminance))")
    }
    if name.contains("-light") && s.meanLuminance < lightMinLuminance {
        failures.append("\(name): not light enough (mean lum \(String(format: "%.2f", s.meanLuminance)) < \(lightMinLuminance))")
    }
}

if !failures.isEmpty {
    for f in failures {
        fputs("FAIL: \(f)\n", stderr)
    }
    exit(1)
}

print("validated \(files.count) screenshots")
exit(0)