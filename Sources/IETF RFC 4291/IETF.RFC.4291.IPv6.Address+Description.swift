extension IETF.RFC.`4291`.IPv6.Address: CustomStringConvertible {

    /// The address as text in the canonical form of RFC 5952 section 4.
    ///
    /// Each 16-bit field is written in lowercase hexadecimal without leading zeros. The longest
    /// run of two or more zero fields is written as `::`; when two runs are equally long, the first
    /// one is. So `2001:0db8:0001:0002:0000:0000:0000:0000` is written `2001:db8:1:2::`.
    ///
    /// This form needs no trait. The Coder trait adds serializers for the other text forms.
    public var description: String {
        let fields = [
            segments.0, segments.1, segments.2, segments.3,
            segments.4, segments.5, segments.6, segments.7,
        ]
        var best: Range<Int>? = nil
        var index = 0
        while index < fields.count {
            guard fields[index] == 0 else {
                index += 1
                continue
            }
            var end = index
            while end < fields.count, fields[end] == 0 { end += 1 }
            if end - index >= 2, end - index > (best?.count ?? 0) {
                best = index..<end
            }
            index = end
        }
        func hex(_ range: Range<Int>) -> String {
            fields[range].map { String($0, radix: 16) }.joined(separator: ":")
        }
        guard let best else { return hex(0..<fields.count) }
        return hex(0..<best.lowerBound) + "::" + hex(best.upperBound..<fields.count)
    }
}
