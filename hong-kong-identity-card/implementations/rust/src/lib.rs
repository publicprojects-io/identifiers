//! # Hong Kong Identity Card Number — Hong Kong
//!
//! Validate the Hong Kong Identity Card Number of Hong Kong (香港身份證號碼).
//!
//! One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check
//! digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a
//! space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the
//! check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when
//! the result is 10).
//!
//! **Where to find it:** Printed on the Hong Kong Identity Card, and asked for by hospitals,
//! clinics, banks, employers and government services.
//!
//! |  |  |
//! |---|---|
//! | Country | Hong Kong (香港 (Hēunggóng)), ISO 3166 code `HK` |
//! | Identifier | Hong Kong Identity Card Number |
//! | Native name | 香港身份證號碼 |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Structure`], [`Error::Length`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check
//! digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a
//! space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the
//! check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when
//! the result is 10).
//!
//! ## Validation rules
//!
//! One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single
//! letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum
//! modulo 11 (10 is A, 11 is 0).
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - [`Error::Structure`]: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
//! - [`Error::Length`]: too few or too many characters once separators are removed.
//! - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
//!
//! A string that breaks a rule is invalid data, so it is reported, never repaired: nothing is
//! trimmed to length, padded, re-cased or guessed. A value that passes is well formed; it does not
//! prove that the identifier was issued, or that it belongs to the person presenting it.
//!
//! ## Normalization
//!
//! The identifier as the validator reads it: separators removed (also removes the brackets around
//! the check digit); nothing else is touched. See [`compact`].
//!
//! ## Quick start
//!
//! ```
//! use hong_kong_identity_card::{is_valid, validate, Error};
//!
//! assert_eq!(validate("A123456(3)"), Ok(()));
//! assert!(is_valid("A123456(3)"));
//! assert_eq!(validate("§123456(3)"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use hong_kong_identity_card::{validate, Error};
//!
//! match validate("A123456(3)") {
//!     Ok(()) => println!("valid"),
//!     Err(Error::Characters) => println!("characters: {error_text}", error_text = Error::Characters),
//!     Err(Error::Structure) => println!("structure: {error_text}", error_text = Error::Structure),
//!     Err(Error::Length) => println!("length: {error_text}", error_text = Error::Length),
//!     Err(Error::Checksum) => println!("checksum: {error_text}", error_text = Error::Checksum),
//!     Err(other) => println!("invalid: {other}"),
//! }
//! ```
//!
//! ## Keeping a validated value
//!
//! [`HongKongIdentityCard`] holds an identifier that has passed [`validate`], in its [`compact`]
//! form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use hong_kong_identity_card::HongKongIdentityCard;
//!
//! let id: HongKongIdentityCard = "A123456(3)".parse()?;
//! assert_eq!(id.as_str(), "A1234563");
//! # Ok::<(), hong_kong_identity_card::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use hong_kong_identity_card::{validate, Error};
//!
//! assert_eq!(validate("A123456(3)"), Ok(()));
//! assert_eq!(validate("A1234563"), Ok(()));
//! assert_eq!(validate("A123456(4)"), Err(Error::Checksum));
//! assert_eq!(validate("123456AB(3)"), Err(Error::Structure));
//! assert_eq!(validate("A12345(3)"), Err(Error::Length));
//! assert_eq!(validate("a123456(3)"), Err(Error::Characters));
//! assert_eq!(validate("AB123402(A)"), Ok(()));
//! assert_eq!(validate("A123404(0)"), Ok(()));
//! assert_eq!(validate("ABC12345(6)"), Err(Error::Structure));
//! assert_eq!(validate("A123456(B)"), Err(Error::Structure));
//! assert_eq!(validate("§123456(3)"), Err(Error::Characters));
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
//! - [Hong Kong identity card](https://en.wikipedia.org/wiki/Hong_Kong_identity_card)
//! - Lily Design System `hong-kong-identity-card-input` and `hong-kong-identity-card-view` components, whose documented format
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
/// use hong_kong_identity_card::{validate, Error};
///
/// let error = validate("§123456(3)").unwrap_err();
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
    /// assert_eq!(hong_kong_identity_card::validate("a123456(3)"), Err(hong_kong_identity_card::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(hong_kong_identity_card::validate("A12345(3)"), Err(hong_kong_identity_card::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(hong_kong_identity_card::validate("A123456(4)"), Err(hong_kong_identity_card::Error::Checksum));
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
    /// assert_eq!(hong_kong_identity_card::validate("123456AB(3)"), Err(hong_kong_identity_card::Error::Structure));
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

/// Validates a Hong Kong Identity Card Number (Hong Kong).
///
/// One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single
/// letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum
/// modulo 11 (10 is A, 11 is 0).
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
/// - [`Error::Structure`]: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
/// - [`Error::Length`]: too few or too many characters once separators are removed.
/// - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
///
/// # Examples
///
/// ```
/// use hong_kong_identity_card::{validate, Error};
///
/// assert_eq!(validate("A123456(3)"), Ok(()));
/// assert_eq!(validate("§123456(3)"), Err(Error::Characters));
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
/// use hong_kong_identity_card::is_valid;
///
/// assert!(is_valid("A123456(3)"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Hong Kong Identity Card Number (Hong Kong) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`HongKongIdentityCard::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `HongKongIdentityCard` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use hong_kong_identity_card::HongKongIdentityCard;
///
/// let id: HongKongIdentityCard = "A123456(3)".parse()?;
/// assert_eq!(id.as_str(), "A1234563");
/// assert_eq!(id.to_string(), "A1234563");
/// # Ok::<(), hong_kong_identity_card::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct HongKongIdentityCard(String);

impl HongKongIdentityCard {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use hong_kong_identity_card::{HongKongIdentityCard, Error};
    ///
    /// assert!(HongKongIdentityCard::parse("A123456(3)").is_ok());
    /// assert_eq!(HongKongIdentityCard::parse("§123456(3)"), Err(Error::Characters));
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
    /// let id = hong_kong_identity_card::HongKongIdentityCard::parse("A123456(3)").unwrap();
    /// assert_eq!(id.as_str(), "A1234563");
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
    /// let id = hong_kong_identity_card::HongKongIdentityCard::parse("A123456(3)").unwrap();
    /// assert_eq!(id.into_string(), "A1234563");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`HongKongIdentityCard::parse`], so `"...".parse::<HongKongIdentityCard>()` validates.
impl FromStr for HongKongIdentityCard {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`HongKongIdentityCard::parse`], so `HongKongIdentityCard::try_from("...")` validates.
impl TryFrom<&str> for HongKongIdentityCard {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for HongKongIdentityCard {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for HongKongIdentityCard {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken. Every slice it takes is preceded by a character or
// length check, so slicing never splits a multi-byte character and never panics.

fn validate_compact(s: &str) -> Result<(), E> {
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // The number of leading letters: one for most cards, two for some later series.
    let letters = s.bytes().take_while(u8::is_ascii_uppercase).count();
    let b = s.as_bytes();
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    let shape = (1..=2).contains(&letters)
        && b.len() == letters + 7
        && is_digits(&s[letters..letters + 6])
        && (b[b.len() - 1].is_ascii_digit() || b[b.len() - 1] == b'A');
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if !shape {
        return Err(if (8..=9).contains(&b.len()) {
            E::Structure
        } else {
            E::Length
        });
    }
    // Letter values: A is 10 through Z at 35.
    let letter = |c: u8| u32::from(c - b'A') + 10;
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. b[letters - 1] is the last
    // letter.
    let mut values = vec![
        if letters == 1 { 36 } else { letter(b[0]) },
        letter(b[letters - 1]),
    ];
    // Then the six digits, giving eight values in all.
    values.extend(digits_of(&s[letters..letters + 6]));
    // The eight values are weighted 9 down to 2 from the left.
    let sum = weighted_sum(&values, &[9, 8, 7, 6, 5, 4, 3, 2]);
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    let expected = match 11 - sum % 11 {
        11 => b'0',
        10 => b'A',
        n => b'0' + u8::try_from(n).unwrap_or(0),
    };
    // The computed character must equal the last character, else Checksum.
    if expected == b[b.len() - 1] {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}
/// The identifier as the validator reads it: separators removed (also removes the brackets around
/// the check digit); nothing else is touched.
///
/// [`validate`] calls this first, and [`HongKongIdentityCard`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(hong_kong_identity_card::compact("A123456(3)"), "A1234563");
/// ```
#[must_use]
pub fn compact(value: &str) -> String {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    strip_separators(value).replace(['(', ')'], "")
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
        assert_eq!(validate("A123456(3)"), Ok(()));
        assert!(is_valid("A123456(3)"));
        let id = HongKongIdentityCard::parse("A123456(3)").unwrap();
        assert_eq!(id.as_str(), compact("A123456(3)"));
        assert_eq!(id.as_str(), "A1234563");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(HongKongIdentityCard::try_from("A123456(3)"), Ok(id.clone()));
        assert_eq!("A123456(3)".parse::<HongKongIdentityCard>(), Ok(id.clone()));
        assert_eq!(id.into_string(), compact("A123456(3)"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("A123456(3)"), Ok(()));
        assert_eq!(validate("A1234563"), Ok(()));
        assert_eq!(validate("A123456(4)"), Err(E::Checksum));
        assert_eq!(validate("123456AB(3)"), Err(E::Structure));
        assert_eq!(validate("A12345(3)"), Err(E::Length));
        assert_eq!(validate("a123456(3)"), Err(E::Characters));
        assert_eq!(validate("AB123402(A)"), Ok(()));
        assert_eq!(validate("A123404(0)"), Ok(()));
        assert_eq!(validate("ABC12345(6)"), Err(E::Structure));
        assert_eq!(validate("A123456(B)"), Err(E::Structure));
        assert_eq!(validate("§123456(3)"), Err(E::Characters));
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
        let example: Vec<char> = "A123456(3)".chars().collect();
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
        let error = validate("§123456(3)").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("A123456(3)", Ok(())),
        ("A1234563", Ok(())),
        ("A123456(4)", Err(Error::Checksum)),
        ("123456AB(3)", Err(Error::Structure)),
        ("A12345(3)", Err(Error::Length)),
        ("a123456(3)", Err(Error::Characters)),
        ("AB123402(A)", Ok(())),
        ("A123404(0)", Ok(())),
        ("ABC12345(6)", Err(Error::Structure)),
        ("A123456(B)", Err(Error::Structure)),
        ("§123456(3)", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn checks_one_and_two_letter_prefixes() {
        assert_eq!(validate("A123456(3)"), Ok(()));
        assert_eq!(validate("AB123402(A)"), Ok(()));
        assert_eq!(validate("A123404(0)"), Ok(()));
        assert_eq!(validate("ABC12345(6)"), Err(E::Structure));
        assert_eq!(validate("A123456(B)"), Err(E::Structure));
        assert_eq!(validate("A123456(4)"), Err(E::Checksum));
    }
}
