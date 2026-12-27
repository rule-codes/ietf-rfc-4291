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
        if count < 8 {
            values[count] = value
            count += 1
        } else {
            count = 9
        }
    }

    @inlinable
    mutating func append(contentsOf other: Self) {
        for index in other.values.indices where index < other.count { append(other.values[index]) }
        if other.count > 8 { count = 9 }
    }
}
