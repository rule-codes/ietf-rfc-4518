extension IETF.RFC.`4518` {

    @frozen public enum Matching: Hashable {

        case caseIgnore

        case caseExact

        case numericString

        case telephoneNumber
    }
}
