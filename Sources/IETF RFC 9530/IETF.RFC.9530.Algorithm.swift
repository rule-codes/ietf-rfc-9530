public import IETF_RFC_9651

extension IETF.RFC.`9530` {

    @frozen public struct Algorithm: Hashable {

        public let key: IETF.RFC.`9651`.Key

        public init(_ key: IETF.RFC.`9651`.Key) {
            self.key = key
        }
    }
}

extension IETF.RFC.`9530`.Algorithm {

    public static let sha512 = Self(.init(unchecked: "sha-512"))

    public static let sha256 = Self(.init(unchecked: "sha-256"))

    public static let md5 = Self(.init(unchecked: "md5"))

    public static let sha = Self(.init(unchecked: "sha"))

    public static let unixsum = Self(.init(unchecked: "unixsum"))

    public static let unixcksum = Self(.init(unchecked: "unixcksum"))

    public static let adler = Self(.init(unchecked: "adler"))

    public static let crc32c = Self(.init(unchecked: "crc32c"))
}

extension IETF.RFC.`9530`.Algorithm {

    public var status: IETF.RFC.`9530`.Algorithm.Status? {
        switch self {
        case .sha512, .sha256: .active
        case .md5, .sha, .unixsum, .unixcksum, .adler, .crc32c: .deprecated
        default: nil
        }
    }
}

extension IETF.RFC.`9530`.Algorithm: CustomStringConvertible {

    public var description: String { key.text }
}
