//! # Aadhaar — India
//!
//! Validate the Aadhaar of India (आधार (Aadhaar)).
//!
//! Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed
//! with the Verhoeff algorithm, a checksum that (unlike a simple weighted sum) detects every
//! single-digit error and every adjacent-digit transposition. Issued by the Unique Identification
//! Authority of India (UIDAI); increasingly required to enrol in government health schemes such as
//! Ayushman Bharat.
//!
//! **Where to find it:** Printed on the Aadhaar letter/card issued by UIDAI, and retrievable
//! through the mAadhaar app and UIDAI's online portal.
//!
//! |  |  |
//! |---|---|
//! | Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
//! | Identifier | Aadhaar |
//! | Native name | आधार (Aadhaar) |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed
//! with the Verhoeff algorithm, a checksum that detects every single-digit error and every
//! adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI).
//!
//! ## Validation rules
//!
//! Twelve digits, the first 2 to 9, the last a Verhoeff check digit.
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
//! use bharat_aadhaar::{is_valid, validate, Error};
//!
//! assert_eq!(validate("2341 2341 2346"), Ok(()));
//! assert!(is_valid("2341 2341 2346"));
//! assert_eq!(validate("§341 2341 2346"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use bharat_aadhaar::{validate, Error};
//!
//! match validate("2341 2341 2346") {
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
//! [`BharatAadhaar`] holds an identifier that has passed [`validate`], in its [`compact`] form, so
//! code that
//! receives one never needs to validate it again.
//!
//! ```
//! use bharat_aadhaar::BharatAadhaar;
//!
//! let id: BharatAadhaar = "2341 2341 2346".parse()?;
//! assert_eq!(id.as_str(), "234123412346");
//! # Ok::<(), bharat_aadhaar::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use bharat_aadhaar::{validate, Error};
//!
//! assert_eq!(validate("2341 2341 2346"), Ok(()));
//! assert_eq!(validate("2345678901"), Err(Error::Length));
//! assert_eq!(validate("23456789012x"), Err(Error::Characters));
//! assert_eq!(validate("1341 2341 2346"), Err(Error::Structure));
//! assert_eq!(validate("2341 2341 2345"), Err(Error::Checksum));
//! assert_eq!(validate("§341 2341 2346"), Err(Error::Characters));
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
//! - [Aadhaar](https://en.wikipedia.org/wiki/Aadhaar)
//! - Lily Design System `bharat-aadhaar-input` and `bharat-aadhaar-view` components, whose documented format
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
/// use bharat_aadhaar::{validate, Error};
///
/// let error = validate("§341 2341 2346").unwrap_err();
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
    /// assert_eq!(bharat_aadhaar::validate("23456789012x"), Err(bharat_aadhaar::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(bharat_aadhaar::validate("2345678901"), Err(bharat_aadhaar::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(bharat_aadhaar::validate("2341 2341 2345"), Err(bharat_aadhaar::Error::Checksum));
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
    /// assert_eq!(bharat_aadhaar::validate("1341 2341 2346"), Err(bharat_aadhaar::Error::Structure));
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

/// Validates a Aadhaar (India).
///
/// Twelve digits, the first 2 to 9, the last a Verhoeff check digit.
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
/// use bharat_aadhaar::{validate, Error};
///
/// assert_eq!(validate("2341 2341 2346"), Ok(()));
/// assert_eq!(validate("§341 2341 2346"), Err(Error::Characters));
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
/// use bharat_aadhaar::is_valid;
///
/// assert!(is_valid("2341 2341 2346"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Aadhaar (India) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`BharatAadhaar::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `BharatAadhaar` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use bharat_aadhaar::BharatAadhaar;
///
/// let id: BharatAadhaar = "2341 2341 2346".parse()?;
/// assert_eq!(id.as_str(), "234123412346");
/// assert_eq!(id.to_string(), "234123412346");
/// # Ok::<(), bharat_aadhaar::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct BharatAadhaar(String);

impl BharatAadhaar {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use bharat_aadhaar::{BharatAadhaar, Error};
    ///
    /// assert!(BharatAadhaar::parse("2341 2341 2346").is_ok());
    /// assert_eq!(BharatAadhaar::parse("§341 2341 2346"), Err(Error::Characters));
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
    /// let id = bharat_aadhaar::BharatAadhaar::parse("2341 2341 2346").unwrap();
    /// assert_eq!(id.as_str(), "234123412346");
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
    /// let id = bharat_aadhaar::BharatAadhaar::parse("2341 2341 2346").unwrap();
    /// assert_eq!(id.into_string(), "234123412346");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`BharatAadhaar::parse`], so `"...".parse::<BharatAadhaar>()` validates.
impl FromStr for BharatAadhaar {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`BharatAadhaar::parse`], so `BharatAadhaar::try_from("...")` validates.
impl TryFrom<&str> for BharatAadhaar {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for BharatAadhaar {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for BharatAadhaar {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`BharatAadhaar`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(bharat_aadhaar::compact("2341 2341 2346"), "234123412346");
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
    // An Aadhaar number is always twelve digits.
    check_digits(s, &[12])?;
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if s.starts_with('0') || s.starts_with('1') {
        return Err(E::Structure);
    }
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    if verhoeff_valid(s) {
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

/// True when `digits` (check digit last) passes the Verhoeff check.
fn verhoeff_valid(digits: &str) -> bool {
    const D: [[u8; 10]; 10] = [
        [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
        [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
        [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
        [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
        [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
        [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
        [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
        [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
        [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
        [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
    ];
    const P: [[u8; 10]; 8] = [
        [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
        [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
        [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
        [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
        [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
        [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
        [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
        [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
    ];
    if !is_digits(digits) {
        return false;
    }
    let mut c = 0usize;
    for (i, b) in digits.bytes().rev().enumerate() {
        c = usize::from(D[c][usize::from(P[i % 8][usize::from(b - b'0')])]);
    }
    c == 0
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
        assert_eq!(validate("2341 2341 2346"), Ok(()));
        assert!(is_valid("2341 2341 2346"));
        let id = BharatAadhaar::parse("2341 2341 2346").unwrap();
        assert_eq!(id.as_str(), compact("2341 2341 2346"));
        assert_eq!(id.as_str(), "234123412346");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(BharatAadhaar::try_from("2341 2341 2346"), Ok(id.clone()));
        assert_eq!("2341 2341 2346".parse::<BharatAadhaar>(), Ok(id.clone()));
        assert_eq!(id.into_string(), compact("2341 2341 2346"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("2341 2341 2346"), Ok(()));
        assert_eq!(validate("2345678901"), Err(E::Length));
        assert_eq!(validate("23456789012x"), Err(E::Characters));
        assert_eq!(validate("1341 2341 2346"), Err(E::Structure));
        assert_eq!(validate("2341 2341 2345"), Err(E::Checksum));
        assert_eq!(validate("§341 2341 2346"), Err(E::Characters));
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
        let example: Vec<char> = "2341 2341 2346".chars().collect();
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
        let error = validate("§341 2341 2346").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("2341 2341 2346", Ok(())),
        ("2345678901", Err(Error::Length)),
        ("23456789012x", Err(Error::Characters)),
        ("1341 2341 2346", Err(Error::Structure)),
        ("2341 2341 2345", Err(Error::Checksum)),
        ("§341 2341 2346", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn rejects_a_leading_one_and_a_wrong_check() {
        // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
        assert_eq!(validate("1341 2341 2346"), Err(E::Structure));
        // The example number with its last digit changed fails the Verhoeff check.
        assert_eq!(validate("2341 2341 2345"), Err(E::Checksum));
    }
}
