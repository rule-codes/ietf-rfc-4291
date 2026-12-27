extension IETF.RFC.`4291`.IPv6.Address {

    public func prefix(_ length: IETF.RFC.`4291`.IPv6.Prefix.Length) -> Self {
        let bits = Int(length.bits)

        func masked(_ segment: UInt16, after offset: Int) -> UInt16 {
            let kept = Swift::min(Swift::max(bits &- offset, 0), 16)
            return segment & ~(UInt16.max >> kept)
        }

        return Self(
            masked(segments.0, after: 0),
            masked(segments.1, after: 16),
            masked(segments.2, after: 32),
            masked(segments.3, after: 48),
            masked(segments.4, after: 64),
            masked(segments.5, after: 80),
            masked(segments.6, after: 96),
            masked(segments.7, after: 112)
        )
    }
}
