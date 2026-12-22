#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ASCII
    import Byte
    import IETF_RFC_4291
    import Serializer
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
            Self.record("IETF.RFC.`4291`.IPv6.Address.parse(from:)", expected: 0) {
                var source = octets[...]
                do { Benchmark.consume(try IETF.RFC.`4291`.IPv6.Address.parse(from: &source)) } catch {}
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

        @Test
        func `IETF RFC 4291 coders counted by hand`() {
            typealias Address = IETF.RFC.`4291`.IPv6.Address
            let address = Address(0x2001, 0x0db8, 0, 0, 0, 0, 0xc000, 0x0201)
            let text = ArraySlice([Byte](utf8: "2001:db8::c000:201"))
            var bytes: [Byte] = []
            bytes.reserveCapacity(64)
            var codes: [ASCII.Code] = []
            codes.reserveCapacity(64)
            Self.record("IETF.RFC.`4291`.IPv6.Address.Coder.init()", expected: 0) {
                Benchmark.consume(Address.Coder<ArraySlice<Byte>, [Byte]>())
            }
            Self.record("IETF.RFC.`4291`.IPv6.Address.Coder.parse(_:)", expected: 0) {
                var input = text
                do { Benchmark.consume(try Address.coder.parse(&input)) } catch {}
            }
            Self.record("IETF.RFC.`4291`.IPv6.Address.Coder.serialize(_:into:)", expected: 0) {
                bytes.removeAll(keepingCapacity: true)
                do { try Address.coder.serialize(address, into: &bytes) } catch {}
                Benchmark.consume(bytes.count)
            }
            Self.record("IETF.RFC.`4291`.IPv6.Address.serialize(_:into:serializer:)", expected: 0) {
                codes.removeAll(keepingCapacity: true)
                Address.serialize(address, into: &codes, serializer: Address.Text.Full())
                Benchmark.consume(codes.count)
            }
            Self.record("IETF.RFC.`4291`.IPv6.Address.Text.Full.serialize(_:into:)", expected: 0) {
                codes.removeAll(keepingCapacity: true)
                Address.Text.Full().serialize(address, into: &codes)
                Benchmark.consume(codes.count)
            }
            Self.record("IETF.RFC.`4291`.IPv6.Address.Text.IPv4Mixed.serialize(_:into:)", expected: 0) {
                codes.removeAll(keepingCapacity: true)
                Address.Text.IPv4Mixed().serialize(address, into: &codes)
                Benchmark.consume(codes.count)
            }
            Self.record(
                "IETF.RFC.`4291`.IPv6.Address.serialize(_: IETF.RFC.`4291`.IPv6.Address, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection",
                expected: 0
            ) {
                codes.removeAll(keepingCapacity: true)
                Address.serialize(address, into: &codes)
                Benchmark.consume(codes.count)
            }
            Self.record(
                "IETF.RFC.`4291`.IPv6.Address.serialize(_: IETF.RFC.`4291`.IPv6.Address, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection",
                expected: 0
            ) {
                bytes.removeAll(keepingCapacity: true)
                Address.serialize(address, into: &bytes)
                Benchmark.consume(bytes.count)
            }
            Self.record("Serializer::Serializing.full", expected: 0) {
                let serializer: Address.Text.Full = .full
                Benchmark.consume(serializer)
            }
            Self.record("Serializer::Serializing.ipv4Mixed", expected: 0) {
                let serializer: Address.Text.IPv4Mixed = .ipv4Mixed
                Benchmark.consume(serializer)
            }
        }
    }
#endif
