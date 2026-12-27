public import ASCII
public import Byte

extension IETF.RFC.`4291`.IPv6.Address {

    @usableFromInline
    struct Field {
        @usableFromInline
        let start: Int

        @usableFromInline
        let radix: UInt16

        @usableFromInline
        var count = 0

        @usableFromInline
        var value: UInt16 = 0

        @usableFromInline
        var invalid: ASCII.Code? = nil

        @inlinable
        init(start: Int, radix: UInt16) {
            self.start = start
            self.radix = radix
        }
    }
}

extension IETF.RFC.`4291`.IPv6.Address.Field {

    @inlinable
    mutating func append(_ byte: Byte) {
        count += 1
        guard invalid == nil else { return }
        let code = ASCII.Code(byte.bitPattern & 0x7F)
        if let digit = ASCII.Hexadecimal.value(code), digit < radix {
            value = value &* radix &+ UInt16(digit)
        } else {
            invalid = code
        }
    }
}
