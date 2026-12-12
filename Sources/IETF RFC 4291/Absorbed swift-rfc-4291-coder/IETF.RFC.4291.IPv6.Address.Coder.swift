#if Coder
    import ASCII
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`4291`.IPv6.Address {
        public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`4291`.IPv6.Address.Coder {
        public typealias Output = IETF.RFC.`4291`.IPv6.Address

        public typealias Failure = IETF.RFC.`4291`.IPv6.Address.Error

        @inlinable
        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            var run = IETF.RFC.`4291`.IPv6.Address.Text.Run()
            var overflow: [Byte] = []
            while true {
                let mark = input.checkpoint
                guard let byte = input.next(), Self.isAddressByte(byte.bitPattern) else {
                    input.seek(to: mark)
                    break
                }
                if overflow.isEmpty && run.count < IETF.RFC.`4291`.IPv6.Address.Text.Run.capacity {
                    run.append(byte)
                } else {
                    if overflow.isEmpty {
                        overflow.append(contentsOf: run)
                    }
                    overflow.append(byte)
                }
            }

            do throws(Failure) {
                if overflow.isEmpty {
                    return try IETF.RFC.`4291`.IPv6.Address(ascii: run)
                }
                return try IETF.RFC.`4291`.IPv6.Address(ascii: overflow)
            } catch {
                input.seek(to: start)
                throw error
            }
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            IETF.RFC.`4291`.IPv6.Address.Text.Full.write(output) { buffer.append($0.byte) }
        }

        @usableFromInline
        static func isAddressByte(_ byte: UInt8) -> Bool {
            (0x30...0x39).contains(byte)
                || (0x41...0x46).contains(byte)
                || (0x61...0x66).contains(byte)
                || byte == 0x3A
                || byte == 0x2E
        }
    }
#endif
