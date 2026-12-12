#if Coder
    public import Byte

    extension IETF.RFC.`4291`.IPv6.Address.Text {

        @usableFromInline
        struct Run {
            @usableFromInline
            var storage = InlineArray<45, Byte>(repeating: Byte(bitPattern: 0))

            @usableFromInline
            var count = 0

            @inlinable
            init() {}
        }
    }

    extension IETF.RFC.`4291`.IPv6.Address.Text.Run: RandomAccessCollection {

        @inlinable
        static var capacity: Int { 45 }

        @inlinable
        var startIndex: Int { 0 }

        @inlinable
        var endIndex: Int { count }

        @inlinable
        subscript(position: Int) -> Byte { storage[position] }

        @inlinable
        mutating func append(_ byte: Byte) {
            storage[count] = byte
            count += 1
        }
    }
#endif
