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

            var octets = source.makeIterator()
            let address = IETF.RFC.`4291`.IPv6.Address(octets: &octets)
            source.removeFirst(16)
            return address
        }
    }
#endif
