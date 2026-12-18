import Foundation

/// The parse requests of `State`. A request that arrives while a parse is running doesn't start a
/// second, concurrent parse: it makes the running one do another pass once done. The requests that
/// arrive during the same pass share that one extra pass.
struct ParseRequests {
    private(set) var isParsing = false
    private var isPassRequested = false

    /// - Returns: whether the caller starts parsing
    mutating func request() -> Bool {
        guard !isParsing else {
            isPassRequested = true
            return false
        }

        isParsing = true
        return true
    }

    /// - Returns: whether the parse runs another pass
    mutating func finishPass() -> Bool {
        guard !isPassRequested else {
            isPassRequested = false
            return true
        }

        isParsing = false
        return false
    }
}
