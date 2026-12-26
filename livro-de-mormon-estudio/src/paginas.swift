// Desenha o atlas das páginas impressas: 4 x 2 ladrilhos de 2048 x 3072 (uma página de 13 x 19,5 cm cada).
//   0 folha de rosto   1 texto   2 texto   3 Néfi (abertura de 1 Néfi)
//   4 capítulo 1       5 capa (branco = dourado)   6 lombada (branco = dourado)   7 em branco
// Uso: swift paginas.swift <nefi.png> <versiculo.txt> <saída.rgba> <prévia.png>
// O texto corrido das páginas comuns é de faz de conta (traços, ilegível de propósito); só o versículo 1
// é texto de verdade, citado da fonte anotada no README.
import Foundation
import CoreGraphics
import CoreText
import ImageIO

let TW = 2048, TH = 3072, COLS = 4, ROWS = 2
let W = TW * COLS, H = TH * ROWS
let pw = 13.0, ph = 19.5
let esc = CGFloat(Double(TW) / pw)          // pixels por centímetro
let args = CommandLine.arguments
let rgb = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4, space: rgb,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
let tinta = CGColor(srgbRed: 0.11, green: 0.10, blue: 0.09, alpha: 1)
let branco = CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1)
func cm(_ v: Double) -> CGFloat { CGFloat(v) * esc }

func ladrilho(_ i: Int, fundo: CGFloat, _ desenha: () -> Void) {
  ctx.saveGState()
  ctx.translateBy(x: CGFloat((i % COLS) * TW), y: CGFloat(H - (i / COLS + 1) * TH))
  ctx.clip(to: CGRect(x: 0, y: 0, width: TW, height: TH))
  ctx.setFillColor(red: fundo, green: fundo, blue: fundo, alpha: 1)
  ctx.fill(CGRect(x: 0, y: 0, width: TW, height: TH))
  desenha()
  ctx.restoreGState()
}
func fonte(_ nome: String, _ tamanho: Double) -> CTFont { CTFontCreateWithName(nome as CFString, cm(tamanho), nil) }
func linha(_ s: String, _ f: CTFont, _ cor: CGColor, entre: Double = 0) -> CTLine {
  let a: [NSAttributedString.Key: Any] = [
    NSAttributedString.Key(kCTFontAttributeName as String): f,
    NSAttributedString.Key(kCTForegroundColorAttributeName as String): cor,
    NSAttributedString.Key(kCTKernAttributeName as String): cm(entre),
  ]
  return CTLineCreateWithAttributedString(NSAttributedString(string: s, attributes: a))
}
// Linha centrada em x (cm), com a linha de base em y (cm, a partir do pé da página). Encolhe se passar de `max`.
func centro(_ s: String, _ nome: String, _ tamanho: Double, x: Double = pw / 2, y: Double, cor: CGColor = tinta, entre: Double = 0, max: Double = 10.6) {
  var t = tamanho
  var l = linha(s, fonte(nome, t), cor, entre: entre)
  var larg = CTLineGetBoundsWithOptions(l, .useGlyphPathBounds).width - cm(entre)
  if larg > cm(max) { t *= Double(cm(max) / larg); l = linha(s, fonte(nome, t), cor, entre: entre); larg = CTLineGetBoundsWithOptions(l, .useGlyphPathBounds).width - cm(entre) }
  let b = CTLineGetBoundsWithOptions(l, .useGlyphPathBounds)
  ctx.textMatrix = .identity
  ctx.textPosition = CGPoint(x: cm(x) - b.minX - larg / 2, y: cm(y))
  CTLineDraw(l, ctx)
}
func regua(x0: Double, x1: Double, y: Double, esp: Double, cor: CGColor = tinta) {
  ctx.setFillColor(cor)
  ctx.fill(CGRect(x: cm(x0), y: cm(y) - cm(esp) / 2, width: cm(x1 - x0), height: cm(esp)))
}
func losango(x: Double, y: Double, r: Double, cor: CGColor = tinta) {
  ctx.setFillColor(cor)
  ctx.move(to: CGPoint(x: cm(x - r), y: cm(y))); ctx.addLine(to: CGPoint(x: cm(x), y: cm(y + r)))
  ctx.addLine(to: CGPoint(x: cm(x + r), y: cm(y))); ctx.addLine(to: CGPoint(x: cm(x), y: cm(y - r)))
  ctx.closePath(); ctx.fillPath()
}
func enfeite(y: Double, meia: Double, cor: CGColor = tinta) {
  regua(x0: pw / 2 - meia, x1: pw / 2 - 0.28, y: y, esp: 0.022, cor: cor)
  regua(x0: pw / 2 + 0.28, x1: pw / 2 + meia, y: y, esp: 0.022, cor: cor)
  losango(x: pw / 2, y: y, r: 0.13, cor: cor)
}
// Gerador fixo: as páginas saem sempre iguais.
var semente: UInt64 = 20261223
func sorte() -> Double {
  semente = semente &* 6364136223846793005 &+ 1442695040888963407
  return Double((semente >> 33) & 0xFFFFFF) / Double(0x1000000)
}
// Texto corrido de faz de conta: traços do tamanho de letras, com hastes para cima e para baixo, em linhas
// justificadas e separadas em versículos. De longe parece texto; de perto não diz nada, de propósito.
func barras(x0: Double, x1: Double, topo: Double, pe: Double, passo: Double = 0.36, alt: Double = 0.125) {
  ctx.setFillColor(CGColor(srgbRed: 0.15, green: 0.14, blue: 0.13, alpha: 0.74))
  func palavra(_ x: Double, _ y: Double, _ w: Double) {
    var a = x
    while a < x + w - 0.03 {
      let l = min(0.045 + sorte() * 0.04, x + w - a)
      let r = sorte()
      let sobe = r < 0.22 ? 0.075 : 0.0, desce = r > 0.88 ? 0.06 : 0.0
      ctx.fill(CGRect(x: cm(a), y: cm(y - desce), width: cm(l), height: cm(alt + sobe + desce)))
      a += l + 0.026
    }
  }
  var y = topo
  var resto = Int(2 + sorte() * 5)
  while y > pe {
    let fimDoVersiculo = resto == 0
    var x = x0 + (resto < 0 ? 0.42 : 0)
    if resto < 0 { palavra(x0 + 0.06, y, 0.2) }
    let limite = fimDoVersiculo ? x0 + (x1 - x0) * (0.35 + 0.5 * sorte()) : x1
    while x < limite - 0.25 {
      var w = 0.2 + sorte() * sorte() * 1.1
      if x + w > limite { w = limite - x }
      if w > 0.12 { palavra(x, y, w) }
      x += w + 0.13
    }
    if fimDoVersiculo { resto = -1 } else if resto < 0 { resto = Int(2 + sorte() * 5) } else { resto -= 1 }
    y -= passo
  }
}
func cabecalho(_ titulo: String, numero: String, impar: Bool) {
  centro(titulo, "Baskerville", 0.30, y: 18.25, entre: 0.06)
  let f = fonte("Baskerville", 0.30)
  let l = linha(numero, f, tinta)
  let b = CTLineGetBoundsWithOptions(l, .useGlyphPathBounds)
  ctx.textMatrix = .identity
  ctx.textPosition = CGPoint(x: impar ? cm(pw - 1.25) - b.width : cm(1.25), y: cm(18.25))
  CTLineDraw(l, ctx)
  regua(x0: 1.25, x1: pw - 1.25, y: 18.02, esp: 0.016)
}
func colunas(topo: Double, pe: Double = 1.5) {
  barras(x0: 1.25, x1: 6.25, topo: topo, pe: pe)
  barras(x0: 6.75, x1: pw - 1.25, topo: topo, pe: pe)
  regua(x0: pw / 2 - 0.006, x1: pw / 2 + 0.006, y: 0, esp: 0)   // sem fio entre as colunas
}

// 0: folha de rosto
ladrilho(0, fundo: 1) {
  centro("O LIVRO DE", "Baskerville", 0.62, y: 13.2, entre: 0.16)
  centro("MÓRMON", "Baskerville-SemiBold", 1.95, y: 11.05, entre: 0.10)
  enfeite(y: 10.1, meia: 2.4)
  centro("OUTRO TESTAMENTO", "Baskerville", 0.46, y: 9.05, entre: 0.12)
  centro("DE JESUS CRISTO", "Baskerville", 0.46, y: 8.25, entre: 0.12)
}
// 1 e 2: páginas de texto
ladrilho(1, fundo: 1) { cabecalho("O LIVRO DE MÓRMON", numero: "x", impar: true); colunas(topo: 17.3) }
ladrilho(2, fundo: 1) { cabecalho("O LIVRO DE MÓRMON", numero: "xi", impar: false); colunas(topo: 17.3) }
// 3: abertura de 1 Néfi, com o Néfi no traço do Flovatar
ladrilho(3, fundo: 1) {
  let quadro = CGRect(x: cm(2.2), y: cm(7.2), width: cm(8.6), height: cm(10.2))
  ctx.setFillColor(CGColor(srgbRed: 0.93, green: 0.88, blue: 0.75, alpha: 1))
  ctx.addPath(CGPath(roundedRect: quadro, cornerWidth: cm(0.35), cornerHeight: cm(0.35), transform: nil)); ctx.fillPath()
  ctx.setStrokeColor(tinta); ctx.setLineWidth(cm(0.03))
  ctx.addPath(CGPath(roundedRect: quadro.insetBy(dx: cm(0.16), dy: cm(0.16)), cornerWidth: cm(0.24), cornerHeight: cm(0.24), transform: nil)); ctx.strokePath()
  if let fonteImg = CGImageSourceCreateWithURL(URL(fileURLWithPath: args[1]) as CFURL, nil),
     let img = CGImageSourceCreateImageAtIndex(fonteImg, 0, nil) {
    let alt = 8.9, larg = alt * Double(img.width) / Double(img.height)
    ctx.interpolationQuality = .high
    ctx.draw(img, in: CGRect(x: cm(pw / 2 - larg / 2), y: cm(7.75), width: cm(larg), height: cm(alt)))
  } else { fatalError("não abri a figura do Néfi") }
  centro("PRIMEIRO LIVRO DE", "Baskerville", 0.50, y: 5.75, entre: 0.14)
  centro("NÉFI", "Baskerville-SemiBold", 1.55, y: 3.95, entre: 0.16)
  enfeite(y: 3.2, meia: 2.0)
  centro("SEU GOVERNO E MINISTÉRIO", "Baskerville-Italic", 0.36, y: 2.45, entre: 0.05)
}
// 4: capítulo 1: só o versículo 1, de verdade, em corpo grande
ladrilho(4, fundo: 1) {
  cabecalho("1 NÉFI 1", numero: "1", impar: true)
  centro("CAPÍTULO 1", "Baskerville", 0.60, y: 16.55, entre: 0.16)
  enfeite(y: 15.9, meia: 1.7)
  let verso = try! String(contentsOfFile: args[2], encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines)
  var alinh = CTTextAlignment.justified
  var entrelinha = cm(0.99)
  let par: CTParagraphStyle = withUnsafePointer(to: &alinh) { pa in
    withUnsafePointer(to: &entrelinha) { pe in
      let estilo = [
        CTParagraphStyleSetting(spec: .alignment, valueSize: MemoryLayout<CTTextAlignment>.size, value: pa),
        CTParagraphStyleSetting(spec: .minimumLineHeight, valueSize: MemoryLayout<CGFloat>.size, value: pe),
        CTParagraphStyleSetting(spec: .maximumLineHeight, valueSize: MemoryLayout<CGFloat>.size, value: pe),
      ]
      return CTParagraphStyleCreate(estilo, estilo.count)
    }
  }
  let texto = NSMutableAttributedString(string: "1 " + verso, attributes: [
    NSAttributedString.Key(kCTFontAttributeName as String): fonte("Baskerville", 0.67),
    NSAttributedString.Key(kCTForegroundColorAttributeName as String): tinta,
    NSAttributedString.Key(kCTParagraphStyleAttributeName as String): par,
  ])
  texto.addAttribute(NSAttributedString.Key(kCTFontAttributeName as String), value: fonte("Baskerville-SemiBold", 0.67), range: NSRange(location: 0, length: 1))
  let caixa = CGRect(x: cm(1.3), y: cm(2.6), width: cm(pw - 2.6), height: cm(12.6))
  let quadro = CTFramesetterCreateFrame(CTFramesetterCreateWithAttributedString(texto), CFRange(location: 0, length: 0), CGPath(rect: caixa, transform: nil), nil)
  precondition(CTFrameGetVisibleStringRange(quadro).length == texto.length, "o versículo não coube na caixa")
  ctx.textMatrix = .identity
  CTFrameDraw(quadro, ctx)
  let linhas = CTFrameGetLines(quadro) as! [CTLine]
  var origens = [CGPoint](repeating: .zero, count: linhas.count)
  CTFrameGetLineOrigins(quadro, CFRange(location: 0, length: 0), &origens)
  let fim = Double((caixa.minY + origens.last!.y) / esc)       // linha de base da última linha, em cm
  FileHandle.standardError.write("versículo 1: \(linhas.count) linhas, última em \(fim) cm\n".data(using: .utf8)!)
  enfeite(y: fim - 1.0, meia: 1.7)
}
// 5: capa (branco = dourado)
ladrilho(5, fundo: 0) {
  ctx.setStrokeColor(branco)
  ctx.setLineWidth(cm(0.055)); ctx.stroke(CGRect(x: cm(0.85), y: cm(0.85), width: cm(pw - 1.7), height: cm(ph - 1.7)))
  ctx.setLineWidth(cm(0.02)); ctx.stroke(CGRect(x: cm(1.02), y: cm(1.02), width: cm(pw - 2.04), height: cm(ph - 2.04)))
  centro("O LIVRO DE", "Baskerville-SemiBold", 0.80, y: 13.55, cor: branco, entre: 0.20, max: 9.4)
  centro("MÓRMON", "Baskerville-SemiBold", 2.25, y: 10.95, cor: branco, entre: 0.12, max: 9.4)
  enfeite(y: 9.75, meia: 2.7, cor: branco)
  centro("OUTRO TESTAMENTO", "Baskerville-SemiBold", 0.50, y: 8.55, cor: branco, entre: 0.14, max: 9.4)
  centro("DE JESUS CRISTO", "Baskerville-SemiBold", 0.50, y: 7.7, cor: branco, entre: 0.14, max: 9.4)
}
// 6: lombada (branco = dourado). Faixa de 3,06 cm à esquerda do ladrilho; lê-se de cima para baixo.
ladrilho(6, fundo: 0) {
  let l = linha("O LIVRO DE MÓRMON", fonte("Baskerville-SemiBold", 0.74), branco, entre: 0.10)
  let b = CTLineGetBoundsWithOptions(l, .useGlyphPathBounds)
  ctx.saveGState()
  ctx.translateBy(x: cm(1.42), y: cm(ph / 2))      // altura do meio do título na lombada: 1,42 cm
  ctx.rotate(by: -.pi / 2)
  ctx.textMatrix = .identity
  ctx.textPosition = CGPoint(x: -b.midX, y: -b.midY)
  CTLineDraw(l, ctx)
  ctx.restoreGState()
  ctx.setFillColor(branco)
  for y in [1.5, 1.72, ph - 1.5, ph - 1.72] { ctx.fill(CGRect(x: 0, y: cm(y), width: cm(3.06), height: cm(0.05))) }
}
ladrilho(7, fundo: 1) {}

let dados = Data(bytesNoCopy: ctx.data!, count: W * H * 4, deallocator: .none)
try! dados.write(to: URL(fileURLWithPath: args[3]))
// Prévia reduzida, para conferir a olho.
let pv = CGContext(data: nil, width: W / 4, height: H / 4, bitsPerComponent: 8, bytesPerRow: 0, space: rgb, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
pv.interpolationQuality = .high
pv.draw(ctx.makeImage()!, in: CGRect(x: 0, y: 0, width: W / 4, height: H / 4))
let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: args[4]) as CFURL, "public.png" as CFString, 1, nil)!
CGImageDestinationAddImage(dest, pv.makeImage()!, nil)
precondition(CGImageDestinationFinalize(dest))
