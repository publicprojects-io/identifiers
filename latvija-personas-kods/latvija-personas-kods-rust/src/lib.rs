//! # Personal Code — Latvia
//!
//! Validate the Personal Code of Latvia (Personas kods).
//!
//! Eleven digits in the form DDMMYY-CZZZZ: the first six are the date of birth, C is the century
//! sign (0 for 19th century, 1 for 20th, 2 for 21st), ZZZZ is a serial number, and the last digit
//! is a check digit.
//!
//! **Where to find it:** Latvian eID card, passport, driving licence, and the official Latvija.lv
//! portal.
//!
//! |  |  |
//! |---|---|
//! | Country | Latvia (Latvija), ISO 3166 code `LV` |
//! | Identifier | Personal Code |
//! | Native name | Personas kods |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`], [`Error::Date`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! 11 digits in the form DDMMYY-CZZZZ where the first 6 are the date of birth (DDMMYY) and C
//! encodes the century (0 = 19th, 1 = 20th, 2 = 21st).
//!
//! ## Validation rules
//!
//! Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older
//! code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial,
//! and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten
//! digits) modulo 11 modulo 10.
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
//! use latvija_personas_kods::{is_valid, validate, Error};
//!
//! assert_eq!(validate("161175-19997"), Ok(()));
//! assert!(is_valid("161175-19997"));
//! assert_eq!(validate("§61175-19997"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use latvija_personas_kods::{validate, Error};
//!
//! match validate("161175-19997") {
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
//! [`LatvijaPersonasKods`] holds an identifier that has passed [`validate`], in its [`compact`]
//! form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use latvija_personas_kods::LatvijaPersonasKods;
//!
//! let id: LatvijaPersonasKods = "161175-19997".parse()?;
//! assert_eq!(id.as_str(), "16117519997");
//! # Ok::<(), latvija_personas_kods::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use latvija_personas_kods::{validate, Error};
//!
//! assert_eq!(validate("161175-19997"), Ok(()));
//! assert_eq!(validate("32123456789"), Ok(()));
//! assert_eq!(validate("161175-19998"), Err(Error::Checksum));
//! assert_eq!(validate("311175-19997"), Err(Error::Date));
//! assert_eq!(validate("161175-39997"), Err(Error::Structure));
//! assert_eq!(validate("161175-1999"), Err(Error::Length));
//! assert_eq!(validate("161175-1999x"), Err(Error::Characters));
//! assert_eq!(validate("32009999999"), Ok(()));
//! assert_eq!(validate("290200-20017"), Ok(()));
//! assert_eq!(validate("290200-00017"), Err(Error::Date));
//! assert_eq!(validate("§61175-19997"), Err(Error::Characters));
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
//! - [National identification number — Latvia](https://en.wikipedia.org/wiki/National_identification_number#Latvia)
//! - Lily Design System `latvija-personas-kods-input` and `latvija-personas-kods-view` components, whose documented format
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
/// use latvija_personas_kods::{validate, Error};
///
/// let error = validate("§61175-19997").unwrap_err();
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
    /// assert_eq!(latvija_personas_kods::validate("161175-1999x"), Err(latvija_personas_kods::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(latvija_personas_kods::validate("161175-1999"), Err(latvija_personas_kods::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(latvija_personas_kods::validate("161175-19998"), Err(latvija_personas_kods::Error::Checksum));
    /// ```
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This crate reports it for the
    /// embedded date of birth is not a real calendar date.
    ///
    /// ```
    /// assert_eq!(latvija_personas_kods::validate("311175-19997"), Err(latvija_personas_kods::Error::Date));
    /// ```
    Date,

    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). This crate reports it for a rule of the scheme is broken, such as an unassigned
    /// prefix, a reserved block, a region code that does not exist, or a serial that is never
    /// issued.
    ///
    /// ```
    /// assert_eq!(latvija_personas_kods::validate("161175-39997"), Err(latvija_personas_kods::Error::Structure));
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

/// Validates a Personal Code (Latvia).
///
/// Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older
/// code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial,
/// and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten
/// digits) modulo 11 modulo 10.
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
/// use latvija_personas_kods::{validate, Error};
///
/// assert_eq!(validate("161175-19997"), Ok(()));
/// assert_eq!(validate("§61175-19997"), Err(Error::Characters));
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
/// use latvija_personas_kods::is_valid;
///
/// assert!(is_valid("161175-19997"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Personal Code (Latvia) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`LatvijaPersonasKods::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `LatvijaPersonasKods` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use latvija_personas_kods::LatvijaPersonasKods;
///
/// let id: LatvijaPersonasKods = "161175-19997".parse()?;
/// assert_eq!(id.as_str(), "16117519997");
/// assert_eq!(id.to_string(), "16117519997");
/// # Ok::<(), latvija_personas_kods::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct LatvijaPersonasKods(String);

impl LatvijaPersonasKods {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use latvija_personas_kods::{LatvijaPersonasKods, Error};
    ///
    /// assert!(LatvijaPersonasKods::parse("161175-19997").is_ok());
    /// assert_eq!(LatvijaPersonasKods::parse("§61175-19997"), Err(Error::Characters));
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
    /// let id = latvija_personas_kods::LatvijaPersonasKods::parse("161175-19997").unwrap();
    /// assert_eq!(id.as_str(), "16117519997");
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
    /// let id = latvija_personas_kods::LatvijaPersonasKods::parse("161175-19997").unwrap();
    /// assert_eq!(id.into_string(), "16117519997");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`LatvijaPersonasKods::parse`], so `"...".parse::<LatvijaPersonasKods>()` validates.
impl FromStr for LatvijaPersonasKods {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`LatvijaPersonasKods::parse`], so `LatvijaPersonasKods::try_from("...")` validates.
impl TryFrom<&str> for LatvijaPersonasKods {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for LatvijaPersonasKods {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for LatvijaPersonasKods {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`LatvijaPersonasKods`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(latvija_personas_kods::compact("161175-19997"), "16117519997");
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
    // New-style codes start with 32 and are otherwise random: no date and no check digit,
    // so nothing more can be verified.
    if s.starts_with("32") {
        return Ok(());
    }
    // Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
    let d = digits_of(s);
    // Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
    if d[6] > 2 {
        return Err(E::Structure);
    }
    // 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    let century = 1800 + d[6] * 100;
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if !is_calendar_date(century + field(&s[4..6]), field(&s[2..4]), field(&s[0..2])) {
        return Err(E::Date);
    }
    // Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    // weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
    let sum = i64::from(weighted_sum(&d, &[1, 6, 3, 7, 9, 10, 5, 8, 4, 2]));
    // The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    // The sum is at most 9 * 55 = 495, so 1101 - sum is positive; rem_euclid is just safe.
    let check = (1101 - sum).rem_euclid(11) % 10;
    // The eleventh digit must match; otherwise Checksum.
    if check == i64::from(d[10]) {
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
        assert_eq!(validate("161175-19997"), Ok(()));
        assert!(is_valid("161175-19997"));
        let id = LatvijaPersonasKods::parse("161175-19997").unwrap();
        assert_eq!(id.as_str(), compact("161175-19997"));
        assert_eq!(id.as_str(), "16117519997");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            LatvijaPersonasKods::try_from("161175-19997"),
            Ok(id.clone())
        );
        assert_eq!(
            "161175-19997".parse::<LatvijaPersonasKods>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("161175-19997"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("161175-19997"), Ok(()));
        assert_eq!(validate("32123456789"), Ok(()));
        assert_eq!(validate("161175-19998"), Err(E::Checksum));
        assert_eq!(validate("311175-19997"), Err(E::Date));
        assert_eq!(validate("161175-39997"), Err(E::Structure));
        assert_eq!(validate("161175-1999"), Err(E::Length));
        assert_eq!(validate("161175-1999x"), Err(E::Characters));
        assert_eq!(validate("32009999999"), Ok(()));
        assert_eq!(validate("290200-20017"), Ok(()));
        assert_eq!(validate("290200-00017"), Err(E::Date));
        assert_eq!(validate("§61175-19997"), Err(E::Characters));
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
        let example: Vec<char> = "161175-19997".chars().collect();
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
        let error = validate("§61175-19997").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("161175-19997", Ok(())),
        ("32123456789", Ok(())),
        ("161175-19998", Err(Error::Checksum)),
        ("311175-19997", Err(Error::Date)),
        ("161175-39997", Err(Error::Structure)),
        ("161175-1999", Err(Error::Length)),
        ("161175-1999x", Err(Error::Characters)),
        ("32009999999", Ok(())),
        ("290200-20017", Ok(())),
        ("290200-00017", Err(Error::Date)),
        ("§61175-19997", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn checks_modern_prefix_and_legacy_century() {
        assert_eq!(validate("32009999999"), Ok(()));
        assert_eq!(validate("290200-20017"), Ok(()));
        assert_eq!(validate("290200-00017"), Err(E::Date));
        assert_eq!(validate("161175-39997"), Err(E::Structure));
        assert_eq!(validate("161175-19998"), Err(E::Checksum));
    }
}
