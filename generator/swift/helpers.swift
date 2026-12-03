// Private helper snippets for the Swift packages, the Swift twins of ../helpers.rs and
// ../go/helpers.go. The generator copies into each package only the snippets its validator uses
// (and their dependencies), so every package is self-contained and shares no code.
// Format: "// ---- name: dep dep ..." then the snippet.
//
// The validators work on UTF-8 bytes ([UInt8], or a slice of one), exactly as the Rust crates
// work on the bytes of a &str: s.count is Rust's s.len() and s[i] is s.as_bytes()[i]. The
// character tests below match ASCII bytes only. Helpers accept any collection of bytes, so an
// ArraySlice can be passed without copying.

// ---- stripSeparators:
/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is
/// touched.
private func stripSeparators(_ value: [UInt8]) -> [UInt8] {
    value.filter { $0 != UInt8(ascii: " ") && $0 != UInt8(ascii: ".") && $0 != UInt8(ascii: "-") && $0 != UInt8(ascii: "/") }
}

// ---- isDigits:
/// True when `s` is non-empty and every byte is an ASCII digit.
private func isDigits(_ s: some Collection<UInt8>) -> Bool {
    !s.isEmpty && s.allSatisfy { $0 >= UInt8(ascii: "0") && $0 <= UInt8(ascii: "9") }
}

// ---- isUpper:
/// True when `s` is non-empty and every byte is an ASCII upper-case letter.
private func isUpper(_ s: some Collection<UInt8>) -> Bool {
    !s.isEmpty && s.allSatisfy { $0 >= UInt8(ascii: "A") && $0 <= UInt8(ascii: "Z") }
}

// ---- isUpperAlnum:
/// True when `s` is non-empty and every byte is an ASCII digit or upper-case letter.
private func isUpperAlnum(_ s: some Collection<UInt8>) -> Bool {
    !s.isEmpty && s.allSatisfy {
        ($0 >= UInt8(ascii: "0") && $0 <= UInt8(ascii: "9")) || ($0 >= UInt8(ascii: "A") && $0 <= UInt8(ascii: "Z"))
    }
}

// ---- checkDigits: isDigits
/// Every byte a digit (else `.characters`), and one of the allowed lengths (else `.length`);
/// nil when both hold.
private func checkDigits(_ s: some Collection<UInt8>, _ lengths: Int...) -> ErrorKind? {
    if !isDigits(s) {
        return .characters
    }
    if !lengths.contains(s.count) {
        return .length
    }
    return nil
}

// ---- digitsOf:
/// The value of each byte of an all-digit string, indexed from 0.
private func digitsOf(_ s: some Collection<UInt8>) -> [Int] {
    s.map { Int($0) - 48 }
}

// ---- number:
/// The decimal value of an all-digit string; a value too large saturates at UInt64.max.
private func number(_ s: some Collection<UInt8>) -> UInt64 {
    var n: UInt64 = 0
    for b in s {
        let d = UInt64(b &- 48)
        if n > (UInt64.max - d) / 10 {
            n = UInt64.max
        } else {
            n = n * 10 + d
        }
    }
    return n
}

// ---- field: number
/// The decimal value of a short all-digit field (a day, a month, a year); saturates at Int32.max.
private func field(_ s: some Collection<UInt8>) -> Int {
    Int(min(number(s), UInt64(Int32.max)))
}

// ---- weightedSum:
/// The sum of each digit times its weight, over as many digits as both arrays have.
private func weightedSum(_ digits: [Int], _ weights: [Int]) -> Int {
    zip(digits, weights).reduce(0) { $0 + $1.0 * $1.1 }
}

// ---- modulo:
/// `digits` (an all-digit string) modulo `n`, digit by digit, so a long number stays exact.
private func modulo(_ digits: some Collection<UInt8>, _ n: Int) -> Int {
    digits.reduce(0) { ($0 * 10 + Int($1) - 48) % n }
}

// ---- luhnValid: isDigits
/// True when `digits` (check digit last) passes the Luhn check (ISO/IEC 7812-1).
private func luhnValid(_ digits: some Collection<UInt8>) -> Bool {
    if !isDigits(digits) {
        return false
    }
    var sum = 0
    for (i, b) in digits.reversed().enumerated() {
        var d = Int(b) - 48
        if i % 2 == 1 {
            d *= 2
            if d > 9 {
                d -= 9
            }
        }
        sum += d
    }
    return sum % 10 == 0
}

// ---- verhoeffValid: isDigits
/// True when `digits` (check digit last) passes the Verhoeff check.
private func verhoeffValid(_ digits: some Collection<UInt8>) -> Bool {
    let d: [[Int]] = [
        [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
        [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
        [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
        [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
        [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
        [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
        [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
        [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
        [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
        [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
    ]
    let p: [[Int]] = [
        [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
        [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
        [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
        [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
        [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
        [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
        [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
        [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
    ]
    if !isDigits(digits) {
        return false
    }
    var c = 0
    for (i, b) in digits.reversed().enumerated() {
        c = d[c][p[i % 8][Int(b) - 48]]
    }
    return c == 0
}

// ---- isCalendarDate:
/// True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
private func isCalendarDate(_ year: Int, _ month: Int, _ day: Int) -> Bool {
    let leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
    let last: Int
    switch month {
    case 1, 3, 5, 7, 8, 10, 12:
        last = 31
    case 4, 6, 9, 11:
        last = 30
    case 2:
        last = leap ? 29 : 28
    default:
        return false
    }
    return day >= 1 && day <= last
}

// ---- isMonthDay: isCalendarDate
/// True when month and day could be a real day in some year: February allows 29, because the
/// century of a two-digit year is not always known.
private func isMonthDay(_ month: Int, _ day: Int) -> Bool {
    isCalendarDate(2000, month, day)
}

// ---- scalarCount:
/// The number of Unicode scalars (Rust chars) in UTF-8 bytes: every byte that does not continue
/// a multi-byte sequence starts one.
private func scalarCount(_ s: some Collection<UInt8>) -> Int {
    s.reduce(0) { $1 & 0xC0 != 0x80 ? $0 + 1 : $0 }
}
