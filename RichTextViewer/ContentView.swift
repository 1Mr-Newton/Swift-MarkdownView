//
//  ContentView.swift
//  RichTextViewer
//
//  Created by Mr. Newton on 24/11/2025.
//

import Markdown
import SwiftUI

struct ContentView: View {

  var body: some View {
    ScrollView {
      VStack {
        ForEach(parserResults) { result in
          if result.isCodeBlock {
            Text("Hey Code block")
          } else {
            AttributedTextView(attributedText: result.attributedSTring)
          }
        }
      }
    }
    .frame(maxWidth: .infinity)
  }

  private var parserResults: [ParserResuts] {

    let source = #"""
      # Heading 1 😈
      ## Heading 2  
      Here is some **very _fucking_ cool** markdown, bro.

      Paragraph with **bold**, *italic*, ***bold-italic***, ~~strikethrough~~, and a [link](https://google.com).

      Inline code: `let x = 42`

      Inline math: $E = mc^2$ and $\\frac{a}{b} + c$
      
      @Note {
      This API is unstable. Don't trust it, bro.
      }

      This is normal, but ^[this part](gray) is gray, and ^[this one](code) is shown as code.

      ---


      ## Table

      | Name    | Age         | Role       |
      | ------- | ----------- | ---------- |
      | Newton  | 24          | 🧠 Dev God |
      | ChatGPT | Infinite 🤣 | AI Bro     |

      ---



      ## Code Block
      ```swift
      func helloBro() {
          print("Sup Newton 😎🔥")
      }
      ````

      ---

      ## Block Math

      $$
      \int_0^\infty e^{-x^2} dx = \frac{\sqrt{\pi}}{2}
      $$

      ---

      ## Lists

      * Item 1
      * Item 2

        * Nested item

          * Deep nested item

      1. First
      2. Second
      3. Third

      ---


      > Blockquote time
      > **Powerful shit right here**

      ---

      Mix of inline: normal text, inline math $x^2 + y^2 = r^2$, `inline code`, **bold**, and *italic* all in one line.

      ---

      ## Image

      ![Image](https://images.unsplash.com/photo-1761839257469-96c78a7c2dd3)

      ---

      ## Callout

      @Note {
      This is a callout.
      }

      ---

      ## Todo List

      - [ ] Item 1
      - [x] Item 2
      - [x] Item 3

      """#
      
 
   

    let preprocessed = preprocessMarkdown(source)
      
    let document = Document(
        parsing: preprocessed,
      options: [.parseBlockDirectives]
    )

    var visitor = MDVisitor()
    let results = visitor.parserResults(from: document)
    return results
  }
}

#Preview {
  ContentView()
}
