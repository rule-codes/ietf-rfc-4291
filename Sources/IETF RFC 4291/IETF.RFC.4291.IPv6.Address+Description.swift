extension IETF.RFC.`4291`.IPv6.Address: CustomStringConvertible {

    public var description: String {
        let fields: InlineArray<8, UInt16> = [
            segments.0, segments.1, segments.2, segments.3,
            segments.4, segments.5, segments.6, segments.7,
        ]
        var start = 0
        var end = 0
        var zeros = 0
        for index in fields.indices {
            zeros = fields[index] == 0 ? zeros &+ 1 : 0
            if zeros >= 2, zeros > end &- start {
                start = index &+ 1 &- zeros
                end = index &+ 1
            }
        }
        var text = ""
        for index in fields.indices {
            if index == start, start < end { text += "::" }
            if index >= start, index < end { continue }
            if index > 0, index != end { text += ":" }
            text += String(fields[index], radix: 16)
        }
        return text
    }
}
