import IETF_RFC_3454
import IETF_RFC_4518
import Testing

enum `IETF.RFC.4518 Tests` {}

extension `IETF.RFC.4518 Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension `IETF.RFC.4518 Tests`.Test {

    static let ignoring = IETF.RFC.`4518`.Preparation(.caseIgnore)
    static let exact = IETF.RFC.`4518`.Preparation(.caseExact)
}

extension `IETF.RFC.4518 Tests`.Test.Unit {

    typealias Test = `IETF.RFC.4518 Tests`.Test

    @Test(.tags(.`section 2`, .`section 2.2`))
    func `soft hyphens, controls and the zero width space are mapped to nothing`() throws {
        let prepared = try Test.ignoring.prepare("co\u{00AD}op\u{200B}e\u{0001}r\u{1806}a\u{FE0F}t\u{FEFF}e")
        #expect(prepared == " cooperate ")
    }

    @Test(.tags(.`section 2`, .`section 2.2`))
    func `every separator and line break is a space`() throws {
        #expect(try Test.ignoring.prepare("a\u{00A0}b\u{3000}c\td\u{0085}e") == " a  b  c  d  e ")
    }

    @Test(.tags(.`section 2`, .`section 2.2`))
    func `case ignore folds as table B 2 and case exact does not`() throws {
        #expect(try Test.ignoring.prepare("Straße") == " strasse ")
        #expect(try Test.exact.prepare("Straße") == " Straße ")
    }

    @Test(.tags(.`section 2`, .`section 2.3`))
    func `an accent written in two ways is one`() throws {
        let decomposed = try Test.exact.prepare("e\u{0301}")
        let composed = try Test.exact.prepare("\u{00E9}")
        #expect(decomposed.utf8.elementsEqual(composed.utf8))
    }

    @Test(.tags(.`section 2.6`, .`section 2.6.2`, .`section 2.6.3`))
    func `numeric strings lose their spaces and telephone numbers their hyphens too`() throws {
        #expect(try IETF.RFC.`4518`.Preparation(.numericString).prepare("  123  456  ") == "123456")
        #expect(try IETF.RFC.`4518`.Preparation(.telephoneNumber).prepare(" \u{2010}123  456 -") == "123456")
    }

    @Test(.tags(.`section 2.6.1`, .`section B`))
    func `a substring keeps a space only where section 2 6 1 gives it one`() throws {
        #expect(try Test.exact.prepare("foo bar  ", as: .initial) == " foo  bar ")
        #expect(try Test.exact.prepare("foo bar  ", as: .any) == "foo  bar ")
        #expect(try Test.exact.prepare("foo bar  ", as: .final) == "foo  bar ")
        #expect(try Test.exact.prepare("  ", as: .any) == " ")
    }
}

extension `IETF.RFC.4518 Tests`.Test.`Edge Case` {

    typealias Test = `IETF.RFC.4518 Tests`.Test

    @Test(.tags(.`section 2.4`), arguments: [0x0221, 0xE000, 0xFDD0, 0xFFFD] as [UInt32])
    func `unassigned, private, non character and replacement code points are prohibited`(_ point: UInt32) throws {
        let scalar = try #require(Unicode.Scalar(point))
        #expect(throws: IETF.RFC.`3454`.Error.self) { try Test.ignoring.prepare("a" + String(scalar)) }
    }

    @Test(.tags(.`section 2.6`, .`section 2.6.1`, .`section B`))
    func `a string of spaces is two spaces`() throws {
        #expect(try Test.ignoring.prepare("") == "  ")
        #expect(try Test.ignoring.prepare("    ") == "  ")
    }

    @Test(.tags(.`section 2.6.1`, .`section B`, .`section A`))
    func `a space before a combining mark is a character`() throws {
        let prepared = try Test.exact.prepare("a \u{0301}b")
        #expect(prepared.utf8.elementsEqual(" a \u{0301}b ".utf8))
    }

    @Test(.tags(.`section 2.5`))
    func `right to left characters are accepted beside left to right ones`() throws {
        #expect(try Test.exact.prepare("a\u{05D0}") == " a\u{05D0} ")
    }
}
