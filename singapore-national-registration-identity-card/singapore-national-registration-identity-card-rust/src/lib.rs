//! # National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) — Singapore
//!
//! Validate the National Registration Identity Card Number (NRIC) / Foreign Identification Number
//! (FIN) of Singapore.
//!
//! One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term
//! foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check
//! letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the
//! products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and
//! mapping (10 - remainder) through a lookup table to a letter.
//!
//! **Where to find it:** Printed on the pink (citizen), blue (permanent resident), or FIN-series
//! NRIC/employment/work-pass card, and required to enrol in Singapore's MediSave/MediShield Life
//! national health schemes.
//!
//! |  |  |
//! |---|---|
//! | Country | Singapore, ISO 3166 code `SG` |
//! | Identifier | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
//! | Native name | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! One letter (S or T for citizens/permanent residents; F or G for long-term foreign residents; M
//! for newer FIN series), seven digits, and a trailing check letter. The check letter is computed
//! by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4
//! for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder)
//! through a lookup table to a letter.
//!
//! ## Validation rules
//!
//! A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven
//! digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up
//! in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - [`Error::Length`]: too few or too many characters once separators are removed.
//! - [`Error::Structure`]: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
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
//! use singapore_national_registration_identity_card::{is_valid, validate, Error};
//!
//! assert_eq!(validate("S1234567D"), Ok(()));
//! assert!(is_valid("S1234567D"));
//! assert_eq!(validate("§1234567D"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use singapore_national_registration_identity_card::{validate, Error};
//!
//! match validate("S1234567D") {
//!     Ok(()) => println!("valid"),
//!     Err(Error::Characters) => println!("characters: {error_text}", error_text = Error::Characters),
//!     Err(Error::Length) => println!("length: {error_text}", error_text = Error::Length),
//!     Err(Error::Structure) => println!("structure: {error_text}", error_text = Error::Structure),
//!     Err(Error::Checksum) => println!("checksum: {error_text}", error_text = Error::Checksum),
//!     Err(other) => println!("invalid: {other}"),
//! }
//! ```
//!
//! ## Keeping a validated value
//!
//! [`SingaporeNationalRegistrationIdentityCard`] holds an identifier that has passed [`validate`],
//! in its [`compact`] form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use singapore_national_registration_identity_card::SingaporeNationalRegistrationIdentityCard;
//!
//! let id: SingaporeNationalRegistrationIdentityCard = "S1234567D".parse()?;
//! assert_eq!(id.as_str(), "S1234567D");
//! # Ok::<(), singapore_national_registration_identity_card::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use singapore_national_registration_identity_card::{validate, Error};
//!
//! assert_eq!(validate("S1234567D"), Ok(()));
//! assert_eq!(validate("T1234567J"), Ok(()));
//! assert_eq!(validate("F1234567N"), Ok(()));
//! assert_eq!(validate("G1234567X"), Ok(()));
//! assert_eq!(validate("S1234567"), Err(Error::Length));
//! assert_eq!(validate("01234567D"), Err(Error::Structure));
//! assert_eq!(validate("F1234567D"), Err(Error::Checksum));
//! assert_eq!(validate("§1234567D"), Err(Error::Characters));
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
//! - [National Registration Identity Card](https://en.wikipedia.org/wiki/National_Registration_Identity_Card)
//! - Lily Design System `singapore-national-registration-identity-card-input` and `singapore-national-registration-identity-card-view` components, whose documented format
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
/// use singapore_national_registration_identity_card::{validate, Error};
///
/// let error = validate("§1234567D").unwrap_err();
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
    /// assert_eq!(singapore_national_registration_identity_card::validate("§1234567D"), Err(singapore_national_registration_identity_card::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(singapore_national_registration_identity_card::validate("S1234567"), Err(singapore_national_registration_identity_card::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(singapore_national_registration_identity_card::validate("F1234567D"), Err(singapore_national_registration_identity_card::Error::Checksum));
    /// ```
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
    /// assert_eq!(singapore_national_registration_identity_card::validate("01234567D"), Err(singapore_national_registration_identity_card::Error::Structure));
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

/// Validates a National Registration Identity Card Number (NRIC) / Foreign Identification Number
/// (FIN) (Singapore).
///
/// A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven
/// digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up
/// in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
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
/// - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
///
/// # Examples
///
/// ```
/// use singapore_national_registration_identity_card::{validate, Error};
///
/// assert_eq!(validate("S1234567D"), Ok(()));
/// assert_eq!(validate("§1234567D"), Err(Error::Characters));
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
/// use singapore_national_registration_identity_card::is_valid;
///
/// assert!(is_valid("S1234567D"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) (Singapore) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`SingaporeNationalRegistrationIdentityCard::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `SingaporeNationalRegistrationIdentityCard` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use singapore_national_registration_identity_card::SingaporeNationalRegistrationIdentityCard;
///
/// let id: SingaporeNationalRegistrationIdentityCard = "S1234567D".parse()?;
/// assert_eq!(id.as_str(), "S1234567D");
/// assert_eq!(id.to_string(), "S1234567D");
/// # Ok::<(), singapore_national_registration_identity_card::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct SingaporeNationalRegistrationIdentityCard(String);

impl SingaporeNationalRegistrationIdentityCard {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use singapore_national_registration_identity_card::{SingaporeNationalRegistrationIdentityCard, Error};
    ///
    /// assert!(SingaporeNationalRegistrationIdentityCard::parse("S1234567D").is_ok());
    /// assert_eq!(SingaporeNationalRegistrationIdentityCard::parse("§1234567D"), Err(Error::Characters));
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
    /// let id = singapore_national_registration_identity_card::SingaporeNationalRegistrationIdentityCard::parse("S1234567D").unwrap();
    /// assert_eq!(id.as_str(), "S1234567D");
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
    /// let id = singapore_national_registration_identity_card::SingaporeNationalRegistrationIdentityCard::parse("S1234567D").unwrap();
    /// assert_eq!(id.into_string(), "S1234567D");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`SingaporeNationalRegistrationIdentityCard::parse`], so `"...".parse::<SingaporeNationalRegistrationIdentityCard>()` validates.
impl FromStr for SingaporeNationalRegistrationIdentityCard {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`SingaporeNationalRegistrationIdentityCard::parse`], so `SingaporeNationalRegistrationIdentityCard::try_from("...")` validates.
impl TryFrom<&str> for SingaporeNationalRegistrationIdentityCard {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for SingaporeNationalRegistrationIdentityCard {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for SingaporeNationalRegistrationIdentityCard {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`SingaporeNationalRegistrationIdentityCard`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(singapore_national_registration_identity_card::compact("S1234567D"), "S1234567D");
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
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Prefix letter, seven digits and check letter: nine characters.
    if s.len() != 9 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if !matches!(b[0], b'S' | b'T' | b'F' | b'G')
        || !is_digits(&s[1..8])
        || !b[8].is_ascii_uppercase()
    {
        return Err(E::Structure);
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    let offset = if matches!(b[0], b'T' | b'G') { 4 } else { 0 };
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    let sum = weighted_sum(&digits_of(&s[1..8]), &[2, 7, 6, 5, 4, 3, 2]) + offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    let table: &[u8] = if matches!(b[0], b'S' | b'T') {
        b"JZIHGFEDCBA"
    } else {
        b"XWUTRQPNMLK"
    };
    // The looked-up letter must equal the ninth character, else Checksum.
    if table[usize::try_from(sum % 11).unwrap_or(0)] == b[8] {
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

/// True when `s` is non-empty and every character is an ASCII digit or upper-case letter.
fn is_upper_alnum(s: &str) -> bool {
    !s.is_empty()
        && s.bytes()
            .all(|b| b.is_ascii_digit() || b.is_ascii_uppercase())
}

/// The value of each character of an all-digit string.
fn digits_of(s: &str) -> Vec<u32> {
    s.bytes().map(|b| u32::from(b.wrapping_sub(b'0'))).collect()
}

/// The sum of each digit times its weight, over as many digits as there are weights.
fn weighted_sum(digits: &[u32], weights: &[u32]) -> u32 {
    digits.iter().zip(weights).map(|(d, w)| d * w).sum()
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
        assert_eq!(validate("S1234567D"), Ok(()));
        assert!(is_valid("S1234567D"));
        let id = SingaporeNationalRegistrationIdentityCard::parse("S1234567D").unwrap();
        assert_eq!(id.as_str(), compact("S1234567D"));
        assert_eq!(id.as_str(), "S1234567D");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            SingaporeNationalRegistrationIdentityCard::try_from("S1234567D"),
            Ok(id.clone())
        );
        assert_eq!(
            "S1234567D".parse::<SingaporeNationalRegistrationIdentityCard>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("S1234567D"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("S1234567D"), Ok(()));
        assert_eq!(validate("T1234567J"), Ok(()));
        assert_eq!(validate("F1234567N"), Ok(()));
        assert_eq!(validate("G1234567X"), Ok(()));
        assert_eq!(validate("S1234567"), Err(E::Length));
        assert_eq!(validate("01234567D"), Err(E::Structure));
        assert_eq!(validate("F1234567D"), Err(E::Checksum));
        assert_eq!(validate("§1234567D"), Err(E::Characters));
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
        let example: Vec<char> = "S1234567D".chars().collect();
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
        let error = validate("§1234567D").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("S1234567D", Ok(())),
        ("T1234567J", Ok(())),
        ("F1234567N", Ok(())),
        ("G1234567X", Ok(())),
        ("S1234567", Err(Error::Length)),
        ("01234567D", Err(Error::Structure)),
        ("F1234567D", Err(Error::Checksum)),
        ("§1234567D", Err(Error::Characters)),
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
        assert_eq!(validate("S1234567"), Err(E::Length));
        assert_eq!(validate("01234567D"), Err(E::Structure));
        assert_eq!(validate("F1234567D"), Err(E::Checksum));
    }
}
