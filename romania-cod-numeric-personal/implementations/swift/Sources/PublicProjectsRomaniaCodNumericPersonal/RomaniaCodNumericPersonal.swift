// RomaniaCodNumericPersonal: the Personal Numerical Code (CNP) of Romania (Cod Numeric Personal
// (CNP)).
//
// This module is the Swift twin of the Rust crate romania-cod-numeric-personal: same rules, same
// error kinds, same worked examples. The contract is in spec/index.md.

/// Why an identifier failed validation: which rule it broke.
///
/// Its ``description`` never contains any part of the input, so it is safe to log. The kinds are
/// the same in every identifier package of this family, and match the Rust crates' `Error`
/// variants; ``rawValue`` is the variant's name, such as `"Checksum"`.
public enum ErrorKind: String, Error, CaseIterable, Sendable, CustomStringConvertible {
    /// Characters that cannot appear in this identifier. For this identifier: a character outside
    /// the identifier's alphabet, such as a letter where only digits belong, a lower-case letter,
    /// or a symbol.
    case characters = "Characters"

    /// The wrong number of characters. For this identifier: too few or too many characters once
    /// separators are removed.
    case length = "Length"

    /// The check digit or check letter does not match. For this identifier: the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    case checksum = "Checksum"

    /// An embedded date of birth that is not a real calendar date. For this identifier: the
    /// embedded date of birth is not a real calendar date.
    case date = "Date"

    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). For this identifier: a rule of the scheme is broken, such as an unassigned prefix,
    /// a reserved block, a region code that does not exist, or a serial that is never issued.
    case structure = "Structure"

    /// A short lower-case description of the rule, the same text as the Rust crate's `Display`.
    /// It never contains any part of the input.
    public var description: String {
        switch self {
        case .characters:
            return "characters that cannot appear in this identifier"
        case .length:
            return "the wrong number of characters"
        case .checksum:
            return "the check digit or check letter does not match"
        case .date:
            return "an embedded date that is not a real calendar date"
        case .structure:
            return "a structural rule of the scheme is broken"
        }
    }
}

/// A Personal Numerical Code (CNP) (Romania) that has passed validation, held in its compact form.
///
/// Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male
/// 1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident,
/// 9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for
/// non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a
/// check digit computed by weighted multiplication with the constant 279146358279 modulo 11
/// (remainder 10 maps to 1).
///
/// Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52)
/// and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A
/// resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the
/// 2000s); a foreign resident's (7, 8, 9) is not encoded.
///
/// The rules are tried in order and the first one broken is reported:
///
/// - ``ErrorKind/characters``: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
/// - ``ErrorKind/length``: too few or too many characters once separators are removed.
/// - ``ErrorKind/structure``: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
/// - ``ErrorKind/date``: the embedded date of birth is not a real calendar date.
/// - ``ErrorKind/checksum``: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
///
/// Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
/// that passes is well formed; it does not prove that the identifier was issued.
///
/// Make one with ``parse(_:)`` (which throws the ``ErrorKind``) or ``init(_:)`` (which returns
/// `nil`); two spellings of one identifier give equal values. Equality, hashing and ordering
/// compare the UTF-8 bytes of the compact form. Encoded, it is a single string; decoding
/// validates it.
///
/// ```swift
/// RomaniaCodNumericPersonal.validate("1800101221144") // nil
/// RomaniaCodNumericPersonal.validate("§800101221144") // .characters
/// ```
public struct RomaniaCodNumericPersonal: Hashable, Comparable, Sendable, CustomStringConvertible, LosslessStringConvertible, Codable {
    /// The compact form of the identifier, without separators.
    public let value: String

    private init(compact: [UInt8]) {
        value = String(decoding: compact, as: UTF8.self)
    }

    /// Validates a Personal Numerical Code (CNP) (Romania).
    ///
    /// The value is first reduced to its ``compact(_:)`` form; the rules then run in order and
    /// the first one broken is returned. A passing value is well formed; it is not proof that the
    /// identifier was issued.
    ///
    /// - Parameter value: The identifier as typed, with or without separators.
    /// - Returns: `nil` when every rule passes, otherwise the ``ErrorKind`` of the first rule
    ///   broken.
    public static func validate(_ value: String) -> ErrorKind? {
        // Separators are removed first, then the identifier's own rules run on what remains.
        validateCompact(compactUnchecked(Array(value.utf8)))
    }

    /// Whether ``validate(_:)`` accepts the identifier.
    ///
    /// - Parameter value: The identifier as typed.
    /// - Returns: `true` exactly when ``validate(_:)`` returns `nil`.
    public static func isValid(_ value: String) -> Bool {
        validate(value) == nil
    }

    /// The form that is validated and stored. The identifier with its separators (space, dot, dash,
    /// slash) removed; nothing else is touched.
    ///
    /// It never fails: validation, not normalization, decides whether a value is acceptable.
    /// Applying it twice gives the same result as applying it once.
    ///
    /// - Parameter value: The identifier as typed.
    /// - Returns: The compact form.
    public static func compact(_ value: String) -> String {
        String(decoding: compactUnchecked(Array(value.utf8)), as: UTF8.self)
    }

    /// Validates the identifier and keeps its ``compact(_:)`` form.
    ///
    /// - Parameter value: The identifier as typed.
    /// - Returns: The validated identifier.
    /// - Throws: The ``ErrorKind`` of the first rule broken.
    public static func parse(_ value: String) throws -> RomaniaCodNumericPersonal {
        let compact = compactUnchecked(Array(value.utf8))
        if let error = validateCompact(compact) {
            throw error
        }
        return RomaniaCodNumericPersonal(compact: compact)
    }

    /// Validates the identifier as ``parse(_:)`` does, or returns `nil` when it is not valid.
    ///
    /// - Parameter description: The identifier as typed.
    public init?(_ description: String) {
        guard let parsed = try? RomaniaCodNumericPersonal.parse(description) else {
            return nil
        }
        self = parsed
    }

    /// The compact form, without separators.
    public var description: String {
        value
    }

    /// Two values are equal when the UTF-8 bytes of their compact forms are equal.
    public static func == (lhs: RomaniaCodNumericPersonal, rhs: RomaniaCodNumericPersonal) -> Bool {
        lhs.value.utf8.elementsEqual(rhs.value.utf8)
    }

    /// Hashes the UTF-8 bytes of the compact form, consistently with `==`.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(value.utf8.count)
        for byte in value.utf8 {
            hasher.combine(byte)
        }
    }

    /// Orders values by the UTF-8 bytes of their compact forms, as the Rust crate does.
    public static func < (lhs: RomaniaCodNumericPersonal, rhs: RomaniaCodNumericPersonal) -> Bool {
        lhs.value.utf8.lexicographicallyPrecedes(rhs.value.utf8)
    }

    /// Decodes a single string and validates it as ``parse(_:)`` does.
    ///
    /// - Throws: `DecodingError.dataCorrupted`, whose description is the ``ErrorKind``'s fixed
    ///   message (never the input), when the string is not valid.
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let text = try container.decode(String.self)
        let compact = compactUnchecked(Array(text.utf8))
        if let error = validateCompact(compact) {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: error.description)
        }
        self.init(compact: compact)
    }

    /// Encodes the compact form as a single string.
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(value)
    }
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the UTF-8 bytes of the compact form and applies the scheme's rules
// in order, returning the first rule broken, or nil when every rule passes. It returns exactly
// what the Rust crate's validator returns for the same input.

private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits (else Characters), exactly thirteen (else Length).
    if let e = checkDigits(s, 13) {
        return e
    }
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    let d = digitsOf(s)
    // The first digit is 1-9; 0 is never used (Structure).
    if d[0] == 0 {
        return .structure
    }
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    let county = field(s[7..<9])
    if !((1...46).contains(county) || county == 51 || county == 52) {
        return .structure
    }
    // Positions 4-5 are the month and 6-7 the day of birth.
    let month = field(s[3..<5])
    let day = field(s[5..<7])
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded.
    let century: Int?
    switch d[0] {
    case 1, 2:
        century = 1900
    case 3, 4:
        century = 1800
    case 5, 6:
        century = 2000
    default:
        century = nil
    }
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    let dateOK: Bool
    if let c = century {
        dateOK = isCalendarDate(c + field(s[1..<3]), month, day)
    } else {
        dateOK = isMonthDay(month, day)
    }
    // An impossible date is reported as Date.
    if !dateOK {
        return .date
    }
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    let remainder = weightedSum(d, [2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]) % 11
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else Checksum).
    return (remainder == 10 ? 1 : remainder) == d[12] ? nil : .checksum
}

/// Removes separators; see `compact`.
private func compactUnchecked(_ value: [UInt8]) -> [UInt8] {
    stripSeparators(value)
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies.

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is
/// touched.
private func stripSeparators(_ value: [UInt8]) -> [UInt8] {
    value.filter { $0 != UInt8(ascii: " ") && $0 != UInt8(ascii: ".") && $0 != UInt8(ascii: "-") && $0 != UInt8(ascii: "/") }
}

/// True when `s` is non-empty and every byte is an ASCII digit.
private func isDigits(_ s: some Collection<UInt8>) -> Bool {
    !s.isEmpty && s.allSatisfy { $0 >= UInt8(ascii: "0") && $0 <= UInt8(ascii: "9") }
}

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

/// The value of each byte of an all-digit string, indexed from 0.
private func digitsOf(_ s: some Collection<UInt8>) -> [Int] {
    s.map { Int($0) - 48 }
}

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

/// The decimal value of a short all-digit field (a day, a month, a year); saturates at Int32.max.
private func field(_ s: some Collection<UInt8>) -> Int {
    Int(min(number(s), UInt64(Int32.max)))
}

/// The sum of each digit times its weight, over as many digits as both arrays have.
private func weightedSum(_ digits: [Int], _ weights: [Int]) -> Int {
    zip(digits, weights).reduce(0) { $0 + $1.0 * $1.1 }
}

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

/// True when month and day could be a real day in some year: February allows 29, because the
/// century of a two-digit year is not always known.
private func isMonthDay(_ month: Int, _ day: Int) -> Bool {
    isCalendarDate(2000, month, day)
}
