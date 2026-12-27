public import IETF_RFC_9110
import IETF_RFC_9651

extension IETF.RFC.`9530` {

    public struct Preferences: Hashable, Sendable {

        var members: IETF.RFC.`9651`.OrderedMap<Preference>

        public init() {
            members = .init()
        }
    }
}

extension IETF.RFC.`9530`.Preferences {

    public init(_ lines: [IETF.RFC.`9110`.Field.Value]) throws(IETF.RFC.`9530`.Error) {
        self.init()
        for (key, member) in try IETF.RFC.`9530`.dictionary(lines) {
            guard case .item(let item) = member, case .integer(let integer) = item.value else {
                throw .value(.init(key))
            }
            members[key] = try .init(integer.value)
        }
    }

    public subscript(algorithm: IETF.RFC.`9530`.Algorithm) -> IETF.RFC.`9530`.Preference? {
        get { members[algorithm.key] }
        set { members[algorithm.key] = newValue }
    }

    public var algorithms: [IETF.RFC.`9530`.Algorithm] {
        members.map { .init($0.key) }
    }

    public var value: IETF.RFC.`9110`.Field.Value? {
        guard !members.isEmpty else { return nil }
        var text = ""
        for (key, preference) in members {
            if !text.isEmpty { text += ", " }
            text += "\(key.text)=\(preference.weight)"
        }
        return .init(unchecked: text)
    }

    public func preferred(among algorithms: [IETF.RFC.`9530`.Algorithm]) -> IETF.RFC.`9530`.Algorithm? {
        var best: (algorithm: IETF.RFC.`9530`.Algorithm, preference: IETF.RFC.`9530`.Preference)?
        for algorithm in algorithms {
            guard let preference = self[algorithm], preference.isAcceptable else { continue }
            if let best, best.preference >= preference { continue }
            best = (algorithm, preference)
        }
        return best?.algorithm
    }
}
