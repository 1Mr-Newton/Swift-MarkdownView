# RichTextViewer

A SwiftUI markdown viewer for iOS and macOS with support for text selection, math formulas, images, and various markdown elements.

## Overview

RichTextViewer is a work-in-progress Swift project that renders markdown content with rich formatting, including support for LaTeX math formulas, images, and text selection. The project uses Apple's `swift-markdown` library for parsing and provides a custom visitor pattern implementation to convert markdown into `NSAttributedString` for display.

## Features

### ✅ Currently Implemented

- **Text Selection**: Full text selection support for both regular text and math formulas
- **Math Formulas**: 
  - Inline math using `$...$` syntax
  - Block math using `$$...$$` syntax
  - Rendered using SwiftMath library
- **Markdown Elements**:
  - Headings (H1-H6)
  - Bold, italic, strikethrough text
  - Links
  - Inline code
  - Lists (ordered and unordered, with nesting support)
  - Blockquotes (with nesting support)
  - Images (bundled and remote URLs)
  - Horizontal rules
  - Custom block directives (e.g., `@Note { ... }`)
  - Inline attributes (e.g., `^[text](gray)`, `^[text](code)`)
- **Image Support**: 
  - Bundled images from asset catalog
  - Remote images from HTTP/HTTPS URLs
  - Automatic image loading and sizing

### 🚧 Planned Features

- **Code Blocks**: Syntax-highlighted code block rendering (currently shows placeholder)
- **Tables**: Enhanced table rendering with proper styling (basic support exists but needs improvement)

## Requirements

- iOS 15.0+ / macOS 12.0+
- Xcode 14.0+
- Swift 5.7+

## Dependencies

This project uses Swift Package Manager and includes the following dependencies:

- **[swift-markdown](https://github.com/swiftlang/swift-markdown)** (v0.7.3) - Apple's official markdown parser
- **[SwiftMath](https://github.com/mgriebling/SwiftMath)** (v1.7.3) - LaTeX math rendering
- **[Highlightr](https://github.com/raspu/Highlightr)** (v2.3.0) - Syntax highlighting for code blocks

## Installation

1. Clone the repository:
```bash
git clone https://github.com/1Mr-Newton/swift-markdownviewer.git
cd richtextviewer
```

2. Open the project in Xcode:
```bash
open RichTextViewer.xcodeproj
```

3. Xcode will automatically resolve Swift Package Manager dependencies.

4. Build and run the project.

## Usage

The project includes a demo `ContentView` that shows various markdown features. To use RichTextViewer in your own project:

```swift
import SwiftUI
import Markdown

struct MyMarkdownView: View {
    let markdownSource: String
    
    var body: some View {
        ScrollView {
            VStack {
                ForEach(parserResults) { result in
                    if result.isCodeBlock {
                        // Handle code blocks (placeholder for now)
                        Text("Code block")
                    } else {
                        AttributedTextView(attributedText: result.attributedSTring)
                    }
                }
            }
        }
    }
    
    private var parserResults: [ParserResuts] {
        let preprocessed = preprocessMarkdown(markdownSource)
        let document = Document(
            parsing: preprocessed,
            options: [.parseBlockDirectives]
        )
        var visitor = MDVisitor()
        return visitor.parserResults(from: document)
    }
}
```

## Project Structure

```
RichTextViewer/
├── App.swift                    # Main app entry point
├── ContentView.swift            # Demo view with sample markdown
├── AttributedTextView.swift     # SwiftUI wrapper for UITextView
├── MDVisitor.swift              # Markdown visitor pattern implementation
├── Markdownosaur.swift          # Attributed string extensions and utilities
├── MathAttachment.swift         # NSTextAttachment for math formulas
├── MarkdownImageAttachment.swift # NSTextAttachment for images
├── ParserResuts.swift           # Result model for parsed markdown
└── Utils/
    └── PreProcessor.swift       # Preprocessing for math syntax conversion
```

## Math Formula Syntax

### Inline Math
```markdown
This is inline math: $E = mc^2$ and $\frac{a}{b} + c$
```

### Block Math
```markdown
$$
\int_0^\infty e^{-x^2} dx = \frac{\sqrt{\pi}}{2}
$$
```

## Custom Attributes

The project supports custom inline attributes:

- `^[text](gray)` - Gray text
- `^[text](code)` - Code-styled text
- `^[latex](math)` - Inline math (automatically converted from `$...$`)

## Contributing

This project is currently incomplete and under active development. Feel free to fork, improve, and use it in your own projects. Contributions are welcome!

## Status

**⚠️ Work in Progress**: This project is not complete. The author will continue development when time permits. For now, anyone who wants to build their own markdown viewer can take this code and improve upon it.

## Credits & Acknowledgments

- **Created by**: Mr. Newton ([@1mr-newton](https://github.com/1mr-newton))
- **Markdownosaur.swift**: Based on code by [Christian Selig](https://github.com/christianselig) from [Markdownosaur](https://github.com/christianselig/Markdownosaur) (created on 2021-11-02)
- **MDVisitor.swift**: Inspired by [XCoding with Alfian](https://www.youtube.com/watch?v=DYD6_3JD7jk) YouTube tutorial
- **ChatGPT**: Assisted with development and implementation
- **Apple**: For the excellent `swift-markdown` library
- **SwiftMath**: For LaTeX rendering capabilities
- **Highlightr**: For code syntax highlighting support

## License

This project is provided as-is for educational and development purposes. Feel free to use and modify as needed.

## Notes

- Text selection works for both regular text and math formulas
- Code block view implementation is planned for future updates
- Table rendering improvements are planned for future updates
- The project uses `NSAttributedString` for rich text rendering, allowing for native text selection and interaction

