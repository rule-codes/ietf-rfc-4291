#if Coder
    public import ASCII
    import ASCII_Grammar
    public import Serializer

    extension IETF.RFC.`4291`.IPv6.Address.Text {

        public struct Full: Serializer::Serializing {

            public init() {}
        }
    }

    extension IETF.RFC.`4291`.IPv6.Address.Text.Full {
        public typealias Output = IETF.RFC.`4291`.IPv6.Address
        public typealias Buffer = [ASCII.Code]
        public typealias Failure = Never

        public borrowing func serialize(
            _ address: IETF.RFC.`4291`.IPv6.Address,
            into buffer: inout [ASCII.Code]
        ) {
            buffer.reserveCapacity(39)
            Self.write(address) { buffer.append($0) }
        }

        static func write(
            _ address: IETF.RFC.`4291`.IPv6.Address,
            _ append: (ASCII.Code) -> Void
        ) {
            let s = address.segments
            func group(_ segment: UInt16) {
                var shift: UInt16 = 12
                while true {
                    let nibble = UInt8((segment >> shift) & 0xF)
                    let code =
                        nibble < 10
                        ? ASCII.Code(ASCII.Code.`0`.underlying &+ nibble)
                        : ASCII.Code(ASCII.Code.a.underlying &+ (nibble &- 10))
                    append(code)
                    if shift == 0 { break }
                    shift &-= 4
                }
            }
            func separated(_ segment: UInt16) {
                append(ASCII.Code.colon)
                group(segment)
            }
            group(s.0)
            separated(s.1)
            separated(s.2)
            separated(s.3)
            separated(s.4)
            separated(s.5)
            separated(s.6)
            separated(s.7)
        }
    }

    extension Serializer::Serializing where Self == IETF.RFC.`4291`.IPv6.Address.Text.Full {

        public static var full: IETF.RFC.`4291`.IPv6.Address.Text.Full { .init() }
    }

    extension IETF.RFC.`4291`.IPv6.Address.Text.Full: Swift.Sendable {}
    extension IETF.RFC.`4291`.IPv6.Address.Text.Full: Swift.Equatable {}
    extension IETF.RFC.`4291`.IPv6.Address.Text.Full: Swift.Hashable {}
#endif
