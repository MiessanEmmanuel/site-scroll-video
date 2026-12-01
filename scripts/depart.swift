// Fabrique l'image de DÉBUT d'une vidéo (1920×1080) : l'objet détouré posé sur la couleur de la page,
// à la même taille et la même place qu'à l'écran, pour que le passage ne se voie pas.
// Usage : swift depart.swift objet.png debut.png [largeur_objet=0.46] [centre_y_px=450] [fond=F2EBDF]
// Noter ensuite dans le code : OBJ = { x: 960, y: centre_y, w: 1920 * largeur_objet }.
import Foundation
import CoreImage
let a = CommandLine.arguments
func couleur(_ h: String) -> CIColor { let v = Int(h, radix: 16)!; return CIColor(red: CGFloat((v >> 16) & 255) / 255, green: CGFloat((v >> 8) & 255) / 255, blue: CGFloat(v & 255) / 255) }
let objet = CIImage(contentsOf: URL(fileURLWithPath: a[1]))!
let W: CGFloat = 1920, H: CGFloat = 1080
let part = CGFloat(Double(a.count > 3 ? a[3] : "0.46")!), cy = CGFloat(Double(a.count > 4 ? a[4] : "450")!)
let fond = CIImage(color: couleur(a.count > 5 ? a[5] : "F2EBDF")).cropped(to: CGRect(x: 0, y: 0, width: W, height: H))
let s = (W * part) / objet.extent.width
let p = objet.transformed(by: CGAffineTransform(scaleX: s, y: s))
let x = W / 2 - p.extent.width / 2, y = H - cy - p.extent.height / 2
let out = p.transformed(by: CGAffineTransform(translationX: x, y: y)).composited(over: fond)
try CIContext().writePNGRepresentation(of: out, to: URL(fileURLWithPath: a[2]), format: .RGBA8, colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!)
print("OBJ = { x: 960, y: \(Int(cy)), w: \(Int(W * part)) }")
