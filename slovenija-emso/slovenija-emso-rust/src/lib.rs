//! # Unique Master Citizen Number (EMŠO) — Slovenia
//!
//! Validate the Unique Master Citizen Number (EMŠO) of Slovenia (Enotna Matična Številka Občana
//! (EMŠO)).
//!
//! Thirteen digits in the form DDMMYYY-RR-GGGC: seven-digit date of birth (last three digits of the
//! year), a two-digit registry/republic code (50/59 for Slovenia after 18 February 1999, with 10–19
//! Bosnia and Herzegovina, 20–29 Montenegro, 30–39 Croatia, 40–49 Macedonia, 70–79 Serbia, 80–89
//! Autonomous Province of Vojvodina, 90–99 Kosovo for pre-1999 issuance), three digits combining
//! sex and serial number (000–499 male, 500–999 female), and a weighted Modulus-11 check digit
//! defined in Article 4 of the Regulation on the way of assigning the personal identification
//! number.
//!
//! **Where to find it:** Slovenian Personal Identity Card (Osebna izkaznica), passport, birth
//! certificate, and tax records.
//!
//! |  |  |
//! |---|---|
//! | Country | Slovenia (Slovenija), ISO 3166 code `SI` |
//! | Identifier | Unique Master Citizen Number (EMŠO) |
//! | Native name | Enotna Matična Številka Občana (EMŠO) |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Date`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! 13 digits: the first 7 are the date of birth (DDMMYYY), digits 8-9 the register, 10-12 a
//! sex-and-serial component (000-499 male, 500-999 female), 13 a check digit.
//!
//! ## Validation rules
//!
//! Thirteen digits: DDMMYYY (a three-digit year, 2000 to 2099 below 100 and 1000 to 1999 above), a
//! two-digit region, a serial, and a check from weights 7 6 5 4 3 2 7 6 5 4 3 2 modulo 11 (11 minus
//! the remainder; 11 gives 0, and 10 is never issued).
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
//! use slovenija_emso::{is_valid, validate, Error};
//!
//! assert_eq!(validate("0101006500006"), Ok(()));
//! assert!(is_valid("0101006500006"));
//! assert_eq!(validate("§101006500006"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use slovenija_emso::{validate, Error};
//!
//! match validate("0101006500006") {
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
//! [`SlovenijaEmso`] holds an identifier that has passed [`validate`], in its [`compact`] form, so
//! code that
//! receives one never needs to validate it again.
//!
//! ```
//! use slovenija_emso::SlovenijaEmso;
//!
//! let id: SlovenijaEmso = "0101006500006".parse()?;
//! assert_eq!(id.as_str(), "0101006500006");
//! # Ok::<(), slovenija_emso::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use slovenija_emso::{validate, Error};
//!
//! assert_eq!(validate("0101006500006"), Ok(()));
//! assert_eq!(validate("0101006500007"), Err(Error::Checksum));
//! assert_eq!(validate("3102006500006"), Err(Error::Date));
//! assert_eq!(validate("010100650000"), Err(Error::Length));
//! assert_eq!(validate("010100650000x"), Err(Error::Characters));
//! assert_eq!(validate("2902000500004"), Ok(()));
//! assert_eq!(validate("0101006500030"), Ok(()));
//! assert_eq!(validate("0101006500090"), Err(Error::Checksum));
//! assert_eq!(validate("2902900500004"), Err(Error::Date));
//! assert_eq!(validate("§101006500006"), Err(Error::Characters));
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
//! - [Unique Master Citizen Number](https://en.wikipedia.org/wiki/Unique_Master_Citizen_Number)
//! - Lily Design System `slovenija-emso-input` and `slovenija-emso-view` components, whose documented format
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
/// use slovenija_emso::{validate, Error};
///
/// let error = validate("§101006500006").unwrap_err();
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
    /// assert_eq!(slovenija_emso::validate("010100650000x"), Err(slovenija_emso::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(slovenija_emso::validate("010100650000"), Err(slovenija_emso::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(slovenija_emso::validate("0101006500007"), Err(slovenija_emso::Error::Checksum));
    /// ```
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This crate reports it for the
    /// embedded date of birth is not a real calendar date.
    ///
    /// ```
    /// assert_eq!(slovenija_emso::validate("3102006500006"), Err(slovenija_emso::Error::Date));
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

/// Validates a Unique Master Citizen Number (EMŠO) (Slovenia).
///
/// Thirteen digits: DDMMYYY (a three-digit year, 2000 to 2099 below 100 and 1000 to 1999 above), a
/// two-digit region, a serial, and a check from weights 7 6 5 4 3 2 7 6 5 4 3 2 modulo 11 (11 minus
/// the remainder; 11 gives 0, and 10 is never issued).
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
/// use slovenija_emso::{validate, Error};
///
/// assert_eq!(validate("0101006500006"), Ok(()));
/// assert_eq!(validate("§101006500006"), Err(Error::Characters));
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
/// use slovenija_emso::is_valid;
///
/// assert!(is_valid("0101006500006"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Unique Master Citizen Number (EMŠO) (Slovenia) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`SlovenijaEmso::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `SlovenijaEmso` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use slovenija_emso::SlovenijaEmso;
///
/// let id: SlovenijaEmso = "0101006500006".parse()?;
/// assert_eq!(id.as_str(), "0101006500006");
/// assert_eq!(id.to_string(), "0101006500006");
/// # Ok::<(), slovenija_emso::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct SlovenijaEmso(String);

impl SlovenijaEmso {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use slovenija_emso::{SlovenijaEmso, Error};
    ///
    /// assert!(SlovenijaEmso::parse("0101006500006").is_ok());
    /// assert_eq!(SlovenijaEmso::parse("§101006500006"), Err(Error::Characters));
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
    /// let id = slovenija_emso::SlovenijaEmso::parse("0101006500006").unwrap();
    /// assert_eq!(id.as_str(), "0101006500006");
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
    /// let id = slovenija_emso::SlovenijaEmso::parse("0101006500006").unwrap();
    /// assert_eq!(id.into_string(), "0101006500006");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`SlovenijaEmso::parse`], so `"...".parse::<SlovenijaEmso>()` validates.
impl FromStr for SlovenijaEmso {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`SlovenijaEmso::parse`], so `SlovenijaEmso::try_from("...")` validates.
impl TryFrom<&str> for SlovenijaEmso {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for SlovenijaEmso {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for SlovenijaEmso {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`SlovenijaEmso`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(slovenija_emso::compact("0101006500006"), "0101006500006");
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
    // Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
    let d = digits_of(s);
    // Positions 5-7 are the last three digits of the year of birth.
    let yyy = field(&s[4..7]);
    // Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    // is 1976).
    let year = if yyy < 100 { 2000 + yyy } else { 1000 + yyy };
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date).
    if !is_calendar_date(year, field(&s[2..4]), field(&s[0..2])) {
        return Err(E::Date);
    }
    // Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    // minus the remainder modulo 11, with 11 written as 0.
    let check = match 11 - weighted_sum(&d, &[7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11 {
        11 => 0,
        n => n,
    };
    // A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    // thirteenth digit must match. Both failures are Checksum.
    if check != 10 && check == d[12] {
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
        assert_eq!(validate("0101006500006"), Ok(()));
        assert!(is_valid("0101006500006"));
        let id = SlovenijaEmso::parse("0101006500006").unwrap();
        assert_eq!(id.as_str(), compact("0101006500006"));
        assert_eq!(id.as_str(), "0101006500006");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(SlovenijaEmso::try_from("0101006500006"), Ok(id.clone()));
        assert_eq!("0101006500006".parse::<SlovenijaEmso>(), Ok(id.clone()));
        assert_eq!(id.into_string(), compact("0101006500006"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("0101006500006"), Ok(()));
        assert_eq!(validate("0101006500007"), Err(E::Checksum));
        assert_eq!(validate("3102006500006"), Err(E::Date));
        assert_eq!(validate("010100650000"), Err(E::Length));
        assert_eq!(validate("010100650000x"), Err(E::Characters));
        assert_eq!(validate("2902000500004"), Ok(()));
        assert_eq!(validate("0101006500030"), Ok(()));
        assert_eq!(validate("0101006500090"), Err(E::Checksum));
        assert_eq!(validate("2902900500004"), Err(E::Date));
        assert_eq!(validate("§101006500006"), Err(E::Characters));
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
        let example: Vec<char> = "0101006500006".chars().collect();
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
        let error = validate("§101006500006").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("0101006500006", Ok(())),
        ("0101006500007", Err(Error::Checksum)),
        ("3102006500006", Err(Error::Date)),
        ("010100650000", Err(Error::Length)),
        ("010100650000x", Err(Error::Characters)),
        ("2902000500004", Ok(())),
        ("0101006500030", Ok(())),
        ("0101006500090", Err(Error::Checksum)),
        ("2902900500004", Err(Error::Date)),
        ("§101006500006", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn checks_millennium_year_and_unissued_ten() {
        assert_eq!(validate("2902000500004"), Ok(()));
        assert_eq!(validate("0101006500030"), Ok(()));
        assert_eq!(validate("0101006500090"), Err(E::Checksum));
        assert_eq!(validate("2902900500004"), Err(E::Date));
    }
}
