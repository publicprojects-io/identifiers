//! # Tax Identification Number — Spain
//!
//! Validate the Tax Identification Number of Spain (Código de Identificación Fiscal (CIF) / Número
//! de Identificación Fiscal (NIF)).
//!
//! Nine characters: eight digits plus a control letter (the letters I, Ñ, O, and U are not used).
//! Example: 99111222J. For Spanish citizens the NIF equals the DNI; foreign residents use the NIE
//! (leading letter X, Y, or Z). Since 2008 the CIF form is reserved for legal entities, while NIF
//! designates natural persons.
//!
//! **Where to find it:** Spanish national identity card (DNI), the residence card (NIE) for foreign
//! residents, the driving licence, and the social security card.
//!
//! |  |  |
//! |---|---|
//! | Country | Spain (España), ISO 3166 code `ES` |
//! | Identifier | Tax Identification Number |
//! | Native name | Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! 9 characters: 8 numbers and a control letter (the letters I, Ñ, O, and U are not used).
//!
//! ## Validation rules
//!
//! Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so
//! the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF
//! have other shapes and are not covered.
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
//! use espana_codigo_de_identificacion_fiscal::{is_valid, validate, Error};
//!
//! assert_eq!(validate("12345678Z"), Ok(()));
//! assert!(is_valid("12345678Z"));
//! assert_eq!(validate("§2345678Z"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use espana_codigo_de_identificacion_fiscal::{validate, Error};
//!
//! match validate("12345678Z") {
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
//! [`EspanaCodigoDeIdentificacionFiscal`] holds an identifier that has passed [`validate`], in its
//! [`compact`] form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use espana_codigo_de_identificacion_fiscal::EspanaCodigoDeIdentificacionFiscal;
//!
//! let id: EspanaCodigoDeIdentificacionFiscal = "12345678Z".parse()?;
//! assert_eq!(id.as_str(), "12345678Z");
//! # Ok::<(), espana_codigo_de_identificacion_fiscal::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use espana_codigo_de_identificacion_fiscal::{validate, Error};
//!
//! assert_eq!(validate("12345678Z"), Ok(()));
//! assert_eq!(validate("00000000T"), Ok(()));
//! assert_eq!(validate("00000022E"), Ok(()));
//! assert_eq!(validate("12345678A"), Err(Error::Checksum));
//! assert_eq!(validate("12345678U"), Err(Error::Checksum));
//! assert_eq!(validate("1234567Z"), Err(Error::Length));
//! assert_eq!(validate("12345678z"), Err(Error::Characters));
//! assert_eq!(validate("X2345678Z"), Err(Error::Structure));
//! assert_eq!(validate("99111222J"), Ok(()));
//! assert_eq!(validate("99111222M"), Err(Error::Checksum));
//! assert_eq!(validate("§2345678Z"), Err(Error::Characters));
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
//! - [VAT identification number — Spain](https://en.wikipedia.org/wiki/VAT_identification_number#Spain)
//! - Lily Design System `espana-codigo-de-identificacion-fiscal-input` and `espana-codigo-de-identificacion-fiscal-view` components, whose documented format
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
/// use espana_codigo_de_identificacion_fiscal::{validate, Error};
///
/// let error = validate("§2345678Z").unwrap_err();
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
    /// assert_eq!(espana_codigo_de_identificacion_fiscal::validate("12345678z"), Err(espana_codigo_de_identificacion_fiscal::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(espana_codigo_de_identificacion_fiscal::validate("1234567Z"), Err(espana_codigo_de_identificacion_fiscal::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(espana_codigo_de_identificacion_fiscal::validate("12345678A"), Err(espana_codigo_de_identificacion_fiscal::Error::Checksum));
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
    /// assert_eq!(espana_codigo_de_identificacion_fiscal::validate("X2345678Z"), Err(espana_codigo_de_identificacion_fiscal::Error::Structure));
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

/// Validates a Tax Identification Number (Spain).
///
/// Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so
/// the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF
/// have other shapes and are not covered.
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
/// use espana_codigo_de_identificacion_fiscal::{validate, Error};
///
/// assert_eq!(validate("12345678Z"), Ok(()));
/// assert_eq!(validate("§2345678Z"), Err(Error::Characters));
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
/// use espana_codigo_de_identificacion_fiscal::is_valid;
///
/// assert!(is_valid("12345678Z"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Tax Identification Number (Spain) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`EspanaCodigoDeIdentificacionFiscal::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `EspanaCodigoDeIdentificacionFiscal` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use espana_codigo_de_identificacion_fiscal::EspanaCodigoDeIdentificacionFiscal;
///
/// let id: EspanaCodigoDeIdentificacionFiscal = "12345678Z".parse()?;
/// assert_eq!(id.as_str(), "12345678Z");
/// assert_eq!(id.to_string(), "12345678Z");
/// # Ok::<(), espana_codigo_de_identificacion_fiscal::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct EspanaCodigoDeIdentificacionFiscal(String);

impl EspanaCodigoDeIdentificacionFiscal {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use espana_codigo_de_identificacion_fiscal::{EspanaCodigoDeIdentificacionFiscal, Error};
    ///
    /// assert!(EspanaCodigoDeIdentificacionFiscal::parse("12345678Z").is_ok());
    /// assert_eq!(EspanaCodigoDeIdentificacionFiscal::parse("§2345678Z"), Err(Error::Characters));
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
    /// let id = espana_codigo_de_identificacion_fiscal::EspanaCodigoDeIdentificacionFiscal::parse("12345678Z").unwrap();
    /// assert_eq!(id.as_str(), "12345678Z");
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
    /// let id = espana_codigo_de_identificacion_fiscal::EspanaCodigoDeIdentificacionFiscal::parse("12345678Z").unwrap();
    /// assert_eq!(id.into_string(), "12345678Z");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`EspanaCodigoDeIdentificacionFiscal::parse`], so `"...".parse::<EspanaCodigoDeIdentificacionFiscal>()` validates.
impl FromStr for EspanaCodigoDeIdentificacionFiscal {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`EspanaCodigoDeIdentificacionFiscal::parse`], so `EspanaCodigoDeIdentificacionFiscal::try_from("...")` validates.
impl TryFrom<&str> for EspanaCodigoDeIdentificacionFiscal {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for EspanaCodigoDeIdentificacionFiscal {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for EspanaCodigoDeIdentificacionFiscal {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`EspanaCodigoDeIdentificacionFiscal`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(espana_codigo_de_identificacion_fiscal::compact("12345678Z"), "12345678Z");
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
    // Only digits and upper-case letters may appear (else Characters).
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Eight digits plus one letter: nine characters (else Length).
    if s.len() != 9 {
        return Err(E::Length);
    }
    // Positions 1-8 must be digits and position 9 a letter (else Structure).
    if !is_digits(&s[..8]) || !s.as_bytes()[8].is_ascii_uppercase() {
        return Err(E::Structure);
    }
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    let table = b"TRWAGMYFPDXBNJZSQVHLCKE";
    // The eight-digit number modulo 23 picks the letter (always below 23, so the fallback
    // to 0 is never used).
    let index = usize::try_from(number(&s[..8]) % 23).unwrap_or(0);
    // Position 9 must be that letter; otherwise Checksum.
    if table[index] == s.as_bytes()[8] {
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

/// True when `s` is non-empty and every character is an ASCII digit or upper-case letter.
fn is_upper_alnum(s: &str) -> bool {
    !s.is_empty()
        && s.bytes()
            .all(|b| b.is_ascii_digit() || b.is_ascii_uppercase())
}

/// The decimal value of an all-digit string; long input saturates.
fn number(s: &str) -> u64 {
    s.bytes().fold(0u64, |n, b| {
        n.saturating_mul(10)
            .saturating_add(u64::from(b.wrapping_sub(b'0')))
    })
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
        assert_eq!(validate("12345678Z"), Ok(()));
        assert!(is_valid("12345678Z"));
        let id = EspanaCodigoDeIdentificacionFiscal::parse("12345678Z").unwrap();
        assert_eq!(id.as_str(), compact("12345678Z"));
        assert_eq!(id.as_str(), "12345678Z");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            EspanaCodigoDeIdentificacionFiscal::try_from("12345678Z"),
            Ok(id.clone())
        );
        assert_eq!(
            "12345678Z".parse::<EspanaCodigoDeIdentificacionFiscal>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("12345678Z"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("12345678Z"), Ok(()));
        assert_eq!(validate("00000000T"), Ok(()));
        assert_eq!(validate("00000022E"), Ok(()));
        assert_eq!(validate("12345678A"), Err(E::Checksum));
        assert_eq!(validate("12345678U"), Err(E::Checksum));
        assert_eq!(validate("1234567Z"), Err(E::Length));
        assert_eq!(validate("12345678z"), Err(E::Characters));
        assert_eq!(validate("X2345678Z"), Err(E::Structure));
        assert_eq!(validate("99111222J"), Ok(()));
        assert_eq!(validate("99111222M"), Err(E::Checksum));
        assert_eq!(validate("§2345678Z"), Err(E::Characters));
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
        let example: Vec<char> = "12345678Z".chars().collect();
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
        let error = validate("§2345678Z").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("12345678Z", Ok(())),
        ("00000000T", Ok(())),
        ("00000022E", Ok(())),
        ("12345678A", Err(Error::Checksum)),
        ("12345678U", Err(Error::Checksum)),
        ("1234567Z", Err(Error::Length)),
        ("12345678z", Err(Error::Characters)),
        ("X2345678Z", Err(Error::Structure)),
        ("99111222J", Ok(())),
        ("99111222M", Err(Error::Checksum)),
        ("§2345678Z", Err(Error::Characters)),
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
        assert_eq!(validate("99111222J"), Ok(()));
        assert_eq!(validate("99111222M"), Err(E::Checksum));
    }
}
