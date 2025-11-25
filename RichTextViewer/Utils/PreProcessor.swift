//
//  PreProcessor.swift
//  RichTextViewer
//
//  Created by Mr. Newton on 25/11/2025.
//

import Foundation


func preprocessMarkdown(_ source: String) -> String {
    let withBlockMath = replaceBlockMath(in: source)
    let withInlineMath = replaceInlineMath(in: withBlockMath)
    return withInlineMath
}




private func replaceBlockMath(in text: String) -> String {
    // Match:
    // $$
    //   ...any content...
    // $$
    //
    // group 1 = inner math
    let pattern = #"\$\$([\s\S]*?)\$\$"#
    let regex = try! NSRegularExpression(
        pattern: pattern,
        options: [.dotMatchesLineSeparators]
    )

    var ns = text as NSString
    let matches = regex.matches(
        in: text,
        options: [],
        range: NSRange(location: 0, length: ns.length)
    )

    for match in matches.reversed() {
        let bodyRange = match.range(at: 1)
        let body = ns.substring(with: bodyRange).trimmingCharacters(in: .whitespacesAndNewlines)

        let replacement = """
        @MathBlock(\(body)) {
        
        }

        """

        ns = ns.replacingCharacters(in: match.range, with: replacement) as NSString
    }

    return ns as String
}



private func replaceInlineMath(in text: String) -> String {
    // Match $...$ on a single line
    // group 1 = inner math
    let pattern = #"\$([^$\n]+)\$"#
    let regex = try! NSRegularExpression(pattern: pattern, options: [])

    var ns = text as NSString
    let matches = regex.matches(
        in: text,
        options: [],
        range: NSRange(location: 0, length: ns.length)
    )

    for match in matches.reversed() {
        let math = ns.substring(with: match.range(at: 1)).trimmingCharacters(in: .whitespaces)

        // InlineAttributes syntax: ^[text](role)
        let replacement = "^[\(math)](math)"

        ns = ns.replacingCharacters(in: match.range, with: replacement) as NSString
    }

    return ns as String
}
