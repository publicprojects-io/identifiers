//! # Resident Registration Number (RRN) — South Korea
//!
//! Validate the Resident Registration Number (RRN) of South Korea (주민등록번호 (Jumin Deungnok Beonho)).
//!
//! Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth
//! (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode
//! place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check
//! digit over the preceding twelve. Every resident is enrolled in National Health Insurance (NHIS)
//! against this number.
//!
//! **Where to find it:** Printed on the Resident Registration Card (주민등록증) and required for
//! enrolling in National Health Insurance, banking, and most administrative services.
//!
//! |  |  |
//! |---|---|
//! | Country | South Korea (한국 (Hanguk)), ISO 3166 code `KR` |
//! | Identifier | Resident Registration Number (RRN) |
//! | Native name | 주민등록번호 (Jumin Deungnok Beonho) |
//! | Check digit | none published; format rules only |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Date`] |
//!
//! ## Format
//!
//! Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth
//! (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode
//! place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check
//! digit over the preceding twelve.
//!
//! ## Validation rules
//!
//! Thirteen digits: YYMMDD, a sex-and-century digit (9 and 0 the 1800s; 1, 2, 5 and 6 the 1900s; 3,
//! 4, 7 and 8 the 2000s), and six more. Numbers issued since October 2020 carry no valid check
//! digit, so the old check is not applied: only the date.
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - [`Error::Length`]: too few or too many characters once separators are removed.
//! - [`Error::Date`]: the embedded date of birth is not a real calendar date.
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
//! use hanguk_jumin_deungnok_beonho::{is_valid, validate, Error};
//!
//! assert_eq!(validate("800101-1234567"), Ok(()));
//! assert!(is_valid("800101-1234567"));
//! assert_eq!(validate("§00101-1234567"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use hanguk_jumin_deungnok_beonho::{validate, Error};
//!
//! match validate("800101-1234567") {
//!     Ok(()) => println!("valid"),
//!     Err(Error::Characters) => println!("characters: {error_text}", error_text = Error::Characters),
//!     Err(Error::Length) => println!("length: {error_text}", error_text = Error::Length),
//!     Err(Error::Date) => println!("date: {error_text}", error_text = Error::Date),
//!     Err(other) => println!("invalid: {other}"),
//! }
//! ```
//!
//! ## Keeping a validated value
//!
//! [`HangukJuminDeungnokBeonho`] holds an identifier that has passed [`validate`], in its
//! [`compact`] form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use hanguk_jumin_deungnok_beonho::HangukJuminDeungnokBeonho;
//!
//! let id: HangukJuminDeungnokBeonho = "800101-1234567".parse()?;
//! assert_eq!(id.as_str(), "8001011234567");
//! # Ok::<(), hanguk_jumin_deungnok_beonho::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use hanguk_jumin_deungnok_beonho::{validate, Error};
//!
//! assert_eq!(validate("800101-1234567"), Ok(()));
//! assert_eq!(validate("000229-3000000"), Ok(()));
//! assert_eq!(validate("000229-1000000"), Err(Error::Date));
//! assert_eq!(validate("800101123456"), Err(Error::Length));
//! assert_eq!(validate("§00101-1234567"), Err(Error::Characters));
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
//! - [Resident registration number](https://en.wikipedia.org/wiki/Resident_registration_number)
//! - Lily Design System `hanguk-jumin-deungnok-beonho-input` and `hanguk-jumin-deungnok-beonho-view` components, whose documented format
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
/// use hanguk_jumin_deungnok_beonho::{validate, Error};
///
/// let error = validate("§00101-1234567").unwrap_err();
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
    /// assert_eq!(hanguk_jumin_deungnok_beonho::validate("§00101-1234567"), Err(hanguk_jumin_deungnok_beonho::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(hanguk_jumin_deungnok_beonho::validate("800101123456"), Err(hanguk_jumin_deungnok_beonho::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This identifier's rules never report this
    /// variant; it exists so that every identifier crate has the same error type.
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This crate reports it for the
    /// embedded date of birth is not a real calendar date.
    ///
    /// ```
    /// assert_eq!(hanguk_jumin_deungnok_beonho::validate("000229-1000000"), Err(hanguk_jumin_deungnok_beonho::Error::Date));
    /// ```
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

/// Validates a Resident Registration Number (RRN) (South Korea).
///
/// Thirteen digits: YYMMDD, a sex-and-century digit (9 and 0 the 1800s; 1, 2, 5 and 6 the 1900s; 3,
/// 4, 7 and 8 the 2000s), and six more. Numbers issued since October 2020 carry no valid check
/// digit, so the old check is not applied: only the date.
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
///
/// # Examples
///
/// ```
/// use hanguk_jumin_deungnok_beonho::{validate, Error};
///
/// assert_eq!(validate("800101-1234567"), Ok(()));
/// assert_eq!(validate("§00101-1234567"), Err(Error::Characters));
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
/// use hanguk_jumin_deungnok_beonho::is_valid;
///
/// assert!(is_valid("800101-1234567"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Resident Registration Number (RRN) (South Korea) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`HangukJuminDeungnokBeonho::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `HangukJuminDeungnokBeonho` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use hanguk_jumin_deungnok_beonho::HangukJuminDeungnokBeonho;
///
/// let id: HangukJuminDeungnokBeonho = "800101-1234567".parse()?;
/// assert_eq!(id.as_str(), "8001011234567");
/// assert_eq!(id.to_string(), "8001011234567");
/// # Ok::<(), hanguk_jumin_deungnok_beonho::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct HangukJuminDeungnokBeonho(String);

impl HangukJuminDeungnokBeonho {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use hanguk_jumin_deungnok_beonho::{HangukJuminDeungnokBeonho, Error};
    ///
    /// assert!(HangukJuminDeungnokBeonho::parse("800101-1234567").is_ok());
    /// assert_eq!(HangukJuminDeungnokBeonho::parse("§00101-1234567"), Err(Error::Characters));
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
    /// let id = hanguk_jumin_deungnok_beonho::HangukJuminDeungnokBeonho::parse("800101-1234567").unwrap();
    /// assert_eq!(id.as_str(), "8001011234567");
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
    /// let id = hanguk_jumin_deungnok_beonho::HangukJuminDeungnokBeonho::parse("800101-1234567").unwrap();
    /// assert_eq!(id.into_string(), "8001011234567");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`HangukJuminDeungnokBeonho::parse`], so `"...".parse::<HangukJuminDeungnokBeonho>()` validates.
impl FromStr for HangukJuminDeungnokBeonho {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`HangukJuminDeungnokBeonho::parse`], so `HangukJuminDeungnokBeonho::try_from("...")` validates.
impl TryFrom<&str> for HangukJuminDeungnokBeonho {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for HangukJuminDeungnokBeonho {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for HangukJuminDeungnokBeonho {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`HangukJuminDeungnokBeonho`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(hanguk_jumin_deungnok_beonho::compact("800101-1234567"), "8001011234567");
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
    // Digits only (else Characters), thirteen of them (else Length).
    check_digits(s, &[13])?;
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    let century = match s.as_bytes()[6] {
        b'9' | b'0' => 1800,
        b'1' | b'2' | b'5' | b'6' => 1900,
        _ => 2000,
    };
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    if is_calendar_date(century + field(&s[0..2]), field(&s[2..4]), field(&s[4..6])) {
        Ok(())
    } else {
        Err(E::Date)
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
        assert_eq!(validate("800101-1234567"), Ok(()));
        assert!(is_valid("800101-1234567"));
        let id = HangukJuminDeungnokBeonho::parse("800101-1234567").unwrap();
        assert_eq!(id.as_str(), compact("800101-1234567"));
        assert_eq!(id.as_str(), "8001011234567");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            HangukJuminDeungnokBeonho::try_from("800101-1234567"),
            Ok(id.clone())
        );
        assert_eq!(
            "800101-1234567".parse::<HangukJuminDeungnokBeonho>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("800101-1234567"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("800101-1234567"), Ok(()));
        assert_eq!(validate("000229-3000000"), Ok(()));
        assert_eq!(validate("000229-1000000"), Err(E::Date));
        assert_eq!(validate("800101123456"), Err(E::Length));
        assert_eq!(validate("§00101-1234567"), Err(E::Characters));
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
        let example: Vec<char> = "800101-1234567".chars().collect();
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
        let error = validate("§00101-1234567").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("800101-1234567", Ok(())),
        ("000229-3000000", Ok(())),
        ("000229-1000000", Err(Error::Date)),
        ("800101123456", Err(Error::Length)),
        ("§00101-1234567", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn uses_the_century_digit() {
        // Century digit 3 means 2000, a leap year, so 29 February exists.
        assert_eq!(validate("000229-3000000"), Ok(()));
        // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
        assert_eq!(validate("000229-1000000"), Err(E::Date));
    }

    #[test]
    fn covers_worked_cases() {
        assert_eq!(validate("800101123456"), Err(E::Length));
    }
}
