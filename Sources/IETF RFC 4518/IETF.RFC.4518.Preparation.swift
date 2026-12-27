public import IETF_RFC_3454

extension IETF.RFC.`4518` {

    @frozen public struct Preparation: Hashable {

        public let matching: IETF.RFC.`4518`.Matching

        public init(_ matching: IETF.RFC.`4518`.Matching) {
            self.matching = matching
        }
    }
}

extension IETF.RFC.`4518`.Preparation {

    public func prepare(_ string: String) throws(IETF.RFC.`3454`.Error) -> String {
        let prepared = try self.profiled(string)
        switch self.matching {
        case .caseIgnore, .caseExact:
            let words = Self.words(of: prepared)
            guard !words.isEmpty else { return "  " }
            return " " + words.joined(separator: "  ") + " "

        case .numericString:
            return Self.removing(prepared) { $0 == " " }

        case .telephoneNumber:
            return Self.removing(prepared) { $0 == " " || Self.isHyphen($0) }
        }
    }

    public func prepare(
        _ string: String,
        as substring: IETF.RFC.`4518`.Substring
    ) throws(IETF.RFC.`3454`.Error) -> String {
        guard self.matching == .caseIgnore || self.matching == .caseExact else { return try self.prepare(string) }
        let prepared = try self.profiled(string)
        let words = Self.words(of: prepared)
        guard !words.isEmpty else { return " " }
        let scalars = Self.scalars(of: prepared)
        let starts = substring == .initial || Self.isSpace(at: scalars.startIndex, in: scalars)
        let ends = substring == .final || Self.isSpace(at: scalars.index(before: scalars.endIndex), in: scalars)
        return (starts ? " " : "") + words.joined(separator: "  ") + (ends ? " " : "")
    }
}

extension IETF.RFC.`4518`.Preparation {

    private var profile: IETF.RFC.`3454`.Profile {
        .init(
            mappings: self.matching == .caseIgnore || self.matching == .numericString ? [.init(.b2)] : [],
            normalized: true,
            prohibited: [.c3, .c4, .c5, .c6, .c8],
            bidirectional: false,
            unassigned: .a1
        )
    }

    private func profiled(_ string: String) throws(IETF.RFC.`3454`.Error) -> String {
        var mapped = String.UnicodeScalarView()
        mapped.append(contentsOf: Self.scalars(of: string).compactMap(Self.mapped))
        return try self.profile.prepare(String(mapped), as: .stored)
    }

    private static func scalars(of string: String) -> [Unicode.Scalar] {
        Array(string.unicodeScalars)
    }

    private static func mapped(_ scalar: Unicode.Scalar) -> Unicode.Scalar? {
        switch scalar.value {
        case 0x0009...0x000D, 0x0085, 0x0020, 0x00A0, 0x1680, 0x2000...0x200A, 0x2028, 0x2029, 0x202F, 0x205F, 0x3000:
            " "

        case 0x0000...0x0008, 0x000E...0x001F, 0x007F...0x0084, 0x0086...0x009F, 0x00AD, 0x034F, 0x06DD, 0x070F,
            0x1806, 0x180B...0x180E, 0x200B...0x200F, 0x202A...0x202E, 0x2060...0x2063, 0x206A...0x206F,
            0xFE00...0xFE0F, 0xFEFF, 0xFFF9...0xFFFC, 0x1D173...0x1D17A, 0xE0001, 0xE0020...0xE007F:
            nil

        default:
            scalar
        }
    }

    private static func isMark(_ scalar: Unicode.Scalar) -> Bool {
        switch scalar.properties.generalCategory {
        case .nonspacingMark, .spacingMark, .enclosingMark: true
        default: false
        }
    }

    private static func isHyphen(_ scalar: Unicode.Scalar) -> Bool {
        switch scalar.value {
        case 0x002D, 0x058A, 0x2010, 0x2011, 0x2212, 0xFE63, 0xFF0D: true
        default: false
        }
    }

    private static func isSpace(at index: Int, in scalars: [Unicode.Scalar]) -> Bool {
        guard scalars[index] == " " else { return false }
        return scalars.dropFirst(index + 1).first.map { !Self.isMark($0) } ?? true
    }

    private static func words(of string: String) -> [String] {
        let scalars = Self.scalars(of: string)
        var words: [String] = []
        var word = String.UnicodeScalarView()
        for index in scalars.indices {
            guard Self.isSpace(at: index, in: scalars) else {
                word.append(scalars[index])
                continue
            }
            if !word.isEmpty { words.append(String(word)) }
            word = .init()
        }
        if !word.isEmpty { words.append(String(word)) }
        return words
    }

    private static func removing(_ string: String, where removes: (Unicode.Scalar) -> Bool) -> String {
        let scalars = Self.scalars(of: string)
        var kept = String.UnicodeScalarView()
        for index in scalars.indices {
            let isFollowedByMark = scalars.dropFirst(index + 1).first.map(Self.isMark) ?? false
            if removes(scalars[index]) && !isFollowedByMark { continue }
            kept.append(scalars[index])
        }
        return String(kept)
    }
}
