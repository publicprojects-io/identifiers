//! # National Passport Number — Netherlands
//!
//! Validate the National Passport Number of Netherlands (Paspoortnummer).
//!
//! Nine characters: positions 1 and 2 are uppercase letters \[A-Z\] except O; positions 3–8 are
//! alphanumeric \[A-Z\]\[0-9\] except O; position 9 is a digit \[0-9\].
//!
//! **Where to find it:** Dutch passport (Nederlands paspoort), printed on the data page and in the
//! machine-readable zone.
//!
//! |  |  |
//! |---|---|
//! | Country | Netherlands (Nederland), ISO 3166 code `NL` |
//! | Identifier | National Passport Number |
//! | Native name | Paspoortnummer |
//! | Check digit | none published; format rules only |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`] |
//!
//! ## Format
//!
//! 9 characters: positions 1-2 \[A-Z\] except 'O', positions 3-8 \[A-Z 0-9\] except 'O', position 9
//! \[0-9\].
//!
//! ## Validation rules
//!
//! Nine upper-case characters: two letters, six letters or digits, and a digit. The letter O is
//! never used (the digit 0 is). No check digit is published.
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - [`Error::Length`]: too few or too many characters once separators are removed.
//! - [`Error::Structure`]: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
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
//! use nederland_paspoort_nummer::{is_valid, validate, Error};
//!
//! assert_eq!(validate("SPECI2014"), Ok(()));
//! assert!(is_valid("SPECI2014"));
//! assert_eq!(validate("§PECI2014"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use nederland_paspoort_nummer::{validate, Error};
//!
//! match validate("SPECI2014") {
//!     Ok(()) => println!("valid"),
//!     Err(Error::Characters) => println!("characters: {error_text}", error_text = Error::Characters),
//!     Err(Error::Length) => println!("length: {error_text}", error_text = Error::Length),
//!     Err(Error::Structure) => println!("structure: {error_text}", error_text = Error::Structure),
//!     Err(other) => println!("invalid: {other}"),
//! }
//! ```
//!
//! ## Keeping a validated value
//!
//! [`NederlandPaspoortNummer`] holds an identifier that has passed [`validate`], in its [`compact`]
//! form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use nederland_paspoort_nummer::NederlandPaspoortNummer;
//!
//! let id: NederlandPaspoortNummer = "SPECI2014".parse()?;
//! assert_eq!(id.as_str(), "SPECI2014");
//! # Ok::<(), nederland_paspoort_nummer::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use nederland_paspoort_nummer::{validate, Error};
//!
//! assert_eq!(validate("SPECI2014"), Ok(()));
//! assert_eq!(validate("SPOCI2014"), Err(Error::Structure));
//! assert_eq!(validate("S1ECI2014"), Err(Error::Structure));
//! assert_eq!(validate("SPECI201X"), Err(Error::Structure));
//! assert_eq!(validate("SPECI201"), Err(Error::Length));
//! assert_eq!(validate("§PECI2014"), Err(Error::Characters));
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
//! - [Dutch passport](https://en.wikipedia.org/wiki/Dutch_passport)
//! - Lily Design System `nederland-paspoort-nummer-input` and `nederland-paspoort-nummer-view` components, whose documented format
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
/// use nederland_paspoort_nummer::{validate, Error};
///
/// let error = validate("§PECI2014").unwrap_err();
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
    /// assert_eq!(nederland_paspoort_nummer::validate("§PECI2014"), Err(nederland_paspoort_nummer::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(nederland_paspoort_nummer::validate("SPECI201"), Err(nederland_paspoort_nummer::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This identifier's rules never report this
    /// variant; it exists so that every identifier crate has the same error type.
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This identifier's rules never
    /// report this variant; it exists so that every identifier crate has the same error type.
    Date,

    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). This crate reports it for a rule of the scheme is broken, such as an unassigned
    /// prefix, a reserved block, a region code that does not exist, or a serial that is never
    /// issued.
    ///
    /// ```
    /// assert_eq!(nederland_paspoort_nummer::validate("SPOCI2014"), Err(nederland_paspoort_nummer::Error::Structure));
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

/// Validates a National Passport Number (Netherlands).
///
/// Nine upper-case characters: two letters, six letters or digits, and a digit. The letter O is
/// never used (the digit 0 is). No check digit is published.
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
///
/// # Examples
///
/// ```
/// use nederland_paspoort_nummer::{validate, Error};
///
/// assert_eq!(validate("SPECI2014"), Ok(()));
/// assert_eq!(validate("§PECI2014"), Err(Error::Characters));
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
/// use nederland_paspoort_nummer::is_valid;
///
/// assert!(is_valid("SPECI2014"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A National Passport Number (Netherlands) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`NederlandPaspoortNummer::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `NederlandPaspoortNummer` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use nederland_paspoort_nummer::NederlandPaspoortNummer;
///
/// let id: NederlandPaspoortNummer = "SPECI2014".parse()?;
/// assert_eq!(id.as_str(), "SPECI2014");
/// assert_eq!(id.to_string(), "SPECI2014");
/// # Ok::<(), nederland_paspoort_nummer::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct NederlandPaspoortNummer(String);

impl NederlandPaspoortNummer {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use nederland_paspoort_nummer::{NederlandPaspoortNummer, Error};
    ///
    /// assert!(NederlandPaspoortNummer::parse("SPECI2014").is_ok());
    /// assert_eq!(NederlandPaspoortNummer::parse("§PECI2014"), Err(Error::Characters));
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
    /// let id = nederland_paspoort_nummer::NederlandPaspoortNummer::parse("SPECI2014").unwrap();
    /// assert_eq!(id.as_str(), "SPECI2014");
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
    /// let id = nederland_paspoort_nummer::NederlandPaspoortNummer::parse("SPECI2014").unwrap();
    /// assert_eq!(id.into_string(), "SPECI2014");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`NederlandPaspoortNummer::parse`], so `"...".parse::<NederlandPaspoortNummer>()` validates.
impl FromStr for NederlandPaspoortNummer {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`NederlandPaspoortNummer::parse`], so `NederlandPaspoortNummer::try_from("...")` validates.
impl TryFrom<&str> for NederlandPaspoortNummer {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for NederlandPaspoortNummer {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for NederlandPaspoortNummer {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`NederlandPaspoortNummer`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(nederland_paspoort_nummer::compact("SPECI2014"), "SPECI2014");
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
    // Dutch passports and identity cards share one document-number layout.
    dutch_document_number(s)
}
/// Checks the Dutch travel-document number layout: nine digits or upper-case letters
/// (else `Characters` or `Length`), two letters first, a digit last, and no letter O anywhere
/// (else `Structure`). No check digit is published, so none is applied.
fn dutch_document_number(s: &str) -> Result<(), E> {
    // Only digits and upper-case letters may appear.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // The document number is always nine characters.
    if s.len() != 9 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    let shape = is_upper(&s[..2]) && b[8].is_ascii_digit() && !b.contains(&b'O');
    // Any deviation from that layout is a Structure error.
    if shape { Ok(()) } else { Err(E::Structure) }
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

/// True when `s` is non-empty and every character is an ASCII upper-case letter.
fn is_upper(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_uppercase())
}

/// True when `s` is non-empty and every character is an ASCII digit or upper-case letter.
fn is_upper_alnum(s: &str) -> bool {
    !s.is_empty()
        && s.bytes()
            .all(|b| b.is_ascii_digit() || b.is_ascii_uppercase())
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
        assert_eq!(validate("SPECI2014"), Ok(()));
        assert!(is_valid("SPECI2014"));
        let id = NederlandPaspoortNummer::parse("SPECI2014").unwrap();
        assert_eq!(id.as_str(), compact("SPECI2014"));
        assert_eq!(id.as_str(), "SPECI2014");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            NederlandPaspoortNummer::try_from("SPECI2014"),
            Ok(id.clone())
        );
        assert_eq!(
            "SPECI2014".parse::<NederlandPaspoortNummer>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("SPECI2014"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("SPECI2014"), Ok(()));
        assert_eq!(validate("SPOCI2014"), Err(E::Structure));
        assert_eq!(validate("S1ECI2014"), Err(E::Structure));
        assert_eq!(validate("SPECI201X"), Err(E::Structure));
        assert_eq!(validate("SPECI201"), Err(E::Length));
        assert_eq!(validate("§PECI2014"), Err(E::Characters));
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
        let example: Vec<char> = "SPECI2014".chars().collect();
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
        let error = validate("§PECI2014").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("SPECI2014", Ok(())),
        ("SPOCI2014", Err(Error::Structure)),
        ("S1ECI2014", Err(Error::Structure)),
        ("SPECI201X", Err(Error::Structure)),
        ("SPECI201", Err(Error::Length)),
        ("§PECI2014", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn rejects_the_letter_o() {
        // The letter O is never used in a document number.
        assert_eq!(validate("SPOCI2014"), Err(E::Structure));
        // The second character must be a letter, not a digit.
        assert_eq!(validate("S1ECI2014"), Err(E::Structure));
        // The last character must be a digit.
        assert_eq!(validate("SPECI201X"), Err(E::Structure));
    }

    #[test]
    fn covers_worked_cases() {
        assert_eq!(validate("SPECI201"), Err(E::Length));
    }
}
