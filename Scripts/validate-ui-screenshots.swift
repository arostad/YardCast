#!/usr/bin/swift
import AppKit
import Foundation

struct ImageStats {
    let stddev: Double
    let meanLuminance: Double
}

struct RGB {
    let r: Double
    let g: Double
    let b: Double
}

func bitmapRep(for url: URL) -> NSBitmapImageRep? {
    guard let image = NSImage(contentsOf: url) else { return nil }
    return image.representations.first as? NSBitmapImageRep
        ?? image.bestRepresentation(
            for: NSRect(x: 0, y: 0, width: image.size.width, height: image.size.height),
            context: nil,
            hints: nil
        ) as? NSBitmapImageRep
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

func iconCropRect(pixelsWide: Int, pixelsHigh: Int, scale: Int) -> (x: Int, y: Int, w: Int, h: Int) {
    let frameW = 340 * scale
    let padding = 28 * scale
    let icon = 96 * scale
    let x = max(0, (frameW - icon) / 2)
    let yTop = max(0, padding)
    let y = max(0, pixelsHigh - yTop - icon)
    let w = min(icon, pixelsWide - x)
    let h = min(icon, pixelsHigh - y)
    return (x, y, w, h)
}

func meanRGB(in rep: NSBitmapImageRep, rect: (x: Int, y: Int, w: Int, h: Int)) -> RGB? {
    guard let data = rep.bitmapData else { return nil }
    let bpp = rep.bitsPerPixel / 8
    guard bpp >= 3, rect.w > 0, rect.h > 0 else { return nil }
    var sumR = 0.0
    var sumG = 0.0
    var sumB = 0.0
    var count = 0
    let stride = rep.bytesPerRow
    for row in rect.y ..< min(rect.y + rect.h, rep.pixelsHigh) {
        for col in rect.x ..< min(rect.x + rect.w, rep.pixelsWide) {
            let offset = row * stride + col * bpp
            sumR += Double(data[offset])
            sumG += Double(data[offset + 1])
            sumB += Double(data[offset + 2])
            count += 1
        }
    }
    guard count > 0 else { return nil }
    let n = Double(count)
    return RGB(r: sumR / n, g: sumG / n, b: sumB / n)
}

func rmseReference(in rep: NSBitmapImageRep, rect: (x: Int, y: Int, w: Int, h: Int), reference: NSBitmapImageRep) -> Double? {
    guard let refData = reference.bitmapData, let data = rep.bitmapData else { return nil }
    let bpp = rep.bitsPerPixel / 8
    let refBpp = reference.bitsPerPixel / 8
    guard bpp >= 3, refBpp >= 3, rect.w > 0, rect.h > 0 else { return nil }
    var sumSq = 0.0
    var count = 0
    let stride = rep.bytesPerRow
    let refStride = reference.bytesPerRow
    let rw = reference.pixelsWide
    let rh = reference.pixelsHigh
    for row in 0 ..< rect.h {
        for col in 0 ..< rect.w {
            let srcRow = rect.y + row
            let srcCol = rect.x + col
            guard srcRow < rep.pixelsHigh, srcCol < rep.pixelsWide else { continue }
            let refRow = row * rh / rect.h
            let refCol = col * rw / rect.w
            let srcOffset = srcRow * stride + srcCol * bpp
            let refOffset = refRow * refStride + refCol * refBpp
            let dr = Double(data[srcOffset]) - Double(refData[refOffset])
            let dg = Double(data[srcOffset + 1]) - Double(refData[refOffset + 1])
            let db = Double(data[srcOffset + 2]) - Double(refData[refOffset + 2])
            sumSq += dr * dr + dg * dg + db * db
            count += 1
        }
    }
    guard count > 0 else { return nil }
    return sqrt(sumSq / (Double(count) * 3.0))
}

func validateAboutBrandIcon(name: String, screenshot: URL, repoRoot: URL) -> String? {
    guard name.hasPrefix("about-"), name.contains("@2x") else { return nil }
    let isDark = name.contains("-dark")
    let refFile = isDark ? "about-dark@2x.png" : "about-light@2x.png"
    let refURL = repoRoot
        .appendingPathComponent("YardCast/Assets.xcassets/AboutAppIcon.imageset/\(refFile)")
    guard let rep = bitmapRep(for: screenshot), let reference = bitmapRep(for: refURL) else {
        return "\(name): could not load screenshot or reference icon"
    }
    let scale = name.contains("@2x") ? 2 : 1
    let rect = iconCropRect(pixelsWide: rep.pixelsWide, pixelsHigh: rep.pixelsHigh, scale: scale)
    guard let cropStats = stats(for: screenshot) else { return "\(name): could not stats" }
    _ = cropStats
    guard let rgb = meanRGB(in: rep, rect: rect) else {
        return "\(name): could not sample icon crop"
    }
    // macOS placeholder app icon is cool blue with a flat grid; YardCast art is warm (sunrise / night).
    if rgb.b > rgb.r + 20, rgb.b > rgb.g + 5 {
        return String(format: "%@: icon crop looks like placeholder (mean RGB %.0f,%.0f,%.0f)", name, rgb.r, rgb.g, rgb.b)
    }
    if let rmse = rmseReference(in: rep, rect: rect, reference: reference), rmse > 48 {
        return String(format: "%@: icon crop does not match brand artwork (rmse %.1f > 48)", name, rmse)
    }
    print(String(format: "%@: icon crop RGB=%.0f,%.0f,%.0f", name, rgb.r, rgb.g, rgb.b))
    return nil
}

let minStddev = 12.0
let darkMaxLuminance = 110.0
let lightMinLuminance = 130.0

guard CommandLine.arguments.count >= 2 else {
    fputs("usage: validate-ui-screenshots.swift <directory>\n", stderr)
    exit(2)
}

let dir = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let repoRoot = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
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
    if let iconFailure = validateAboutBrandIcon(name: name, screenshot: file, repoRoot: repoRoot) {
        failures.append(iconFailure)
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