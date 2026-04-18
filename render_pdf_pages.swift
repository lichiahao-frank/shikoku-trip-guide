import AppKit
import Foundation
import PDFKit

if CommandLine.arguments.count < 3 {
    fputs("Usage: render_pdf_pages.swift <pdf-path> <output-dir>\n", stderr)
    exit(1)
}

let pdfURL = URL(fileURLWithPath: CommandLine.arguments[1])
let outputDir = URL(fileURLWithPath: CommandLine.arguments[2], isDirectory: true)

try FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)

guard let document = PDFDocument(url: pdfURL) else {
    fputs("Failed to open PDF.\n", stderr)
    exit(1)
}

for index in 0..<document.pageCount {
    guard let page = document.page(at: index) else { continue }
    let bounds = page.bounds(for: .mediaBox)
    let image = page.thumbnail(
        of: CGSize(width: bounds.width * 2, height: bounds.height * 2),
        for: .mediaBox
    )

    guard
        let tiffData = image.tiffRepresentation,
        let rep = NSBitmapImageRep(data: tiffData),
        let pngData = rep.representation(using: .png, properties: [:])
    else {
        fputs("Failed to render page \(index + 1).\n", stderr)
        continue
    }

    let filename = String(format: "page-%02d.png", index + 1)
    let outputURL = outputDir.appendingPathComponent(filename)
    try pngData.write(to: outputURL)
    print(outputURL.path)
}
