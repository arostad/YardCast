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

struct IconCrop {
    let x: Int
    let yTop: Int
    let width: Int
    let height: Int
}

func iconCrop(in rep: NSBitmapImageRep, scale: Int) -> IconCrop {
    let frameW = 340 * scale
    let icon = 96 * scale
    let x = max(0, (frameW - icon) / 2)
    let w = min(icon, rep.pixelsWide - x)
    let h = min(icon, rep.pixelsHigh)
    let searchMaxY = min(rep.pixelsHigh, 200 * scale)
    var bestY = max(0, 28 * scale)
    var bestStd = 0.0
    for y in 0 ..< max(1, searchMaxY - h) {
        let candidate = IconCrop(x: x, yTop: y, width: w, height: h)
        guard let sigma = cropStddev(in: rep, crop: candidate) else { continue }
        if sigma > bestStd {
            bestStd = sigma
            bestY = y
        }
    }
    return IconCrop(x: x, yTop: bestY, width: w, height: h)
}

func rgbaAt(rep: NSBitmapImageRep, x: Int, yFromTop: Int) -> (r: Double, g: Double, b: Double)? {
    guard let data = rep.bitmapData else { return nil }
    let bpp = rep.bitsPerPixel / 8
    guard bpp >= 3, x >= 0, x < rep.pixelsWide, yFromTop >= 0, yFromTop < rep.pixelsHigh else { return nil }
    let row = rep.pixelsHigh - 1 - yFromTop
    let offset = row * rep.bytesPerRow + x * bpp
    return (Double(data[offset]), Double(data[offset + 1]), Double(data[offset + 2]))
}

func meanRGB(in rep: NSBitmapImageRep, crop: IconCrop) -> RGB? {
    guard crop.width > 0, crop.height > 0 else { return nil }
    var sumR = 0.0
    var sumG = 0.0
    var sumB = 0.0
    var count = 0
    for dy in 0 ..< crop.height {
        for dx in 0 ..< crop.width {
            guard let px = rgbaAt(rep: rep, x: crop.x + dx, yFromTop: crop.yTop + dy) else { continue }
            sumR += px.r
            sumG += px.g
            sumB += px.b
            count += 1
        }
    }
    guard count > 0 else { return nil }
    let n = Double(count)
    return RGB(r: sumR / n, g: sumG / n, b: sumB / n)
}

func cropStddev(in rep: NSBitmapImageRep, crop: IconCrop) -> Double? {
    guard crop.width > 0, crop.height > 0 else { return nil }
    var lums: [Double] = []
    for dy in 0 ..< crop.height {
        for dx in 0 ..< crop.width {
            guard let px = rgbaAt(rep: rep, x: crop.x + dx, yFromTop: crop.yTop + dy) else { continue }
            lums.append(0.299 * px.r + 0.587 * px.g + 0.114 * px.b)
        }
    }
    guard !lums.isEmpty else { return nil }
    let mean = lums.reduce(0, +) / Double(lums.count)
    let variance = lums.reduce(0) { $0 + ($1 - mean) * ($1 - mean) } / Double(lums.count)
    return sqrt(variance)
}

func validateAboutBrandIcon(name: String, screenshot: URL, repoRoot: URL) -> String? {
    guard name.hasPrefix("about-"), name.contains("@2x") else { return nil }
    let isDark = name.contains("-dark")
    guard let rep = bitmapRep(for: screenshot) else {
        return "\(name): could not load screenshot"
    }
    let scale = name.contains("@2x") ? 2 : 1
    let crop = iconCrop(for: rep.pixelsWide, pixelsHigh: rep.pixelsHigh, scale: scale)
    guard let rgb = meanRGB(in: rep, crop: crop) else {
        return "\(name): could not sample icon crop"
    }
    guard let cropSigma = cropStddev(in: rep, crop: crop) else {
        return "\(name): could not measure icon crop variation"
    }
    if cropSigma < 12 {
        return String(format: "%@: icon crop too flat (stddev %.1f)", name, cropSigma)
    }
    // macOS placeholder app icon is cool blue with a flat grid; YardCast art is warm (sunrise / night).
    if rgb.b > rgb.r + 20 && rgb.b > rgb.g + 5 {
        return String(format: "%@: icon crop looks like placeholder (mean RGB %.0f,%.0f,%.0f)", name, rgb.r, rgb.g, rgb.b)
    }
    if !isDark, rgb.r < rgb.b {
        return String(format: "%@: light About icon should use sunrise artwork (mean RGB %.0f,%.0f,%.0f)", name, rgb.r, rgb.g, rgb.b)
    }
    if isDark, rgb.b > rgb.r + 28 {
        return String(format: "%@: dark About icon should use night artwork (mean RGB %.0f,%.0f,%.0f)", name, rgb.r, rgb.g, rgb.b)
    }
    let refURL = repoRoot.appendingPathComponent(
        "YardCast/Assets.xcassets/AboutAppIcon.imageset/\(isDark ? "about-dark@2x.png" : "about-light@2x.png")"
    )
    guard FileManager.default.fileExists(atPath: refURL.path) else {
        return "\(name): missing reference artwork at \(refURL.path)"
    }
    print(String(format: "%@: icon crop RGB=%.0f,%.0f,%.0f stddev=%.1f", name, rgb.r, rgb.g, rgb.b, cropSigma))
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