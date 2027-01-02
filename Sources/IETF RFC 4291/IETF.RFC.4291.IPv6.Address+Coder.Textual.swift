#if Coder
    import Byte
    public import Coder

    extension IETF.RFC.`4291`.IPv6.Address: Coder::Coder.Textual {

        public init(coded text: Swift::String) throws(Coder::Coder.Refusal) {
            do throws(IETF.RFC.`4291`.IPv6.Address.Error) {
                try self.init(ascii: [Byte](bitPatterns: text.utf8))
            } catch {
                throw Coder::Coder.Refusal(expected: "IPv6 address", text: text)
            }
        }

        public var coded: Swift::String { description }
    }
#endif
