//! # Civil Registration Number — Mongolia
//!
//! Validate the Civil Registration Number of Mongolia (Регистрийн дугаар (Registriin dugaar)).
//!
//! Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of
//! birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male,
//! even female) and a control digit whose algorithm is not published.
//!
//! **Where to find it:** Printed on the Mongolian citizen identity card, passport and birth
//! certificate, and on tax receipts.
//!
//! |  |  |
//! |---|---|
//! | Country | Mongolia (Монгол Улс (Mongol Uls)), ISO 3166 code `MN` |
//! | Identifier | Civil Registration Number |
//! | Native name | Регистрийн дугаар (Registriin dugaar) |
//! | Check digit | none published; format rules only |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`], [`Error::Date`] |
//!
//! ## Format
//!
//! Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of
//! birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male,
//! even female) and a control digit whose algorithm is not published.
//!
//! ## Validation rules
//!
//! Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the
//! date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit
//! (odd male, even female) and a control digit whose algorithm is not published.
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - [`Error::Length`]: too few or too many characters once separators are removed.
//! - [`Error::Structure`]: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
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
//! use mongol_registriin_dugaar::{is_valid, validate, Error};
//!
//! assert_eq!(validate("УБ90010112"), Ok(()));
//! assert!(is_valid("УБ90010112"));
//! assert_eq!(validate("§Б90010112"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use mongol_registriin_dugaar::{validate, Error};
//!
//! match validate("УБ90010112") {
//!     Ok(()) => println!("valid"),
//!     Err(Error::Characters) => println!("characters: {error_text}", error_text = Error::Characters),
//!     Err(Error::Length) => println!("length: {error_text}", error_text = Error::Length),
//!     Err(Error::Structure) => println!("structure: {error_text}", error_text = Error::Structure),
//!     Err(Error::Date) => println!("date: {error_text}", error_text = Error::Date),
//!     Err(other) => println!("invalid: {other}"),
//! }
//! ```
//!
//! ## Keeping a validated value
//!
//! [`MongolRegistriinDugaar`] holds an identifier that has passed [`validate`], in its [`compact`]
//! form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use mongol_registriin_dugaar::MongolRegistriinDugaar;
//!
//! let id: MongolRegistriinDugaar = "УБ90010112".parse()?;
//! assert_eq!(id.as_str(), "УБ90010112");
//! # Ok::<(), mongol_registriin_dugaar::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use mongol_registriin_dugaar::{validate, Error};
//!
//! assert_eq!(validate("УБ90010112"), Ok(()));
//! assert_eq!(validate("УБ9001011"), Err(Error::Length));
//! assert_eq!(validate("У190010112"), Err(Error::Structure));
//! assert_eq!(validate("УБ90130112"), Err(Error::Date));
//! assert_eq!(validate("ӨҮ02270934"), Ok(()));
//! assert_eq!(validate("уб90010112"), Err(Error::Characters));
//! assert_eq!(validate("UB90010112"), Err(Error::Characters));
//! assert_eq!(validate("§Б90010112"), Err(Error::Characters));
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
//! - Lily Design System `mongol-registriin-dugaar-input` and `mongol-registriin-dugaar-view` components, whose documented format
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
/// use mongol_registriin_dugaar::{validate, Error};
///
/// let error = validate("§Б90010112").unwrap_err();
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
    /// assert_eq!(mongol_registriin_dugaar::validate("уб90010112"), Err(mongol_registriin_dugaar::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(mongol_registriin_dugaar::validate("УБ9001011"), Err(mongol_registriin_dugaar::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This identifier's rules never report this
    /// variant; it exists so that every identifier crate has the same error type.
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This crate reports it for the
    /// embedded date of birth is not a real calendar date.
    ///
    /// ```
    /// assert_eq!(mongol_registriin_dugaar::validate("УБ90130112"), Err(mongol_registriin_dugaar::Error::Date));
    /// ```
    Date,

    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). This crate reports it for a rule of the scheme is broken, such as an unassigned
    /// prefix, a reserved block, a region code that does not exist, or a serial that is never
    /// issued.
    ///
    /// ```
    /// assert_eq!(mongol_registriin_dugaar::validate("У190010112"), Err(mongol_registriin_dugaar::Error::Structure));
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

/// Validates a Civil Registration Number (Mongolia).
///
/// Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the
/// date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit
/// (odd male, even female) and a control digit whose algorithm is not published.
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
///
/// # Examples
///
/// ```
/// use mongol_registriin_dugaar::{validate, Error};
///
/// assert_eq!(validate("УБ90010112"), Ok(()));
/// assert_eq!(validate("§Б90010112"), Err(Error::Characters));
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
/// use mongol_registriin_dugaar::is_valid;
///
/// assert!(is_valid("УБ90010112"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Civil Registration Number (Mongolia) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`MongolRegistriinDugaar::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `MongolRegistriinDugaar` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use mongol_registriin_dugaar::MongolRegistriinDugaar;
///
/// let id: MongolRegistriinDugaar = "УБ90010112".parse()?;
/// assert_eq!(id.as_str(), "УБ90010112");
/// assert_eq!(id.to_string(), "УБ90010112");
/// # Ok::<(), mongol_registriin_dugaar::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct MongolRegistriinDugaar(String);

impl MongolRegistriinDugaar {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use mongol_registriin_dugaar::{MongolRegistriinDugaar, Error};
    ///
    /// assert!(MongolRegistriinDugaar::parse("УБ90010112").is_ok());
    /// assert_eq!(MongolRegistriinDugaar::parse("§Б90010112"), Err(Error::Characters));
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
    /// let id = mongol_registriin_dugaar::MongolRegistriinDugaar::parse("УБ90010112").unwrap();
    /// assert_eq!(id.as_str(), "УБ90010112");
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
    /// let id = mongol_registriin_dugaar::MongolRegistriinDugaar::parse("УБ90010112").unwrap();
    /// assert_eq!(id.into_string(), "УБ90010112");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`MongolRegistriinDugaar::parse`], so `"...".parse::<MongolRegistriinDugaar>()` validates.
impl FromStr for MongolRegistriinDugaar {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`MongolRegistriinDugaar::parse`], so `MongolRegistriinDugaar::try_from("...")` validates.
impl TryFrom<&str> for MongolRegistriinDugaar {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for MongolRegistriinDugaar {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for MongolRegistriinDugaar {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`MongolRegistriinDugaar`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(mongol_registriin_dugaar::compact("УБ90010112"), "УБ90010112");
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
    // The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү.
    const LETTERS: &str = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ";
    let letter = |c: char| LETTERS.contains(c);
    let chars: Vec<char> = s.chars().collect();
    // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
    // fails too); anything else is Characters.
    if chars.is_empty() || !chars.iter().all(|&c| c.is_ascii_digit() || letter(c)) {
        return Err(E::Characters);
    }
    // Two letters and eight digits: ten characters (not bytes), else Length.
    if chars.len() != 10 {
        return Err(E::Length);
    }
    // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    if !(letter(chars[0]) && letter(chars[1]) && chars[2..].iter().all(char::is_ascii_digit)) {
        return Err(E::Structure);
    }
    // The eight digits, now ASCII, so byte positions are character positions.
    let d: String = chars[2..].iter().collect();
    // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    let month = field(&d[2..4]);
    let (year, month) = if month > 20 {
        (2000 + field(&d[..2]), month - 20)
    } else {
        (1900 + field(&d[..2]), month)
    };
    // The birth date must be a real day, else Date. The control digit is not checked.
    if is_calendar_date(year, month, field(&d[4..6])) {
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
        assert_eq!(validate("УБ90010112"), Ok(()));
        assert!(is_valid("УБ90010112"));
        let id = MongolRegistriinDugaar::parse("УБ90010112").unwrap();
        assert_eq!(id.as_str(), compact("УБ90010112"));
        assert_eq!(id.as_str(), "УБ90010112");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            MongolRegistriinDugaar::try_from("УБ90010112"),
            Ok(id.clone())
        );
        assert_eq!(
            "УБ90010112".parse::<MongolRegistriinDugaar>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("УБ90010112"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("УБ90010112"), Ok(()));
        assert_eq!(validate("УБ9001011"), Err(E::Length));
        assert_eq!(validate("У190010112"), Err(E::Structure));
        assert_eq!(validate("УБ90130112"), Err(E::Date));
        assert_eq!(validate("ӨҮ02270934"), Ok(()));
        assert_eq!(validate("уб90010112"), Err(E::Characters));
        assert_eq!(validate("UB90010112"), Err(E::Characters));
        assert_eq!(validate("§Б90010112"), Err(E::Characters));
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
        let example: Vec<char> = "УБ90010112".chars().collect();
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
        let error = validate("§Б90010112").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("УБ90010112", Ok(())),
        ("УБ9001011", Err(Error::Length)),
        ("У190010112", Err(Error::Structure)),
        ("УБ90130112", Err(Error::Date)),
        ("ӨҮ02270934", Ok(())),
        ("уб90010112", Err(Error::Characters)),
        ("UB90010112", Err(Error::Characters)),
        ("§Б90010112", Err(Error::Characters)),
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
        assert_eq!(validate("УБ9001011"), Err(E::Length));
        assert_eq!(validate("У190010112"), Err(E::Structure));
        assert_eq!(validate("УБ90130112"), Err(E::Date));
        assert_eq!(validate("ӨҮ02270934"), Ok(()));
        assert_eq!(validate("уб90010112"), Err(E::Characters));
        assert_eq!(validate("UB90010112"), Err(E::Characters));
    }
}
