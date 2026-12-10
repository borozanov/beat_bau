import Foundation

/// The stars a won battle earns. A win always earns at least one: there is no failure. Fewer
/// hints and retries earn more, which gives a reason for a rematch.
public enum Stars {
    public static let most = 3
    public static let fewest = 1
    /// The most hints and retries together that still earn two stars.
    public static let mistakesForTwo = 2

    /// 3 with no hints or retries, 2 with up to two, otherwise 1.
    public static func earned(hints: Int, retries: Int) -> Int {
        switch hints + retries {
        case ...0: most
        case ...mistakesForTwo: most - 1
        default: fewest
        }
    }
}
