extension IETF.RFC.`9530` {

    @frozen public struct Preference: Hashable {

        public let weight: UInt8

        public init(_ weight: some BinaryInteger) throws(Error) {
            guard let weight = UInt8(exactly: weight), weight <= 10 else { throw .weight }
            self.weight = weight
        }
    }
}

extension IETF.RFC.`9530`.Preference {

    public var isAcceptable: Bool { weight > 0 }
}

extension IETF.RFC.`9530`.Preference: Comparable {

    public static func < (lhs: Self, rhs: Self) -> Bool { lhs.weight < rhs.weight }
}
