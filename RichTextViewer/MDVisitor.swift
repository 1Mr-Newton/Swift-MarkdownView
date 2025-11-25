//
//  MDVisitor.swift
//  RichTextViewer
//
//  Created by Mr. Newton on 25/11/2025.
//


import UIKit
import Markdown
import Highlightr

public struct MDVisitor: MarkupVisitor {
    let baseFontSize: CGFloat = 15.0
    
    let highlightr = Highlightr()
   
    
    // Credits: XCoding with Alfian
    // YouTube: https://www.youtube.com/watch?v=DYD6_3JD7jk
    mutating func parserResults(from document: Document) -> [ParserResuts] {
        var results = [ParserResuts]()
        
        var currentAttrString = NSMutableAttributedString()
        
        func appendCurrentAttrString() {
            if !currentAttrString.string.isEmpty {
                let currentAttrStringToAppend = currentAttrString
                results.append(
                    .init(
                        attributedSTring: currentAttrStringToAppend,
                        isCodeBlock: false,
                        codeBlockLanguage: nil
                    )
                )
            }
        }
        
        document.children.forEach { markup in
            let attrString = visit(markup)
            if let codeBlock = markup as? CodeBlock {
                appendCurrentAttrString()
                
                let attrStringToAppend = attrString

                results.append(
                    .init(
                        attributedSTring: attrStringToAppend,
                        isCodeBlock: true,
                        codeBlockLanguage: codeBlock.language
                    )
                )
                
                currentAttrString = NSMutableAttributedString()
            } else {
                currentAttrString.append(attrString)
            }
            
        }
        
        appendCurrentAttrString()
        
        return results
    }
    
    
    mutating public func defaultVisit(_ markup: Markup) -> NSAttributedString {
        let result = NSMutableAttributedString()
        
        for child in markup.children {
            result.append(visit(child))
        }
        
        return result
    }
    
    
    public mutating func attributedString(from document: Document) -> NSAttributedString {
        return visit(document)
    }
    
    
   
    mutating public func visitBlockQuote(_ blockQuote: BlockQuote) -> NSAttributedString {
        let result = NSMutableAttributedString()
        
        for child in blockQuote.children {
            var quoteAttributes: [NSAttributedString.Key: Any] = [:]
            
            let quoteParagraphStyle = NSMutableParagraphStyle()
            
            let baseLeftMargin: CGFloat = 15.0
            let leftMarginOffset = baseLeftMargin + (20.0 * CGFloat(blockQuote.quoteDepth))
            
            quoteParagraphStyle.tabStops = [NSTextTab(textAlignment: .left, location: leftMarginOffset)]
            
            quoteParagraphStyle.headIndent = leftMarginOffset
            
            quoteAttributes[.paragraphStyle] = quoteParagraphStyle
            quoteAttributes[.font] = UIFont.systemFont(ofSize: baseFontSize, weight: .regular)
            quoteAttributes[.listDepth] = blockQuote.quoteDepth
            
            let quoteAttributedString = visit(child).mutableCopy() as! NSMutableAttributedString
            quoteAttributedString.insert(NSAttributedString(string: "\t", attributes: quoteAttributes), at: 0)
            
            quoteAttributedString.addAttribute(.foregroundColor, value: UIColor.systemGray)
            
            result.append(quoteAttributedString)
        }
        
        if blockQuote.hasSuccessor {
            result.append(.doubleNewline(withFontSize: baseFontSize))
        }
        
        return result
    }
    
    
    public func visitCodeBlock(_ codeBlock: CodeBlock) -> NSAttributedString {
 
        guard let result = highlightr?.highlight(codeBlock.code) else {
                    let r = NSAttributedString(
                        string: codeBlock.code,
                        attributes: [
                            .font: UIFont.monospacedSystemFont(
                                ofSize: baseFontSize - 1.0,
                                weight: .regular
                            ),
                            .foregroundColor: UIColor.systemGray
                        ]
                    )
            return r
        }

     
    
        return result
    }
    
    public mutating func visitCustomBlock(_ customBlock: CustomBlock) -> NSAttributedString {
        return defaultVisit(customBlock)
    }
    mutating public func visitDocument(_ document: Document) -> NSAttributedString {
     
     
        
        return defaultVisit(document)
    }

    mutating public func visitHeading(_ heading: Heading) -> NSAttributedString {
        let result = NSMutableAttributedString()
        
        for child in heading.children {
            result.append(visit(child))
        }
        
        result.applyHeading(withLevel: heading.level)
        
        if heading.hasSuccessor {
            result.append(.doubleNewline(withFontSize: baseFontSize))
        }
        
        return result
    }
    public mutating func visitThematicBreak(_ thematicBreak: ThematicBreak) -> NSAttributedString {
        return defaultVisit(thematicBreak)
    }
    public mutating func visitHTMLBlock(_ html: HTMLBlock) -> NSAttributedString {
        return defaultVisit(html)
    }
    mutating public func visitListItem(_ listItem: ListItem) -> NSAttributedString {
        let result = NSMutableAttributedString()
        
        for child in listItem.children {
            result.append(visit(child))
        }
        
        if listItem.hasSuccessor {
            result.append(.singleNewline(withFontSize: baseFontSize))
        }
        
        return result
    }
    
    mutating public func visitOrderedList(_ orderedList: OrderedList) -> NSAttributedString {
        let result = NSMutableAttributedString()
        
        for (index, listItem) in orderedList.listItems.enumerated() {
            var listItemAttributes: [NSAttributedString.Key: Any] = [:]
            
            let font = UIFont.systemFont(ofSize: baseFontSize, weight: .regular)
            let numeralFont = UIFont.monospacedDigitSystemFont(ofSize: baseFontSize, weight: .regular)
            
            let listItemParagraphStyle = NSMutableParagraphStyle()
            
            // Implement a base amount to be spaced from the left side at all times to better visually differentiate it as a list
            let baseLeftMargin: CGFloat = 15.0
            let leftMarginOffset = baseLeftMargin + (20.0 * CGFloat(orderedList.listDepth))
            
            // Grab the highest number to be displayed and measure its width (yes normally some digits are wider than others but since we're using the numeral mono font all will be the same width in this case)
            let highestNumberInList = orderedList.childCount
            let numeralColumnWidth = ceil(NSAttributedString(string: "\(highestNumberInList).", attributes: [.font: numeralFont]).size().width)
            
            let spacingFromIndex: CGFloat = 8.0
            let firstTabLocation = leftMarginOffset + numeralColumnWidth
            let secondTabLocation = firstTabLocation + spacingFromIndex
            
            listItemParagraphStyle.tabStops = [
                NSTextTab(textAlignment: .right, location: firstTabLocation),
                NSTextTab(textAlignment: .left, location: secondTabLocation)
            ]
            
            listItemParagraphStyle.headIndent = secondTabLocation
            
            listItemAttributes[.paragraphStyle] = listItemParagraphStyle
            listItemAttributes[.font] = font
            listItemAttributes[.listDepth] = orderedList.listDepth

            let listItemAttributedString = visit(listItem).mutableCopy() as! NSMutableAttributedString
            
            // Same as the normal list attributes, but for prettiness in formatting we want to use the cool monospaced numeral font
            var numberAttributes = listItemAttributes
            numberAttributes[.font] = numeralFont
            
            let numberAttributedString = NSAttributedString(string: "\t\(index + 1).\t", attributes: numberAttributes)
            listItemAttributedString.insert(numberAttributedString, at: 0)
            
            result.append(listItemAttributedString)
        }
        
        if orderedList.hasSuccessor {
            result.append(orderedList.isContainedInList ? .singleNewline(withFontSize: baseFontSize) : .doubleNewline(withFontSize: baseFontSize))
        }
        
        return result
    }
    
    mutating public func visitUnorderedList(_ unorderedList: UnorderedList) -> NSAttributedString {
        let result = NSMutableAttributedString()
        
        let font = UIFont.systemFont(ofSize: baseFontSize, weight: .regular)
                
        for listItem in unorderedList.listItems {
            var listItemAttributes: [NSAttributedString.Key: Any] = [:]
            
            let listItemParagraphStyle = NSMutableParagraphStyle()
            
            let baseLeftMargin: CGFloat = 15.0
            let leftMarginOffset = baseLeftMargin + (20.0 * CGFloat(unorderedList.listDepth))
            let spacingFromIndex: CGFloat = 8.0
            let bulletWidth = ceil(NSAttributedString(string: "•", attributes: [.font: font]).size().width)
            let firstTabLocation = leftMarginOffset + bulletWidth
            let secondTabLocation = firstTabLocation + spacingFromIndex
            
            listItemParagraphStyle.tabStops = [
                NSTextTab(textAlignment: .right, location: firstTabLocation),
                NSTextTab(textAlignment: .left, location: secondTabLocation)
            ]
            
            listItemParagraphStyle.headIndent = secondTabLocation
            
            listItemAttributes[.paragraphStyle] = listItemParagraphStyle
            listItemAttributes[.font] = UIFont.systemFont(ofSize: baseFontSize, weight: .regular)
            listItemAttributes[.listDepth] = unorderedList.listDepth
            
            let listItemAttributedString = visit(listItem).mutableCopy() as! NSMutableAttributedString
            listItemAttributedString.insert(NSAttributedString(string: "\t•\t", attributes: listItemAttributes), at: 0)
            
            result.append(listItemAttributedString)
        }
        
        if unorderedList.hasSuccessor {
            result.append(.doubleNewline(withFontSize: baseFontSize))
        }
        
        return result
    }
    
    mutating public func visitParagraph(_ paragraph: Paragraph) -> NSAttributedString {
        let result = NSMutableAttributedString()
        
// intentionally commented out. will be using later.
//        let attachment = NSTextAttachment()
//        attachment.image = UIImage(systemName: "arrow.up.trash.fill")
//        let attachmentString = NSAttributedString(attachment: attachment)
//        result.append(attachmentString)
        
        for child in paragraph.children {
            result.append(visit(child))
        }
        
        if paragraph.hasSuccessor {
            result.append(
                paragraph.isContainedInList ?
                    .singleNewline(withFontSize: baseFontSize) : 
                        .doubleNewline(withFontSize: baseFontSize)
            )
        }
        
        return result
    }
    
    private mutating func renderBlockMath(from blockDirective: BlockDirective) -> NSAttributedString {
        let result = NSMutableAttributedString()

        // The content of the directive is just children -> plain text math
        let inner = defaultVisit(blockDirective)

        // Here you can:
        // - wrap it in an attachment using SwiftMath (like your MathAttachment)
        // - or style as monospaced / bigger font centered
        let mathAttachment = MathAttachment(latex: inner.string)
        let mathAttr = NSAttributedString(attachment: mathAttachment)

        result.append(mathAttr)
        result.append(.doubleNewline(withFontSize: baseFontSize)) // if you have this helper

        return result
    }
    
 

//    mutating public func visitBlockDirective(_ blockDirective: BlockDirective) -> NSAttributedString {
//
//
//        let result = NSMutableAttributedString()
//        for child in blockDirective.children {
//            result.append(visit(child))
//        }
//        result.append(.singleNewline(withFontSize: baseFontSize))
//
//        return result
//    }
    
    public mutating func visitBlockDirective(_ blockDirective: BlockDirective) -> NSAttributedString {
        
        switch blockDirective.name {
        case "MathBlock":
            let latex = blockDirective.argumentText.segments
                .map { $0.trimmedText }
                .joined(separator: " ")
                .trimmingCharacters(in: .whitespacesAndNewlines)
 

            guard !latex.isEmpty else {
                return NSAttributedString(string: "")
            }

            let attachment = MathAttachment(latex: latex)
            let result = NSMutableAttributedString(attachment: attachment)
            result.append(.doubleNewline(withFontSize: baseFontSize)) // assuming you already have this helper
            return result
            
        default:
            let result = NSMutableAttributedString()
            
            
            
            let label = NSAttributedString(
                string: "@\(blockDirective.name)\n",
                attributes: [
                    .font: UIFont.boldSystemFont(ofSize: 12),
                    .foregroundColor: UIColor.systemGray
                ]
            )
            result.append(label)
            
            for child in blockDirective.children {
                result.append(visit(child))
            }
            result.append(.singleNewline(withFontSize: baseFontSize))
            
             
            return result
        }
        
 
      
    }


    
    mutating public func visitInlineCode(_ inlineCode: InlineCode) -> NSAttributedString {
        return NSAttributedString(string: inlineCode.code, attributes: [.font: UIFont.monospacedSystemFont(ofSize: baseFontSize - 1.0, weight: .regular), .foregroundColor: UIColor.systemGray])
    }
    public mutating func visitCustomInline(_ customInline: CustomInline) -> NSAttributedString {
        return defaultVisit(customInline)
    }
    
    mutating public func visitEmphasis(_ emphasis: Emphasis) -> NSAttributedString {
        let result = NSMutableAttributedString()
        
        for child in emphasis.children {
            result.append(visit(child))
        }
        
        result.applyEmphasis()
        
        return result
    }
    
   
    public mutating func visitImage(_ image: Image) -> NSAttributedString {
        let result = NSMutableAttributedString()

        let attachment = MarkdownImageAttachment(markdownImage: image)
        let attachmentString = NSAttributedString(attachment: attachment)
        result.append(attachmentString)
        if image.hasSuccessor {
            result.append(NSAttributedString(string: "\n\n"))
        }

        return result
    }

    public mutating func visitInlineHTML(_ inlineHTML: InlineHTML) -> NSAttributedString {
        return defaultVisit(inlineHTML)
    }
    public mutating func visitLineBreak(_ lineBreak: LineBreak) -> NSAttributedString {
        return defaultVisit(lineBreak)
    }
    mutating public func visitLink(_ link: Link) -> NSAttributedString {
        let result = NSMutableAttributedString()
        
        for child in link.children {
            result.append(visit(child))
        }
        
        let url = link.destination != nil ? URL(string: link.destination!) : nil
        
        result.applyLink(withURL: url)
        
        return result
    }
    public mutating func visitSoftBreak(_ softBreak: SoftBreak) -> NSAttributedString {
        return defaultVisit(softBreak)
    }
    mutating public func visitStrong(_ strong: Strong) -> NSAttributedString {
        let result = NSMutableAttributedString()
        
        for child in strong.children {
            result.append(visit(child))
        }
        
        result.applyStrong()
        
        return result
    }
    public mutating func visitText(_ text: Text) -> NSAttributedString {
        return NSAttributedString(
            string: text.plainText,
            attributes: [.font: UIFont.systemFont(
                ofSize: baseFontSize,
                weight: .regular
            )]
        )
    }
    
    
    mutating public func visitStrikethrough(_ strikethrough: Strikethrough) -> NSAttributedString {
        let result = NSMutableAttributedString()
        
        for child in strikethrough.children {
            result.append(visit(child))
        }
        
        result.applyStrikethrough()
        
        return result
    }
    
    public mutating func visitTable(_ table: Table) -> NSAttributedString {
        let result = NSMutableAttributedString()

        for child in table.children {
            result.append(visit(child))
        }

        // spacing after the whole table
        if table.hasSuccessor {
            result.append(
                table.isContainedInList
                ? .singleNewline(withFontSize: baseFontSize)
                : .doubleNewline(withFontSize: baseFontSize)
            )
        }

        return result
    }

    
    public mutating func visitTableHead(_ tableHead: Table.Head) -> NSAttributedString {
        let result = NSMutableAttributedString()
        for child in tableHead.children {
            result.append(visit(child))
        }

        // bold the whole header
        result.addAttribute(
            .font,
            value: UIFont.boldSystemFont(ofSize: baseFontSize),
            range: NSRange(location: 0, length: result.length)
        )
        
        if tableHead.hasSuccessor {
            result.append(
                .singleNewline(withFontSize: baseFontSize)
            )
        }

        return result
    }

    
    
    public mutating func visitTableBody(_ tableBody: Table.Body) -> NSAttributedString {
        let result = NSMutableAttributedString()
        for child in tableBody.children {
            result.append(visit(child))
        }
        return result
    }
    
    public mutating func visitTableRow(_ row: Table.Row) -> NSAttributedString {
        let result = NSMutableAttributedString()

        var isFirstCell = true
        for child in row.children {
            if let cell = child as? Table.Cell {
                if !isFirstCell {
                    result.append(NSAttributedString(string: " | "))
                }
                result.append(visit(cell))
                isFirstCell = false
            } else {
                // just in case there are weird children
                result.append(visit(child))
            }
        }

        // end of row
        result.append(NSAttributedString(string: "\n"))

        return result
    }

    
    public mutating func visitTableCell(_ cell: Table.Cell) -> NSAttributedString {
        let result = NSMutableAttributedString()
        for child in cell.children {
            result.append(visit(child))
        }
        result.append(NSAttributedString("\t\t"))
        return result
    }

    
    public mutating func visitSymbolLink(_ symbolLink: SymbolLink) -> NSAttributedString {
        return defaultVisit(symbolLink)
    }
    
    mutating public func visitInlineAttributes(_ inline: InlineAttributes) -> NSAttributedString {
        // Render children first
        let inner = NSMutableAttributedString()
        for child in inline.children {
            inner.append(visit(child))
        }

        // This is the thing inside the ()
        let attr = inline.attributes

        switch attr {
        case "math":
            // Use the *text* inside as LaTeX
            let latex = inner.string
                .trimmingCharacters(in: .whitespacesAndNewlines)

            guard !latex.isEmpty else {
                return NSAttributedString(string: "")
            }

            let attachment = MathAttachment(latex: latex)
            let math = NSMutableAttributedString(attachment: attachment)
            return math

        case "gray":
            inner.addAttribute(
                .foregroundColor,
                value: UIColor.tertiaryLabel,
                range: NSRange(location: 0, length: inner.length)
            )
            return inner

        case "code":
            // inline “code-style” look
            inner.addAttributes(
                [
                    .font: UIFont.monospacedSystemFont(ofSize: baseFontSize, weight: .regular),
                    .foregroundColor: UIColor.systemOrange
                ],
                range: NSRange(location: 0, length: inner.length)
            )
            return inner

        default:
            // Unknown attribute? Just return the content as-is.
            return inner
        }
    }


    
    public mutating func visitDoxygenAbstract(_ doxygenAbstract: DoxygenAbstract) -> NSAttributedString {
        let result = NSMutableAttributedString()
        
        // Optional "Summary" title
        result.append(makeSectionTitle("Summary"))
        
        for child in doxygenAbstract.children {
            result.append(visit(child))
        }
        
        result.append(.doubleNewline(withFontSize: baseFontSize))
        return result
    }

    public mutating func visitDoxygenDiscussion(_ doxygenDiscussion: DoxygenDiscussion) -> NSAttributedString {
        let result = NSMutableAttributedString()
        
        // Optional heading
        result.append(makeSectionTitle("Discussion"))
        
        for child in doxygenDiscussion.children {
            result.append(visit(child))
        }
        
        result.append(.doubleNewline(withFontSize: baseFontSize))
        return result
    }

    public mutating func visitDoxygenNote(_ doxygenNote: DoxygenNote) -> NSAttributedString {
        let result = NSMutableAttributedString()
        
        // "Note: " prefix in bold
        let noteLabel = NSMutableAttributedString(string: "Note: ")
        noteLabel.applyStrong()
        result.append(noteLabel)
        
        // The note body
        for child in doxygenNote.children {
            result.append(visit(child))
        }
        
        result.append(.singleNewline(withFontSize: baseFontSize))
        return result
    }

    public mutating func visitDoxygenParameter(_ doxygenParam: DoxygenParameter) -> NSAttributedString {
        let result = NSMutableAttributedString()
        
        // Bullet for each parameter
        let bullet = NSAttributedString(string: "• ")
        result.append(bullet)
        
        // Right now we just render children.
        // If you want parameter *name* styling, you can inspect
        // the `doxygenParam` properties in Xcode and style the name separately.
        for child in doxygenParam.children {
            result.append(visit(child))
        }
        
        result.append(.singleNewline(withFontSize: baseFontSize))
        return result
    }

    public mutating func visitDoxygenReturns(_ doxygenReturns: DoxygenReturns) -> NSAttributedString {
        let result = NSMutableAttributedString()
        
        // "Returns:" label
        let label = NSMutableAttributedString(string: "Returns: ")
        label.applyStrong()
        result.append(label)
        
        for child in doxygenReturns.children {
            result.append(visit(child))
        }
        
        result.append(.doubleNewline(withFontSize: baseFontSize))
        return result
    }

    private func makeSectionTitle(_ title: String) -> NSAttributedString {
        let attr = NSMutableAttributedString(string: title + "\n")
        attr.applyStrong()
        return attr
    }

}




