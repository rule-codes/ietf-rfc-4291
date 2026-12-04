#if Coder
    public import Serializer

    extension IETF.RFC.`4291`.IPv6.Address {

        public enum Text {}
    }

    extension IETF.RFC.`4291`.IPv6.Address {

        public static func serialize<S: Serializer::Serializing>(
            _ address: IETF.RFC.`4291`.IPv6.Address,
            into buffer: inout S.Buffer,
            serializer: borrowing S
        ) where S.Output == IETF.RFC.`4291`.IPv6.Address, S.Failure == Never {
            serializer.serialize(address, into: &buffer)
        }
    }
#endif
