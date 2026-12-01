// Détourage propre d'une image fixe, sans halo. Usage : swift masque.swift entree.png sortie.png [resserrage_px=1.5]
import Foundation
import Vision
import CoreImage
let a = CommandLine.arguments
let src = CIImage(contentsOf: URL(fileURLWithPath: a[1]))!
let blanc = CIImage(color: .white).cropped(to: src.extent)
let surBlanc = src.composited(over: blanc)
let req = VNGenerateForegroundInstanceMaskRequest()
let h = VNImageRequestHandler(ciImage: surBlanc)
try h.perform([req])
guard let r = req.results?.first else { print("no subject"); exit(1) }
print("instances", r.allInstances.count)
let m = try r.generateScaledMaskForImage(forInstances: r.allInstances, from: h)
var mask = CIImage(cvPixelBuffer: m)
// resserre un peu le bord pour enlever le halo
let serre = Double(a.count > 3 ? a[3] : "1.5")!
mask = mask.applyingFilter("CIMorphologyMinimum", parameters: ["inputRadius": serre]).applyingGaussianBlur(sigma: 0.8).cropped(to: src.extent)
let out = src.applyingFilter("CIBlendWithMask", parameters: ["inputBackgroundImage": CIImage(color: .clear).cropped(to: src.extent), "inputMaskImage": mask])
try CIContext().writePNGRepresentation(of: out, to: URL(fileURLWithPath: a[2]), format: .RGBA8, colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!)
print("ok", out.extent)
