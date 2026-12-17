// CostaRicaCedulaDeIdentidad: the Identity Card Number of Costa Rica (Cédula de Identidad (Cédula
// de Persona Física)).
//
// This module is the Swift twin of the Rust crate costa-rica-cedula-de-identidad: same rules, same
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

    /// The check digit or check letter does not match. Never reported by this identifier; it exists
    /// so that every identifier package has the same error kinds.
    case checksum = "Checksum"

    /// An embedded date of birth that is not a real calendar date. Never reported by this
    /// identifier; it exists so that every identifier package has the same error kinds.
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

/// A Identity Card Number (Costa Rica) that has passed validation, held in its compact form.
///
/// A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four
/// digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the
/// leading zeroes padded. It has no check digit, so only the parts and their lengths can be
/// checked.
///
/// A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
/// Written with dashes, each part is checked; written as one number, nine digits (or ten with a
/// leading zero) are required. There is no check digit.
///
/// The rules are tried in order and the first one broken is reported:
///
/// - ``ErrorKind/characters``: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
/// - ``ErrorKind/length``: too few or too many characters once separators are removed.
/// - ``ErrorKind/structure``: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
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
/// CostaRicaCedulaDeIdentidad.validate("1-0613-0584") // nil
/// CostaRicaCedulaDeIdentidad.validate("§-0613-0584") // .characters
/// ```
public struct CostaRicaCedulaDeIdentidad: Hashable, Comparable, Sendable, CustomStringConvertible, LosslessStringConvertible, Codable {
    /// The compact form of the identifier, without separators.
    public let value: String

    private init(compact: [UInt8]) {
        value = String(decoding: compact, as: UTF8.self)
    }

    /// Validates a Identity Card Number (Costa Rica).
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
    /// removed (keeps nothing but digits; the written form P-TTTT-AAAA is checked part by part);
    /// nothing else is touched.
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
    public static func parse(_ value: String) throws -> CostaRicaCedulaDeIdentidad {
        let compact = compactUnchecked(Array(value.utf8))
        if let error = validateCompact(compact) {
            throw error
        }
        return CostaRicaCedulaDeIdentidad(compact: compact)
    }

    /// Validates the identifier as ``parse(_:)`` does, or returns `nil` when it is not valid.
    ///
    /// - Parameter description: The identifier as typed.
    public init?(_ description: String) {
        guard let parsed = try? CostaRicaCedulaDeIdentidad.parse(description) else {
            return nil
        }
        self = parsed
    }

    /// The compact form, without separators.
    public var description: String {
        value
    }

    /// Two values are equal when the UTF-8 bytes of their compact forms are equal.
    public static func == (lhs: CostaRicaCedulaDeIdentidad, rhs: CostaRicaCedulaDeIdentidad) -> Bool {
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
    public static func < (lhs: CostaRicaCedulaDeIdentidad, rhs: CostaRicaCedulaDeIdentidad) -> Bool {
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
