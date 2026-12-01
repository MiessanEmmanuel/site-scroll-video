// Contrôle d'un détourage : l'image posée sur fond foncé (à gauche) et sur le fond de la page (à droite).
// Usage : swift apercu.swift image.png apercu.jpg [fond_fonce=1B1511] [fond_page=F2EBDF]
import Foundation
import CoreImage
let a = CommandLine.arguments
func couleur(_ h: String) -> CIColor { let v = Int(h, radix: 16)!; return CIColor(red: CGFloat((v >> 16) & 255) / 255, green: CGFloat((v >> 8) & 255) / 255, blue: CGFloat(v & 255) / 255) }
let img = CIImage(contentsOf: URL(fileURLWithPath: a[1]))!
let e = img.extent
let fonce = CIImage(color: couleur(a.count > 3 ? a[3] : "1B1511")).cropped(to: e)
let page = CIImage(color: couleur(a.count > 4 ? a[4] : "F2EBDF")).cropped(to: e)
let g = img.composited(over: fonce)
let d = img.composited(over: page).transformed(by: CGAffineTransform(translationX: e.width, y: 0))
try CIContext().writeJPEGRepresentation(of: d.composited(over: g), to: URL(fileURLWithPath: a[2]), colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, options: [:])
