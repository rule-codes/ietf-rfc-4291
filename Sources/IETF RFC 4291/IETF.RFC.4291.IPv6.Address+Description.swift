extension IETF.RFC.`4291`.IPv6.Address: CustomStringConvertible {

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
