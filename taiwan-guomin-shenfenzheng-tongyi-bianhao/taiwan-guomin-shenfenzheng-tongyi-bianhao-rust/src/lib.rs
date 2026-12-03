//! # National Identification Card Number — Taiwan
//!
//! Validate the National Identification Card Number of Taiwan (國民身分證統一編號 (Guómín Shēnfènzhèng
//! Tǒngyī Biānhào)).
//!
//! One uppercase letter for the household-registration office, then nine digits. The first digit is
//! 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a
//! check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official
//! order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the
//! weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.
//!
//! **Where to find it:** Printed on the National Identification Card (國民身分證) and used for National
//! Health Insurance, banking, tax filing and household registration.
//!
//! |  |  |
//! |---|---|
//! | Country | Taiwan (臺灣 (Táiwān)), ISO 3166 code `TW` |
//! | Identifier | National Identification Card Number |
//! | Native name | 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! One uppercase letter for the household-registration office, then nine digits. The first digit is
//! 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a
//! check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official
//! order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the
//! weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.
//!
//! ## Validation rules
//!
//! A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The
//! letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the
//! eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.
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
//! use taiwan_guomin_shenfenzheng_tongyi_bianhao::{is_valid, validate, Error};
//!
//! assert_eq!(validate("A123456789"), Ok(()));
//! assert!(is_valid("A123456789"));
//! assert_eq!(validate("§123456789"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use taiwan_guomin_shenfenzheng_tongyi_bianhao::{validate, Error};
//!
//! match validate("A123456789") {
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
//! [`TaiwanGuominShenfenzhengTongyiBianhao`] holds an identifier that has passed [`validate`], in
//! its [`compact`] form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use taiwan_guomin_shenfenzheng_tongyi_bianhao::TaiwanGuominShenfenzhengTongyiBianhao;
//!
//! let id: TaiwanGuominShenfenzhengTongyiBianhao = "A123456789".parse()?;
//! assert_eq!(id.as_str(), "A123456789");
//! # Ok::<(), taiwan_guomin_shenfenzheng_tongyi_bianhao::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use taiwan_guomin_shenfenzheng_tongyi_bianhao::{validate, Error};
//!
//! assert_eq!(validate("A123456789"), Ok(()));
//! assert_eq!(validate("A12345678"), Err(Error::Length));
//! assert_eq!(validate("0123456789"), Err(Error::Structure));
//! assert_eq!(validate("B123456789"), Err(Error::Checksum));
//! assert_eq!(validate("§123456789"), Err(Error::Characters));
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
//! - [National identification card (Taiwan)](https://en.wikipedia.org/wiki/National_identification_card_(Taiwan))
//! - Lily Design System `taiwan-guomin-shenfenzheng-tongyi-bianhao-input` and `taiwan-guomin-shenfenzheng-tongyi-bianhao-view` components, whose documented format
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
/// use taiwan_guomin_shenfenzheng_tongyi_bianhao::{validate, Error};
///
/// let error = validate("§123456789").unwrap_err();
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
    /// assert_eq!(taiwan_guomin_shenfenzheng_tongyi_bianhao::validate("§123456789"), Err(taiwan_guomin_shenfenzheng_tongyi_bianhao::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(taiwan_guomin_shenfenzheng_tongyi_bianhao::validate("A12345678"), Err(taiwan_guomin_shenfenzheng_tongyi_bianhao::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(taiwan_guomin_shenfenzheng_tongyi_bianhao::validate("B123456789"), Err(taiwan_guomin_shenfenzheng_tongyi_bianhao::Error::Checksum));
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
    /// assert_eq!(taiwan_guomin_shenfenzheng_tongyi_bianhao::validate("0123456789"), Err(taiwan_guomin_shenfenzheng_tongyi_bianhao::Error::Structure));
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

/// Validates a National Identification Card Number (Taiwan).
///
/// A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The
/// letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the
/// eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.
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
/// use taiwan_guomin_shenfenzheng_tongyi_bianhao::{validate, Error};
///
/// assert_eq!(validate("A123456789"), Ok(()));
/// assert_eq!(validate("§123456789"), Err(Error::Characters));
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
/// use taiwan_guomin_shenfenzheng_tongyi_bianhao::is_valid;
///
/// assert!(is_valid("A123456789"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A National Identification Card Number (Taiwan) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`TaiwanGuominShenfenzhengTongyiBianhao::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `TaiwanGuominShenfenzhengTongyiBianhao` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use taiwan_guomin_shenfenzheng_tongyi_bianhao::TaiwanGuominShenfenzhengTongyiBianhao;
///
/// let id: TaiwanGuominShenfenzhengTongyiBianhao = "A123456789".parse()?;
/// assert_eq!(id.as_str(), "A123456789");
/// assert_eq!(id.to_string(), "A123456789");
/// # Ok::<(), taiwan_guomin_shenfenzheng_tongyi_bianhao::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct TaiwanGuominShenfenzhengTongyiBianhao(String);

impl TaiwanGuominShenfenzhengTongyiBianhao {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use taiwan_guomin_shenfenzheng_tongyi_bianhao::{TaiwanGuominShenfenzhengTongyiBianhao, Error};
    ///
    /// assert!(TaiwanGuominShenfenzhengTongyiBianhao::parse("A123456789").is_ok());
    /// assert_eq!(TaiwanGuominShenfenzhengTongyiBianhao::parse("§123456789"), Err(Error::Characters));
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
    /// let id = taiwan_guomin_shenfenzheng_tongyi_bianhao::TaiwanGuominShenfenzhengTongyiBianhao::parse("A123456789").unwrap();
    /// assert_eq!(id.as_str(), "A123456789");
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
    /// let id = taiwan_guomin_shenfenzheng_tongyi_bianhao::TaiwanGuominShenfenzhengTongyiBianhao::parse("A123456789").unwrap();
    /// assert_eq!(id.into_string(), "A123456789");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`TaiwanGuominShenfenzhengTongyiBianhao::parse`], so `"...".parse::<TaiwanGuominShenfenzhengTongyiBianhao>()` validates.
impl FromStr for TaiwanGuominShenfenzhengTongyiBianhao {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`TaiwanGuominShenfenzhengTongyiBianhao::parse`], so `TaiwanGuominShenfenzhengTongyiBianhao::try_from("...")` validates.
impl TryFrom<&str> for TaiwanGuominShenfenzhengTongyiBianhao {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for TaiwanGuominShenfenzhengTongyiBianhao {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for TaiwanGuominShenfenzhengTongyiBianhao {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`TaiwanGuominShenfenzhengTongyiBianhao`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(taiwan_guomin_shenfenzheng_tongyi_bianhao::compact("A123456789"), "A123456789");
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
    // Only upper-case letters and digits occur; anything else is Characters.
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // One letter and nine digits: ten characters.
    if s.len() != 10 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if !b[0].is_ascii_uppercase()
        || !matches!(b[1], b'1' | b'2' | b'8' | b'9')
        || !is_digits(&s[1..])
    {
        return Err(E::Structure);
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    let letters = b"ABCDEFGHJKLMNPQRSTUVXYWZIO";
    // The two-digit code for the first letter (its index in that order plus 10).
    let code =
        u32::try_from(letters.iter().position(|&c| c == b[0]).unwrap_or(0)).unwrap_or(0) + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    let d = digits_of(&s[1..]);
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    let sum = code / 10 + code % 10 * 9 + weighted_sum(&d, &[8, 7, 6, 5, 4, 3, 2, 1]) + d[8];
    // The total must be a multiple of 10, else Checksum.
    if sum.is_multiple_of(10) {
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
        assert_eq!(validate("A123456789"), Ok(()));
        assert!(is_valid("A123456789"));
        let id = TaiwanGuominShenfenzhengTongyiBianhao::parse("A123456789").unwrap();
        assert_eq!(id.as_str(), compact("A123456789"));
        assert_eq!(id.as_str(), "A123456789");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            TaiwanGuominShenfenzhengTongyiBianhao::try_from("A123456789"),
            Ok(id.clone())
        );
        assert_eq!(
            "A123456789".parse::<TaiwanGuominShenfenzhengTongyiBianhao>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("A123456789"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("A123456789"), Ok(()));
        assert_eq!(validate("A12345678"), Err(E::Length));
        assert_eq!(validate("0123456789"), Err(E::Structure));
        assert_eq!(validate("B123456789"), Err(E::Checksum));
        assert_eq!(validate("§123456789"), Err(E::Characters));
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
        let example: Vec<char> = "A123456789".chars().collect();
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
        let error = validate("§123456789").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("A123456789", Ok(())),
        ("A12345678", Err(Error::Length)),
        ("0123456789", Err(Error::Structure)),
        ("B123456789", Err(Error::Checksum)),
        ("§123456789", Err(Error::Characters)),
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
        assert_eq!(validate("0123456789"), Err(E::Structure));
        assert_eq!(validate("B123456789"), Err(E::Checksum));
    }
}
