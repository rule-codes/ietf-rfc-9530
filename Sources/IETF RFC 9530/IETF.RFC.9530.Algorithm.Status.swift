extension IETF.RFC.`9530`.Algorithm {

    @frozen public enum Status: Hashable {
        case active
        case provisional
        case deprecated
    }
}
