//
//  AttributedTextView.swift
//  RichTextViewer
//
//  Created by Mr. Newton on 24/11/2025.
//

import SwiftUI

import SwiftUI

struct AttributedTextView: UIViewRepresentable {
    let attributedText: NSAttributedString

    func makeUIView(context: Context) -> UITextView {
        let tv = UITextView()

        tv.isEditable = false
        tv.isScrollEnabled = false
        tv.backgroundColor = .clear

        // 🔑 These two are SUPER important
        tv.textContainerInset = .zero
        tv.textContainer.lineFragmentPadding = 0

        // Help SwiftUI size this thing properly
        tv.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        tv.setContentHuggingPriority(.required, for: .vertical)

        return tv
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        uiView.attributedText = attributedText

        // tiny layout poke
        uiView.setNeedsLayout()
        uiView.layoutIfNeeded()
    }

}




