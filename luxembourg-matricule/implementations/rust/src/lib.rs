//! # National Identification Number (Matricule) — Luxembourg
//!
//! Validate the National Identification Number (Matricule) of Luxembourg (Numéro d'Identification
//! Nationale (Matricule)).
//!
//! Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth
//! (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check
//! digit computed over the first eleven digits; the thirteenth digit is a second, independent check
//! digit computed with the Verhoeff algorithm over the first eleven digits.
//!
//! **Where to find it:** Printed on the Luxembourg eID card and required for CCSS (Centre commun de
//! la sécurité sociale) health-insurance registration, tax, and social-security records.
//!
//! |  |  |
//! |---|---|
//! | Country | Luxembourg, ISO 3166 code `LU` |
//! | Identifier | National Identification Number (Matricule) |
//! | Native name | Numéro d'Identification Nationale (Matricule) |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Date`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth
//! (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check
//! digit computed over the first eleven digits; the thirteenth digit is a second, independent check
//! digit computed with the Verhoeff algorithm over the first eleven digits.
//!
//! ## Validation rules
//!
//! Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the
//! first eleven digits, and a Verhoeff check digit over the same eleven digits.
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
//! use luxembourg_matricule::{is_valid, validate, Error};
//!
//! assert_eq!(validate("1893 1201 05732"), Ok(()));
//! assert!(is_valid("1893 1201 05732"));
//! assert_eq!(validate("§893 1201 05732"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use luxembourg_matricule::{validate, Error};
//!
//! match validate("1893 1201 05732") {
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
//! [`LuxembourgMatricule`] holds an identifier that has passed [`validate`], in its [`compact`]
//! form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use luxembourg_matricule::LuxembourgMatricule;
//!
//! let id: LuxembourgMatricule = "1893 1201 05732".parse()?;
//! assert_eq!(id.as_str(), "1893120105732");
//! # Ok::<(), luxembourg_matricule::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use luxembourg_matricule::{validate, Error};
//!
//! assert_eq!(validate("1893 1201 05732"), Ok(()));
//! assert_eq!(validate("1893120105742"), Err(Error::Checksum));
//! assert_eq!(validate("1893120105733"), Err(Error::Checksum));
//! assert_eq!(validate("1893130105732"), Err(Error::Date));
//! assert_eq!(validate("189312010573"), Err(Error::Length));
//! assert_eq!(validate("§893 1201 05732"), Err(Error::Characters));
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
//! - [Numéro d'identification national](https://ccss.public.lu/fr/glossaire/numero-identification-national/matricule-national.html)
//! - Lily Design System `luxembourg-matricule-input` and `luxembourg-matricule-view` components, whose documented format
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
/// use luxembourg_matricule::{validate, Error};
///
/// let error = validate("§893 1201 05732").unwrap_err();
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
    /// assert_eq!(luxembourg_matricule::validate("§893 1201 05732"), Err(luxembourg_matricule::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(luxembourg_matricule::validate("189312010573"), Err(luxembourg_matricule::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(luxembourg_matricule::validate("1893120105742"), Err(luxembourg_matricule::Error::Checksum));
    /// ```
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This crate reports it for the
    /// embedded date of birth is not a real calendar date.
    ///
    /// ```
    /// assert_eq!(luxembourg_matricule::validate("1893130105732"), Err(luxembourg_matricule::Error::Date));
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

/// Validates a National Identification Number (Matricule) (Luxembourg).
///
/// Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the
/// first eleven digits, and a Verhoeff check digit over the same eleven digits.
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
/// use luxembourg_matricule::{validate, Error};
///
/// assert_eq!(validate("1893 1201 05732"), Ok(()));
/// assert_eq!(validate("§893 1201 05732"), Err(Error::Characters));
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
/// use luxembourg_matricule::is_valid;
///
/// assert!(is_valid("1893 1201 05732"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A National Identification Number (Matricule) (Luxembourg) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`LuxembourgMatricule::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `LuxembourgMatricule` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use luxembourg_matricule::LuxembourgMatricule;
///
/// let id: LuxembourgMatricule = "1893 1201 05732".parse()?;
/// assert_eq!(id.as_str(), "1893120105732");
/// assert_eq!(id.to_string(), "1893120105732");
/// # Ok::<(), luxembourg_matricule::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct LuxembourgMatricule(String);

impl LuxembourgMatricule {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use luxembourg_matricule::{LuxembourgMatricule, Error};
    ///
    /// assert!(LuxembourgMatricule::parse("1893 1201 05732").is_ok());
    /// assert_eq!(LuxembourgMatricule::parse("§893 1201 05732"), Err(Error::Characters));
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
    /// let id = luxembourg_matricule::LuxembourgMatricule::parse("1893 1201 05732").unwrap();
    /// assert_eq!(id.as_str(), "1893120105732");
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
    /// let id = luxembourg_matricule::LuxembourgMatricule::parse("1893 1201 05732").unwrap();
    /// assert_eq!(id.into_string(), "1893120105732");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`LuxembourgMatricule::parse`], so `"...".parse::<LuxembourgMatricule>()` validates.
impl FromStr for LuxembourgMatricule {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`LuxembourgMatricule::parse`], so `LuxembourgMatricule::try_from("...")` validates.
impl TryFrom<&str> for LuxembourgMatricule {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for LuxembourgMatricule {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for LuxembourgMatricule {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`LuxembourgMatricule`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(luxembourg_matricule::compact("1893 1201 05732"), "1893120105732");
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
    // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    // date must exist (else Date).
    if !is_calendar_date(field(&s[0..4]), field(&s[4..6]), field(&s[6..8])) {
        return Err(E::Date);
    }
    // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    // together must pass the Luhn test.
    let luhn = luhn_valid(&s[..12]);
    // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    // digit), so it is tested on those eleven followed by the last digit.
    let verhoeff = verhoeff_valid(&format!("{}{}", &s[..11], &s[12..]));
    // Both check digits must hold; either failing is Checksum.
    if luhn && verhoeff {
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
        assert_eq!(validate("1893 1201 05732"), Ok(()));
        assert!(is_valid("1893 1201 05732"));
        let id = LuxembourgMatricule::parse("1893 1201 05732").unwrap();
        assert_eq!(id.as_str(), compact("1893 1201 05732"));
        assert_eq!(id.as_str(), "1893120105732");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            LuxembourgMatricule::try_from("1893 1201 05732"),
            Ok(id.clone())
        );
        assert_eq!(
            "1893 1201 05732".parse::<LuxembourgMatricule>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("1893 1201 05732"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("1893 1201 05732"), Ok(()));
        assert_eq!(validate("1893120105742"), Err(E::Checksum));
        assert_eq!(validate("1893120105733"), Err(E::Checksum));
        assert_eq!(validate("1893130105732"), Err(E::Date));
        assert_eq!(validate("189312010573"), Err(E::Length));
        assert_eq!(validate("§893 1201 05732"), Err(E::Characters));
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
        let example: Vec<char> = "1893 1201 05732".chars().collect();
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
        let error = validate("§893 1201 05732").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("1893 1201 05732", Ok(())),
        ("1893120105742", Err(Error::Checksum)),
        ("1893120105733", Err(Error::Checksum)),
        ("1893130105732", Err(Error::Date)),
        ("189312010573", Err(Error::Length)),
        ("§893 1201 05732", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn rejects_each_check_digit() {
        // The example with its Luhn digit (position 12) changed from 3 to 4.
        assert_eq!(validate("1893120105742"), Err(E::Checksum));
        // The example with its Verhoeff digit (position 13) changed from 2 to 3.
        assert_eq!(validate("1893120105733"), Err(E::Checksum));
        // Month 13 does not exist, so the date rule fires before either check digit.
        assert_eq!(validate("1893130105732"), Err(E::Date));
    }

    #[test]
    fn covers_worked_cases() {
        assert_eq!(validate("189312010573"), Err(E::Length));
    }
}
