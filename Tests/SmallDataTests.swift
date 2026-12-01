// SmallDataTests.swift
//
// A `Data` of up to 14 bytes keeps them inside itself: they are valid only while the closure that gives their
// address runs, and the parser must read them there.

import XCTest
import Fuzi

class SmallDataTests: XCTestCase {
  func testDocumentFromDataOfEveryShortLength() throws {
    for text in 1...7 {
      let content = String(repeating: "x", count: text)
      // `<a>` + content + `</a>`: from 8 to 14 bytes
      let data = Data("<a>\(content)</a>".utf8)
      XCTAssertLessThanOrEqual(data.count, 14)
      let document = try XMLDocument(data: data)
      XCTAssertEqual(document.root?.tag, "a")
      XCTAssertEqual(document.root?.stringValue, content)
    }
  }

  func testDocumentFromManyShortReplies() throws {
    // the memory below the call is used again and again: a pointer that is no longer valid would show it
    var seen = 0
    for round in 0..<20_000 {
      let content = String(repeating: Character(UnicodeScalar(97 + UInt8(round % 26))), count: 1 + round % 7)
      let document = try XMLDocument(data: Data("<a>\(content)</a>".utf8))
      if document.root?.stringValue == content { seen += 1 }
    }
    XCTAssertEqual(seen, 20_000)
  }

  func testDocumentFromAShortArrayOfBytes() throws {
    let document = try XMLDocument(cChars: Array("<a>x</a>".utf8CString))
    XCTAssertEqual(document.root?.stringValue, "x")
  }
}
