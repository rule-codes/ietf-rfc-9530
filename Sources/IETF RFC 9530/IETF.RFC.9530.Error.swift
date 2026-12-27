public import IETF_RFC_9651

extension IETF.RFC.`9530` {

    @frozen public enum Error: Swift.Error, Hashable {
        case field(IETF.RFC.`9651`.Error)
        case value(Algorithm)
        case weight
        case unsupported(Algorithm)
        case missing
        case mismatch(Algorithm)
    }
}

extension IETF.RFC.`9530`.Error: CustomStringConvertible {

    public var description: String {
        switch self {
        case .field(let error): "The field is no dictionary of structured fields: \(error)"
        case .value(let algorithm): "The value of '\(algorithm)' is not of the type that the field asks for"
        case .weight: "A preference is a whole number from 0 to 10"
        case .unsupported(let algorithm): "No digest is computed here with '\(algorithm)'"
        case .missing: "The field holds no digest of an accepted algorithm"
        case .mismatch(let algorithm): "The bytes do not have the digest that the field gives for '\(algorithm)'"
        }
    }
}
