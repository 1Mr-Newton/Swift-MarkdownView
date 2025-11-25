//
//  ParserResuts.swift
//  RichTextViewer
//
//  Created by Mr. Newton on 25/11/2025.
//

import Foundation

struct ParserResuts: Identifiable {
    let id: UUID = UUID()
    let attributedSTring: NSAttributedString
    let isCodeBlock: Bool
    let codeBlockLanguage: String?
}
