//! # National Health Service (NHS) Number — United Kingdom
//!
//! Validate the National Health Service (NHS) Number of United Kingdom.
//!
//! Shared NHS numbering scheme across England, Wales, and the Isle of Man: ten digits in 3-3-4
//! format with a Modulus-11 check digit. Scotland and Tuaisceart Eireann operate parallel schemes
//! (CHI and H&C Number) using the same ten-digit shape.
//!
//! **Where to find it:** NHS medical card, GP correspondence, prescriptions, hospital letters, and
//! the NHS App.
//!
//! |  |  |
//! |---|---|
//! | Country | United Kingdom, ISO 3166 code `GB` |
//! | Identifier | National Health Service (NHS) Number |
//! | Native name | National Health Service (NHS) Number |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! 10 digits in 3-3-4 format with a Modulus-11 check digit, shared across England, Wales, and the
//! Isle of Man.
//!
//! ## Validation rules
//!
//! Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A
//! remainder that would give check digit 10 is never issued, so it is invalid.
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - [`Error::Length`]: too few or too many characters once separators are removed.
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
//! use united_kingdom_national_health_service_number::{is_valid, validate, Error};
//!
//! assert_eq!(validate("943 476 5919"), Ok(()));
//! assert!(is_valid("943 476 5919"));
//! assert_eq!(validate("§43 476 5919"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use united_kingdom_national_health_service_number::{validate, Error};
//!
//! match validate("943 476 5919") {
//!     Ok(()) => println!("valid"),
//!     Err(Error::Characters) => println!("characters: {error_text}", error_text = Error::Characters),
//!     Err(Error::Length) => println!("length: {error_text}", error_text = Error::Length),
//!     Err(Error::Checksum) => println!("checksum: {error_text}", error_text = Error::Checksum),
//!     Err(other) => println!("invalid: {other}"),
//! }
//! ```
//!
//! ## Keeping a validated value
//!
//! [`UnitedKingdomNationalHealthServiceNumber`] holds an identifier that has passed [`validate`],
//! in its [`compact`] form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use united_kingdom_national_health_service_number::UnitedKingdomNationalHealthServiceNumber;
//!
//! let id: UnitedKingdomNationalHealthServiceNumber = "943 476 5919".parse()?;
//! assert_eq!(id.as_str(), "9434765919");
//! # Ok::<(), united_kingdom_national_health_service_number::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use united_kingdom_national_health_service_number::{validate, Error};
//!
//! assert_eq!(validate("943 476 5919"), Ok(()));
//! assert_eq!(validate("9434765919"), Ok(()));
//! assert_eq!(validate("943 476 5900"), Ok(()));
//! assert_eq!(validate("999 999 9999"), Ok(()));
//! assert_eq!(validate("943 476 5918"), Err(Error::Checksum));
//! assert_eq!(validate("943 476 5960"), Err(Error::Checksum));
//! assert_eq!(validate("943 476 591"), Err(Error::Length));
//! assert_eq!(validate("943 476 59190"), Err(Error::Length));
//! assert_eq!(validate("943 476 591X"), Err(Error::Characters));
//! assert_eq!(validate(""), Err(Error::Characters));
//! assert_eq!(validate("9434765080"), Ok(()));
//! assert_eq!(validate("9434765030"), Err(Error::Checksum));
//! assert_eq!(validate("9434765918"), Err(Error::Checksum));
//! assert_eq!(validate("§43 476 5919"), Err(Error::Characters));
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
//! - [NHS number](https://en.wikipedia.org/wiki/NHS_number)
//! - Lily Design System `united-kingdom-national-health-service-number-input` and `united-kingdom-national-health-service-number-view` components, whose documented format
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
/// use united_kingdom_national_health_service_number::{validate, Error};
///
/// let error = validate("§43 476 5919").unwrap_err();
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
    /// assert_eq!(united_kingdom_national_health_service_number::validate("943 476 591X"), Err(united_kingdom_national_health_service_number::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(united_kingdom_national_health_service_number::validate("943 476 591"), Err(united_kingdom_national_health_service_number::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(united_kingdom_national_health_service_number::validate("943 476 5918"), Err(united_kingdom_national_health_service_number::Error::Checksum));
    /// ```
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This identifier's rules never
    /// report this variant; it exists so that every identifier crate has the same error type.
    Date,

    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). This identifier's rules never report this variant; it exists so that every
    /// identifier crate has the same error type.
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

/// Validates a National Health Service (NHS) Number (United Kingdom).
///
/// Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A
/// remainder that would give check digit 10 is never issued, so it is invalid.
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
/// - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
///
/// # Examples
///
/// ```
/// use united_kingdom_national_health_service_number::{validate, Error};
///
/// assert_eq!(validate("943 476 5919"), Ok(()));
/// assert_eq!(validate("§43 476 5919"), Err(Error::Characters));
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
/// use united_kingdom_national_health_service_number::is_valid;
///
/// assert!(is_valid("943 476 5919"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A National Health Service (NHS) Number (United Kingdom) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`UnitedKingdomNationalHealthServiceNumber::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `UnitedKingdomNationalHealthServiceNumber` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use united_kingdom_national_health_service_number::UnitedKingdomNationalHealthServiceNumber;
///
/// let id: UnitedKingdomNationalHealthServiceNumber = "943 476 5919".parse()?;
/// assert_eq!(id.as_str(), "9434765919");
/// assert_eq!(id.to_string(), "9434765919");
/// # Ok::<(), united_kingdom_national_health_service_number::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct UnitedKingdomNationalHealthServiceNumber(String);

impl UnitedKingdomNationalHealthServiceNumber {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use united_kingdom_national_health_service_number::{UnitedKingdomNationalHealthServiceNumber, Error};
    ///
    /// assert!(UnitedKingdomNationalHealthServiceNumber::parse("943 476 5919").is_ok());
    /// assert_eq!(UnitedKingdomNationalHealthServiceNumber::parse("§43 476 5919"), Err(Error::Characters));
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
    /// let id = united_kingdom_national_health_service_number::UnitedKingdomNationalHealthServiceNumber::parse("943 476 5919").unwrap();
    /// assert_eq!(id.as_str(), "9434765919");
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
    /// let id = united_kingdom_national_health_service_number::UnitedKingdomNationalHealthServiceNumber::parse("943 476 5919").unwrap();
    /// assert_eq!(id.into_string(), "9434765919");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`UnitedKingdomNationalHealthServiceNumber::parse`], so `"...".parse::<UnitedKingdomNationalHealthServiceNumber>()` validates.
impl FromStr for UnitedKingdomNationalHealthServiceNumber {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`UnitedKingdomNationalHealthServiceNumber::parse`], so `UnitedKingdomNationalHealthServiceNumber::try_from("...")` validates.
impl TryFrom<&str> for UnitedKingdomNationalHealthServiceNumber {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for UnitedKingdomNationalHealthServiceNumber {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for UnitedKingdomNationalHealthServiceNumber {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`UnitedKingdomNationalHealthServiceNumber`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(united_kingdom_national_health_service_number::compact("943 476 5919"), "9434765919");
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
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    check_digits(s, &[10])?;
    // Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    let d = digits_of(s);
    // Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
    // and keep the remainder modulo 11; the tenth digit is not weighted.
    let remainder = weighted_sum(&d, &[10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
    let check = if remainder == 0 { 0 } else { 11 - remainder };
    // A check of 10 cannot be written as one digit, so such numbers are never issued; any
    // other mismatch with the tenth digit is a typing error. Both report Checksum.
    if check == 10 || check != d[9] {
        return Err(E::Checksum);
    }
    // All rules passed.
    Ok(())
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
        assert_eq!(validate("943 476 5919"), Ok(()));
        assert!(is_valid("943 476 5919"));
        let id = UnitedKingdomNationalHealthServiceNumber::parse("943 476 5919").unwrap();
        assert_eq!(id.as_str(), compact("943 476 5919"));
        assert_eq!(id.as_str(), "9434765919");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            UnitedKingdomNationalHealthServiceNumber::try_from("943 476 5919"),
            Ok(id.clone())
        );
        assert_eq!(
            "943 476 5919".parse::<UnitedKingdomNationalHealthServiceNumber>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("943 476 5919"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("943 476 5919"), Ok(()));
        assert_eq!(validate("9434765919"), Ok(()));
        assert_eq!(validate("943 476 5900"), Ok(()));
        assert_eq!(validate("999 999 9999"), Ok(()));
        assert_eq!(validate("943 476 5918"), Err(E::Checksum));
        assert_eq!(validate("943 476 5960"), Err(E::Checksum));
        assert_eq!(validate("943 476 591"), Err(E::Length));
        assert_eq!(validate("943 476 59190"), Err(E::Length));
        assert_eq!(validate("943 476 591X"), Err(E::Characters));
        assert_eq!(validate(""), Err(E::Characters));
        assert_eq!(validate("9434765080"), Ok(()));
        assert_eq!(validate("9434765030"), Err(E::Checksum));
        assert_eq!(validate("9434765918"), Err(E::Checksum));
        assert_eq!(validate("§43 476 5919"), Err(E::Characters));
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
        let example: Vec<char> = "943 476 5919".chars().collect();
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
        let error = validate("§43 476 5919").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("943 476 5919", Ok(())),
        ("9434765919", Ok(())),
        ("943 476 5900", Ok(())),
        ("999 999 9999", Ok(())),
        ("943 476 5918", Err(Error::Checksum)),
        ("943 476 5960", Err(Error::Checksum)),
        ("943 476 591", Err(Error::Length)),
        ("943 476 59190", Err(Error::Length)),
        ("943 476 591X", Err(Error::Characters)),
        ("", Err(Error::Characters)),
        ("9434765080", Ok(())),
        ("9434765030", Err(Error::Checksum)),
        ("9434765918", Err(Error::Checksum)),
        ("§43 476 5919", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn checks_modulus11_and_unissued_ten() {
        assert_eq!(validate("9434765080"), Ok(()));
        assert_eq!(validate("9434765030"), Err(E::Checksum));
        assert_eq!(validate("9434765918"), Err(E::Checksum));
    }
}
