public import Byte
public import IETF_RFC_9110
import IETF_RFC_9651

extension IETF.RFC.`9530` {

    public struct Integrity: Hashable, Sendable {

        var digests: IETF.RFC.`9651`.OrderedMap<[Byte]>

        public init() {
            digests = .init()
        }
    }
}

extension IETF.RFC.`9530`.Integrity {

    public init(
        of bytes: [Byte],
        by algorithms: [IETF.RFC.`9530`.Algorithm] = [.sha256]
    ) throws(IETF.RFC.`9530`.Error) {
        self.init()
        for algorithm in algorithms { self[algorithm] = try algorithm.digest(of: bytes) }
    }

    public init(_ lines: [IETF.RFC.`9110`.Field.Value]) throws(IETF.RFC.`9530`.Error) {
        self.init()
        for (key, member) in try IETF.RFC.`9530`.dictionary(lines) {
            guard case .item(let item) = member, case .byteSequence(let digest) = item.value else {
                throw .value(.init(key))
            }
            digests[key] = digest
        }
    }

    public subscript(algorithm: IETF.RFC.`9530`.Algorithm) -> [Byte]? {
        get { digests[algorithm.key] }
        set { digests[algorithm.key] = newValue }
    }

    public var algorithms: [IETF.RFC.`9530`.Algorithm] {
        digests.map { .init($0.key) }
    }

    public var value: IETF.RFC.`9110`.Field.Value? {
        var dictionary = IETF.RFC.`9651`.Dictionary()
        for (key, digest) in digests { dictionary[key] = .item(.init(.byteSequence(digest))) }
        return dictionary.text.map(IETF.RFC.`9110`.Field.Value.init(unchecked:))
    }
}

extension IETF.RFC.`9530`.Integrity {

    public func verify(
        _ bytes: [Byte],
        accepting accepted: [IETF.RFC.`9530`.Algorithm] = [.sha512, .sha256]
    ) throws(IETF.RFC.`9530`.Error) {
        var isVerified = false
        for algorithm in accepted {
            guard let digest = self[algorithm] else { continue }
            guard try algorithm.digest(of: bytes) == digest else { throw .mismatch(algorithm) }
            isVerified = true
        }
        guard isVerified else { throw .missing }
    }
}
