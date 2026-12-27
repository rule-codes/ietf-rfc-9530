import IETF_RFC_9110
import IETF_RFC_9651

extension IETF.RFC.`9530` {

    static func dictionary(_ lines: [IETF.RFC.`9110`.Field.Value]) throws(Error) -> IETF.RFC.`9651`.Dictionary {
        do throws(IETF.RFC.`9651`.Error) {
            return try IETF.RFC.`9651`.Dictionary(lines, edition: .`8941`)
        } catch {
            throw .field(error)
        }
    }
}
