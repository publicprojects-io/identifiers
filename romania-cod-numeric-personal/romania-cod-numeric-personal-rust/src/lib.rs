//! # Personal Numerical Code (CNP) — Romania
//!
//! Validate the Personal Numerical Code (CNP) of Romania (Cod Numeric Personal (CNP)).
//!
//! Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male
//! 1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident,
//! 9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for
//! non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a
//! check digit computed by weighted multiplication with the constant 279146358279 modulo 11
//! (remainder 10 maps to 1).
//!
//! **Where to find it:** Romanian Birth Certificate, Identity Card (Carte de Identitate), and
//! Driving Licence.
//!
//! |  |  |
//! |---|---|
//! | Country | Romania (România), ISO 3166 code `RO` |
//! | Identifier | Personal Numerical Code (CNP) |
//! | Native name | Cod Numeric Personal (CNP) |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`], [`Error::Date`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! 13 digits: gender and century (1/3/5/7 male; 2/4/6/8 female; 9 foreigner), date of birth
//! (YYMMDD), country zone (01-52, or 99 for Bucharest sectors), serial (3 digits), and a Modulus-11
//! checksum digit.
//!
//! ## Validation rules
//!
//! Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52)
//! and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A
//! resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the
//! 2000s); a foreign resident's (7, 8, 9) is not encoded.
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
//! The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
//! See [`compact`].
//!
//! ## Quick start
//!
//! ```
//! use romania_cod_numeric_personal::{is_valid, validate, Error};
//!
//! assert_eq!(validate("1800101221144"), Ok(()));
//! assert!(is_valid("1800101221144"));
//! assert_eq!(validate("§800101221144"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use romania_cod_numeric_personal::{validate, Error};
//!
//! match validate("1800101221144") {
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
//! [`RomaniaCodNumericPersonal`] holds an identifier that has passed [`validate`], in its
//! [`compact`] form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use romania_cod_numeric_personal::RomaniaCodNumericPersonal;
//!
//! let id: RomaniaCodNumericPersonal = "1800101221144".parse()?;
//! assert_eq!(id.as_str(), "1800101221144");
//! # Ok::<(), romania_cod_numeric_personal::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use romania_cod_numeric_personal::{validate, Error};
//!
//! assert_eq!(validate("1800101221144"), Ok(()));
//! assert_eq!(validate("1800101221145"), Err(Error::Checksum));
//! assert_eq!(validate("1800101991144"), Err(Error::Structure));
//! assert_eq!(validate("1800231221144"), Err(Error::Date));
//! assert_eq!(validate("180010122114"), Err(Error::Length));
//! assert_eq!(validate("180010122114x"), Err(Error::Characters));
//! assert_eq!(validate("5000229510010"), Ok(()));
//! assert_eq!(validate("7990229010012"), Ok(()));
//! assert_eq!(validate("1800101010041"), Ok(()));
//! assert_eq!(validate("0800101221144"), Err(Error::Structure));
//! assert_eq!(validate("1800101471144"), Err(Error::Structure));
//! assert_eq!(validate("3000229010010"), Err(Error::Date));
//! assert_eq!(validate("§800101221144"), Err(Error::Characters));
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
//! - [National identification number — Romania](https://en.wikipedia.org/wiki/National_identification_number#Romania)
//! - Lily Design System `romania-cod-numeric-personal-input` and `romania-cod-numeric-personal-view` components, whose documented format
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
/// use romania_cod_numeric_personal::{validate, Error};
///
/// let error = validate("§800101221144").unwrap_err();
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
    /// assert_eq!(romania_cod_numeric_personal::validate("180010122114x"), Err(romania_cod_numeric_personal::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(romania_cod_numeric_personal::validate("180010122114"), Err(romania_cod_numeric_personal::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(romania_cod_numeric_personal::validate("1800101221145"), Err(romania_cod_numeric_personal::Error::Checksum));
    /// ```
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This crate reports it for the
    /// embedded date of birth is not a real calendar date.
    ///
    /// ```
    /// assert_eq!(romania_cod_numeric_personal::validate("1800231221144"), Err(romania_cod_numeric_personal::Error::Date));
    /// ```
    Date,

    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). This crate reports it for a rule of the scheme is broken, such as an unassigned
    /// prefix, a reserved block, a region code that does not exist, or a serial that is never
    /// issued.
    ///
    /// ```
    /// assert_eq!(romania_cod_numeric_personal::validate("1800101991144"), Err(romania_cod_numeric_personal::Error::Structure));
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

/// Validates a Personal Numerical Code (CNP) (Romania).
///
/// Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52)
/// and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A
/// resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the
/// 2000s); a foreign resident's (7, 8, 9) is not encoded.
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
/// use romania_cod_numeric_personal::{validate, Error};
///
/// assert_eq!(validate("1800101221144"), Ok(()));
/// assert_eq!(validate("§800101221144"), Err(Error::Characters));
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
/// use romania_cod_numeric_personal::is_valid;
///
/// assert!(is_valid("1800101221144"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Personal Numerical Code (CNP) (Romania) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`RomaniaCodNumericPersonal::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `RomaniaCodNumericPersonal` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use romania_cod_numeric_personal::RomaniaCodNumericPersonal;
///
/// let id: RomaniaCodNumericPersonal = "1800101221144".parse()?;
/// assert_eq!(id.as_str(), "1800101221144");
/// assert_eq!(id.to_string(), "1800101221144");
/// # Ok::<(), romania_cod_numeric_personal::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct RomaniaCodNumericPersonal(String);

impl RomaniaCodNumericPersonal {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use romania_cod_numeric_personal::{RomaniaCodNumericPersonal, Error};
    ///
    /// assert!(RomaniaCodNumericPersonal::parse("1800101221144").is_ok());
    /// assert_eq!(RomaniaCodNumericPersonal::parse("§800101221144"), Err(Error::Characters));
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
    /// let id = romania_cod_numeric_personal::RomaniaCodNumericPersonal::parse("1800101221144").unwrap();
    /// assert_eq!(id.as_str(), "1800101221144");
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
    /// let id = romania_cod_numeric_personal::RomaniaCodNumericPersonal::parse("1800101221144").unwrap();
    /// assert_eq!(id.into_string(), "1800101221144");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`RomaniaCodNumericPersonal::parse`], so `"...".parse::<RomaniaCodNumericPersonal>()` validates.
impl FromStr for RomaniaCodNumericPersonal {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`RomaniaCodNumericPersonal::parse`], so `RomaniaCodNumericPersonal::try_from("...")` validates.
impl TryFrom<&str> for RomaniaCodNumericPersonal {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for RomaniaCodNumericPersonal {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for RomaniaCodNumericPersonal {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`RomaniaCodNumericPersonal`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(romania_cod_numeric_personal::compact("1800101221144"), "1800101221144");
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
    // Only digits (else Characters), exactly thirteen (else Length).
    check_digits(s, &[13])?;
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    let d = digits_of(s);
    // The first digit is 1-9; 0 is never used (Structure).
    if d[0] == 0 {
        return Err(E::Structure);
    }
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    let county = field(&s[7..9]);
    if !((1..=46).contains(&county) || county == 51 || county == 52) {
        return Err(E::Structure);
    }
    // Positions 4-5 are the month and 6-7 the day of birth.
    let month = field(&s[3..5]);
    let day = field(&s[5..7]);
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded.
    let century = match d[0] {
        1 | 2 => Some(1900),
        3 | 4 => Some(1800),
        5 | 6 => Some(2000),
        _ => None,
    };
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    let date_ok = match century {
        Some(c) => is_calendar_date(c + field(&s[1..3]), month, day),
        None => is_month_day(month, day),
    };
    // An impossible date is reported as Date.
    if !date_ok {
        return Err(E::Date);
    }
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    let remainder = weighted_sum(&d, &[2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else Checksum).
    if (if remainder == 10 { 1 } else { remainder }) == d[12] {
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

/// The sum of each digit times its weight, over as many digits as there are weights.
fn weighted_sum(digits: &[u32], weights: &[u32]) -> u32 {
    digits.iter().zip(weights).map(|(d, w)| d * w).sum()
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
        assert_eq!(validate("1800101221144"), Ok(()));
        assert!(is_valid("1800101221144"));
        let id = RomaniaCodNumericPersonal::parse("1800101221144").unwrap();
        assert_eq!(id.as_str(), compact("1800101221144"));
        assert_eq!(id.as_str(), "1800101221144");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            RomaniaCodNumericPersonal::try_from("1800101221144"),
            Ok(id.clone())
        );
        assert_eq!(
            "1800101221144".parse::<RomaniaCodNumericPersonal>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("1800101221144"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("1800101221144"), Ok(()));
        assert_eq!(validate("1800101221145"), Err(E::Checksum));
        assert_eq!(validate("1800101991144"), Err(E::Structure));
        assert_eq!(validate("1800231221144"), Err(E::Date));
        assert_eq!(validate("180010122114"), Err(E::Length));
        assert_eq!(validate("180010122114x"), Err(E::Characters));
        assert_eq!(validate("5000229510010"), Ok(()));
        assert_eq!(validate("7990229010012"), Ok(()));
        assert_eq!(validate("1800101010041"), Ok(()));
        assert_eq!(validate("0800101221144"), Err(E::Structure));
        assert_eq!(validate("1800101471144"), Err(E::Structure));
        assert_eq!(validate("3000229010010"), Err(E::Date));
        assert_eq!(validate("§800101221144"), Err(E::Characters));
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
        let example: Vec<char> = "1800101221144".chars().collect();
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
        let error = validate("§800101221144").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("1800101221144", Ok(())),
        ("1800101221145", Err(Error::Checksum)),
        ("1800101991144", Err(Error::Structure)),
        ("1800231221144", Err(Error::Date)),
        ("180010122114", Err(Error::Length)),
        ("180010122114x", Err(Error::Characters)),
        ("5000229510010", Ok(())),
        ("7990229010012", Ok(())),
        ("1800101010041", Ok(())),
        ("0800101221144", Err(Error::Structure)),
        ("1800101471144", Err(Error::Structure)),
        ("3000229010010", Err(Error::Date)),
        ("§800101221144", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn checks_counties_foreigners_and_remainder_ten() {
        assert_eq!(validate("5000229510010"), Ok(()));
        assert_eq!(validate("7990229010012"), Ok(()));
        assert_eq!(validate("1800101010041"), Ok(()));
        assert_eq!(validate("0800101221144"), Err(E::Structure));
        assert_eq!(validate("1800101471144"), Err(E::Structure));
        assert_eq!(validate("3000229010010"), Err(E::Date));
        assert_eq!(validate("1800101221145"), Err(E::Checksum));
    }
}
