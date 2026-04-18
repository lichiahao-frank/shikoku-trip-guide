import Foundation
import PDFKit
import Vision

if CommandLine.arguments.count < 2 {
    fputs("Usage: ocr_pdf.swift <pdf-path>\n", stderr)
    exit(1)
}

let url = URL(fileURLWithPath: CommandLine.arguments[1])
guard let document = PDFDocument(url: url) else {
    fputs("Failed to open PDF.\n", stderr)
    exit(1)
}

print("PAGES\t\(document.pageCount)")

for index in 0..<document.pageCount {
    guard let page = document.page(at: index) else { continue }
    let bounds = page.bounds(for: .mediaBox)
    let image = page.thumbnail(
        of: CGSize(width: bounds.width * 2.5, height: bounds.height * 2.5),
        for: .mediaBox
    )

    guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        print("PAGE\t\(index + 1)\tNO_IMAGE")
        continue
    }

    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = true
    request.recognitionLanguages = ["zh-Hant", "ja-JP", "en-US"]

    let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
    do {
        try handler.perform([request])
        print("PAGE\t\(index + 1)")
        let lines = (request.results ?? []).compactMap { observation in
            observation.topCandidates(1).first?.string
        }
        print(lines.joined(separator: "\n"))
        print("END_PAGE\t\(index + 1)")
    } catch {
        print("PAGE\t\(index + 1)\tERROR\t\(error.localizedDescription)")
    }
}
