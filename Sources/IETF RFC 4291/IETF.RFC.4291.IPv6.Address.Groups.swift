extension IETF.RFC.`4291`.IPv6.Address {

    @usableFromInline
    struct Groups {
        @usableFromInline
        var values: InlineArray<8, UInt16>

        @usableFromInline
        var count: Int

        @inlinable
        init() {
            values = .init(repeating: 0)
            count = 0
        }
    }
}

extension IETF.RFC.`4291`.IPv6.Address.Groups {

    @inlinable
    mutating func append(_ value: UInt16) {
        if count < 8 { values[count] = value }
        count += 1
    }

    @inlinable
    mutating func append(contentsOf other: Self) {
        for index in 0..<Swift::min(other.count, 8) { append(other.values[index]) }
        count += Swift::max(other.count - 8, 0)
    }
}
