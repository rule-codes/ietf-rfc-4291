import ASCII
import Byte
import IETF_RFC_4291
import Standard_Library_Extensions_Test_Support
import Testing

enum `RFC 4291 Tests` {}

extension `RFC 4291 Tests` {
    @Suite struct `Address Tests` {}

    @Suite struct `Classification Tests` {}

    @Suite struct `Text Grammar Tests` {}

    @Suite struct `IPv4 Mixed Grammar Tests` {}

    @Suite struct `Octet Tests` {}

    @Suite struct `Prefix Tests` {}
}

extension `RFC 4291 Tests`.`Address Tests` {

    @Test
    func `eight segments construct an address`() {
        let address = IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 0, 0, 0, 1)
        #expect(address.segments.0 == 0x2001)
        #expect(address.segments.1 == 0x0db8)
        #expect(address.segments.7 == 1)
    }

    @Test
    func `the unspecified address is all zeros`() {
        #expect(IETF.RFC.`4291`.IPv6.Address.unspecified == IETF.RFC.`4291`.IPv6.Address(0, 0, 0, 0, 0, 0, 0, 0))
    }

    @Test
    func `the loopback address is ::1`() {
        #expect(IETF.RFC.`4291`.IPv6.Address.loopback == IETF.RFC.`4291`.IPv6.Address(0, 0, 0, 0, 0, 0, 0, 1))
    }

    @Test
    func `addresses are equatable and hashable by segments`() {
        let a = IETF.RFC.`4291`.IPv6.Address(0xfe80, 0, 0, 0, 0, 0, 0, 1)
        let b = IETF.RFC.`4291`.IPv6.Address(0xfe80, 0, 0, 0, 0, 0, 0, 1)
        #expect(a == b)
        #expect(a.hashValue == b.hashValue)
        #expect(Set([a, b]).count == 1)
    }

    @Test
    func `addresses compare segment by segment from the left`() {
        #expect(IETF.RFC.`4291`.IPv6.Address.unspecified < IETF.RFC.`4291`.IPv6.Address.loopback)
        #expect(IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 0, 0, 0, 1) < IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db9, 0, 0, 0, 0, 0, 0))
        #expect(IETF.RFC.`4291`.IPv6.Address(0xfe80, 0, 0, 0, 0, 0, 0, 1) > IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 0, 0, 0, 1))
    }

    @Test(arguments: 0..<8)
    func `the first group that differs decides the order, whatever follows it`(position: Int) {
        func address(_ value: UInt16, then rest: UInt16) -> IETF.RFC.`4291`.IPv6.Address {
            let g = (0..<8).map { $0 < position ? 7 : $0 == position ? value : rest }
            return IETF.RFC.`4291`.IPv6.Address(g[0], g[1], g[2], g[3], g[4], g[5], g[6], g[7])
        }
        #expect(address(1, then: 9) < address(2, then: 0))
        #expect(!(address(2, then: 0) < address(1, then: 9)))
        #expect(!(address(1, then: 9) < address(1, then: 9)))
        #expect(address(1, then: 9) != address(2, then: 9))
    }
}

extension `RFC 4291 Tests`.`Classification Tests` {

    @Test
    func `the unspecified and loopback addresses classify themselves`() {
        #expect(IETF.RFC.`4291`.IPv6.Address.unspecified.is.unspecified)
        #expect(IETF.RFC.`4291`.IPv6.Address.loopback.is.loopback)
        #expect(!IETF.RFC.`4291`.IPv6.Address.loopback.is.globalUnicast)
    }

    @Test
    func `ff00::/8 is multicast`() {
        #expect(IETF.RFC.`4291`.IPv6.Address(0xff02, 0, 0, 0, 0, 0, 0, 1).is.multicast)
        #expect(!IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 0, 0, 0, 1).is.multicast)
    }

    @Test
    func `fe80::/10 is link-local`() {
        #expect(IETF.RFC.`4291`.IPv6.Address(0xfe80, 0, 0, 0, 0, 0, 0, 1).is.linkLocal)
        #expect(IETF.RFC.`4291`.IPv6.Address(0xfebf, 0, 0, 0, 0, 0, 0, 1).is.linkLocal)
        #expect(!IETF.RFC.`4291`.IPv6.Address(0xfec0, 0, 0, 0, 0, 0, 0, 1).is.linkLocal)
    }

    @Test
    func `fc00::/7 is unique local`() {
        #expect(IETF.RFC.`4291`.IPv6.Address(0xfc00, 0, 0, 0, 0, 0, 0, 1).is.uniqueLocal)
        #expect(IETF.RFC.`4291`.IPv6.Address(0xfd12, 0x3456, 0, 0, 0, 0, 0, 1).is.uniqueLocal)
        #expect(!IETF.RFC.`4291`.IPv6.Address(0xfe80, 0, 0, 0, 0, 0, 0, 1).is.uniqueLocal)
    }

    @Test
    func `everything else is global unicast`() {
        #expect(IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 0, 0, 0, 1).is.globalUnicast)
        #expect(!IETF.RFC.`4291`.IPv6.Address(0xfe80, 0, 0, 0, 0, 0, 0, 1).is.globalUnicast)
    }
}

extension `RFC 4291 Tests`.`Text Grammar Tests` {

    @Test
    func `the compressed form validates to segments`() throws {
        #expect(try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "2001:db8::1")) == IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 0, 0, 0, 1))
    }

    @Test
    func `the fully expanded form validates to segments`() throws {
        #expect(
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "2001:0db8:0000:0000:0000:0000:0000:0001"))
                == IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 0, 0, 0, 1)
        )
    }

    @Test
    func `:: is accepted at the start, in the middle and at the end`() throws {
        #expect(try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "::8a2e:7334")) == IETF.RFC.`4291`.IPv6.Address(0, 0, 0, 0, 0, 0, 0x8a2e, 0x7334))
        #expect(try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "2001:db8::8a2e:7334")) == IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 0, 0, 0x8a2e, 0x7334))
        #expect(try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "2001:db8:8a2e:7334::")) == IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0x8a2e, 0x7334, 0, 0, 0, 0))
        #expect(try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "::")) == .unspecified)
        #expect(try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "::1")) == .loopback)
    }

    @Test
    func `empty text is refused`() {
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.empty) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: ""))
        }
    }

    @Test
    func `a second :: is refused`() {
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.multipleCompressions("2001::db8::1")) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "2001::db8::1"))
        }
    }

    @Test
    func `too few and too many segments are refused`() {
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.tooFewSegments("1:2:3")) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "1:2:3"))
        }
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.tooManySegments("1:2:3:4:5:6:7:8:9")) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "1:2:3:4:5:6:7:8:9"))
        }
    }

    @Test
    func `a lone leading or trailing colon is refused`() {
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.invalidFormat(":1:2:3:4:5:6:7:8")) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: ":1:2:3:4:5:6:7:8"))
        }
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.invalidFormat("1:2:3:4:5:6:7:8:")) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "1:2:3:4:5:6:7:8:"))
        }
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.invalidFormat(":1::2")) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: ":1::2"))
        }
    }

    @Test
    func `a trailing colon is refused after ::, too`() {
        for text in ["::1:", "1::2:", "2001:db8::7:bf2e:"] {
            #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.invalidFormat(text)) {
                try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: text))
            }
        }
    }

    @Test
    func `:: must stand for at least one group of zeros`() {
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.tooManySegments("1::2:3:4:5:6:7:8")) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "1::2:3:4:5:6:7:8"))
        }
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.tooManySegments("1:2:3:4:5:6:7:8::")) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "1:2:3:4:5:6:7:8::"))
        }
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.tooManySegments("::1:2:3:4:5:6:7:8")) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "::1:2:3:4:5:6:7:8"))
        }
    }

    @Test
    func `non-hexadecimal characters and oversized segments are refused`() {
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.self) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "not-an-address"))
        }
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.invalidSegment("12345")) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "12345::1"))
        }
    }

    @Test
    func `text outside ASCII is refused as a whole`() {
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.invalidFormat("2001:db8::\u{e9}")) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "2001:db8::\u{e9}"))
        }
    }

    @Test
    func `the first character that is no hexadecimal digit is named`() {
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.invalidCharacter("2001:dxy8::1", code: .x)) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "2001:dxy8::1"))
        }
    }

    @Test
    func `an oversized segment after :: is quoted alone`() {
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.invalidSegment("98765")) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "1:2::3:98765:4"))
        }
    }

    @Test
    func `the largest group of either case validates`() throws {
        #expect(try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "ffff::FFFF")) == IETF.RFC.`4291`.IPv6.Address(0xffff, 0, 0, 0, 0, 0, 0, 0xffff))
    }

    @Test
    func `:: may stand for exactly one group`() throws {
        #expect(try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "1:2:3::5:6:7:8")) == IETF.RFC.`4291`.IPv6.Address(1, 2, 3, 0, 5, 6, 7, 8))
    }

    @Test
    func `far more groups than an address has are refused`() {
        let groups = Array(repeating: "1", count: 40).joined(separator: ":")
        for text in [groups, "::" + groups, groups + "::", groups + "::" + groups] {
            #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.tooManySegments(text)) {
                try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: text))
            }
        }
    }
}

extension `RFC 4291 Tests`.`IPv4 Mixed Grammar Tests` {

    @Test
    func `the uncompressed IPv4-mixed form validates to segments`() throws {
        #expect(
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "0:0:0:0:0:ffff:192.168.1.1"))
                == IETF.RFC.`4291`.IPv6.Address(0, 0, 0, 0, 0, 0xffff, 0xc0a8, 0x0101)
        )
    }

    @Test
    func `the compressed IPv4-mixed forms validate to segments`() throws {
        #expect(try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "::ffff:192.168.1.1")) == IETF.RFC.`4291`.IPv6.Address(0, 0, 0, 0, 0, 0xffff, 0xc0a8, 0x0101))
        #expect(try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "::13.1.68.3")) == IETF.RFC.`4291`.IPv6.Address(0, 0, 0, 0, 0, 0, 0x0d01, 0x4403))
        #expect(try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "64:ff9b::192.0.2.33")) == IETF.RFC.`4291`.IPv6.Address(0x64, 0xff9b, 0, 0, 0, 0, 0xc000, 0x0221))
    }

    @Test
    func `malformed IPv4 tails are refused`() {
        for text in ["::ffff:256.0.0.1", "::ffff:1.2.3", "::ffff:1.2.3.4.5", "::ffff:1.2.3.a", "192.168.1.1", ":1.2.3.4", "::ffff:1..2.3", "1:2:3:4:5:6:7:1.2.3.4", "1:2:3:4:5:6::1.2.3.4"] {
            #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.self, "\(text)") {
                try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: text))
            }
        }
    }

    @Test
    func `each octet of the IPv4 tail runs from 0 to 255`() throws {
        #expect(try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "::255.0.255.0")) == IETF.RFC.`4291`.IPv6.Address(0, 0, 0, 0, 0, 0, 0xff00, 0xff00))
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.invalidSegment("256")) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "::1.256.0.1"))
        }
    }

    @Test
    func `an IPv4 tail names its fault`() {
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.invalidFormat("::1.0255.0.1")) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "::1.0255.0.1"))
        }
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.invalidCharacter("::1.a.0.1", code: .a)) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "::1.a.0.1"))
        }
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.invalidFormat("1.2.3.4")) {
            try IETF.RFC.`4291`.IPv6.Address(ascii: [Byte](utf8: "1.2.3.4"))
        }
    }
}

extension `RFC 4291 Tests`.`Octet Tests` {

    @Test
    func `sixteen network-order octets validate to segments`() throws {
        let octets: [Byte] = ([0x20, 0x01, 0x0d, 0xb8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1] as [UInt8]).map(Byte.init(bitPattern:))
        #expect(try IETF.RFC.`4291`.IPv6.Address(binary: octets) == IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 0, 0, 0, 1))
    }

    @Test
    func `any other octet count is refused`() {
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.self) {
            try IETF.RFC.`4291`.IPv6.Address(binary: [Byte](repeating: Byte(bitPattern: 0), count: 4))
        }
        #expect(throws: IETF.RFC.`4291`.IPv6.Address.Error.self) {
            try IETF.RFC.`4291`.IPv6.Address(binary: [Byte](repeating: Byte(bitPattern: 0), count: 20))
        }
    }
}

extension `RFC 4291 Tests`.`Prefix Tests` {

    static let address = IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0x1234, 0x5678, 0x9abc, 0xdef0, 0xffff, 0xffff)

    @Test
    func `a prefix of 0 bits is the unspecified address`() {
        #expect(Self.address.prefix(0) == .unspecified)
    }

    @Test
    func `a prefix of 64 bits keeps the first four groups`() {
        #expect(Self.address.prefix(64) == IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0x1234, 0x5678, 0, 0, 0, 0))
    }

    @Test
    func `a prefix of 127 bits clears only the last bit`() {
        #expect(Self.address.prefix(127) == IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0x1234, 0x5678, 0x9abc, 0xdef0, 0xffff, 0xfffe))
    }

    @Test
    func `a prefix of 128 bits is the address unchanged`() {
        #expect(Self.address.prefix(128) == Self.address)
    }

    @Test
    func `a prefix length that is not a multiple of 8 cuts inside a group`() {
        #expect(Self.address.prefix(37) == IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0x1000, 0, 0, 0, 0, 0))
        #expect(IETF.RFC.`4291`.IPv6.Address(0xfebf, 1, 2, 3, 4, 5, 6, 7).prefix(10) == IETF.RFC.`4291`.IPv6.Address(0xfe80, 0, 0, 0, 0, 0, 0, 0))
    }

    @Test
    func `addresses in one /64 share a prefix and addresses in another do not`() {
        let a = IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 1, 0, 0, 0, 1)
        let b = IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 1, 0xffff, 0xffff, 0xffff, 0xffff)
        let c = IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 2, 0, 0, 0, 1)
        #expect(a.prefix(64) == b.prefix(64))
        #expect(a.prefix(64) != c.prefix(64))
    }

    @Test(arguments: 0...128)
    func `every prefix length keeps exactly that many leading one bits`(bits: Int) throws {
        let length = try #require(IETF.RFC.`4291`.IPv6.Prefix.Length(bits))
        let ones = IETF.RFC.`4291`.IPv6.Address(0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff)
        let p = ones.prefix(length)
        let groups = [p.segments.0, p.segments.1, p.segments.2, p.segments.3, p.segments.4, p.segments.5, p.segments.6, p.segments.7]
        #expect(groups.reduce(0) { $0 + $1.nonzeroBitCount } == bits)
        #expect(p.prefix(length) == p)
    }

    @Test
    func `a prefix length outside 0 to 128 is refused`() {
        let below: Int = -1
        let above: Int = 129
        let top: Int = 128
        #expect(IETF.RFC.`4291`.IPv6.Prefix.Length(below) == nil)
        #expect(IETF.RFC.`4291`.IPv6.Prefix.Length(above) == nil)
        #expect(IETF.RFC.`4291`.IPv6.Prefix.Length(top)?.bits == 128)
    }

    @Test
    func `a prefix length of any integer type is refused when it is out of range`() {
        #expect(IETF.RFC.`4291`.IPv6.Prefix.Length(UInt64.max) == nil)
        #expect(IETF.RFC.`4291`.IPv6.Prefix.Length(Int8(-1)) == nil)
        #expect(IETF.RFC.`4291`.IPv6.Prefix.Length(256 as Int) == nil)
    }

    @Test
    func `the literal 128 is a prefix length`() {
        #expect((128 as IETF.RFC.`4291`.IPv6.Prefix.Length).bits == 128)
    }

    #if os(macOS) || os(Linux) || os(Windows)
        @Test(.hang)
        func `the literal 129 stops the process`() async {
            await #expect(processExitsWith: .failure) {
                _ = IETF.RFC.`4291`.IPv6.Prefix.Length(integerLiteral: 129)
            }
        }
    #endif
}

extension `RFC 4291 Tests` {
    @Suite struct `Description Tests` {}
}

extension `RFC 4291 Tests`.`Description Tests` {

    @Test
    func `a /64 prefix is written with the trailing zeros compressed`() {
        let address = IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0x0001, 0x0002, 0x0003, 0x0004, 0x0005, 0x0006)
        #expect(address.prefix(64).description == "2001:db8:1:2::")
    }

    @Test
    func `the loopback and unspecified addresses are ::1 and ::`() {
        #expect(IETF.RFC.`4291`.IPv6.Address.loopback.description == "::1")
        #expect(IETF.RFC.`4291`.IPv6.Address.unspecified.description == "::")
    }

    @Test
    func `the longest run of zeros is compressed, the first one on a tie`() {
        #expect(IETF.RFC.`4291`.IPv6.Address(0x2001, 0xdb8, 0, 0, 1, 0, 0, 0).description == "2001:db8:0:0:1::")
        #expect(IETF.RFC.`4291`.IPv6.Address(0x2001, 0xdb8, 0, 0, 1, 0, 0, 1).description == "2001:db8::1:0:0:1")
    }

    @Test
    func `a single zero field is not compressed`() {
        #expect(IETF.RFC.`4291`.IPv6.Address(0x2001, 0xdb8, 0, 1, 1, 1, 1, 1).description == "2001:db8:0:1:1:1:1:1")
    }

    @Test
    func `an address without a run of zeros is written in full, without leading zeros`() {
        #expect(IETF.RFC.`4291`.IPv6.Address(0, 0x0db8, 0, 0xffff, 0, 1, 0, 0x10).description == "0:db8:0:ffff:0:1:0:10")
    }

    @Test
    func `a run of two zeros at the start or in the middle is compressed`() {
        #expect(IETF.RFC.`4291`.IPv6.Address(0, 0, 1, 2, 3, 4, 5, 6).description == "::1:2:3:4:5:6")
        #expect(IETF.RFC.`4291`.IPv6.Address(1, 2, 3, 0, 0, 4, 5, 6).description == "1:2:3::4:5:6")
    }

    @Test
    func `a later run of zeros is compressed only when it is longer`() {
        #expect(IETF.RFC.`4291`.IPv6.Address(0, 0, 1, 0, 0, 0, 2, 0).description == "0:0:1::2:0")
        #expect(IETF.RFC.`4291`.IPv6.Address(0, 0, 0, 1, 2, 0, 0, 0).description == "::1:2:0:0:0")
    }
}
