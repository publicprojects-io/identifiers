//! # Birth Number / Personal Number — Slovakia
//!
//! Validate the Birth Number / Personal Number of Slovakia (Rodné číslo (RČ)).
//!
//! Ten-digit code in the form YYMMDDCCCX: the first six digits are the date of birth (with month
//! offset of +50 for women, so MM is 01–12 for men and 51–62 for women), CCC is a serial number
//! distinguishing persons born on the same date, and X is a check digit such that the entire number
//! is divisible by 11.
//!
//! **Where to find it:** Birth certificate (rodný list), national ID card (občiansky preukaz),
//! driving licence, and other personal documents.
//!
//! |  |  |
//! |---|---|
//! | Country | Slovakia (Slovensko), ISO 3166 code `SK` |
//! | Identifier | Birth Number / Personal Number |
//! | Native name | Rodné číslo (RČ) |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`], [`Error::Date`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! 10 digits in the form YYMMDDCCCX where MM is 01-12 for males and 51-62 for females; X is a check
//! digit and the whole number is divisible by 11.
//!
//! ## Validation rules
//!
//! YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number
//! divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985).
//! The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.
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
//! use slovensko_rodne_cislo::{is_valid, validate, Error};
//!
//! assert_eq!(validate("736028/5163"), Ok(()));
//! assert!(is_valid("736028/5163"));
//! assert_eq!(validate("§36028/5163"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use slovensko_rodne_cislo::{validate, Error};
//!
//! match validate("736028/5163") {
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
//! [`SlovenskoRodneCislo`] holds an identifier that has passed [`validate`], in its [`compact`]
//! form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use slovensko_rodne_cislo::SlovenskoRodneCislo;
//!
//! let id: SlovenskoRodneCislo = "736028/5163".parse()?;
//! assert_eq!(id.as_str(), "7360285163");
//! # Ok::<(), slovensko_rodne_cislo::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use slovensko_rodne_cislo::{validate, Error};
//!
//! assert_eq!(validate("736028/5163"), Ok(()));
//! assert_eq!(validate("710319/2745"), Ok(()));
//! assert_eq!(validate("535319/123"), Ok(()));
//! assert_eq!(validate("710319/2746"), Err(Error::Checksum));
//! assert_eq!(validate("711319/2745"), Err(Error::Date));
//! assert_eq!(validate("710319/123"), Err(Error::Structure));
//! assert_eq!(validate("71031927"), Err(Error::Length));
//! assert_eq!(validate("530101/123"), Ok(()));
//! assert_eq!(validate("540101/123"), Err(Error::Structure));
//! assert_eq!(validate("047101/0012"), Ok(()));
//! assert_eq!(validate("800101/0040"), Ok(()));
//! assert_eq!(validate("010229/0016"), Err(Error::Date));
//! assert_eq!(validate("736028/5164"), Err(Error::Checksum));
//! assert_eq!(validate("§36028/5163"), Err(Error::Characters));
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
//! - [National identification number — Slovakia](https://en.wikipedia.org/wiki/National_identification_number#Slovakia)
//! - Lily Design System `slovensko-rodne-cislo-input` and `slovensko-rodne-cislo-view` components, whose documented format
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
/// use slovensko_rodne_cislo::{validate, Error};
///
/// let error = validate("§36028/5163").unwrap_err();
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
    /// assert_eq!(slovensko_rodne_cislo::validate("§36028/5163"), Err(slovensko_rodne_cislo::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(slovensko_rodne_cislo::validate("71031927"), Err(slovensko_rodne_cislo::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(slovensko_rodne_cislo::validate("710319/2746"), Err(slovensko_rodne_cislo::Error::Checksum));
    /// ```
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This crate reports it for the
    /// embedded date of birth is not a real calendar date.
    ///
    /// ```
    /// assert_eq!(slovensko_rodne_cislo::validate("711319/2745"), Err(slovensko_rodne_cislo::Error::Date));
    /// ```
    Date,

    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). This crate reports it for a rule of the scheme is broken, such as an unassigned
    /// prefix, a reserved block, a region code that does not exist, or a serial that is never
    /// issued.
    ///
    /// ```
    /// assert_eq!(slovensko_rodne_cislo::validate("710319/123"), Err(slovensko_rodne_cislo::Error::Structure));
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

/// Validates a Birth Number / Personal Number (Slovakia).
///
/// YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number
/// divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985).
/// The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.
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
/// use slovensko_rodne_cislo::{validate, Error};
///
/// assert_eq!(validate("736028/5163"), Ok(()));
/// assert_eq!(validate("§36028/5163"), Err(Error::Characters));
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
/// use slovensko_rodne_cislo::is_valid;
///
/// assert!(is_valid("736028/5163"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Birth Number / Personal Number (Slovakia) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`SlovenskoRodneCislo::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `SlovenskoRodneCislo` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use slovensko_rodne_cislo::SlovenskoRodneCislo;
///
/// let id: SlovenskoRodneCislo = "736028/5163".parse()?;
/// assert_eq!(id.as_str(), "7360285163");
/// assert_eq!(id.to_string(), "7360285163");
/// # Ok::<(), slovensko_rodne_cislo::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct SlovenskoRodneCislo(String);

impl SlovenskoRodneCislo {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use slovensko_rodne_cislo::{SlovenskoRodneCislo, Error};
    ///
    /// assert!(SlovenskoRodneCislo::parse("736028/5163").is_ok());
    /// assert_eq!(SlovenskoRodneCislo::parse("§36028/5163"), Err(Error::Characters));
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
    /// let id = slovensko_rodne_cislo::SlovenskoRodneCislo::parse("736028/5163").unwrap();
    /// assert_eq!(id.as_str(), "7360285163");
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
    /// let id = slovensko_rodne_cislo::SlovenskoRodneCislo::parse("736028/5163").unwrap();
    /// assert_eq!(id.into_string(), "7360285163");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`SlovenskoRodneCislo::parse`], so `"...".parse::<SlovenskoRodneCislo>()` validates.
impl FromStr for SlovenskoRodneCislo {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`SlovenskoRodneCislo::parse`], so `SlovenskoRodneCislo::try_from("...")` validates.
impl TryFrom<&str> for SlovenskoRodneCislo {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for SlovenskoRodneCislo {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for SlovenskoRodneCislo {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`SlovenskoRodneCislo`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(slovensko_rodne_cislo::compact("736028/5163"), "7360285163");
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
    // Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
    check_digits(s, &[9, 10])?;
    // Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
    let yy = field(&s[0..2]);
    let mut month = field(&s[2..4]);
    let day = field(&s[4..6]);
    // The nine-digit form was only issued before 1954; a nine-digit number with a year of
    // 54 or above is not a shape that exists (Structure).
    if s.len() == 9 && yy >= 54 {
        return Err(E::Structure);
    }
    // Women have 50 added to the month; remove it.
    if month > 50 {
        month -= 50;
    }
    // Since 2004, 20 more is added when all serial numbers for a birth date are used up;
    // remove that too (a woman's month can thus be 71-82).
    if month > 20 {
        month -= 20;
    }
    // Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
    // the 2000s; everything else is from the 1900s.
    let year = if s.len() == 10 && yy < 54 {
        2000 + yy
    } else {
        1900 + yy
    };
    // The full date must exist in that year (else Date).
    if !is_calendar_date(year, month, day) {
        return Err(E::Date);
    }
    // The old nine-digit numbers have no check digit, so a valid date is all there is.
    if s.len() == 9 {
        return Ok(());
    }
    // Positions 1-9 and the check digit in position 10.
    let first9 = number(&s[..9]);
    let check = number(&s[9..]);
    // The check digit makes the whole ten-digit number divisible by 11. When the first nine
    // modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
    // a check of 0 instead. Neither case holding is a Checksum error.
    if number(s).is_multiple_of(11) || (first9 % 11 == 10 && check == 0) {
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
        assert_eq!(validate("736028/5163"), Ok(()));
        assert!(is_valid("736028/5163"));
        let id = SlovenskoRodneCislo::parse("736028/5163").unwrap();
        assert_eq!(id.as_str(), compact("736028/5163"));
        assert_eq!(id.as_str(), "7360285163");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(SlovenskoRodneCislo::try_from("736028/5163"), Ok(id.clone()));
        assert_eq!("736028/5163".parse::<SlovenskoRodneCislo>(), Ok(id.clone()));
        assert_eq!(id.into_string(), compact("736028/5163"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("736028/5163"), Ok(()));
        assert_eq!(validate("710319/2745"), Ok(()));
        assert_eq!(validate("535319/123"), Ok(()));
        assert_eq!(validate("710319/2746"), Err(E::Checksum));
        assert_eq!(validate("711319/2745"), Err(E::Date));
        assert_eq!(validate("710319/123"), Err(E::Structure));
        assert_eq!(validate("71031927"), Err(E::Length));
        assert_eq!(validate("530101/123"), Ok(()));
        assert_eq!(validate("540101/123"), Err(E::Structure));
        assert_eq!(validate("047101/0012"), Ok(()));
        assert_eq!(validate("800101/0040"), Ok(()));
        assert_eq!(validate("010229/0016"), Err(E::Date));
        assert_eq!(validate("736028/5164"), Err(E::Checksum));
        assert_eq!(validate("§36028/5163"), Err(E::Characters));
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
        let example: Vec<char> = "736028/5163".chars().collect();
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
        let error = validate("§36028/5163").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("736028/5163", Ok(())),
        ("710319/2745", Ok(())),
        ("535319/123", Ok(())),
        ("710319/2746", Err(Error::Checksum)),
        ("711319/2745", Err(Error::Date)),
        ("710319/123", Err(Error::Structure)),
        ("71031927", Err(Error::Length)),
        ("530101/123", Ok(())),
        ("540101/123", Err(Error::Structure)),
        ("047101/0012", Ok(())),
        ("800101/0040", Ok(())),
        ("010229/0016", Err(Error::Date)),
        ("736028/5164", Err(Error::Checksum)),
        ("§36028/5163", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn checks_nine_digit_overflow_month_and_mod11() {
        assert_eq!(validate("530101/123"), Ok(()));
        assert_eq!(validate("540101/123"), Err(E::Structure));
        assert_eq!(validate("047101/0012"), Ok(()));
        assert_eq!(validate("800101/0040"), Ok(()));
        assert_eq!(validate("010229/0016"), Err(E::Date));
        assert_eq!(validate("736028/5164"), Err(E::Checksum));
    }
}
