extension IETF.RFC.`4291`.IPv6.Prefix {

    public struct Length: Sendable {

        public let bits: UInt8

        public init?<Bits: BinaryInteger>(_ bits: Bits) {
            guard bits >= 0, bits <= 128 else { return nil }
            self.bits = UInt8(bits)
        }
    }
}

extension IETF.RFC.`4291`.IPv6.Prefix.Length: Hashable {}

extension IETF.RFC.`4291`.IPv6.Prefix.Length: Comparable {
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.bits < rhs.bits
    }
}

extension IETF.RFC.`4291`.IPv6.Prefix.Length: ExpressibleByIntegerLiteral {

    public init(integerLiteral value: UInt8) {
        precondition(value <= 128, "An IPv6 prefix length is from 0 to 128, got \(value)")
        self.bits = value
    }
}
