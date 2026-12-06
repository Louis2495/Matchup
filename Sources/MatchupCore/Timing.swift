public enum Timing {
    public static func milliseconds(_ duration: Duration) -> Int {
        let parts = duration.components
        return Int(parts.seconds) * 1000 + Int(parts.attoseconds / 1_000_000_000_000_000)
    }

    public static func tenSecondError(_ elapsed: Int) -> Int { abs(10_000 - elapsed) }

    public static func winner(first: Int?, second: Int?) -> Player? {
        switch (first, second) {
        case (.none, .none): return nil
        case (.some, .none): return .one
        case (.none, .some): return .two
        case let (first?, second?):
            if first == second { return nil }
            return first < second ? .one : .two
        }
    }
}
