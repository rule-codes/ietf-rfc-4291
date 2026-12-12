#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_4291
    import Testing

    extension Allocations {
        @Test
        func `IETF RFC 4291 counted by hand`() {
            let address = IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 0, 0, 0, 1)
            let text: [Byte] = [Byte](utf8: "2001:db8::ffff:192.0.2.1")
            let octets: [Byte] = [
                0x20, 0x01, 0x0d, 0xb8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1,
            ].map { Byte(bitPattern: $0) }
            Self.record("IETF.RFC.`4291`.IPv6.Address.init(ascii:)", expected: 0) {
                do { Benchmark.consume(try IETF.RFC.`4291`.IPv6.Address(ascii: text)) } catch {}
            }
            Self.record("IETF.RFC.`4291`.IPv6.Address.init(binary:)", expected: 0) {
                do { Benchmark.consume(try IETF.RFC.`4291`.IPv6.Address(binary: octets)) } catch {}
            }
            Self.record("IETF.RFC.`4291`.IPv6.Prefix.Length.init(_:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`4291`.IPv6.Prefix.Length(64))
            }
            Self.record("IETF.RFC.`4291`.IPv6.Address.Is.unspecified", expected: 0) {
                Benchmark.consume(address.is.unspecified)
            }
            Self.record("IETF.RFC.`4291`.IPv6.Address.Is.loopback", expected: 0) {
                Benchmark.consume(address.is.loopback)
            }
            Self.record("IETF.RFC.`4291`.IPv6.Address.Is.multicast", expected: 0) {
                Benchmark.consume(address.is.multicast)
            }
            Self.record("IETF.RFC.`4291`.IPv6.Address.Is.linkLocal", expected: 0) {
                Benchmark.consume(address.is.linkLocal)
            }
            Self.record("IETF.RFC.`4291`.IPv6.Address.Is.uniqueLocal", expected: 0) {
                Benchmark.consume(address.is.uniqueLocal)
            }
            Self.record("IETF.RFC.`4291`.IPv6.Address.Is.globalUnicast", expected: 0) {
                Benchmark.consume(address.is.globalUnicast)
            }
        }
    }
#endif
