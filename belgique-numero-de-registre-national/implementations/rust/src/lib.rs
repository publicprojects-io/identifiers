//! # National Register Number (NRN) — Belgium
//!
//! Validate the National Register Number (NRN) of Belgium (Numéro de Registre National /
//! Rijksregisternummer (NRN)).
//!
//! Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial
//! ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.
//!
//! **Where to find it:** Belgian electronic identity card (eID), SIS social-security card,
//! passport, residence permit, and tax/health correspondence.
//!
//! |  |  |
//! |---|---|
//! | Country | Belgium (Belgique / België / Belgien), ISO 3166 code `BE` |
//! | Identifier | National Register Number (NRN) |
//! | Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Date`], [`Error::Structure`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! 11 digits where the first 6 are the date of birth (YYMMDD), the next 3 are an ordering number
//! (uneven for men, even for women) and the last 2 a check digit.
//!
//! ## Validation rules
//!
//! Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check
//! equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in
//! 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed
//! for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is
//! never issued.
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - [`Error::Length`]: too few or too many characters once separators are removed.
//! - [`Error::Date`]: the embedded date of birth is not a real calendar date.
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
//! use belgique_numero_de_registre_national::{is_valid, validate, Error};
//!
//! assert_eq!(validate("85.07.30-033.28"), Ok(()));
//! assert!(is_valid("85.07.30-033.28"));
//! assert_eq!(validate("§5.07.30-033.28"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use belgique_numero_de_registre_national::{validate, Error};
//!
//! match validate("85.07.30-033.28") {
//!     Ok(()) => println!("valid"),
//!     Err(Error::Characters) => println!("characters: {error_text}", error_text = Error::Characters),
//!     Err(Error::Length) => println!("length: {error_text}", error_text = Error::Length),
//!     Err(Error::Date) => println!("date: {error_text}", error_text = Error::Date),
//!     Err(Error::Structure) => println!("structure: {error_text}", error_text = Error::Structure),
//!     Err(Error::Checksum) => println!("checksum: {error_text}", error_text = Error::Checksum),
//!     Err(other) => println!("invalid: {other}"),
//! }
//! ```
//!
//! ## Keeping a validated value
//!
//! [`BelgiqueNumeroDeRegistreNational`] holds an identifier that has passed [`validate`], in its
//! [`compact`] form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use belgique_numero_de_registre_national::BelgiqueNumeroDeRegistreNational;
//!
//! let id: BelgiqueNumeroDeRegistreNational = "85.07.30-033.28".parse()?;
//! assert_eq!(id.as_str(), "85073003328");
//! # Ok::<(), belgique_numero_de_registre_national::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use belgique_numero_de_registre_national::{validate, Error};
//!
//! assert_eq!(validate("85.07.30-033.28"), Ok(()));
//! assert_eq!(validate("85.07.30-033.29"), Err(Error::Checksum));
//! assert_eq!(validate("85.19.30-033.28"), Err(Error::Date));
//! assert_eq!(validate("85.07.32-033.28"), Err(Error::Date));
//! assert_eq!(validate("85.07.30-000.28"), Err(Error::Structure));
//! assert_eq!(validate("85.07.30-033.2"), Err(Error::Length));
//! assert_eq!(validate("85.07.30-033.2x"), Err(Error::Characters));
//! assert_eq!(validate("20.01.01-001.37"), Ok(()));
//! assert_eq!(validate("00.01.01-001.05"), Ok(()));
//! assert_eq!(validate("85.27.30-033.71"), Ok(()));
//! assert_eq!(validate("85.47.30-033.17"), Ok(()));
//! assert_eq!(validate("85.00.00-001.38"), Ok(()));
//! assert_eq!(validate("85.13.01-001.00"), Err(Error::Date));
//! assert_eq!(validate("85.07.30-000.61"), Err(Error::Structure));
//! assert_eq!(validate("§5.07.30-033.28"), Err(Error::Characters));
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
//! - [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)
//! - Lily Design System `belgique-numero-de-registre-national-input` and `belgique-numero-de-registre-national-view` components, whose documented format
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
/// use belgique_numero_de_registre_national::{validate, Error};
///
/// let error = validate("§5.07.30-033.28").unwrap_err();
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
    /// assert_eq!(belgique_numero_de_registre_national::validate("85.07.30-033.2x"), Err(belgique_numero_de_registre_national::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(belgique_numero_de_registre_national::validate("85.07.30-033.2"), Err(belgique_numero_de_registre_national::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(belgique_numero_de_registre_national::validate("85.07.30-033.29"), Err(belgique_numero_de_registre_national::Error::Checksum));
    /// ```
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This crate reports it for the
    /// embedded date of birth is not a real calendar date.
    ///
    /// ```
    /// assert_eq!(belgique_numero_de_registre_national::validate("85.19.30-033.28"), Err(belgique_numero_de_registre_national::Error::Date));
    /// ```
    Date,

    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). This crate reports it for a rule of the scheme is broken, such as an unassigned
    /// prefix, a reserved block, a region code that does not exist, or a serial that is never
    /// issued.
    ///
    /// ```
    /// assert_eq!(belgique_numero_de_registre_national::validate("85.07.30-000.28"), Err(belgique_numero_de_registre_national::Error::Structure));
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

/// Validates a National Register Number (NRN) (Belgium).
///
/// Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check
/// equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in
/// 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed
/// for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is
/// never issued.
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
/// - [`Error::Date`]: the embedded date of birth is not a real calendar date.
/// - [`Error::Structure`]: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
/// - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
///
/// # Examples
///
/// ```
/// use belgique_numero_de_registre_national::{validate, Error};
///
/// assert_eq!(validate("85.07.30-033.28"), Ok(()));
/// assert_eq!(validate("§5.07.30-033.28"), Err(Error::Characters));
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
/// use belgique_numero_de_registre_national::is_valid;
///
/// assert!(is_valid("85.07.30-033.28"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A National Register Number (NRN) (Belgium) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`BelgiqueNumeroDeRegistreNational::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `BelgiqueNumeroDeRegistreNational` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use belgique_numero_de_registre_national::BelgiqueNumeroDeRegistreNational;
///
/// let id: BelgiqueNumeroDeRegistreNational = "85.07.30-033.28".parse()?;
/// assert_eq!(id.as_str(), "85073003328");
/// assert_eq!(id.to_string(), "85073003328");
/// # Ok::<(), belgique_numero_de_registre_national::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct BelgiqueNumeroDeRegistreNational(String);

impl BelgiqueNumeroDeRegistreNational {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use belgique_numero_de_registre_national::{BelgiqueNumeroDeRegistreNational, Error};
    ///
    /// assert!(BelgiqueNumeroDeRegistreNational::parse("85.07.30-033.28").is_ok());
    /// assert_eq!(BelgiqueNumeroDeRegistreNational::parse("§5.07.30-033.28"), Err(Error::Characters));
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
    /// let id = belgique_numero_de_registre_national::BelgiqueNumeroDeRegistreNational::parse("85.07.30-033.28").unwrap();
    /// assert_eq!(id.as_str(), "85073003328");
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
    /// let id = belgique_numero_de_registre_national::BelgiqueNumeroDeRegistreNational::parse("85.07.30-033.28").unwrap();
    /// assert_eq!(id.into_string(), "85073003328");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`BelgiqueNumeroDeRegistreNational::parse`], so `"...".parse::<BelgiqueNumeroDeRegistreNational>()` validates.
impl FromStr for BelgiqueNumeroDeRegistreNational {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`BelgiqueNumeroDeRegistreNational::parse`], so `BelgiqueNumeroDeRegistreNational::try_from("...")` validates.
impl TryFrom<&str> for BelgiqueNumeroDeRegistreNational {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for BelgiqueNumeroDeRegistreNational {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for BelgiqueNumeroDeRegistreNational {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`BelgiqueNumeroDeRegistreNational`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(belgique_numero_de_registre_national::compact("85.07.30-033.28"), "85073003328");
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
    // Only digits (else Characters), exactly eleven (else Length).
    check_digits(s, &[11])?;
    // Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    let month = field(&s[2..4]);
    let day = field(&s[4..6]);
    // Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
    // people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
    // month, giving 20-32 or 40-52. Any other month value is a Date error.
    if month > 12 && !(20..=32).contains(&month) && !(40..=52).contains(&month) {
        return Err(E::Date);
    }
    // The day may be 00 (unknown) but never above 31. The month/day pair is not checked
    // against a calendar because of these placeholder values.
    if day > 31 {
        return Err(E::Date);
    }
    // Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
    // which is a Structure error rather than a date or checksum problem.
    if field(&s[6..9]) == 0 {
        return Err(E::Structure);
    }
    // Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
    let check = number(&s[9..]);
    let base = number(&s[..9]);
    // The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
    let expected = |n: u64| 97 - (n % 97);
    // For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
    // is the same as adding 2,000,000,000. The century is not written anywhere else, so the
    // number is valid if either form matches; neither matching is a Checksum error.
    if check == expected(base) || check == expected(2_000_000_000 + base) {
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
        assert_eq!(validate("85.07.30-033.28"), Ok(()));
        assert!(is_valid("85.07.30-033.28"));
        let id = BelgiqueNumeroDeRegistreNational::parse("85.07.30-033.28").unwrap();
        assert_eq!(id.as_str(), compact("85.07.30-033.28"));
        assert_eq!(id.as_str(), "85073003328");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            BelgiqueNumeroDeRegistreNational::try_from("85.07.30-033.28"),
            Ok(id.clone())
        );
        assert_eq!(
            "85.07.30-033.28".parse::<BelgiqueNumeroDeRegistreNational>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("85.07.30-033.28"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("85.07.30-033.28"), Ok(()));
        assert_eq!(validate("85.07.30-033.29"), Err(E::Checksum));
        assert_eq!(validate("85.19.30-033.28"), Err(E::Date));
        assert_eq!(validate("85.07.32-033.28"), Err(E::Date));
        assert_eq!(validate("85.07.30-000.28"), Err(E::Structure));
        assert_eq!(validate("85.07.30-033.2"), Err(E::Length));
        assert_eq!(validate("85.07.30-033.2x"), Err(E::Characters));
        assert_eq!(validate("20.01.01-001.37"), Ok(()));
        assert_eq!(validate("00.01.01-001.05"), Ok(()));
        assert_eq!(validate("85.27.30-033.71"), Ok(()));
        assert_eq!(validate("85.47.30-033.17"), Ok(()));
        assert_eq!(validate("85.00.00-001.38"), Ok(()));
        assert_eq!(validate("85.13.01-001.00"), Err(E::Date));
        assert_eq!(validate("85.07.30-000.61"), Err(E::Structure));
        assert_eq!(validate("§5.07.30-033.28"), Err(E::Characters));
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
        let example: Vec<char> = "85.07.30-033.28".chars().collect();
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
        let error = validate("§5.07.30-033.28").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("85.07.30-033.28", Ok(())),
        ("85.07.30-033.29", Err(Error::Checksum)),
        ("85.19.30-033.28", Err(Error::Date)),
        ("85.07.32-033.28", Err(Error::Date)),
        ("85.07.30-000.28", Err(Error::Structure)),
        ("85.07.30-033.2", Err(Error::Length)),
        ("85.07.30-033.2x", Err(Error::Characters)),
        ("20.01.01-001.37", Ok(())),
        ("00.01.01-001.05", Ok(())),
        ("85.27.30-033.71", Ok(())),
        ("85.47.30-033.17", Ok(())),
        ("85.00.00-001.38", Ok(())),
        ("85.13.01-001.00", Err(Error::Date)),
        ("85.07.30-000.61", Err(Error::Structure)),
        ("§5.07.30-033.28", Err(Error::Characters)),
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
        assert_eq!(validate("20.01.01-001.37"), Ok(()));
    }

    #[test]
    fn checks_century_bis_months_and_serial() {
        assert_eq!(validate("00.01.01-001.05"), Ok(()));
        assert_eq!(validate("85.27.30-033.71"), Ok(()));
        assert_eq!(validate("85.47.30-033.17"), Ok(()));
        assert_eq!(validate("85.00.00-001.38"), Ok(()));
        assert_eq!(validate("85.13.01-001.00"), Err(E::Date));
        assert_eq!(validate("85.07.30-000.61"), Err(E::Structure));
        assert_eq!(validate("85.07.30-033.29"), Err(E::Checksum));
    }
}
