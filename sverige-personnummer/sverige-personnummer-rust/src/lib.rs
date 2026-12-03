//! # Personal Identity Number — Sweden
//!
//! Validate the Personal Identity Number of Sweden (Personnummer).
//!
//! National identification number issued by Skatteverket since 1947, twelve digits CCYYMMDDZZZQ in
//! automated data (or ten digits when the century is implicit). CCYYMMDD is the date of birth, ZZZ
//! is the individual serial number whose third digit is odd for males and even for females, and Q
//! is a Luhn check digit.
//!
//! **Where to find it:** Passports, national ID cards, driving licences, health-care cards,
//! payslips, and tax correspondence; held by the Swedish Tax Agency (Skatteverket).
//!
//! |  |  |
//! |---|---|
//! | Country | Sweden (Sverige), ISO 3166 code `SE` |
//! | Identifier | Personal Identity Number |
//! | Native name | Personnummer |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Date`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! 12 digits in the format CCYYMMDDZZZQ: CCYYMMDD is the date of birth, ZZZ a serial (odd male,
//! even female), and Q a Luhn check digit.
//!
//! ## Validation rules
//!
//! Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit
//! form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+"
//! that marks someone aged 100 or more is a separator here.
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - [`Error::Length`]: too few or too many characters once separators are removed.
//! - [`Error::Date`]: the embedded date of birth is not a real calendar date.
//! - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
//!
//! A string that breaks a rule is invalid data, so it is reported, never repaired: nothing is
//! trimmed to length, padded, re-cased or guessed. A value that passes is well formed; it does not
//! prove that the identifier was issued, or that it belongs to the person presenting it.
//!
//! ## Normalization
//!
//! The identifier as the validator reads it: separators removed (also removes "+"); nothing else is
//! touched. See [`compact`].
//!
//! ## Quick start
//!
//! ```
//! use sverige_personnummer::{is_valid, validate, Error};
//!
//! assert_eq!(validate("811218-9876"), Ok(()));
//! assert!(is_valid("811218-9876"));
//! assert_eq!(validate("§11218-9876"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use sverige_personnummer::{validate, Error};
//!
//! match validate("811218-9876") {
//!     Ok(()) => println!("valid"),
//!     Err(Error::Characters) => println!("characters: {error_text}", error_text = Error::Characters),
//!     Err(Error::Length) => println!("length: {error_text}", error_text = Error::Length),
//!     Err(Error::Date) => println!("date: {error_text}", error_text = Error::Date),
//!     Err(Error::Checksum) => println!("checksum: {error_text}", error_text = Error::Checksum),
//!     Err(other) => println!("invalid: {other}"),
//! }
//! ```
//!
//! ## Keeping a validated value
//!
//! [`SverigePersonnummer`] holds an identifier that has passed [`validate`], in its [`compact`]
//! form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use sverige_personnummer::SverigePersonnummer;
//!
//! let id: SverigePersonnummer = "811218-9876".parse()?;
//! assert_eq!(id.as_str(), "8112189876");
//! # Ok::<(), sverige_personnummer::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use sverige_personnummer::{validate, Error};
//!
//! assert_eq!(validate("811218-9876"), Ok(()));
//! assert_eq!(validate("811228-9874"), Ok(()));
//! assert_eq!(validate("19811228-9874"), Ok(()));
//! assert_eq!(validate("198112289874"), Ok(()));
//! assert_eq!(validate("198102909874"), Err(Error::Date));
//! assert_eq!(validate("811228-9875"), Err(Error::Checksum));
//! assert_eq!(validate("19810230-9874"), Err(Error::Date));
//! assert_eq!(validate("811228-987"), Err(Error::Length));
//! assert_eq!(validate("81122x-9874"), Err(Error::Characters));
//! assert_eq!(validate("811218+9876"), Ok(()));
//! assert_eq!(validate("811278-9873"), Ok(()));
//! assert_eq!(validate("20000229-2399"), Ok(()));
//! assert_eq!(validate("19000229-2399"), Err(Error::Date));
//! assert_eq!(validate("19811218-9877"), Err(Error::Checksum));
//! assert_eq!(validate("§11218-9876"), Err(Error::Characters));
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
//! - [Personal identity number (Sweden)](https://en.wikipedia.org/wiki/Personal_identity_number_(Sweden))
//! - Lily Design System `sverige-personnummer-input` and `sverige-personnummer-view` components, whose documented format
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
/// use sverige_personnummer::{validate, Error};
///
/// let error = validate("§11218-9876").unwrap_err();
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
    /// assert_eq!(sverige_personnummer::validate("81122x-9874"), Err(sverige_personnummer::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(sverige_personnummer::validate("811228-987"), Err(sverige_personnummer::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(sverige_personnummer::validate("811228-9875"), Err(sverige_personnummer::Error::Checksum));
    /// ```
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This crate reports it for the
    /// embedded date of birth is not a real calendar date.
    ///
    /// ```
    /// assert_eq!(sverige_personnummer::validate("198102909874"), Err(sverige_personnummer::Error::Date));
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

/// Validates a Personal Identity Number (Sweden).
///
/// Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit
/// form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+"
/// that marks someone aged 100 or more is a separator here.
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
/// - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
///
/// # Examples
///
/// ```
/// use sverige_personnummer::{validate, Error};
///
/// assert_eq!(validate("811218-9876"), Ok(()));
/// assert_eq!(validate("§11218-9876"), Err(Error::Characters));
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
/// use sverige_personnummer::is_valid;
///
/// assert!(is_valid("811218-9876"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Personal Identity Number (Sweden) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`SverigePersonnummer::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `SverigePersonnummer` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use sverige_personnummer::SverigePersonnummer;
///
/// let id: SverigePersonnummer = "811218-9876".parse()?;
/// assert_eq!(id.as_str(), "8112189876");
/// assert_eq!(id.to_string(), "8112189876");
/// # Ok::<(), sverige_personnummer::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct SverigePersonnummer(String);

impl SverigePersonnummer {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use sverige_personnummer::{SverigePersonnummer, Error};
    ///
    /// assert!(SverigePersonnummer::parse("811218-9876").is_ok());
    /// assert_eq!(SverigePersonnummer::parse("§11218-9876"), Err(Error::Characters));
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
    /// let id = sverige_personnummer::SverigePersonnummer::parse("811218-9876").unwrap();
    /// assert_eq!(id.as_str(), "8112189876");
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
    /// let id = sverige_personnummer::SverigePersonnummer::parse("811218-9876").unwrap();
    /// assert_eq!(id.into_string(), "8112189876");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`SverigePersonnummer::parse`], so `"...".parse::<SverigePersonnummer>()` validates.
impl FromStr for SverigePersonnummer {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`SverigePersonnummer::parse`], so `SverigePersonnummer::try_from("...")` validates.
impl TryFrom<&str> for SverigePersonnummer {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for SverigePersonnummer {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for SverigePersonnummer {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken. Every slice it takes is preceded by a character or
// length check, so slicing never splits a multi-byte character and never panics.

fn validate_compact(s: &str) -> Result<(), E> {
    // Only digits (else Characters), ten or twelve of them (else Length).
    check_digits(s, &[10, 12])?;
    // The twelve-digit form only adds the two century digits in front, so dropping them gives
    // the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    let ten = if s.len() == 12 { &s[2..] } else { s };
    // In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    let mm = field(&ten[2..4]);
    let mut dd = field(&ten[4..6]);
    // A samordningsnummer (coordination number, for people not registered as residents)
    // adds 60 to the day of birth; subtract it to recover the real day.
    if dd > 60 {
        dd -= 60;
    }
    // With a four-digit year the full calendar date can be checked, leap years included.
    // With only YY the century is unknown, so just the month and day ranges are checked.
    let date_ok = if s.len() == 12 {
        is_calendar_date(field(&s[0..4]), mm, dd)
    } else {
        (1..=12).contains(&mm) && (1..=31).contains(&dd)
    };
    // An impossible date is reported as Date.
    if !date_ok {
        return Err(E::Date);
    }
    // The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    // ten digits; the century digits of the long form are not part of it.
    if luhn_valid(ten) {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}
/// The identifier as the validator reads it: separators removed (also removes "+"); nothing else is
/// touched.
///
/// [`validate`] calls this first, and [`SverigePersonnummer`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(sverige_personnummer::compact("811218-9876"), "8112189876");
/// ```
#[must_use]
pub fn compact(value: &str) -> String {
    // Remove the usual separators, and also "+", which in the printed form replaces "-" for
    // people aged 100 or more and so carries no information the digits need.
    strip_separators(value).replace('+', "")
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

/// True when `digits` (check digit last) passes the Luhn check (ISO/IEC 7812-1).
fn luhn_valid(digits: &str) -> bool {
    if !is_digits(digits) {
        return false;
    }
    let sum: u32 = digits
        .bytes()
        .rev()
        .enumerate()
        .map(|(i, b)| {
            let d = u32::from(b - b'0');
            if i % 2 == 1 {
                let doubled = d * 2;
                if doubled > 9 { doubled - 9 } else { doubled }
            } else {
                d
            }
        })
        .sum();
    sum.is_multiple_of(10)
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
        assert_eq!(validate("811218-9876"), Ok(()));
        assert!(is_valid("811218-9876"));
        let id = SverigePersonnummer::parse("811218-9876").unwrap();
        assert_eq!(id.as_str(), compact("811218-9876"));
        assert_eq!(id.as_str(), "8112189876");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(SverigePersonnummer::try_from("811218-9876"), Ok(id.clone()));
        assert_eq!("811218-9876".parse::<SverigePersonnummer>(), Ok(id.clone()));
        assert_eq!(id.into_string(), compact("811218-9876"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("811218-9876"), Ok(()));
        assert_eq!(validate("811228-9874"), Ok(()));
        assert_eq!(validate("19811228-9874"), Ok(()));
        assert_eq!(validate("198112289874"), Ok(()));
        assert_eq!(validate("198102909874"), Err(E::Date));
        assert_eq!(validate("811228-9875"), Err(E::Checksum));
        assert_eq!(validate("19810230-9874"), Err(E::Date));
        assert_eq!(validate("811228-987"), Err(E::Length));
        assert_eq!(validate("81122x-9874"), Err(E::Characters));
        assert_eq!(validate("811218+9876"), Ok(()));
        assert_eq!(validate("811278-9873"), Ok(()));
        assert_eq!(validate("20000229-2399"), Ok(()));
        assert_eq!(validate("19000229-2399"), Err(E::Date));
        assert_eq!(validate("19811218-9877"), Err(E::Checksum));
        assert_eq!(validate("§11218-9876"), Err(E::Characters));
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
        let example: Vec<char> = "811218-9876".chars().collect();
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
        let error = validate("§11218-9876").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("811218-9876", Ok(())),
        ("811228-9874", Ok(())),
        ("19811228-9874", Ok(())),
        ("198112289874", Ok(())),
        ("198102909874", Err(Error::Date)),
        ("811228-9875", Err(Error::Checksum)),
        ("19810230-9874", Err(Error::Date)),
        ("811228-987", Err(Error::Length)),
        ("81122x-9874", Err(Error::Characters)),
        ("811218+9876", Ok(())),
        ("811278-9873", Ok(())),
        ("20000229-2399", Ok(())),
        ("19000229-2399", Err(Error::Date)),
        ("19811218-9877", Err(Error::Checksum)),
        ("§11218-9876", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn checks_plus_coordination_and_leap_years() {
        assert_eq!(validate("811218+9876"), Ok(()));
        assert_eq!(validate("811278-9873"), Ok(()));
        assert_eq!(validate("20000229-2399"), Ok(()));
        assert_eq!(validate("19000229-2399"), Err(E::Date));
        assert_eq!(validate("19811218-9877"), Err(E::Checksum));
    }
}
