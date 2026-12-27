public import Byte
import NIST_FIPS_180

extension IETF.RFC.`9530`.Algorithm {

    public func digest(of bytes: [Byte]) throws(IETF.RFC.`9530`.Error) -> [Byte] {
        switch self {
        case .sha512: NIST.FIPS.`180`.SHA512.digest(bytes).bytes
        case .sha256: NIST.FIPS.`180`.SHA256.digest(bytes).bytes
        default: throw .unsupported(self)
        }
    }
}
