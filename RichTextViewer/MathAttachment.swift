//
//  MathAttachment.swift
//  RichTextViewer
//
//  Created by Mr. Newton on 25/11/2025.
//


import SwiftMath
import SwiftUI

class MathAttachment: NSTextAttachment {
  let latex: String

  init(latex: String) {
    self.latex = latex
    super.init(data: nil, ofType: nil)

    let image = MathAttachment.render(latex: latex)


    self.image = image
    self.bounds = CGRect(
      x: 0,
      y: -3,
      width: image.size.width,
      height: image.size.height
    )
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  private static func render(latex: String) -> UIImage {
    let mathLabel = MTMathUILabel()
    mathLabel.backgroundColor = .clear
    mathLabel.contentMode = .redraw
    mathLabel.isUserInteractionEnabled = false

    mathLabel.latex = latex
    mathLabel.fontSize = 18
    mathLabel.labelMode = .text
    mathLabel.textAlignment = .left
    mathLabel.textColor = .label

    
    var size = mathLabel.intrinsicContentSize
    if size.width <= 0 || size.height <= 0 {
      let maxSide: CGFloat = .greatestFiniteMagnitude
      size = mathLabel.sizeThatFits(CGSize(width: maxSide, height: maxSide))
    }

    guard size.width > 0, size.height > 0 else {
      return UIImage()
    }

    mathLabel.bounds = CGRect(origin: .zero, size: size)

    let format = UIGraphicsImageRendererFormat()
    format.scale = UIScreen.main.scale
    format.opaque = false

    let renderer = UIGraphicsImageRenderer(size: size, format: format)

    return renderer.image { ctx in
      let cg = ctx.cgContext

      // Flip the context vertically so the label isn't upside down
      cg.translateBy(x: 0, y: size.height)
      cg.scaleBy(x: 1, y: -1)

      mathLabel.layer.render(in: cg)
    }
  }
}
