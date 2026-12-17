//! # Permanent Account Number (PAN) — India
//!
//! Validate the Permanent Account Number (PAN) of India.
//!
//! Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter
//! for the holder's status (P for an individual), the first letter of the surname or name, a
//! four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.
//!
//! **Where to find it:** Printed on the PAN card and e-PAN, and on tax returns, Form 16 and TDS
//! certificates, bank account opening forms and invoices.
//!
//! |  |  |
//! |---|---|
//! | Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
//! | Identifier | Permanent Account Number (PAN) |
//! | Native name | Permanent Account Number (PAN) |
//! | Check digit | none published; format rules only |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`] |
//!
//! ## Format
//!
//! Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter
//! for the holder's status (P for an individual), the first letter of the surname or name, a
//! four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.
//!
//! ## Validation rules
//!
//! Ten characters, AAAAA9999A: a three-letter series, a letter for the holder's status (P
//! individual, C company, H Hindu undivided family, F firm, A association of persons, T trust, B
//! body of individuals, L local authority, J artificial juridical person, G government), the first
//! letter of the surname or name, a serial from 0001 to 9999 and a check letter whose algorithm is
//! not published.
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - [`Error::Length`]: too few or too many characters once separators are removed.
//! - [`Error::Structure`]: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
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
//! use bharat_permanent_account_number::{is_valid, validate, Error};
//!
//! assert_eq!(validate("ABCPE1234F"), Ok(()));
//! assert!(is_valid("ABCPE1234F"));
//! assert_eq!(validate("§BCPE1234F"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use bharat_permanent_account_number::{validate, Error};
//!
//! match validate("ABCPE1234F") {
//!     Ok(()) => println!("valid"),
//!     Err(Error::Characters) => println!("characters: {error_text}", error_text = Error::Characters),
//!     Err(Error::Length) => println!("length: {error_text}", error_text = Error::Length),
//!     Err(Error::Structure) => println!("structure: {error_text}", error_text = Error::Structure),
//!     Err(other) => println!("invalid: {other}"),
//! }
//! ```
//!
//! ## Keeping a validated value
//!
//! [`BharatPermanentAccountNumber`] holds an identifier that has passed [`validate`], in its
//! [`compact`] form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use bharat_permanent_account_number::BharatPermanentAccountNumber;
//!
//! let id: BharatPermanentAccountNumber = "ABCPE1234F".parse()?;
//! assert_eq!(id.as_str(), "ABCPE1234F");
//! # Ok::<(), bharat_permanent_account_number::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use bharat_permanent_account_number::{validate, Error};
//!
//! assert_eq!(validate("ABCPE1234F"), Ok(()));
//! assert_eq!(validate("ABCPE1234"), Err(Error::Length));
//! assert_eq!(validate("ABCPE12345"), Err(Error::Structure));
//! assert_eq!(validate("ABCXE1234F"), Err(Error::Structure));
//! assert_eq!(validate("ABCPE0000F"), Err(Error::Structure));
//! assert_eq!(validate("ABCCE1234F"), Ok(()));
//! assert_eq!(validate("§BCPE1234F"), Err(Error::Characters));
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
//! - [Permanent account number](https://en.wikipedia.org/wiki/Permanent_account_number)
//! - Lily Design System `bharat-permanent-account-number-input` and `bharat-permanent-account-number-view` components, whose documented format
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
/// use bharat_permanent_account_number::{validate, Error};
///
/// let error = validate("§BCPE1234F").unwrap_err();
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
    /// assert_eq!(bharat_permanent_account_number::validate("§BCPE1234F"), Err(bharat_permanent_account_number::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(bharat_permanent_account_number::validate("ABCPE1234"), Err(bharat_permanent_account_number::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This identifier's rules never report this
    /// variant; it exists so that every identifier crate has the same error type.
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
    /// assert_eq!(bharat_permanent_account_number::validate("ABCPE12345"), Err(bharat_permanent_account_number::Error::Structure));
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

/// Validates a Permanent Account Number (PAN) (India).
///
/// Ten characters, AAAAA9999A: a three-letter series, a letter for the holder's status (P
/// individual, C company, H Hindu undivided family, F firm, A association of persons, T trust, B
/// body of individuals, L local authority, J artificial juridical person, G government), the first
/// letter of the surname or name, a serial from 0001 to 9999 and a check letter whose algorithm is
/// not published.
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
///
/// # Examples
///
/// ```
/// use bharat_permanent_account_number::{validate, Error};
///
/// assert_eq!(validate("ABCPE1234F"), Ok(()));
/// assert_eq!(validate("§BCPE1234F"), Err(Error::Characters));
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
/// use bharat_permanent_account_number::is_valid;
///
/// assert!(is_valid("ABCPE1234F"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Permanent Account Number (PAN) (India) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`BharatPermanentAccountNumber::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `BharatPermanentAccountNumber` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use bharat_permanent_account_number::BharatPermanentAccountNumber;
///
/// let id: BharatPermanentAccountNumber = "ABCPE1234F".parse()?;
/// assert_eq!(id.as_str(), "ABCPE1234F");
/// assert_eq!(id.to_string(), "ABCPE1234F");
/// # Ok::<(), bharat_permanent_account_number::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct BharatPermanentAccountNumber(String);

impl BharatPermanentAccountNumber {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use bharat_permanent_account_number::{BharatPermanentAccountNumber, Error};
    ///
    /// assert!(BharatPermanentAccountNumber::parse("ABCPE1234F").is_ok());
    /// assert_eq!(BharatPermanentAccountNumber::parse("§BCPE1234F"), Err(Error::Characters));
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
    /// let id = bharat_permanent_account_number::BharatPermanentAccountNumber::parse("ABCPE1234F").unwrap();
    /// assert_eq!(id.as_str(), "ABCPE1234F");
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
    /// let id = bharat_permanent_account_number::BharatPermanentAccountNumber::parse("ABCPE1234F").unwrap();
    /// assert_eq!(id.into_string(), "ABCPE1234F");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`BharatPermanentAccountNumber::parse`], so `"...".parse::<BharatPermanentAccountNumber>()` validates.
impl FromStr for BharatPermanentAccountNumber {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`BharatPermanentAccountNumber::parse`], so `BharatPermanentAccountNumber::try_from("...")` validates.
impl TryFrom<&str> for BharatPermanentAccountNumber {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for BharatPermanentAccountNumber {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for BharatPermanentAccountNumber {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`BharatPermanentAccountNumber`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(bharat_permanent_account_number::compact("ABCPE1234F"), "ABCPE1234F");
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
    // Only digits and upper-case letters may appear.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // A PAN is exactly ten characters.
    if s.len() != 10 {
        return Err(E::Length);
    }
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if !(is_upper(&s[..5]) && is_digits(&s[5..9]) && is_upper(&s[9..])) {
        return Err(E::Structure);
    }
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    if "ABCFGHJLPT".contains(&s[3..4]) && field(&s[5..9]) != 0 {
        Ok(())
    } else {
        Err(E::Structure)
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
        assert_eq!(validate("ABCPE1234F"), Ok(()));
        assert!(is_valid("ABCPE1234F"));
        let id = BharatPermanentAccountNumber::parse("ABCPE1234F").unwrap();
        assert_eq!(id.as_str(), compact("ABCPE1234F"));
        assert_eq!(id.as_str(), "ABCPE1234F");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            BharatPermanentAccountNumber::try_from("ABCPE1234F"),
            Ok(id.clone())
        );
        assert_eq!(
            "ABCPE1234F".parse::<BharatPermanentAccountNumber>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("ABCPE1234F"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("ABCPE1234F"), Ok(()));
        assert_eq!(validate("ABCPE1234"), Err(E::Length));
        assert_eq!(validate("ABCPE12345"), Err(E::Structure));
        assert_eq!(validate("ABCXE1234F"), Err(E::Structure));
        assert_eq!(validate("ABCPE0000F"), Err(E::Structure));
        assert_eq!(validate("ABCCE1234F"), Ok(()));
        assert_eq!(validate("§BCPE1234F"), Err(E::Characters));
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
        let example: Vec<char> = "ABCPE1234F".chars().collect();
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
        let error = validate("§BCPE1234F").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("ABCPE1234F", Ok(())),
        ("ABCPE1234", Err(Error::Length)),
        ("ABCPE12345", Err(Error::Structure)),
        ("ABCXE1234F", Err(Error::Structure)),
        ("ABCPE0000F", Err(Error::Structure)),
        ("ABCCE1234F", Ok(())),
        ("§BCPE1234F", Err(Error::Characters)),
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
        assert_eq!(validate("ABCPE1234"), Err(E::Length));
        assert_eq!(validate("ABCPE12345"), Err(E::Structure));
        assert_eq!(validate("ABCXE1234F"), Err(E::Structure));
        assert_eq!(validate("ABCPE0000F"), Err(E::Structure));
        assert_eq!(validate("ABCCE1234F"), Ok(()));
    }
}
