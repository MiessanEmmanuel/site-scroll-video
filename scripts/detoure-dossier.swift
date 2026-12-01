// Détoure toutes les images PNG d'un dossier (Vision). Usage : swift detoure-dossier.swift dossier_png/ dossier_sortie/
import Foundation
import Vision
import CoreImage
let a = CommandLine.arguments
let inDir = URL(fileURLWithPath: a[1]), outDir = URL(fileURLWithPath: a[2])
try? FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)
let files = try FileManager.default.contentsOfDirectory(at: inDir, includingPropertiesForKeys: nil).filter { $0.pathExtension == "png" }.sorted { $0.lastPathComponent < $1.lastPathComponent }
let ctx = CIContext()
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
var fail = 0
for f in files {
  autoreleasepool {
    guard let ci = CIImage(contentsOf: f) else { fail += 1; return }
    let h = VNImageRequestHandler(ciImage: ci)
    let r = VNGenerateForegroundInstanceMaskRequest()
    do {
      try h.perform([r])
      guard let res = r.results?.first else { fail += 1; print("nosubject \(f.lastPathComponent)"); return }
      let buf = try res.generateMaskedImage(ofInstances: res.allInstances, from: h, croppedToInstancesExtent: false)
      try ctx.writePNGRepresentation(of: CIImage(cvPixelBuffer: buf), to: outDir.appendingPathComponent(f.lastPathComponent), format: .RGBA8, colorSpace: cs)
    } catch { fail += 1; print("err \(f.lastPathComponent)") }
  }
}
print("done \(files.count) fail \(fail)")
