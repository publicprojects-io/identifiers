//! # Unique Population Registry Code (CURP) — Mexico
//!
//! Validate the Unique Population Registry Code (CURP) of Mexico (Clave Única de Registro de
//! Población (CURP)).
//!
//! Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth:
//! first letter of the first surname plus its first internal vowel; first letter of the second
//! surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M
//! for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from
//! each of the first surname, second surname, and given name; then a disambiguating character and a
//! trailing check digit. Required to register with IMSS, ISSSTE, and other public health
//! institutions.
//!
//! **Where to find it:** Printed on the CURP certificate issued by RENAPO, and on Mexican identity
//! documents including the INE voter card and (for minors) birth certificates.
//!
//! |  |  |
//! |---|---|
//! | Country | Mexico (México), ISO 3166 code `MX` |
//! | Identifier | Unique Population Registry Code (CURP) |
//! | Native name | Clave Única de Registro de Población (CURP) |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`], [`Error::Date`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth:
//! first letter of the first surname plus its first internal vowel; first letter of the second
//! surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M
//! for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from
//! each surname and the given name; then a disambiguating character and a trailing check digit.
//!
//! ## Validation rules
//!
//! Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
//! consonant block, a disambiguating character, and a check digit from the position-weighted (18
//! down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - [`Error::Length`]: too few or too many characters once separators are removed.
//! - [`Error::Structure`]: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
//! - [`Error::Date`]: the embedded date of birth is not a real calendar date.
//! - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
//!
//! A string that breaks a rule is invalid data, so it is reported, never repaired: nothing is
//! trimmed to length, padded, re-cased or guessed. A value that passes is well formed; it does not
//! prove that the identifier was issued, or that it belongs to the person presenting it.
//!
//! ## Normalization
//!
//! The identifier as the validator reads it: separators removed (none; the value is taken exactly
//! as given); nothing else is touched. See [`compact`].
//!
//! ## Quick start
//!
//! ```
//! use mexico_clave_unica_de_registro_de_poblacion::{is_valid, validate, Error};
//!
//! assert_eq!(validate("GODE561231HDFRRN00"), Ok(()));
//! assert!(is_valid("GODE561231HDFRRN00"));
//! assert_eq!(validate("§ODE561231HDFRRN00"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use mexico_clave_unica_de_registro_de_poblacion::{validate, Error};
//!
//! match validate("GODE561231HDFRRN00") {
//!     Ok(()) => println!("valid"),
//!     Err(Error::Characters) => println!("characters: {error_text}", error_text = Error::Characters),
//!     Err(Error::Length) => println!("length: {error_text}", error_text = Error::Length),
//!     Err(Error::Structure) => println!("structure: {error_text}", error_text = Error::Structure),
//!     Err(Error::Date) => println!("date: {error_text}", error_text = Error::Date),
//!     Err(Error::Checksum) => println!("checksum: {error_text}", error_text = Error::Checksum),
//!     Err(other) => println!("invalid: {other}"),
//! }
//! ```
//!
//! ## Keeping a validated value
//!
//! [`MexicoClaveUnicaDeRegistroDePoblacion`] holds an identifier that has passed [`validate`], in
//! its [`compact`] form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use mexico_clave_unica_de_registro_de_poblacion::MexicoClaveUnicaDeRegistroDePoblacion;
//!
//! let id: MexicoClaveUnicaDeRegistroDePoblacion = "GODE561231HDFRRN00".parse()?;
//! assert_eq!(id.as_str(), "GODE561231HDFRRN00");
//! # Ok::<(), mexico_clave_unica_de_registro_de_poblacion::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use mexico_clave_unica_de_registro_de_poblacion::{validate, Error};
//!
//! assert_eq!(validate("GODE561231HDFRRN00"), Ok(()));
//! assert_eq!(validate("HEGG560427MVZRRL04"), Ok(()));
//! assert_eq!(validate("GODE561231HDFRRN0"), Err(Error::Length));
//! assert_eq!(validate("0ODE561231HDFRRN00"), Err(Error::Structure));
//! assert_eq!(validate("GODE560231HDFRRN00"), Err(Error::Date));
//! assert_eq!(validate("AODE561231HDFRRN00"), Err(Error::Checksum));
//! assert_eq!(validate("GODE560229XDFRRN04"), Ok(()));
//! assert_eq!(validate("GODE561231ÑDFRRN00"), Err(Error::Structure));
//! assert_eq!(validate("GODE561231ZDFRRN00"), Err(Error::Structure));
//! assert_eq!(validate("§ODE561231HDFRRN00"), Err(Error::Characters));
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
//! - [Unique Population Registry Code](https://en.wikipedia.org/wiki/Unique_Population_Registry_Code)
//! - Lily Design System `mexico-clave-unica-de-registro-de-poblacion-input` and `mexico-clave-unica-de-registro-de-poblacion-view` components, whose documented format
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
/// use mexico_clave_unica_de_registro_de_poblacion::{validate, Error};
///
/// let error = validate("§ODE561231HDFRRN00").unwrap_err();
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
    /// assert_eq!(mexico_clave_unica_de_registro_de_poblacion::validate("§ODE561231HDFRRN00"), Err(mexico_clave_unica_de_registro_de_poblacion::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(mexico_clave_unica_de_registro_de_poblacion::validate("GODE561231HDFRRN0"), Err(mexico_clave_unica_de_registro_de_poblacion::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(mexico_clave_unica_de_registro_de_poblacion::validate("AODE561231HDFRRN00"), Err(mexico_clave_unica_de_registro_de_poblacion::Error::Checksum));
    /// ```
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This crate reports it for the
    /// embedded date of birth is not a real calendar date.
    ///
    /// ```
    /// assert_eq!(mexico_clave_unica_de_registro_de_poblacion::validate("GODE560231HDFRRN00"), Err(mexico_clave_unica_de_registro_de_poblacion::Error::Date));
    /// ```
    Date,

    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). This crate reports it for a rule of the scheme is broken, such as an unassigned
    /// prefix, a reserved block, a region code that does not exist, or a serial that is never
    /// issued.
    ///
    /// ```
    /// assert_eq!(mexico_clave_unica_de_registro_de_poblacion::validate("0ODE561231HDFRRN00"), Err(mexico_clave_unica_de_registro_de_poblacion::Error::Structure));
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

/// Validates a Unique Population Registry Code (CURP) (Mexico).
///
/// Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
/// consonant block, a disambiguating character, and a check digit from the position-weighted (18
/// down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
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
/// - [`Error::Date`]: the embedded date of birth is not a real calendar date.
/// - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
///
/// # Examples
///
/// ```
/// use mexico_clave_unica_de_registro_de_poblacion::{validate, Error};
///
/// assert_eq!(validate("GODE561231HDFRRN00"), Ok(()));
/// assert_eq!(validate("§ODE561231HDFRRN00"), Err(Error::Characters));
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
/// use mexico_clave_unica_de_registro_de_poblacion::is_valid;
///
/// assert!(is_valid("GODE561231HDFRRN00"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Unique Population Registry Code (CURP) (Mexico) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`MexicoClaveUnicaDeRegistroDePoblacion::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `MexicoClaveUnicaDeRegistroDePoblacion` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use mexico_clave_unica_de_registro_de_poblacion::MexicoClaveUnicaDeRegistroDePoblacion;
///
/// let id: MexicoClaveUnicaDeRegistroDePoblacion = "GODE561231HDFRRN00".parse()?;
/// assert_eq!(id.as_str(), "GODE561231HDFRRN00");
/// assert_eq!(id.to_string(), "GODE561231HDFRRN00");
/// # Ok::<(), mexico_clave_unica_de_registro_de_poblacion::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct MexicoClaveUnicaDeRegistroDePoblacion(String);

impl MexicoClaveUnicaDeRegistroDePoblacion {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use mexico_clave_unica_de_registro_de_poblacion::{MexicoClaveUnicaDeRegistroDePoblacion, Error};
    ///
    /// assert!(MexicoClaveUnicaDeRegistroDePoblacion::parse("GODE561231HDFRRN00").is_ok());
    /// assert_eq!(MexicoClaveUnicaDeRegistroDePoblacion::parse("§ODE561231HDFRRN00"), Err(Error::Characters));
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
    /// let id = mexico_clave_unica_de_registro_de_poblacion::MexicoClaveUnicaDeRegistroDePoblacion::parse("GODE561231HDFRRN00").unwrap();
    /// assert_eq!(id.as_str(), "GODE561231HDFRRN00");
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
    /// let id = mexico_clave_unica_de_registro_de_poblacion::MexicoClaveUnicaDeRegistroDePoblacion::parse("GODE561231HDFRRN00").unwrap();
    /// assert_eq!(id.into_string(), "GODE561231HDFRRN00");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`MexicoClaveUnicaDeRegistroDePoblacion::parse`], so `"...".parse::<MexicoClaveUnicaDeRegistroDePoblacion>()` validates.
impl FromStr for MexicoClaveUnicaDeRegistroDePoblacion {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`MexicoClaveUnicaDeRegistroDePoblacion::parse`], so `MexicoClaveUnicaDeRegistroDePoblacion::try_from("...")` validates.
impl TryFrom<&str> for MexicoClaveUnicaDeRegistroDePoblacion {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for MexicoClaveUnicaDeRegistroDePoblacion {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for MexicoClaveUnicaDeRegistroDePoblacion {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken. Every slice it takes is preceded by a character or
// length check, so slicing never splits a multi-byte character and never panics.

fn validate_compact(s: &str) -> Result<(), E> {
    // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    // else (lower case, spaces, punctuation) is Characters.
    if s.is_empty()
        || !s
            .chars()
            .all(|c| c.is_ascii_digit() || c.is_ascii_uppercase() || c == 'Ñ')
    {
        return Err(E::Characters);
    }
    // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    if s.chars().count() != 18 {
        return Err(E::Length);
    }
    // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes byte indexing safe.
    if !s.is_ascii() {
        return Err(E::Structure);
    }
    let b = s.as_bytes();
    // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    // consonants of the names (five letters together), 17 a digit or letter that tells apart
    // people with the same data (and marks the century), 18 the check digit.
    let shape = is_upper(&s[0..4])
        && is_digits(&s[4..10])
        && matches!(b[10], b'H' | b'M' | b'X')
        && is_upper(&s[11..16])
        && is_upper_alnum(&s[16..17])
        && b[17].is_ascii_digit();
    // A character of the right kind in the wrong place is Structure.
    if !shape {
        return Err(E::Structure);
    }
    // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    // here, so 29 February is accepted for any year; an impossible day is Date.
    if !is_month_day(field(&s[6..8]), field(&s[8..10])) {
        return Err(E::Date);
    }
    // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
    // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
    let value = |c: u8| -> u32 {
        match c {
            b'0'..=b'9' => u32::from(c - b'0'),
            b'A'..=b'N' => u32::from(c - b'A') + 10,
            _ => u32::from(c - b'A') + 11,
        }
    };
    // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    let sum: u32 = b[..17]
        .iter()
        .zip((2..=18).rev())
        .map(|(&c, w)| value(c) * w)
        .sum();
    // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    if (10 - sum % 10) % 10 == u32::from(b[17] - b'0') {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}
/// The identifier as the validator reads it: separators removed (none; the value is taken exactly
/// as given); nothing else is touched.
///
/// [`validate`] calls this first, and [`MexicoClaveUnicaDeRegistroDePoblacion`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(mexico_clave_unica_de_registro_de_poblacion::compact("GODE561231HDFRRN00"), "GODE561231HDFRRN00");
/// ```
#[must_use]
pub fn compact(value: &str) -> String {
    // A CURP has no separators to strip, so the value is used exactly as given.
    value.to_string()
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier crate carries its own copy of the helpers it uses, so the
// crates share no code and have no dependencies.

/// True when `s` is non-empty and every character is an ASCII digit.
fn is_digits(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit())
}

/// True when `s` is non-empty and every character is an ASCII upper-case letter.
fn is_upper(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_uppercase())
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

/// The decimal value of a short all-digit field (a day, a month, a year).
fn field(s: &str) -> u32 {
    u32::try_from(number(s)).unwrap_or(u32::MAX)
}

/// True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
fn is_calendar_date(year: u32, month: u32, day: u32) -> bool {
    let leap = (year.is_multiple_of(4) && !year.is_multiple_of(100)) || year.is_multiple_of(400);
    let last = match month {
        1 | 3 | 5 | 7 | 8 | 10 | 12 => 31,
        4 | 6 | 9 | 11 => 30,
        2 if leap => 29,
        2 => 28,
        _ => return false,
    };
    (1..=last).contains(&day)
}

/// True when month and day could be a real day in some year: February allows 29, because the
/// century of a two-digit year is not always known.
fn is_month_day(month: u32, day: u32) -> bool {
    is_calendar_date(2000, month, day)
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
        assert_eq!(validate("GODE561231HDFRRN00"), Ok(()));
        assert!(is_valid("GODE561231HDFRRN00"));
        let id = MexicoClaveUnicaDeRegistroDePoblacion::parse("GODE561231HDFRRN00").unwrap();
        assert_eq!(id.as_str(), compact("GODE561231HDFRRN00"));
        assert_eq!(id.as_str(), "GODE561231HDFRRN00");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            MexicoClaveUnicaDeRegistroDePoblacion::try_from("GODE561231HDFRRN00"),
            Ok(id.clone())
        );
        assert_eq!(
            "GODE561231HDFRRN00".parse::<MexicoClaveUnicaDeRegistroDePoblacion>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("GODE561231HDFRRN00"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("GODE561231HDFRRN00"), Ok(()));
        assert_eq!(validate("HEGG560427MVZRRL04"), Ok(()));
        assert_eq!(validate("GODE561231HDFRRN0"), Err(E::Length));
        assert_eq!(validate("0ODE561231HDFRRN00"), Err(E::Structure));
        assert_eq!(validate("GODE560231HDFRRN00"), Err(E::Date));
        assert_eq!(validate("AODE561231HDFRRN00"), Err(E::Checksum));
        assert_eq!(validate("GODE560229XDFRRN04"), Ok(()));
        assert_eq!(validate("GODE561231ÑDFRRN00"), Err(E::Structure));
        assert_eq!(validate("GODE561231ZDFRRN00"), Err(E::Structure));
        assert_eq!(validate("§ODE561231HDFRRN00"), Err(E::Characters));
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
        let example: Vec<char> = "GODE561231HDFRRN00".chars().collect();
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
        let error = validate("§ODE561231HDFRRN00").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("GODE561231HDFRRN00", Ok(())),
        ("HEGG560427MVZRRL04", Ok(())),
        ("GODE561231HDFRRN0", Err(Error::Length)),
        ("0ODE561231HDFRRN00", Err(Error::Structure)),
        ("GODE560231HDFRRN00", Err(Error::Date)),
        ("AODE561231HDFRRN00", Err(Error::Checksum)),
        ("GODE560229XDFRRN04", Ok(())),
        ("GODE561231ÑDFRRN00", Err(Error::Structure)),
        ("GODE561231ZDFRRN00", Err(Error::Structure)),
        ("§ODE561231HDFRRN00", Err(Error::Characters)),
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
        assert_eq!(validate("GODE561231HDFRRN0"), Err(E::Length));
        assert_eq!(validate("0ODE561231HDFRRN00"), Err(E::Structure));
        assert_eq!(validate("GODE560231HDFRRN00"), Err(E::Date));
        assert_eq!(validate("AODE561231HDFRRN00"), Err(E::Checksum));
    }

    #[test]
    fn checks_sex_letter_and_enye() {
        assert_eq!(validate("GODE560229XDFRRN04"), Ok(()));
        assert_eq!(validate("GODE561231ÑDFRRN00"), Err(E::Structure));
        assert_eq!(validate("GODE561231ZDFRRN00"), Err(E::Structure));
    }
}
