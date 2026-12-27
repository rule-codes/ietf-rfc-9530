import IETF_RFC_9110
import IETF_RFC_9530
import Testing

@Suite struct `IETF.RFC.9530.Preferences Tests` {

    static func preferences(_ text: String) throws -> IETF.RFC.`9530`.Preferences {
        try .init([.init(text)])
    }

    @Test(arguments: ["sha-256=1", "sha-512=3, sha-256=10, unixsum=0", "sha-256=3, sha=10", "sha=10"])
    func `reads and writes the examples of section 4 and appendix C`(text: String) throws {
        #expect(try Self.preferences(text).value?.text == text)
    }

    @Test
    func `the highest weight wins, and 0 is not acceptable`() throws {
        let preferences = try Self.preferences("sha-512=3, sha-256=10, unixsum=0")
        #expect(preferences.algorithms == [.sha512, .sha256, .unixsum])
        #expect(preferences.preferred(among: [.sha512, .sha256]) == .sha256)
        #expect(preferences.preferred(among: [.sha512, .unixsum]) == .sha512)
        #expect(preferences.preferred(among: [.unixsum]) == nil)
        #expect(preferences.preferred(among: [.md5]) == nil)
    }

    @Test
    func `equal weights leave the first one offered`() throws {
        let preferences = try Self.preferences("sha-256=5, sha-512=5")
        #expect(preferences.preferred(among: [.sha512, .sha256]) == .sha512)
    }

    @Test
    func `is made from algorithms and weights`() throws {
        var preferences = IETF.RFC.`9530`.Preferences()
        #expect(preferences.value == nil)
        preferences[.sha512] = try .init(10)
        preferences[.sha256] = try .init(1)
        #expect(preferences.value?.text == "sha-512=10, sha-256=1")
        #expect(preferences[.sha256]?.weight == 1)
    }

    @Test(arguments: ["sha-256=11", "sha-256=-1", "sha-256=999"])
    func `a weight outside 0 to 10 is refused`(text: String) {
        #expect(throws: IETF.RFC.`9530`.Error.weight) { try Self.preferences(text) }
    }

    @Test(arguments: ["sha-256", "sha-256=1.0", "sha-256=(1)"])
    func `a value that is no integer is refused`(text: String) {
        #expect(throws: IETF.RFC.`9530`.Error.value(.sha256)) { try Self.preferences(text) }
    }
}
