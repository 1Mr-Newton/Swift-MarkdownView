//
//  MarkdownImageAttachment.swift
//  RichTextViewer
//
//  Created by Mr. Newton on 25/11/2025.
//


import UIKit
import Markdown

final class MarkdownImageAttachment: NSTextAttachment {
    private let markdownImage: Image

    init(markdownImage: Image) {
        self.markdownImage = markdownImage
        super.init(data: nil, ofType: nil)

        configureInitialImage()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configureInitialImage() {
        let source = markdownImage.source
        

        // 1. Try bundled image first (e.g. "my_image")
        if let source, let bundled = UIImage(named: source) {
            self.image = bundled
            self.bounds = CGRect(
                x: 0,
                y: -3,
                width: bundled.size.width,
                height: bundled.size.height
            )
            return
        }

        // 2. Try treat it as URL
        if let source, let  url = URL(string: source),
           let scheme = url.scheme,
           scheme == "http" || scheme == "https" {
//            print("Source: ", source)

            // Placeholder while loading
            self.image = UIImage(systemName: "photo")
            self.bounds = CGRect(x: 0, y: -3, width: 24, height: 24)

            loadRemoteImage(from: url)
            return
        }

        // 3. Fallback: show alt text as plain text if you want
        if let alt = markdownImage.title {
            let img = MarkdownImageAttachment.renderTextImage(text: alt)
            self.image = img
            self.bounds = CGRect(
                x: 0,
                y: -3,
                width: img.size.width,
                height: img.size.height
            )
        }
    }

    private func loadRemoteImage(from url: URL) {
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
 



            guard let self,
                  let data,
                  let img = UIImage(data: data) else {
                return
            }

            DispatchQueue.main.async {
                self.image = img

                let maxWidth: CGFloat = 240
                let scale = min(1, maxWidth / max(img.size.width, 1))
                let size = CGSize(width: img.size.width * scale,
                                  height: img.size.height * scale)

                self.bounds = CGRect(
                    x: 0,
                    y: -3,
                    width: size.width,
                    height: size.height
                )
            }
        }.resume()
    }


    // Simple helper to render alt text as an image if needed
    private static func renderTextImage(text: String) -> UIImage {
        let font = UIFont.systemFont(ofSize: 14)
        let attrs: [NSAttributedString.Key: Any] = [.font: font]

        let size = (text as NSString).size(withAttributes: attrs)
        let bounds = CGRect(origin: .zero, size: size)

        UIGraphicsBeginImageContextWithOptions(bounds.size, false, 0)
        text.draw(in: bounds, withAttributes: attrs)
        let img = UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
        UIGraphicsEndImageContext()
        return img
    }
}
