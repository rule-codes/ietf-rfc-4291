#if Coder
    public import Binary
    public import Binary_Parser
    public import Byte

    extension IETF.RFC.`4291`.IPv6.Address: Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ address: borrowing IETF.RFC.`4291`.IPv6.Address,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            let s = address.segments
            func append(_ segment: UInt16) {
                buffer.append(Byte(bitPattern: UInt8(truncatingIfNeeded: segment >> 8)))
                buffer.append(Byte(bitPattern: UInt8(truncatingIfNeeded: segment)))
            }
            append(s.0)
            append(s.1)
            append(s.2)
            append(s.3)
            append(s.4)
            append(s.5)
            append(s.6)
            append(s.7)
        }
    }

    extension IETF.RFC.`4291`.IPv6.Address: Binary.Parseable {

        @inlinable
        public static func parse<Source: RangeReplaceableCollection>(
            from source: inout Source
        ) throws(Binary.Parse.Failure) -> IETF.RFC.`4291`.IPv6.Address
        where Source.Element == Byte {
            guard source.count >= 16 else {
                throw .insufficient(needed: 16)
            }

            var iterator = source.makeIterator()
            func next16() -> UInt16 {
                guard let high = iterator.next(), let low = iterator.next() else {
                    preconditionFailure("The byte count was checked to be 16 before iterating")
                }
                let hi = UInt16(high.bitPattern)
                let lo = UInt16(low.bitPattern)
                return (hi << 8) | lo
            }
            let s0 = next16()
            let s1 = next16()
            let s2 = next16()
            let s3 = next16()
            let s4 = next16()
            let s5 = next16()
            let s6 = next16()
            let s7 = next16()
            source.removeFirst(16)

            return IETF.RFC.`4291`.IPv6.Address(s0, s1, s2, s3, s4, s5, s6, s7)
        }
    }
#endif
