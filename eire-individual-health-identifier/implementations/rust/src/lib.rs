//! # Individual Health Identifier (IHI) — Eire
//!
//! Validate the Individual Health Identifier (IHI) of Eire.
//!
//! Ten-digit lifelong identifier created under the 2014 Health Identifiers Act and operated by the
//! Health Service Executive (HSE) to uniquely identify every person using a health or social care
//! service in Eire.
//!
//! **Where to find it:** HSE correspondence, hospital and GP appointment letters, the National
//! Shared Care Record, and patient-facing portals.
//!
//! |  |  |
//! |---|---|
//! | Country | Eire (Éire / Eire), ISO 3166 code `IE` |
//! | Identifier | Individual Health Identifier (IHI) |
//! | Native name | Individual Health Identifier (IHI) |
//! | Check digit | none published; format rules only |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`] |
//!
//! ## Format
//!
//! 10-digit lifelong identifier issued by the Health Service Executive (HSE); no published
//! check-digit algorithm.
//!
//! ## Validation rules
//!
//! Ten digits. The Health Service Executive does not publish a check algorithm.
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - [`Error::Length`]: too few or too many characters once separators are removed.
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
//! use eire_individual_health_identifier::{is_valid, validate, Error};
//!
//! assert_eq!(validate("1234567890"), Ok(()));
//! assert!(is_valid("1234567890"));
//! assert_eq!(validate("§234567890"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use eire_individual_health_identifier::{validate, Error};
//!
//! match validate("1234567890") {
//!     Ok(()) => println!("valid"),
//!     Err(Error::Characters) => println!("characters: {error_text}", error_text = Error::Characters),
//!     Err(Error::Length) => println!("length: {error_text}", error_text = Error::Length),
//!     Err(other) => println!("invalid: {other}"),
//! }
//! ```
//!
//! ## Keeping a validated value
//!
//! [`EireIndividualHealthIdentifier`] holds an identifier that has passed [`validate`], in its
//! [`compact`] form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use eire_individual_health_identifier::EireIndividualHealthIdentifier;
//!
//! let id: EireIndividualHealthIdentifier = "1234567890".parse()?;
//! assert_eq!(id.as_str(), "1234567890");
//! # Ok::<(), eire_individual_health_identifier::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use eire_individual_health_identifier::{validate, Error};
//!
//! assert_eq!(validate("1234567890"), Ok(()));
//! assert_eq!(validate("123456789"), Err(Error::Length));
//! assert_eq!(validate("§234567890"), Err(Error::Characters));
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
//! - [Healthcare in Republic of Eire](https://en.wikipedia.org/wiki/Healthcare_in_Republic_of_Ireland)
//! - Lily Design System `eire-individual-health-identifier-input` and `eire-individual-health-identifier-view` components, whose documented format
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
/// use eire_individual_health_identifier::{validate, Error};
///
/// let error = validate("§234567890").unwrap_err();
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
    /// assert_eq!(eire_individual_health_identifier::validate("§234567890"), Err(eire_individual_health_identifier::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(eire_individual_health_identifier::validate("123456789"), Err(eire_individual_health_identifier::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This identifier's rules never report this
    /// variant; it exists so that every identifier crate has the same error type.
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

/// Validates a Individual Health Identifier (IHI) (Eire).
///
/// Ten digits. The Health Service Executive does not publish a check algorithm.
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
///
/// # Examples
///
/// ```
/// use eire_individual_health_identifier::{validate, Error};
///
/// assert_eq!(validate("1234567890"), Ok(()));
/// assert_eq!(validate("§234567890"), Err(Error::Characters));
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
/// use eire_individual_health_identifier::is_valid;
///
/// assert!(is_valid("1234567890"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Individual Health Identifier (IHI) (Eire) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`EireIndividualHealthIdentifier::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `EireIndividualHealthIdentifier` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use eire_individual_health_identifier::EireIndividualHealthIdentifier;
///
/// let id: EireIndividualHealthIdentifier = "1234567890".parse()?;
/// assert_eq!(id.as_str(), "1234567890");
/// assert_eq!(id.to_string(), "1234567890");
/// # Ok::<(), eire_individual_health_identifier::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct EireIndividualHealthIdentifier(String);

impl EireIndividualHealthIdentifier {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use eire_individual_health_identifier::{EireIndividualHealthIdentifier, Error};
    ///
    /// assert!(EireIndividualHealthIdentifier::parse("1234567890").is_ok());
    /// assert_eq!(EireIndividualHealthIdentifier::parse("§234567890"), Err(Error::Characters));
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
    /// let id = eire_individual_health_identifier::EireIndividualHealthIdentifier::parse("1234567890").unwrap();
    /// assert_eq!(id.as_str(), "1234567890");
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
    /// let id = eire_individual_health_identifier::EireIndividualHealthIdentifier::parse("1234567890").unwrap();
    /// assert_eq!(id.into_string(), "1234567890");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`EireIndividualHealthIdentifier::parse`], so `"...".parse::<EireIndividualHealthIdentifier>()` validates.
impl FromStr for EireIndividualHealthIdentifier {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`EireIndividualHealthIdentifier::parse`], so `EireIndividualHealthIdentifier::try_from("...")` validates.
impl TryFrom<&str> for EireIndividualHealthIdentifier {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for EireIndividualHealthIdentifier {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for EireIndividualHealthIdentifier {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`EireIndividualHealthIdentifier`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(eire_individual_health_identifier::compact("1234567890"), "1234567890");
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
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    check_digits(s, &[10])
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
        assert_eq!(validate("1234567890"), Ok(()));
        assert!(is_valid("1234567890"));
        let id = EireIndividualHealthIdentifier::parse("1234567890").unwrap();
        assert_eq!(id.as_str(), compact("1234567890"));
        assert_eq!(id.as_str(), "1234567890");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            EireIndividualHealthIdentifier::try_from("1234567890"),
            Ok(id.clone())
        );
        assert_eq!(
            "1234567890".parse::<EireIndividualHealthIdentifier>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("1234567890"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("1234567890"), Ok(()));
        assert_eq!(validate("123456789"), Err(E::Length));
        assert_eq!(validate("§234567890"), Err(E::Characters));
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
        let example: Vec<char> = "1234567890".chars().collect();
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
        let error = validate("§234567890").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("1234567890", Ok(())),
        ("123456789", Err(Error::Length)),
        ("§234567890", Err(Error::Characters)),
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
        assert_eq!(validate("123456789"), Err(E::Length));
    }
}
