public import IETF_RFC
public import IETF_RFC_9110

extension IETF.RFC.`9110`.Field.Name {

    public static var contentDigest: Self { Self(unchecked: "Content-Digest") }

    public static var reprDigest: Self { Self(unchecked: "Repr-Digest") }

    public static var wantContentDigest: Self { Self(unchecked: "Want-Content-Digest") }

    public static var wantReprDigest: Self { Self(unchecked: "Want-Repr-Digest") }
}
