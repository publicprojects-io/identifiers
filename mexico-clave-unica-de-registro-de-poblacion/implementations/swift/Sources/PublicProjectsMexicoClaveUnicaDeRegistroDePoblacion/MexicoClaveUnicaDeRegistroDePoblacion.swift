// MexicoClaveUnicaDeRegistroDePoblacion: the Unique Population Registry Code (CURP) of Mexico
// (Clave Única de Registro de Población (CURP)).
//
// This module is the Swift twin of the Rust crate mexico-clave-unica-de-registro-de-poblacion: same
// rules, same error kinds, same worked examples. The contract is in spec/index.md.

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

/// A Unique Population Registry Code (CURP) (Mexico) that has passed validation, held in its
/// compact form.
///
/// Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth:
/// first letter of the first surname plus its first internal vowel; first letter of the second
/// surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M
/// for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from
/// each of the first surname, second surname, and given name; then a disambiguating character and a
/// trailing check digit. Required to register with IMSS, ISSSTE, and other public health
/// institutions.
///
/// Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
/// consonant block, a disambiguating character, and a check digit from the position-weighted (18
/// down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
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
/// MexicoClaveUnicaDeRegistroDePoblacion.validate("GODE561231HDFRRN00") // nil
/// MexicoClaveUnicaDeRegistroDePoblacion.validate("§ODE561231HDFRRN00") // .characters
/// ```
public struct MexicoClaveUnicaDeRegistroDePoblacion: Hashable, Comparable, Sendable, CustomStringConvertible, LosslessStringConvertible, Codable {
    /// The compact form of the identifier, without separators.
    public let value: String

    private init(compact: [UInt8]) {
        value = String(decoding: compact, as: UTF8.self)
    }

    /// Validates a Unique Population Registry Code (CURP) (Mexico).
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

    /// The form that is validated and stored. The identifier as the validator reads it: separators
    /// removed (none; the value is taken exactly as given); nothing else is touched.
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
    public static func parse(_ value: String) throws -> MexicoClaveUnicaDeRegistroDePoblacion {
        let compact = compactUnchecked(Array(value.utf8))
        if let error = validateCompact(compact) {
            throw error
        }
        return MexicoClaveUnicaDeRegistroDePoblacion(compact: compact)
    }

    /// Validates the identifier as ``parse(_:)`` does, or returns `nil` when it is not valid.
    ///
    /// - Parameter description: The identifier as typed.
    public init?(_ description: String) {
        guard let parsed = try? MexicoClaveUnicaDeRegistroDePoblacion.parse(description) else {
            return nil
        }
        self = parsed
    }

    /// The compact form, without separators.
    public var description: String {
        value
    }

    /// Two values are equal when the UTF-8 bytes of their compact forms are equal.
    public static func == (lhs: MexicoClaveUnicaDeRegistroDePoblacion, rhs: MexicoClaveUnicaDeRegistroDePoblacion) -> Bool {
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
    public static func < (lhs: MexicoClaveUnicaDeRegistroDePoblacion, rhs: MexicoClaveUnicaDeRegistroDePoblacion) -> Bool {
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
    // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    // else (lower case, spaces, punctuation) is Characters.
    if s.isEmpty {
        return .characters
    }
    var i = 0
    while i < s.count {
        let c = s[i]
        if (c >= UInt8(ascii: "0") && c <= UInt8(ascii: "9")) || (c >= UInt8(ascii: "A") && c <= UInt8(ascii: "Z")) {
            i += 1
        } else if c == 0xC3 && i + 1 < s.count && s[i + 1] == 0x91 {
            // Ñ is the two UTF-8 bytes C3 91.
            i += 2
        } else {
            return .characters
        }
    }
    // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    if scalarCount(s) != 18 {
        return .length
    }
    // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes byte indexing safe.
    if s.count != 18 {
        return .structure
    }
    let b = s
    // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    // consonants of the names (five letters together), 17 a digit or letter that tells apart
    // people with the same data (and marks the century), 18 the check digit.
    let shape = isUpper(s[0..<4])
        && isDigits(s[4..<10])
        && (b[10] == UInt8(ascii: "H") || b[10] == UInt8(ascii: "M") || b[10] == UInt8(ascii: "X"))
        && isUpper(s[11..<16])
        && isUpperAlnum(s[16..<17])
        && b[17] >= UInt8(ascii: "0") && b[17] <= UInt8(ascii: "9")
    // A character of the right kind in the wrong place is Structure.
    if !shape {
        return .structure
    }
    // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    // here, so 29 February is accepted for any year; an impossible day is Date.
    if !isMonthDay(field(s[6..<8]), field(s[8..<10])) {
        return .date
    }
    // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
    // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
    func value(_ c: UInt8) -> Int {
        if c >= UInt8(ascii: "0") && c <= UInt8(ascii: "9") {
            return Int(c) - 48
        }
        if c >= UInt8(ascii: "A") && c <= UInt8(ascii: "N") {
            return Int(c) - 65 + 10
        }
        return Int(c) - 65 + 11
    }
    // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    var sum = 0
    for i in 0..<17 {
        sum += value(b[i]) * (18 - i)
    }
    // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    return (10 - sum % 10) % 10 == Int(b[17]) - 48 ? nil : .checksum
}

private func compactUnchecked(_ value: [UInt8]) -> [UInt8] {
    // A CURP has no separators to strip, so the value is used exactly as given.
    value
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies.

/// True when `s` is non-empty and every byte is an ASCII digit.
private func isDigits(_ s: some Collection<UInt8>) -> Bool {
    !s.isEmpty && s.allSatisfy { $0 >= UInt8(ascii: "0") && $0 <= UInt8(ascii: "9") }
}

/// True when `s` is non-empty and every byte is an ASCII upper-case letter.
private func isUpper(_ s: some Collection<UInt8>) -> Bool {
    !s.isEmpty && s.allSatisfy { $0 >= UInt8(ascii: "A") && $0 <= UInt8(ascii: "Z") }
}

/// True when `s` is non-empty and every byte is an ASCII digit or upper-case letter.
private func isUpperAlnum(_ s: some Collection<UInt8>) -> Bool {
    !s.isEmpty && s.allSatisfy {
        ($0 >= UInt8(ascii: "0") && $0 <= UInt8(ascii: "9")) || ($0 >= UInt8(ascii: "A") && $0 <= UInt8(ascii: "Z"))
    }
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

/// The number of Unicode scalars (Rust chars) in UTF-8 bytes: every byte that does not continue
/// a multi-byte sequence starts one.
private func scalarCount(_ s: some Collection<UInt8>) -> Int {
    s.reduce(0) { $1 & 0xC0 != 0x80 ? $0 + 1 : $0 }
}
