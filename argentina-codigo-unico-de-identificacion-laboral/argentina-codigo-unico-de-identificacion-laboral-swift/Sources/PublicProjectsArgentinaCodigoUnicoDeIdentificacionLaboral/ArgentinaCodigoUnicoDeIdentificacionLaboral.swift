// ArgentinaCodigoUnicoDeIdentificacionLaboral: the Unique Labour Identification Code (CUIL) of
// Argentina (Código Único de Identificación Laboral (CUIL)).
//
// This module is the Swift twin of the Rust crate argentina-codigo-unico-de-identificacion-laboral:
// same rules, same error kinds, same worked examples. The contract is in spec/index.md.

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

/// A Unique Labour Identification Code (CUIL) (Argentina) that has passed validation, held in its
/// compact form.
///
/// Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20
/// male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI
/// (national identity document) number, and a Modulus-11 check digit computed over the ten
/// preceding digits.
///
/// Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from
/// weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).
///
/// The rules are tried in order and the first one broken is reported:
///
/// - ``ErrorKind/characters``: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
/// - ``ErrorKind/length``: too few or too many characters once separators are removed.
/// - ``ErrorKind/structure``: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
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
/// ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("20-12345678-6") // nil
/// ArgentinaCodigoUnicoDeIdentificacionLaboral.validate("§0-12345678-6") // .characters
/// ```
public struct ArgentinaCodigoUnicoDeIdentificacionLaboral: Hashable, Comparable, Sendable, CustomStringConvertible, LosslessStringConvertible, Codable {
    /// The compact form of the identifier, without separators.
    public let value: String

    private init(compact: [UInt8]) {
        value = String(decoding: compact, as: UTF8.self)
    }

    /// Validates a Unique Labour Identification Code (CUIL) (Argentina).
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
    public static func parse(_ value: String) throws -> ArgentinaCodigoUnicoDeIdentificacionLaboral {
        let compact = compactUnchecked(Array(value.utf8))
        if let error = validateCompact(compact) {
            throw error
        }
        return ArgentinaCodigoUnicoDeIdentificacionLaboral(compact: compact)
    }

    /// Validates the identifier as ``parse(_:)`` does, or returns `nil` when it is not valid.
    ///
    /// - Parameter description: The identifier as typed.
    public init?(_ description: String) {
        guard let parsed = try? ArgentinaCodigoUnicoDeIdentificacionLaboral.parse(description) else {
            return nil
        }
        self = parsed
    }

    /// The compact form, without separators.
    public var description: String {
        value
    }

    /// Two values are equal when the UTF-8 bytes of their compact forms are equal.
    public static func == (lhs: ArgentinaCodigoUnicoDeIdentificacionLaboral, rhs: ArgentinaCodigoUnicoDeIdentificacionLaboral) -> Bool {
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
    public static func < (lhs: ArgentinaCodigoUnicoDeIdentificacionLaboral, rhs: ArgentinaCodigoUnicoDeIdentificacionLaboral) -> Bool {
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
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    if let e = checkDigits(s, 11) {
        return e
    }
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if ![20, 23, 24, 27, 30, 33, 34].contains(field(s[0..<2])) {
        return .structure
    }
    let d = digitsOf(s)
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    var check = 11 - weightedSum(d, [5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11
    if check == 11 {
        check = 0
    }
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return check != 10 && check == d[10] ? nil : .checksum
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
