#if Coder
    import Coder
    import IETF_RFC_4291
    import Testing

    @Suite struct `IETF.RFC.4291.IPv6.Address+Coder.Textual Tests` {

        @Test func `an IPv6 address is coded as its text, with the longest run of zeros shortened`() throws {
            #expect(try IETF.RFC.`4291`.IPv6.Address(coded: "2001:DB8:0:0:0:0:0:1").coded == "2001:db8::1")
        }

        @Test func `a text that is no IPv6 address is refused in exact words`() {
            #expect(throws: Coder::Coder.Refusal(expected: "IPv6 address", found: #""1::2::3""#)) {
                try IETF.RFC.`4291`.IPv6.Address(coded: "1::2::3")
            }
        }
    }
#endif
