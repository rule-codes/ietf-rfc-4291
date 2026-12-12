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
        var iterator = bytes.makeIterator()

        func next16() -> UInt16 {
            guard let high = iterator.next(), let low = iterator.next() else {
                preconditionFailure("The byte count was checked to be 16 before iterating")
            }
            let hi = UInt16(high.bitPattern)
            let lo = UInt16(low.bitPattern)
            return (hi << 8) | lo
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

        func text(_ range: Range<Bytes.Index>) -> String {
            String(decoding: bytes[range].lazy.map({ $0.bitPattern }), as: UTF8.self)
        }

        for byte in bytes where byte.bitPattern >= 0x80 {
            throw Error.invalidFormat(input())
        }

        let colon = ASCII.Code.colon.underlying
        let period = ASCII.Code.period.underlying

        var compression: Bytes.Index? = nil
        var lastColon: Bytes.Index? = nil
        var hasPeriod = false
        var previousColon: Bytes.Index? = nil
        var index = bytes.startIndex
        while index != bytes.endIndex {
            let byte = bytes[index].bitPattern
            if byte == colon {
                if let previous = previousColon {
                    if compression != nil {
                        throw Error.multipleCompressions(input())
                    }
                    compression = previous
                }
                previousColon = index
                lastColon = index
            } else {
                previousColon = nil
                if byte == period { hasPeriod = true }
            }
            index = bytes.index(after: index)
        }

        func invalidCharacter(_ byte: Byte) -> IETF.RFC.`4291`.IPv6.Address.Error {
            .invalidCharacter(input(), code: ASCII.Code(unchecked: byte))
        }

        func groups(_ range: Range<Bytes.Index>, into result: inout Groups) throws(Error) {
            var start = range.lowerBound
            var cursor = range.lowerBound
            while true {
                let end = cursor == range.upperBound
                if end || bytes[cursor].bitPattern == colon {
                    let part = start..<cursor
                    guard !part.isEmpty else { throw Error.invalidFormat(input()) }
                    guard bytes.distance(from: part.lowerBound, to: part.upperBound) <= 4 else {
                        throw Error.invalidSegment(text(part))
                    }
                    var value: UInt16 = 0
                    for byte in bytes[part] {
                        guard let nibble = ASCII.Hexadecimal.value(ASCII.Code(unchecked: byte)) else {
                            throw invalidCharacter(byte)
                        }
                        value = value * 16 + UInt16(nibble)
                    }
                    result.append(value)
                    if end { return }
                    start = bytes.index(after: cursor)
                }
                cursor = bytes.index(after: cursor)
            }
        }

        var tail = Groups()
        var hexEnd = bytes.endIndex
        if hasPeriod {
            guard let lastColon else { throw Error.invalidFormat(input()) }
            var octets = Groups()
            var start = bytes.index(after: lastColon)
            var cursor = start
            while true {
                let end = cursor == bytes.endIndex
                if end || bytes[cursor].bitPattern == period {
                    let part = start..<cursor
                    guard !part.isEmpty, bytes.distance(from: part.lowerBound, to: part.upperBound) <= 3 else {
                        throw Error.invalidFormat(input())
                    }
                    var value: UInt16 = 0
                    for byte in bytes[part] {
                        guard let digit = ASCII.Hexadecimal.value(ASCII.Code(unchecked: byte)), digit <= 9 else {
                            throw invalidCharacter(byte)
                        }
                        value = value * 10 + UInt16(digit)
                    }
                    guard value <= 255 else { throw Error.invalidSegment(text(part)) }
                    octets.append(value)
                    if end { break }
                    start = bytes.index(after: cursor)
                }
                cursor = bytes.index(after: cursor)
            }
            guard octets.count == 4 else { throw Error.invalidFormat(input()) }
            tail.append((octets.values[0] << 8) | octets.values[1])
            tail.append((octets.values[2] << 8) | octets.values[3])
            hexEnd = lastColon
        }

        var segments = Groups()
        if let compression {
            var before = Groups()
            var after = Groups()
            if bytes.startIndex < compression {
                try groups(bytes.startIndex..<compression, into: &before)
            }
            let afterStart = Swift::min(bytes.index(compression, offsetBy: 2), hexEnd)
            if afterStart < hexEnd {
                try groups(afterStart..<hexEnd, into: &after)
            }
            let zeros = 8 - (before.count + after.count + tail.count)
            guard zeros > 0 else { throw Error.tooManySegments(input()) }
            segments.append(contentsOf: before)
            for _ in 0..<zeros { segments.append(0) }
            segments.append(contentsOf: after)
        } else {
            try groups(bytes.startIndex..<hexEnd, into: &segments)
        }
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
