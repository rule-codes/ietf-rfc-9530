import Byte
import IETF_RFC_9110
import IETF_RFC_9530
import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9530.Integrity Tests` {

    static let hello = #"{"hello": "world"}"#

    static let title = #"{"title": "New Title"}"# + "\n"

    static let book = "{\n  \"id\": \"123\",\n  \"title\": \"New Title\"\n}\n"

    static let status = """
        {
          "status": "created",
          "id": "123",
          "ts": 1569327729,
          "instance": "/books/123"
        }

        """

    static let missing = """
        {
          "title": "Not Found",
          "detail": "Cannot PATCH a non-existent resource",
          "status": 404
        }

        """

    static let brotli: [UInt8] = [
        0x0B, 0x09, 0x80, 0x7B, 0x22, 0x68, 0x65, 0x6C, 0x6C, 0x6F, 0x22, 0x3A, 0x20, 0x22, 0x77, 0x6F, 0x72, 0x6C, 0x64,
        0x22, 0x7D, 0x0A, 0x03,
    ]

    static func integrity(_ text: String) throws -> IETF.RFC.`9530`.Integrity {
        try .init([.init(text)])
    }

    @Test(
        arguments: [
            (hello + "\n", "sha-256=:RK/0qy18MlBSVnWgjwz6lZEWjP/lF5HF9bvEF8FabDg=:"),
            ("", "sha-256=:47DEQpj8HBSa+/TImW+5JCeuQeRkm5NMpJWZG3hSuFU=:"),
            ("\"world\"}\n", "sha-256=:jjcgBDWNAtbYUXI37CVG3gRuGOAjaaDRGpIUFsdyepQ=:"),
            (title, "sha-256=:mEkdbO7Srd9LIOegftO0aBX+VPTVz7/CSHes2Z27gc4=:"),
            (book, "sha-256=:uVSlinTTdQUwm2On4k8TJUikGN1bf/Ds8WPX4oe0h9I=:"),
            (status, "sha-256=:yXIGDTN5VrfoyisKlXgRKUHHMs35SNtyC3szSz1dbO8=:"),
            (missing, "sha-256=:EXB0S2VF2H7ijkAVJkH1Sm0pBho0iDZcvVUHHXTTZSA=:"),
            (hello, "sha-256=:X48E9qOokqqrvdts8nOJRJN3OWDUoyWxBf7kbu9DBPE=:"),
        ]
    )
    func `gives the SHA-256 digests of appendix B and appendix D`(content: String, field: String) throws {
        let bytes = [Byte](utf8: content)
        #expect(try IETF.RFC.`9530`.Integrity(of: bytes).value?.text == field)
        try Self.integrity(field).verify(bytes)
    }

    @Test(
        arguments: [
            (
                hello,
                "sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLvRwEmTHWXvJwew==:"
            ),
            (
                hello + "\n",
                "sha-512=:YMAam51Jz/jOATT6/zvHrLVgOYTGFy1d6GJiOHTohq4yP+pgk4vf2aCsyRZOtw8MjkM7iw7yZ/WkppmM44T3qg==:"
            ),
        ]
    )
    func `gives the SHA-512 digests of appendix C and appendix D`(content: String, field: String) throws {
        let bytes = [Byte](utf8: content)
        #expect(try IETF.RFC.`9530`.Integrity(of: bytes, by: [.sha512]).value?.text == field)
        try Self.integrity(field).verify(bytes)
    }

    @Test
    func `checks the two digests of B 6, made of a stream that begins 0B 09, where the RFC prints 8B 08`() throws {
        let lines = try [
            "sha-256=:d435Qo+nKZ+gLcUHn7GQtQ72hiBVAgqoLsZnZPiTGPk=:",
            "sha-512=:db7fdBbgZMgX1Wb2MjA8zZj+rSNgfmDCEEXM8qLWfpfoNY0sCpHAzZbj09X1/7HAb7Od5Qfto4QpuBsFbUO3dQ==:",
        ].map { try IETF.RFC.`9110`.Field.Value($0) }
        let bytes = Self.brotli.map(Byte.init(bitPattern:))
        let integrity = try IETF.RFC.`9530`.Integrity(lines)
        try integrity.verify(bytes)
        #expect(integrity.algorithms == [.sha256, .sha512])
        #expect(try integrity == IETF.RFC.`9530`.Integrity(of: bytes, by: [.sha256, .sha512]))
        #expect(integrity.value?.text == lines.map(\.text).joined(separator: ", "))
    }

    @Test
    func `changed bytes fail, whichever accepted algorithm sees it`() throws {
        let bytes = [Byte](utf8: Self.hello)
        let integrity = try IETF.RFC.`9530`.Integrity(of: bytes, by: [.sha256])
        #expect(throws: IETF.RFC.`9530`.Error.mismatch(.sha256)) { try integrity.verify([Byte](utf8: Self.title)) }
        var mixed = try IETF.RFC.`9530`.Integrity(of: bytes, by: [.sha512])
        mixed[.sha256] = []
        #expect(throws: IETF.RFC.`9530`.Error.mismatch(.sha256)) { try mixed.verify(bytes) }
        try mixed.verify(bytes, accepting: [.sha512])
    }

    @Test
    func `a digest of another algorithm is kept and is no proof`() throws {
        let field = "md5=:Sd/dVLAcvNLSq16eXua5uQ==:"
        let bytes = [Byte](utf8: Self.hello)
        let integrity = try Self.integrity(field)
        #expect(integrity.value?.text == field)
        #expect(integrity[.md5]?.count == 16)
        #expect(throws: IETF.RFC.`9530`.Error.missing) { try integrity.verify(bytes) }
        #expect(throws: IETF.RFC.`9530`.Error.unsupported(.md5)) { try integrity.verify(bytes, accepting: [.md5]) }
        #expect(throws: IETF.RFC.`9530`.Error.unsupported(.sha)) { try IETF.RFC.`9530`.Integrity(of: bytes, by: [.sha]) }
    }

    @Test
    func `a field that is no dictionary of byte sequences is refused`() throws {
        #expect(throws: IETF.RFC.`9530`.Error.field(.end)) { try Self.integrity("sha-256=") }
        for value in ["1", "(:AA==:)", "abc", "\"AA==\""] {
            #expect(throws: IETF.RFC.`9530`.Error.value(.sha256)) { try Self.integrity("sha-256=\(value)") }
        }
        #expect(throws: IETF.RFC.`9530`.Error.field(.character(0x40))) { try Self.integrity("sha-256=@1") }
    }

    @Test
    func `no digest is no field`() throws {
        #expect(IETF.RFC.`9530`.Integrity().value == nil)
        #expect(try IETF.RFC.`9530`.Integrity([IETF.RFC.`9110`.Field.Value]()) == .init())
        #expect(throws: IETF.RFC.`9530`.Error.missing) { try IETF.RFC.`9530`.Integrity().verify([]) }
    }
}
