extension IETF.RFC.`4291`.IPv6.Address {

    /// The address with its first `length` bits kept and every bit after them set to zero.
    ///
    /// RFC 4291 section 2.3 writes an address prefix as `address/prefix-length`, where the
    /// length counts the leftmost contiguous bits that make up the prefix. This returns that
    /// prefix as an address, so `2001:db8:1:2:3:4:5:6` with a length of 64 gives
    /// `2001:db8:1:2::`.
    ///
    /// A `/64` identifies one network. It is the usual unit when one client is counted,
    /// for example as the key of a rate limit, because one host can use any address
    /// inside its `/64`.
    ///
    /// - Parameter length: The number of leftmost bits to keep. A length of 0 gives `::`;
    ///   a length of 128 gives the address unchanged.
    public func prefix(_ length: IETF.RFC.`4291`.IPv6.Prefix.Length) -> Self {
        let bits = Int(length.bits)

        func masked(_ segment: UInt16, at index: Int) -> UInt16 {
            let kept = Swift::min(Swift::max(bits - index * 16, 0), 16)
            return segment & ~(UInt16.max >> kept)
        }

        return Self(
            masked(segments.0, at: 0),
            masked(segments.1, at: 1),
            masked(segments.2, at: 2),
            masked(segments.3, at: 3),
            masked(segments.4, at: 4),
            masked(segments.5, at: 5),
            masked(segments.6, at: 6),
            masked(segments.7, at: 7)
        )
    }
}
