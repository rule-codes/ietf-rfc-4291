#if Coder
    public import ASCII

    extension IETF.RFC.`4291`.IPv6.Address: ASCII.Parseable {}

    extension IETF.RFC.`4291`.IPv6.Address: ASCII.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ address: borrowing IETF.RFC.`4291`.IPv6.Address,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            var codes: [ASCII.Code] = []
            IETF.RFC.`4291`.IPv6.Address.Text.Full().serialize(address, into: &codes)
            buffer.append(contentsOf: codes)
        }
    }
#endif
