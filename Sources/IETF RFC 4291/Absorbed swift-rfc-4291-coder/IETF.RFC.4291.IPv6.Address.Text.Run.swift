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
        var startIndex: Int { 0 }

        @inlinable
        var endIndex: Int { count }

        @inlinable
        subscript(position: Int) -> Byte { storage[position] }

        @inlinable
        mutating func append(_ byte: Byte) -> Bool {
            guard count < 45 else { return false }
            storage[count] = byte
            count += 1
            return true
        }
    }
#endif
