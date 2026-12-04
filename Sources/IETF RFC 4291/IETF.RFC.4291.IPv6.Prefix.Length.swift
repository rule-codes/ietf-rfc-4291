extension IETF.RFC.`4291`.IPv6.Prefix {

    /// The number of leftmost contiguous bits of an address that make up a prefix,
    /// from 0 to 128 (RFC 4291 section 2.3, the `prefix-length` in `address/prefix-length`).
    public struct Length: Sendable {

        /// The number of bits, from 0 to 128.
        public let bits: UInt8

        /// A prefix length of `bits` bits, or `nil` when `bits` is not in `0...128`.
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

    /// A prefix length written as a literal, as in `address.prefix(64)`.
    ///
    /// - Precondition: `value` is in `0...128`.
    public init(integerLiteral value: UInt8) {
        precondition(value <= 128, "An IPv6 prefix length is from 0 to 128, got \(value)")
        self.bits = value
    }
}
