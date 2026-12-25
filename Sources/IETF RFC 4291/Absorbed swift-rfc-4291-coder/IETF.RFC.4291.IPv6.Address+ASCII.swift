#if Coder
    public import ASCII
    public import ASCII_Grammar

    extension IETF.RFC.`4291`.IPv6.Address: ASCII.Parseable {}

    extension IETF.RFC.`4291`.IPv6.Address: ASCII.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ address: borrowing IETF.RFC.`4291`.IPv6.Address,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            IETF.RFC.`4291`.IPv6.Address.Text.Full.write(copy address) { buffer.append($0) }
        }
    }
#endif
