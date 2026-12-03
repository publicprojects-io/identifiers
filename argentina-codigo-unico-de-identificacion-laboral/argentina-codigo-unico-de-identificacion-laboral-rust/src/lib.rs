//! # Unique Labour Identification Code (CUIL) — Argentina
//!
//! Validate the Unique Labour Identification Code (CUIL) of Argentina (Código Único de
//! Identificación Laboral (CUIL)).
//!
//! Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20
//! male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI
//! (national identity document) number, and a Modulus-11 check digit computed over the ten
//! preceding digits.
//!
//! **Where to find it:** Printed on the CUIL confirmation letter issued by ANSES, and required to
//! register with an obra social (health-insurance fund) and for all employment and pension records.
//!
//! |  |  |
//! |---|---|
//! | Country | Argentina, ISO 3166 code `AR` |
//! | Identifier | Unique Labour Identification Code (CUIL) |
//! | Native name | Código Único de Identificación Laboral (CUIL) |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20
//! male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI
//! (national identity document) number, and a Modulus-11 check digit computed over the ten
//! preceding digits.
//!
//! ## Validation rules
//!
//! Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from
//! weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - [`Error::Length`]: too few or too many characters once separators are removed.
//! - [`Error::Structure`]: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
//! - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
//!
//! A string that breaks a rule is invalid data, so it is reported, never repaired: nothing is
//! trimmed to length, padded, re-cased or guessed. A value that passes is well formed; it does not
//! prove that the identifier was issued, or that it belongs to the person presenting it.
//!
//! ## Normalization
//!
//! The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
//! See [`compact`].
//!
//! ## Quick start
//!
//! ```
//! use argentina_codigo_unico_de_identificacion_laboral::{is_valid, validate, Error};
//!
//! assert_eq!(validate("20-12345678-6"), Ok(()));
//! assert!(is_valid("20-12345678-6"));
//! assert_eq!(validate("§0-12345678-6"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use argentina_codigo_unico_de_identificacion_laboral::{validate, Error};
//!
//! match validate("20-12345678-6") {
//!     Ok(()) => println!("valid"),
//!     Err(Error::Characters) => println!("characters: {error_text}", error_text = Error::Characters),
//!     Err(Error::Length) => println!("length: {error_text}", error_text = Error::Length),
//!     Err(Error::Structure) => println!("structure: {error_text}", error_text = Error::Structure),
//!     Err(Error::Checksum) => println!("checksum: {error_text}", error_text = Error::Checksum),
//!     Err(other) => println!("invalid: {other}"),
//! }
//! ```
//!
//! ## Keeping a validated value
//!
//! [`ArgentinaCodigoUnicoDeIdentificacionLaboral`] holds an identifier that has passed
//! [`validate`], in its [`compact`] form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use argentina_codigo_unico_de_identificacion_laboral::ArgentinaCodigoUnicoDeIdentificacionLaboral;
//!
//! let id: ArgentinaCodigoUnicoDeIdentificacionLaboral = "20-12345678-6".parse()?;
//! assert_eq!(id.as_str(), "20123456786");
//! # Ok::<(), argentina_codigo_unico_de_identificacion_laboral::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use argentina_codigo_unico_de_identificacion_laboral::{validate, Error};
//!
//! assert_eq!(validate("20-12345678-6"), Ok(()));
//! assert_eq!(validate("2012345678"), Err(Error::Length));
//! assert_eq!(validate("00123456786"), Err(Error::Structure));
//! assert_eq!(validate("30123456786"), Err(Error::Checksum));
//! assert_eq!(validate("§0-12345678-6"), Err(Error::Characters));
//! ```
//!
//! ## Privacy
//!
//! A national identifier is personal data. Validate it where it is entered, store it only where
//! it is needed, and keep it out of logs, URLs and error messages. This crate never logs, stores or
//! transmits anything; [`Error`] values carry no part of the input.
//!
//! ## Specification
//!
//! The contract this crate implements, with every rule and worked example, is in `spec/index.md`
//! in the crate's source. The spec is the source of truth: a change to a rule changes the spec,
//! the code, this documentation and the tests together.
//!
//! ## References
//!
//! - [Código Único de Identificación Laboral](https://en.wikipedia.org/wiki/C%C3%B3digo_%C3%9Anico_de_Identificaci%C3%B3n_Laboral)
//! - Lily Design System `argentina-codigo-unico-de-identificacion-laboral-input` and `argentina-codigo-unico-de-identificacion-laboral-view` components, whose documented format
//!   and validator this crate follows.
//!
#![forbid(unsafe_code)]
#![deny(missing_docs)]
#![deny(clippy::pedantic)]

use core::fmt;
use core::str::FromStr;

/// Why an identifier failed validation: which rule it broke.
///
/// [`validate`] reports the first rule broken. The variants are the same in every identifier
/// crate of this family, so code that handles several identifiers can treat their errors alike.
/// An `Error` carries no part of the rejected input, so it is safe to log.
///
/// # Examples
///
/// ```
/// use argentina_codigo_unico_de_identificacion_laboral::{validate, Error};
///
/// let error = validate("§0-12345678-6").unwrap_err();
/// assert_eq!(error, Error::Characters);
/// assert_eq!(error.to_string(), "characters that cannot appear in this identifier");
/// ```
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub enum Error {
    /// Characters that cannot appear in this identifier. This crate reports it for a character
    /// outside the identifier's alphabet, such as a letter where only digits belong, a lower-case
    /// letter, or a symbol.
    ///
    /// ```
    /// assert_eq!(argentina_codigo_unico_de_identificacion_laboral::validate("§0-12345678-6"), Err(argentina_codigo_unico_de_identificacion_laboral::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(argentina_codigo_unico_de_identificacion_laboral::validate("2012345678"), Err(argentina_codigo_unico_de_identificacion_laboral::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(argentina_codigo_unico_de_identificacion_laboral::validate("30123456786"), Err(argentina_codigo_unico_de_identificacion_laboral::Error::Checksum));
    /// ```
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This identifier's rules never
    /// report this variant; it exists so that every identifier crate has the same error type.
    Date,

    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). This crate reports it for a rule of the scheme is broken, such as an unassigned
    /// prefix, a reserved block, a region code that does not exist, or a serial that is never
    /// issued.
    ///
    /// ```
    /// assert_eq!(argentina_codigo_unico_de_identificacion_laboral::validate("00123456786"), Err(argentina_codigo_unico_de_identificacion_laboral::Error::Structure));
    /// ```
    Structure,
}

/// Writes a short lower-case description of the rule that failed, suitable for a log line or
/// as the basis of a user-facing message.
impl fmt::Display for Error {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(match self {
            Self::Characters => "characters that cannot appear in this identifier",
            Self::Length => "the wrong number of characters",
            Self::Checksum => "the check digit or check letter does not match",
            Self::Date => "an embedded date that is not a real calendar date",
            Self::Structure => "a structural rule of the scheme is broken",
        })
    }
}

/// `Error` is a standard error, so it works with `?`, `Box<dyn std::error::Error>` and error
/// reporting crates.
impl std::error::Error for Error {}

/// Short alias used by the validator below, so that each rule reads `Err(E::Checksum)`.
type E = Error;

/// Validates a Unique Labour Identification Code (CUIL) (Argentina).
///
/// Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from
/// weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).
///
/// The value is first reduced to its [`compact`] form; the rules then run in order and the
/// first one broken is returned.
///
/// # Arguments
///
/// * `value` — the identifier as typed or stored, with or without separators.
///
/// # Returns
///
/// `Ok(())` when every rule passes. A passing value is well formed; it is not proof that the
/// identifier was issued.
///
/// # Errors
///
/// - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
/// - [`Error::Length`]: too few or too many characters once separators are removed.
/// - [`Error::Structure`]: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
/// - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
///
/// # Examples
///
/// ```
/// use argentina_codigo_unico_de_identificacion_laboral::{validate, Error};
///
/// assert_eq!(validate("20-12345678-6"), Ok(()));
/// assert_eq!(validate("§0-12345678-6"), Err(Error::Characters));
/// ```
pub fn validate(value: &str) -> Result<(), Error> {
    // Separators are removed first, then the identifier's own rules run on what remains.
    validate_compact(&compact(value))
}

/// True when [`validate`] accepts the identifier.
///
/// Use it where only a yes or no is needed, such as filtering a list; use [`validate`] when the
/// reason for a rejection matters.
///
/// # Examples
///
/// ```
/// use argentina_codigo_unico_de_identificacion_laboral::is_valid;
///
/// assert!(is_valid("20-12345678-6"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Unique Labour Identification Code (CUIL) (Argentina) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`ArgentinaCodigoUnicoDeIdentificacionLaboral::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `ArgentinaCodigoUnicoDeIdentificacionLaboral` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use argentina_codigo_unico_de_identificacion_laboral::ArgentinaCodigoUnicoDeIdentificacionLaboral;
///
/// let id: ArgentinaCodigoUnicoDeIdentificacionLaboral = "20-12345678-6".parse()?;
/// assert_eq!(id.as_str(), "20123456786");
/// assert_eq!(id.to_string(), "20123456786");
/// # Ok::<(), argentina_codigo_unico_de_identificacion_laboral::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct ArgentinaCodigoUnicoDeIdentificacionLaboral(String);

impl ArgentinaCodigoUnicoDeIdentificacionLaboral {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use argentina_codigo_unico_de_identificacion_laboral::{ArgentinaCodigoUnicoDeIdentificacionLaboral, Error};
    ///
    /// assert!(ArgentinaCodigoUnicoDeIdentificacionLaboral::parse("20-12345678-6").is_ok());
    /// assert_eq!(ArgentinaCodigoUnicoDeIdentificacionLaboral::parse("§0-12345678-6"), Err(Error::Characters));
    /// ```
    pub fn parse(value: &str) -> Result<Self, Error> {
        let normalized = compact(value);
        validate_compact(&normalized)?;
        Ok(Self(normalized))
    }

    /// The identifier in its [`compact`] form.
    ///
    /// # Examples
    ///
    /// ```
    /// let id = argentina_codigo_unico_de_identificacion_laboral::ArgentinaCodigoUnicoDeIdentificacionLaboral::parse("20-12345678-6").unwrap();
    /// assert_eq!(id.as_str(), "20123456786");
    /// ```
    #[must_use]
    pub fn as_str(&self) -> &str {
        &self.0
    }

    /// The identifier in its [`compact`] form, as an owned string.
    ///
    /// # Examples
    ///
    /// ```
    /// let id = argentina_codigo_unico_de_identificacion_laboral::ArgentinaCodigoUnicoDeIdentificacionLaboral::parse("20-12345678-6").unwrap();
    /// assert_eq!(id.into_string(), "20123456786");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`ArgentinaCodigoUnicoDeIdentificacionLaboral::parse`], so `"...".parse::<ArgentinaCodigoUnicoDeIdentificacionLaboral>()` validates.
impl FromStr for ArgentinaCodigoUnicoDeIdentificacionLaboral {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`ArgentinaCodigoUnicoDeIdentificacionLaboral::parse`], so `ArgentinaCodigoUnicoDeIdentificacionLaboral::try_from("...")` validates.
impl TryFrom<&str> for ArgentinaCodigoUnicoDeIdentificacionLaboral {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for ArgentinaCodigoUnicoDeIdentificacionLaboral {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for ArgentinaCodigoUnicoDeIdentificacionLaboral {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`ArgentinaCodigoUnicoDeIdentificacionLaboral`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(argentina_codigo_unico_de_identificacion_laboral::compact("20-12345678-6"), "20123456786");
/// ```
#[must_use]
pub fn compact(value: &str) -> String {
    strip_separators(value)
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken. Every slice it takes is preceded by a character or
// length check, so slicing never splits a multi-byte character and never panics.

fn validate_compact(s: &str) -> Result<(), E> {
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    check_digits(s, &[11])?;
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if !["20", "23", "24", "27", "30", "33", "34"].contains(&&s[..2]) {
        return Err(E::Structure);
    }
    let d = digits_of(s);
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    let check = match 11 - weighted_sum(&d, &[5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11 {
        11 => 0,
        n => n,
    };
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    if check != 10 && check == d[10] {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier crate carries its own copy of the helpers it uses, so the
// crates share no code and have no dependencies.

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
fn strip_separators(value: &str) -> String {
    value
        .chars()
        .filter(|c| !matches!(c, ' ' | '.' | '-' | '/'))
        .collect()
}

/// True when `s` is non-empty and every character is an ASCII digit.
fn is_digits(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit())
}

/// Every character a digit (else `Characters`), and one of the allowed lengths (else `Length`).
fn check_digits(s: &str, lengths: &[usize]) -> Result<(), Error> {
    if !is_digits(s) {
        return Err(Error::Characters);
    }
    if !lengths.contains(&s.len()) {
        return Err(Error::Length);
    }
    Ok(())
}

/// The value of each character of an all-digit string.
fn digits_of(s: &str) -> Vec<u32> {
    s.bytes().map(|b| u32::from(b.wrapping_sub(b'0'))).collect()
}

/// The sum of each digit times its weight, over as many digits as there are weights.
fn weighted_sum(digits: &[u32], weights: &[u32]) -> u32 {
    digits.iter().zip(weights).map(|(d, w)| d * w).sum()
}

/// The README's code examples, compiled and run as doctests so that the README cannot drift
/// from the code.
#[cfg(doctest)]
#[doc = include_str!("../README.md")]
pub struct ReadmeDoctests;

#[cfg(test)]
mod tests {
    use super::*;

    /// The documented example is valid, and every constructor agrees with `validate`.
    #[test]
    fn example_is_valid() {
        assert_eq!(validate("20-12345678-6"), Ok(()));
        assert!(is_valid("20-12345678-6"));
        let id = ArgentinaCodigoUnicoDeIdentificacionLaboral::parse("20-12345678-6").unwrap();
        assert_eq!(id.as_str(), compact("20-12345678-6"));
        assert_eq!(id.as_str(), "20123456786");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            ArgentinaCodigoUnicoDeIdentificacionLaboral::try_from("20-12345678-6"),
            Ok(id.clone())
        );
        assert_eq!(
            "20-12345678-6".parse::<ArgentinaCodigoUnicoDeIdentificacionLaboral>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("20-12345678-6"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("20-12345678-6"), Ok(()));
        assert_eq!(validate("2012345678"), Err(E::Length));
        assert_eq!(validate("00123456786"), Err(E::Structure));
        assert_eq!(validate("30123456786"), Err(E::Checksum));
        assert_eq!(validate("§0-12345678-6"), Err(E::Characters));
    }

    /// Invariant: `compact` is idempotent, and validating a value or its compact form agrees.
    #[test]
    fn compact_is_idempotent() {
        for (value, _) in WORKED {
            let once = compact(value);
            assert_eq!(compact(&once), once);
            assert_eq!(validate(value), validate(&once));
        }
    }

    /// Invariant: validation is total. No input panics, including multi-byte characters at
    /// every position and strings of every length up to well past the identifier's.
    #[test]
    fn never_panics() {
        let example: Vec<char> = "20-12345678-6".chars().collect();
        for i in 0..example.len() {
            for replacement in ['é', '€', '𝟘', '\u{0}', 'a', 'Z', '-', ' '] {
                let mut chars = example.clone();
                chars[i] = replacement;
                let value: String = chars.iter().collect();
                let _ = validate(&value);
                let _ = compact(&value);
            }
        }
        // A two-byte character in place of two one-byte characters keeps the byte length the
        // same, which catches a validator that checks the length in bytes and then slices.
        for i in 0..example.len().saturating_sub(1) {
            for replacement in ['é', 'ß', 'Ñ'] {
                let mut chars = example.clone();
                chars[i] = replacement;
                chars.remove(i + 1);
                let _ = validate(&chars.iter().collect::<String>());
            }
        }
        for n in 0..40 {
            for c in ['0', '9', 'A', 'é', '€', '§'] {
                let _ = validate(&c.to_string().repeat(n));
            }
        }
    }

    /// Invariant: an `Error` displays as a fixed description and never echoes the input.
    #[test]
    fn errors_do_not_echo_input() {
        let error = validate("§0-12345678-6").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("20-12345678-6", Ok(())),
        ("2012345678", Err(Error::Length)),
        ("00123456786", Err(Error::Structure)),
        ("30123456786", Err(Error::Checksum)),
        ("§0-12345678-6", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn covers_worked_cases() {
        assert_eq!(validate("2012345678"), Err(E::Length));
        assert_eq!(validate("00123456786"), Err(E::Structure));
        assert_eq!(validate("30123456786"), Err(E::Checksum));
    }
}
