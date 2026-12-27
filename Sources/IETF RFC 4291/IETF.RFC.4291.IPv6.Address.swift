public import ASCII
public import Byte

extension IETF.RFC.`4291`.IPv6 {

    public struct Address: Sendable {

        public let segments: (UInt16, UInt16, UInt16, UInt16, UInt16, UInt16, UInt16, UInt16)

        public init(
            _ s0: UInt16,
            _ s1: UInt16,
            _ s2: UInt16,
            _ s3: UInt16,
            _ s4: UInt16,
            _ s5: UInt16,
            _ s6: UInt16,
            _ s7: UInt16
        ) {
            self.segments = (s0, s1, s2, s3, s4, s5, s6, s7)
        }

        @usableFromInline
        init(
            __unchecked: Void,
            _ s0: UInt16,
            _ s1: UInt16,
            _ s2: UInt16,
            _ s3: UInt16,
            _ s4: UInt16,
            _ s5: UInt16,
            _ s6: UInt16,
            _ s7: UInt16
        ) {
            self.segments = (s0, s1, s2, s3, s4, s5, s6, s7)
        }
    }
}

extension IETF.RFC.`4291`.IPv6.Address {

    @inlinable
    public init<Bytes: Swift::Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard bytes.count == 16 else {
            throw .invalidFormat("Expected 16 bytes, got \(bytes.count)")
        }
        var octets = bytes.makeIterator()
        self.init(octets: &octets)
    }

    @inlinable
    init<Octets: Swift::IteratorProtocol>(octets: inout Octets) where Octets.Element == Byte {
        func next16() -> UInt16 {
            var bits: UInt16 = 0
            if let high = octets.next(), let low = octets.next() {
                bits = UInt16(high.bitPattern) << 8 | UInt16(low.bitPattern)
            }
            return bits
        }
        self.init(
            next16(),
            next16(),
            next16(),
            next16(),
            next16(),
            next16(),
            next16(),
            next16()
        )
    }
}

extension IETF.RFC.`4291`.IPv6.Address {

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard !bytes.isEmpty else { throw Error.empty }

        func input() -> String {
            String(decoding: bytes.lazy.map({ $0.bitPattern }), as: UTF8.self)
        }

        func text(_ field: Field) -> String {
            String(
                decoding: bytes.enumerated().lazy
                    .filter({ $0.offset >= field.start && $0.offset < field.start &+ field.count })
                    .map({ $0.element.bitPattern }),
                as: UTF8.self
            )
        }

        let colon = ASCII.Code.colon.underlying
        let period = ASCII.Code.period.underlying

        var compression: Int? = nil
        var lastColon: Int? = nil
        var hasPeriod = false
        var followsColon = false
        var isCompressedAgain = false
        var union: UInt8 = 0
        var length = 0
        for byte in bytes {
            union |= byte.bitPattern
            if byte.bitPattern == colon {
                if followsColon {
                    if compression == nil { compression = lastColon } else { isCompressedAgain = true }
                }
                lastColon = length
                followsColon = true
            } else {
                followsColon = false
                if byte.bitPattern == period { hasPeriod = true }
            }
            length += 1
        }
        guard union < 0x80 else { throw Error.invalidFormat(input()) }
        guard !isCompressedAgain else { throw Error.multipleCompressions(input()) }

        func value(_ field: Field) throws(Error) -> UInt16 {
            guard field.count > 0, field.radix == 16 || field.count <= 3 else {
                throw Error.invalidFormat(input())
            }
            guard field.count <= 4 else { throw Error.invalidSegment(text(field)) }
            if let code = field.invalid { throw Error.invalidCharacter(input(), code: code) }
            guard field.radix == 16 || field.value <= 255 else {
                throw Error.invalidSegment(text(field))
            }
            return field.value
        }

        func groups(
            from start: Int,
            to end: Int,
            separator: UInt8,
            radix: UInt16,
            compression: Int?,
            before: inout Groups
        ) throws(Error) -> Groups {
            var result = Groups()
            var field = Field(start: start, radix: radix)
            var position = 0
            for byte in bytes {
                if position >= end { break }
                if position >= field.start {
                    if byte.bitPattern != separator {
                        field.append(byte)
                    } else if position != compression {
                        result.append(try value(field))
                        field = Field(start: position &+ 1, radix: radix)
                    } else {
                        if position > 0 { result.append(try value(field)) }
                        before = result
                        result = Groups()
                        field = Field(start: position &+ 2, radix: radix)
                    }
                }
                position += 1
            }
            if field.count > 0 || field.start &- 2 != compression { result.append(try value(field)) }
            return result
        }

        var segments = Groups()
        var tail = Groups()
        var end = length
        if hasPeriod {
            guard let lastColon else { throw Error.invalidFormat(input()) }
            let octets = try groups(
                from: lastColon &+ 1,
                to: length,
                separator: period,
                radix: 10,
                compression: nil,
                before: &segments
            )
            guard octets.count == 4 else { throw Error.invalidFormat(input()) }
            tail.append((octets.values[0] << 8) | octets.values[1])
            tail.append((octets.values[2] << 8) | octets.values[3])
            end = lastColon
        }

        let after = try groups(
            from: 0,
            to: end,
            separator: colon,
            radix: 16,
            compression: compression,
            before: &segments
        )
        if compression != nil {
            let zeros = 8 &- (segments.count &+ after.count &+ tail.count)
            guard zeros > 0 else { throw Error.tooManySegments(input()) }
            for _ in 0..<zeros { segments.append(0) }
        }
        segments.append(contentsOf: after)
        segments.append(contentsOf: tail)

        guard segments.count >= 8 else { throw Error.tooFewSegments(input()) }
        guard segments.count <= 8 else { throw Error.tooManySegments(input()) }

        let s = segments.values
        self.init(__unchecked: (), s[0], s[1], s[2], s[3], s[4], s[5], s[6], s[7])
    }
}

extension IETF.RFC.`4291`.IPv6.Address: Equatable {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.segments.0 == rhs.segments.0 && lhs.segments.1 == rhs.segments.1
            && lhs.segments.2 == rhs.segments.2 && lhs.segments.3 == rhs.segments.3
            && lhs.segments.4 == rhs.segments.4 && lhs.segments.5 == rhs.segments.5
            && lhs.segments.6 == rhs.segments.6 && lhs.segments.7 == rhs.segments.7
    }
}

extension IETF.RFC.`4291`.IPv6.Address: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(segments.0)
        hasher.combine(segments.1)
        hasher.combine(segments.2)
        hasher.combine(segments.3)
        hasher.combine(segments.4)
        hasher.combine(segments.5)
        hasher.combine(segments.6)
        hasher.combine(segments.7)
    }
}

extension IETF.RFC.`4291`.IPv6.Address: Comparable {

    public static func < (lhs: Self, rhs: Self) -> Bool {

        if lhs.segments.0 != rhs.segments.0 { return lhs.segments.0 < rhs.segments.0 }
        if lhs.segments.1 != rhs.segments.1 { return lhs.segments.1 < rhs.segments.1 }
        if lhs.segments.2 != rhs.segments.2 { return lhs.segments.2 < rhs.segments.2 }
        if lhs.segments.3 != rhs.segments.3 { return lhs.segments.3 < rhs.segments.3 }
        if lhs.segments.4 != rhs.segments.4 { return lhs.segments.4 < rhs.segments.4 }
        if lhs.segments.5 != rhs.segments.5 { return lhs.segments.5 < rhs.segments.5 }
        if lhs.segments.6 != rhs.segments.6 { return lhs.segments.6 < rhs.segments.6 }
        return lhs.segments.7 < rhs.segments.7
    }
}

extension IETF.RFC.`4291`.IPv6.Address {

    public static let unspecified = Self(__unchecked: (), 0, 0, 0, 0, 0, 0, 0, 0)

    public static let loopback = Self(__unchecked: (), 0, 0, 0, 0, 0, 0, 0, 1)
}
