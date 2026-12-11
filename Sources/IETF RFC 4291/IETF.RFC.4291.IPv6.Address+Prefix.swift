extension IETF.RFC.`4291`.IPv6.Address {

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
