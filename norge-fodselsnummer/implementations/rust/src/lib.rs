//! # Birth Number / 11-digit Personal ID — Norway
//!
//! Validate the Birth Number / 11-digit Personal ID of Norway (Fødselsnummer).
//!
//! Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a
//! personal/serial number — odd for males, even for females. The final two digits are check digits
//! computed using a weighted Modulus-11.
//!
//! **Where to find it:** Norwegian passport, national ID card, driving licence, bank cards,
//! payslips, and the Altinn government portal.
//!
//! |  |  |
//! |---|---|
//! | Country | Norway (Norge), ISO 3166 code `NO` |
//! | Identifier | Birth Number / 11-digit Personal ID |
//! | Native name | Fødselsnummer |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Date`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! 11 digits where the first 6 represent the date of birth (DDMMYY).
//!
//! ## Validation rules
//!
//! Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights
//! 3 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be
//! 10 is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the
//! first digit of the month. The century comes from the individual number and the year.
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
//! The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
//! See [`compact`].
//!
//! ## Quick start
//!
//! ```
//! use norge_fodselsnummer::{is_valid, validate, Error};
//!
//! assert_eq!(validate("01010750160"), Ok(()));
//! assert!(is_valid("01010750160"));
//! assert_eq!(validate("§1010750160"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use norge_fodselsnummer::{validate, Error};
//!
//! match validate("01010750160") {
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
//! [`NorgeFodselsnummer`] holds an identifier that has passed [`validate`], in its [`compact`]
//! form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use norge_fodselsnummer::NorgeFodselsnummer;
//!
//! let id: NorgeFodselsnummer = "01010750160".parse()?;
//! assert_eq!(id.as_str(), "01010750160");
//! # Ok::<(), norge_fodselsnummer::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use norge_fodselsnummer::{validate, Error};
//!
//! assert_eq!(validate("01010750160"), Ok(()));
//! assert_eq!(validate("0101851000"), Err(Error::Length));
//! assert_eq!(validate("0101851000x"), Err(Error::Characters));
//! assert_eq!(validate("81010750160"), Err(Error::Date));
//! assert_eq!(validate("11010750160"), Err(Error::Checksum));
//! assert_eq!(validate("§1010750160"), Err(Error::Characters));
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
//! - [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)
//! - Lily Design System `norge-fodselsnummer-input` and `norge-fodselsnummer-view` components, whose documented format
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
/// use norge_fodselsnummer::{validate, Error};
///
/// let error = validate("§1010750160").unwrap_err();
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
    /// assert_eq!(norge_fodselsnummer::validate("0101851000x"), Err(norge_fodselsnummer::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(norge_fodselsnummer::validate("0101851000"), Err(norge_fodselsnummer::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(norge_fodselsnummer::validate("11010750160"), Err(norge_fodselsnummer::Error::Checksum));
    /// ```
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This crate reports it for the
    /// embedded date of birth is not a real calendar date.
    ///
    /// ```
    /// assert_eq!(norge_fodselsnummer::validate("81010750160"), Err(norge_fodselsnummer::Error::Date));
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

/// Validates a Birth Number / 11-digit Personal ID (Norway).
///
/// Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights
/// 3 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be
/// 10 is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the
/// first digit of the month. The century comes from the individual number and the year.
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
/// use norge_fodselsnummer::{validate, Error};
///
/// assert_eq!(validate("01010750160"), Ok(()));
/// assert_eq!(validate("§1010750160"), Err(Error::Characters));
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
/// use norge_fodselsnummer::is_valid;
///
/// assert!(is_valid("01010750160"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Birth Number / 11-digit Personal ID (Norway) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`NorgeFodselsnummer::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `NorgeFodselsnummer` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use norge_fodselsnummer::NorgeFodselsnummer;
///
/// let id: NorgeFodselsnummer = "01010750160".parse()?;
/// assert_eq!(id.as_str(), "01010750160");
/// assert_eq!(id.to_string(), "01010750160");
/// # Ok::<(), norge_fodselsnummer::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct NorgeFodselsnummer(String);

impl NorgeFodselsnummer {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use norge_fodselsnummer::{NorgeFodselsnummer, Error};
    ///
    /// assert!(NorgeFodselsnummer::parse("01010750160").is_ok());
    /// assert_eq!(NorgeFodselsnummer::parse("§1010750160"), Err(Error::Characters));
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
    /// let id = norge_fodselsnummer::NorgeFodselsnummer::parse("01010750160").unwrap();
    /// assert_eq!(id.as_str(), "01010750160");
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
    /// let id = norge_fodselsnummer::NorgeFodselsnummer::parse("01010750160").unwrap();
    /// assert_eq!(id.into_string(), "01010750160");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`NorgeFodselsnummer::parse`], so `"...".parse::<NorgeFodselsnummer>()` validates.
impl FromStr for NorgeFodselsnummer {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`NorgeFodselsnummer::parse`], so `NorgeFodselsnummer::try_from("...")` validates.
impl TryFrom<&str> for NorgeFodselsnummer {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for NorgeFodselsnummer {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for NorgeFodselsnummer {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`NorgeFodselsnummer`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(norge_fodselsnummer::compact("01010750160"), "01010750160");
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
    // Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
    let d = digits_of(s);
    // Positions 1-2 are the day and 3-4 the month of birth.
    let mut day = field(&s[0..2]);
    let mut month = field(&s[2..4]);
    // A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
    // to the day; remove it to get the real day.
    if day > 40 {
        day -= 40;
    }
    // An H-number (a temporary health-care number) adds 40 to the month in the same way.
    if month > 40 {
        month -= 40;
    }
    // Positions 5-6 are the year within the century.
    let yy = field(&s[4..6]);
    // Positions 7-9 are the individual number; its range, together with the year, fixes the
    // century of birth.
    let serial = field(&s[6..9]);
    // Allocation rules:
    //   000-499 -> 1900-1999
    //   500-749 with year 54-99 -> 1854-1899
    //   900-999 with year 40-99 -> 1940-1999
    //   500-999 with year 00-39 -> 2000-2039
    // Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
    // birth year cannot be determined and the number is reported as Date.
    let century = if serial < 500 {
        1900
    } else if serial < 750 && yy >= 54 {
        1800
    } else if serial >= 900 && yy >= 40 {
        1900
    } else if yy < 40 {
        2000
    } else {
        return Err(E::Date);
    };
    // The resulting full date must exist, leap years included (else Date).
    if !is_calendar_date(century + yy, month, day) {
        return Err(E::Date);
    }
    // Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
    // written as 0. A result of 10 is kept as 10 so it can be rejected below.
    let k = |weights: &[u32]| match 11 - weighted_sum(&d, weights) % 11 {
        11 => 0,
        n => n,
    };
    // The first check digit (position 10) covers the nine date and individual digits.
    let k1 = k(&[3, 7, 6, 1, 8, 9, 4, 5, 2]);
    // The second check digit (position 11) covers those nine plus the first check digit.
    let k2 = k(&[5, 4, 3, 2, 7, 6, 5, 4, 3, 2]);
    // Both must match their positions, and neither may be 10, because individual numbers
    // that would produce a two-digit check are skipped when numbers are issued (Checksum).
    if k1 == d[9] && k2 == d[10] && k1 != 10 && k2 != 10 {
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
        assert_eq!(validate("01010750160"), Ok(()));
        assert!(is_valid("01010750160"));
        let id = NorgeFodselsnummer::parse("01010750160").unwrap();
        assert_eq!(id.as_str(), compact("01010750160"));
        assert_eq!(id.as_str(), "01010750160");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(NorgeFodselsnummer::try_from("01010750160"), Ok(id.clone()));
        assert_eq!("01010750160".parse::<NorgeFodselsnummer>(), Ok(id.clone()));
        assert_eq!(id.into_string(), compact("01010750160"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("01010750160"), Ok(()));
        assert_eq!(validate("0101851000"), Err(E::Length));
        assert_eq!(validate("0101851000x"), Err(E::Characters));
        assert_eq!(validate("81010750160"), Err(E::Date));
        assert_eq!(validate("11010750160"), Err(E::Checksum));
        assert_eq!(validate("§1010750160"), Err(E::Characters));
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
        let example: Vec<char> = "01010750160".chars().collect();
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
        let error = validate("§1010750160").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("01010750160", Ok(())),
        ("0101851000", Err(Error::Length)),
        ("0101851000x", Err(Error::Characters)),
        ("81010750160", Err(Error::Date)),
        ("11010750160", Err(Error::Checksum)),
        ("§1010750160", Err(Error::Characters)),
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
        assert_eq!(validate("81010750160"), Err(E::Date));
        assert_eq!(validate("11010750160"), Err(E::Checksum));
    }
}
