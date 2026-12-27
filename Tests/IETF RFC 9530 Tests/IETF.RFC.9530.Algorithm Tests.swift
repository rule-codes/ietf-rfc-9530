import IETF_RFC_9110
import IETF_RFC_9530
import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9530.Algorithm Tests` {

    @Test
    func `the registry of section 7 2 gives each status`() throws {
        for algorithm in [IETF.RFC.`9530`.Algorithm.sha512, .sha256] { #expect(algorithm.status == .active) }
        for algorithm in [IETF.RFC.`9530`.Algorithm.md5, .sha, .unixsum, .unixcksum, .adler, .crc32c] {
            #expect(algorithm.status == .deprecated)
            #expect(try IETF.RFC.`9651`.Key(algorithm.description) == algorithm.key)
        }
        #expect(IETF.RFC.`9530`.Algorithm(try .init("sha3-256")).status == nil)
    }

    @Test
    func `the four fields have the names of the document`() {
        let names: [IETF.RFC.`9110`.Field.Name] = [.contentDigest, .reprDigest, .wantContentDigest, .wantReprDigest]
        #expect(names.map(\.description) == ["Content-Digest", "Repr-Digest", "Want-Content-Digest", "Want-Repr-Digest"])
    }

    @Test
    func `each failure says what is wrong`() {
        let errors: [IETF.RFC.`9530`.Error] = [
            .field(.end), .value(.sha256), .weight, .unsupported(.md5), .missing, .mismatch(.sha512),
        ]
        #expect(Set(errors.map(\.description)).count == errors.count)
    }
}
