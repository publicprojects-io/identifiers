//! # Civil ID Number — Kuwait
//!
//! Validate the Civil ID Number of Kuwait (الرقم المدني (al-Raqm al-Madanī)).
//!
//! Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2
//! for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a
//! Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights;
//! they are the ones community validators agree on. The same number is the individual tax
//! identification number.
//!
//! **Where to find it:** Printed on the Kuwaiti Civil ID card for citizens and residents, and shown
//! in the Kuwait Mobile ID and Sahel apps.
//!
//! |  |  |
//! |---|---|
//! | Country | Kuwait (الكويت (al-Kuwayt)), ISO 3166 code `KW` |
//! | Identifier | Civil ID Number |
//! | Native name | الرقم المدني (al-Raqm al-Madanī) |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`], [`Error::Date`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2
//! for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a
//! Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights;
//! they are the ones community validators agree on. The same number is the individual tax
//! identification number.
//!
//! ## Validation rules
//!
//! Twelve digits: a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD,
//! a four-digit serial and a check digit: the first eleven digits times 2 1 6 3 7 9 10 5 8 4 2,
//! summed, modulo 11, subtracted from 11. A result of 10 or 11 is never issued. The Public
//! Authority for Civil Information does not publish the weights; they are the ones community
//! validators agree on, so a checksum failure deserves a second look.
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
//! use al_kuwayt_al_raqm_al_madani::{is_valid, validate, Error};
//!
//! assert_eq!(validate("290011501239"), Ok(()));
//! assert!(is_valid("290011501239"));
//! assert_eq!(validate("§90011501239"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use al_kuwayt_al_raqm_al_madani::{validate, Error};
//!
//! match validate("290011501239") {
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
//! [`AlKuwaytAlRaqmAlMadani`] holds an identifier that has passed [`validate`], in its [`compact`]
//! form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use al_kuwayt_al_raqm_al_madani::AlKuwaytAlRaqmAlMadani;
//!
//! let id: AlKuwaytAlRaqmAlMadani = "290011501239".parse()?;
//! assert_eq!(id.as_str(), "290011501239");
//! # Ok::<(), al_kuwayt_al_raqm_al_madani::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use al_kuwayt_al_raqm_al_madani::{validate, Error};
//!
//! assert_eq!(validate("290011501239"), Ok(()));
//! assert_eq!(validate("29001150123"), Err(Error::Length));
//! assert_eq!(validate("190011501239"), Err(Error::Structure));
//! assert_eq!(validate("290013501239"), Err(Error::Date));
//! assert_eq!(validate("290011501238"), Err(Error::Checksum));
//! assert_eq!(validate("290011501247"), Ok(()));
//! assert_eq!(validate("000000000027"), Err(Error::Structure));
//! assert_eq!(validate("§90011501239"), Err(Error::Characters));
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
//! - [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
//! - Lily Design System `al-kuwayt-al-raqm-al-madani-input` and `al-kuwayt-al-raqm-al-madani-view` components, whose documented format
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
/// use al_kuwayt_al_raqm_al_madani::{validate, Error};
///
/// let error = validate("§90011501239").unwrap_err();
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
    /// assert_eq!(al_kuwayt_al_raqm_al_madani::validate("§90011501239"), Err(al_kuwayt_al_raqm_al_madani::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(al_kuwayt_al_raqm_al_madani::validate("29001150123"), Err(al_kuwayt_al_raqm_al_madani::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(al_kuwayt_al_raqm_al_madani::validate("290011501238"), Err(al_kuwayt_al_raqm_al_madani::Error::Checksum));
    /// ```
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This crate reports it for the
    /// embedded date of birth is not a real calendar date.
    ///
    /// ```
    /// assert_eq!(al_kuwayt_al_raqm_al_madani::validate("290013501239"), Err(al_kuwayt_al_raqm_al_madani::Error::Date));
    /// ```
    Date,

    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). This crate reports it for a rule of the scheme is broken, such as an unassigned
    /// prefix, a reserved block, a region code that does not exist, or a serial that is never
    /// issued.
    ///
    /// ```
    /// assert_eq!(al_kuwayt_al_raqm_al_madani::validate("190011501239"), Err(al_kuwayt_al_raqm_al_madani::Error::Structure));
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

/// Validates a Civil ID Number (Kuwait).
///
/// Twelve digits: a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD,
/// a four-digit serial and a check digit: the first eleven digits times 2 1 6 3 7 9 10 5 8 4 2,
/// summed, modulo 11, subtracted from 11. A result of 10 or 11 is never issued. The Public
/// Authority for Civil Information does not publish the weights; they are the ones community
/// validators agree on, so a checksum failure deserves a second look.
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
/// use al_kuwayt_al_raqm_al_madani::{validate, Error};
///
/// assert_eq!(validate("290011501239"), Ok(()));
/// assert_eq!(validate("§90011501239"), Err(Error::Characters));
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
/// use al_kuwayt_al_raqm_al_madani::is_valid;
///
/// assert!(is_valid("290011501239"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Civil ID Number (Kuwait) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`AlKuwaytAlRaqmAlMadani::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `AlKuwaytAlRaqmAlMadani` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use al_kuwayt_al_raqm_al_madani::AlKuwaytAlRaqmAlMadani;
///
/// let id: AlKuwaytAlRaqmAlMadani = "290011501239".parse()?;
/// assert_eq!(id.as_str(), "290011501239");
/// assert_eq!(id.to_string(), "290011501239");
/// # Ok::<(), al_kuwayt_al_raqm_al_madani::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct AlKuwaytAlRaqmAlMadani(String);

impl AlKuwaytAlRaqmAlMadani {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use al_kuwayt_al_raqm_al_madani::{AlKuwaytAlRaqmAlMadani, Error};
    ///
    /// assert!(AlKuwaytAlRaqmAlMadani::parse("290011501239").is_ok());
    /// assert_eq!(AlKuwaytAlRaqmAlMadani::parse("§90011501239"), Err(Error::Characters));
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
    /// let id = al_kuwayt_al_raqm_al_madani::AlKuwaytAlRaqmAlMadani::parse("290011501239").unwrap();
    /// assert_eq!(id.as_str(), "290011501239");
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
    /// let id = al_kuwayt_al_raqm_al_madani::AlKuwaytAlRaqmAlMadani::parse("290011501239").unwrap();
    /// assert_eq!(id.into_string(), "290011501239");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`AlKuwaytAlRaqmAlMadani::parse`], so `"...".parse::<AlKuwaytAlRaqmAlMadani>()` validates.
impl FromStr for AlKuwaytAlRaqmAlMadani {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`AlKuwaytAlRaqmAlMadani::parse`], so `AlKuwaytAlRaqmAlMadani::try_from("...")` validates.
impl TryFrom<&str> for AlKuwaytAlRaqmAlMadani {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for AlKuwaytAlRaqmAlMadani {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for AlKuwaytAlRaqmAlMadani {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`AlKuwaytAlRaqmAlMadani`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(al_kuwayt_al_raqm_al_madani::compact("290011501239"), "290011501239");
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
    // A Civil ID number is twelve digits.
    check_digits(s, &[12])?;
    let d = digits_of(s);
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if !(2..=3).contains(&d[0]) {
        return Err(E::Structure);
    }
    // Map 2 to 1900 and 3 to 2000.
    let century = 1700 + d[0] * 100;
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if !is_calendar_date(century + field(&s[1..3]), field(&s[3..5]), field(&s[5..7])) {
        return Err(E::Date);
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    let check = 11 - weighted_sum(&d, &[2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]) % 11;
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    if check < 10 && check == d[11] {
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
        assert_eq!(validate("290011501239"), Ok(()));
        assert!(is_valid("290011501239"));
        let id = AlKuwaytAlRaqmAlMadani::parse("290011501239").unwrap();
        assert_eq!(id.as_str(), compact("290011501239"));
        assert_eq!(id.as_str(), "290011501239");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            AlKuwaytAlRaqmAlMadani::try_from("290011501239"),
            Ok(id.clone())
        );
        assert_eq!(
            "290011501239".parse::<AlKuwaytAlRaqmAlMadani>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("290011501239"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("290011501239"), Ok(()));
        assert_eq!(validate("29001150123"), Err(E::Length));
        assert_eq!(validate("190011501239"), Err(E::Structure));
        assert_eq!(validate("290013501239"), Err(E::Date));
        assert_eq!(validate("290011501238"), Err(E::Checksum));
        assert_eq!(validate("290011501247"), Ok(()));
        assert_eq!(validate("000000000027"), Err(E::Structure));
        assert_eq!(validate("§90011501239"), Err(E::Characters));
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
        let example: Vec<char> = "290011501239".chars().collect();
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
        let error = validate("§90011501239").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("290011501239", Ok(())),
        ("29001150123", Err(Error::Length)),
        ("190011501239", Err(Error::Structure)),
        ("290013501239", Err(Error::Date)),
        ("290011501238", Err(Error::Checksum)),
        ("290011501247", Ok(())),
        ("000000000027", Err(Error::Structure)),
        ("§90011501239", Err(Error::Characters)),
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
        assert_eq!(validate("29001150123"), Err(E::Length));
        assert_eq!(validate("190011501239"), Err(E::Structure));
        assert_eq!(validate("290013501239"), Err(E::Date));
        assert_eq!(validate("290011501238"), Err(E::Checksum));
        assert_eq!(validate("290011501247"), Ok(()));
        assert_eq!(validate("000000000027"), Err(E::Structure));
    }
}
