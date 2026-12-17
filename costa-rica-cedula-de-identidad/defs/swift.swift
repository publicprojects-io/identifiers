// ==== costa-rica-cedula-de-identidad
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    if let e = checkDigits(s, 9, 10) {
        return e
    }
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    if s.count == 10 && s[0] != UInt8(ascii: "0") {
        return .structure
    }
    let rest = s.count == 10 ? s[1...] : s[...]
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    if rest.first == UInt8(ascii: "0") {
        return .structure
    }
    return nil
}
/// Whether the Unicode scalar `r` is in the White_Space set, which is what Rust's str trim
/// removes.
private func isRustWhiteSpace(_ r: UInt32) -> Bool {
    switch r {
    case 0x09...0x0D, 0x20, 0x85, 0xA0, 0x1680, 0x2000...0x200A, 0x2028, 0x2029, 0x202F, 0x205F, 0x3000:
        return true
    default:
        return false
    }
}
/// The UTF-8 bytes with leading and trailing White_Space removed, as Rust's str trim does.
/// The scalars are decoded from the bytes, so the cut always falls on a character boundary.
private func trimRustWhiteSpace(_ value: [UInt8]) -> ArraySlice<UInt8> {
    // start is the first byte of the first non-space character; end is just past the last one.
    var start = value.count
    var end = 0
    var i = 0
    while i < value.count {
        let b = value[i]
        // The length of the sequence and the payload bits of its lead byte.
        let (len, lead): (Int, UInt32)
        if b < 0x80 {
            (len, lead) = (1, UInt32(b))
        } else if b < 0xE0 {
            (len, lead) = (2, UInt32(b & 0x1F))
        } else if b < 0xF0 {
            (len, lead) = (3, UInt32(b & 0x0F))
        } else {
            (len, lead) = (4, UInt32(b & 0x07))
        }
        let next = min(i + len, value.count)
        var r = lead
        for c in value[(i + 1)..<next] {
            r = (r << 6) | UInt32(c & 0x3F)
        }
        if !isRustWhiteSpace(r) {
            start = min(start, i)
            end = next
        }
        i = next
    }
    if start >= end {
        return value[0..<0]
    }
    return value[start..<end]
}
/// Reads the dashed form P-TTTT-AAAA part by part, zero-padding the volume and entry; any
/// other form only loses its separators.
private func compactUnchecked(_ value: [UInt8]) -> [UInt8] {
    // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    let parts = trimRustWhiteSpace(value).split(separator: UInt8(ascii: "-"), omittingEmptySubsequences: false)
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    if parts.count == 3 && parts.allSatisfy({ isDigits($0) }) && parts[0].count == 1 && parts[1].count <= 4 && parts[2].count <= 4 {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        let pad = { (p: ArraySlice<UInt8>) -> [UInt8] in
            [UInt8](repeating: UInt8(ascii: "0"), count: 4 - p.count) + p
        }
        return Array(parts[0]) + pad(parts[1]) + pad(parts[2])
    }
    // Any other written form: just remove separators and let validateCompact judge it.
    return stripSeparators(value)
}
// TESTS
func testReadsTheDashedForm() {
    // The dashed form with short parts is zero-padded to nine digits.
    sameBytes(__TYPE__.compact("1-613-584"), "106130584")
    // That padded form is then accepted.
    expect("1-613-584", nil)
    // Unicode White_Space around the dashed form is trimmed; U+001C is not White_Space.
    sameBytes(__TYPE__.compact("\u{a0}1-613-584\u{3000}"), "106130584")
    expect("\u{a0}1-613-584\u{3000}", nil)
    expect("\u{1c}1-613-584", .characters)
    // The ten-digit form with a leading zero is accepted.
    expect("0106130584", nil)
    // After the leading zero is dropped, province 0 remains, which does not exist.
    expect("0006130584", .structure)
}

func testCoversWorkedCases() {
    expect("10613058", .length)
}
