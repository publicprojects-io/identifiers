//! # French Social Security Number (NIR) — France
//!
//! Validate the French Social Security Number (NIR) of France (Numéro d'Identification au
//! Répertoire (NIR)).
//!
//! Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire
//! National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female),
//! year and month of birth, INSEE département and commune of birth, and a serial number; commonly
//! called the French social security number.
//!
//! **Where to find it:** Carte Vitale health insurance card, payslips, tax forms, the Ameli health
//! portal, France Connect, and pension correspondence.
//!
//! |  |  |
//! |---|---|
//! | Country | France, ISO 3166 code `FR` |
//! | Identifier | French Social Security Number (NIR) |
//! | Native name | Numéro d'Identification au Répertoire (NIR) |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! 15 characters (usually grouped as 1 2 2 2 3 3 2): a 13-character body (sex, birth year and
//! month, department — 2A or 2B for Corsica — commune, and order) followed by a 2-digit Modulus-97
//! check key.
//!
//! ## Validation rules
//!
//! Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
//! order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo
//! 97, with 2A read as 19 and 2B as 18.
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
//! The identifier as the validator reads it: separators removed (also upper-cases nothing;
//! Corsica's 2A and 2B must be upper case); nothing else is touched. See [`compact`].
//!
//! ## Quick start
//!
//! ```
//! use france_numero_d_identification_au_repertoire::{is_valid, validate, Error};
//!
//! assert_eq!(validate("2 55 08 14 168 025 38"), Ok(()));
//! assert!(is_valid("2 55 08 14 168 025 38"));
//! assert_eq!(validate("§ 55 08 14 168 025 38"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use france_numero_d_identification_au_repertoire::{validate, Error};
//!
//! match validate("2 55 08 14 168 025 38") {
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
//! [`FranceNumeroDIdentificationAuRepertoire`] holds an identifier that has passed [`validate`], in
//! its [`compact`] form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use france_numero_d_identification_au_repertoire::FranceNumeroDIdentificationAuRepertoire;
//!
//! let id: FranceNumeroDIdentificationAuRepertoire = "2 55 08 14 168 025 38".parse()?;
//! assert_eq!(id.as_str(), "255081416802538");
//! # Ok::<(), france_numero_d_identification_au_repertoire::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use france_numero_d_identification_au_repertoire::{validate, Error};
//!
//! assert_eq!(validate("2 55 08 14 168 025 38"), Ok(()));
//! assert_eq!(validate("185072C12345600"), Err(Error::Characters));
//! assert_eq!(validate("1850775123456"), Err(Error::Length));
//! assert_eq!(validate("1850775123456x1"), Err(Error::Characters));
//! assert_eq!(validate("A55081416802538"), Err(Error::Structure));
//! assert_eq!(validate("055081416802538"), Err(Error::Checksum));
//! assert_eq!(validate("§ 55 08 14 168 025 38"), Err(Error::Characters));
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
//! - [Numéro de sécurité sociale en France](https://fr.wikipedia.org/wiki/Num%C3%A9ro_de_s%C3%A9curit%C3%A9_sociale_en_France)
//! - Lily Design System `france-numero-d-identification-au-repertoire-input` and `france-numero-d-identification-au-repertoire-view` components, whose documented format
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
/// use france_numero_d_identification_au_repertoire::{validate, Error};
///
/// let error = validate("§ 55 08 14 168 025 38").unwrap_err();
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
    /// assert_eq!(france_numero_d_identification_au_repertoire::validate("185072C12345600"), Err(france_numero_d_identification_au_repertoire::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(france_numero_d_identification_au_repertoire::validate("1850775123456"), Err(france_numero_d_identification_au_repertoire::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(france_numero_d_identification_au_repertoire::validate("055081416802538"), Err(france_numero_d_identification_au_repertoire::Error::Checksum));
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
    /// assert_eq!(france_numero_d_identification_au_repertoire::validate("A55081416802538"), Err(france_numero_d_identification_au_repertoire::Error::Structure));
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

/// Validates a French Social Security Number (NIR) (France).
///
/// Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
/// order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo
/// 97, with 2A read as 19 and 2B as 18.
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
/// use france_numero_d_identification_au_repertoire::{validate, Error};
///
/// assert_eq!(validate("2 55 08 14 168 025 38"), Ok(()));
/// assert_eq!(validate("§ 55 08 14 168 025 38"), Err(Error::Characters));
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
/// use france_numero_d_identification_au_repertoire::is_valid;
///
/// assert!(is_valid("2 55 08 14 168 025 38"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A French Social Security Number (NIR) (France) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`FranceNumeroDIdentificationAuRepertoire::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `FranceNumeroDIdentificationAuRepertoire` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use france_numero_d_identification_au_repertoire::FranceNumeroDIdentificationAuRepertoire;
///
/// let id: FranceNumeroDIdentificationAuRepertoire = "2 55 08 14 168 025 38".parse()?;
/// assert_eq!(id.as_str(), "255081416802538");
/// assert_eq!(id.to_string(), "255081416802538");
/// # Ok::<(), france_numero_d_identification_au_repertoire::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct FranceNumeroDIdentificationAuRepertoire(String);

impl FranceNumeroDIdentificationAuRepertoire {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use france_numero_d_identification_au_repertoire::{FranceNumeroDIdentificationAuRepertoire, Error};
    ///
    /// assert!(FranceNumeroDIdentificationAuRepertoire::parse("2 55 08 14 168 025 38").is_ok());
    /// assert_eq!(FranceNumeroDIdentificationAuRepertoire::parse("§ 55 08 14 168 025 38"), Err(Error::Characters));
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
    /// let id = france_numero_d_identification_au_repertoire::FranceNumeroDIdentificationAuRepertoire::parse("2 55 08 14 168 025 38").unwrap();
    /// assert_eq!(id.as_str(), "255081416802538");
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
    /// let id = france_numero_d_identification_au_repertoire::FranceNumeroDIdentificationAuRepertoire::parse("2 55 08 14 168 025 38").unwrap();
    /// assert_eq!(id.into_string(), "255081416802538");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`FranceNumeroDIdentificationAuRepertoire::parse`], so `"...".parse::<FranceNumeroDIdentificationAuRepertoire>()` validates.
impl FromStr for FranceNumeroDIdentificationAuRepertoire {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`FranceNumeroDIdentificationAuRepertoire::parse`], so `FranceNumeroDIdentificationAuRepertoire::try_from("...")` validates.
impl TryFrom<&str> for FranceNumeroDIdentificationAuRepertoire {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for FranceNumeroDIdentificationAuRepertoire {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for FranceNumeroDIdentificationAuRepertoire {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier as the validator reads it: separators removed (also upper-cases nothing;
/// Corsica's 2A and 2B must be upper case); nothing else is touched.
///
/// [`validate`] calls this first, and [`FranceNumeroDIdentificationAuRepertoire`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(france_numero_d_identification_au_repertoire::compact("2 55 08 14 168 025 38"), "255081416802538");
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
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    if s.is_empty()
        || !s
            .bytes()
            .all(|b| b.is_ascii_digit() || b == b'A' || b == b'B')
    {
        return Err(E::Characters);
    }
    // Thirteen-character body plus a two-digit key.
    if s.len() != 15 {
        return Err(E::Length);
    }
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    let department = &s[5..7];
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if !is_digits(&s[..5])
        || !(is_digits(department) || department == "2A" || department == "2B")
        || !is_digits(&s[7..])
    {
        return Err(E::Structure);
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    let body = s[..13].replace("2A", "19").replace("2B", "18");
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    if u64::from(97 - modulo(&body, 97)) == number(&s[13..]) {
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

/// The decimal value of an all-digit string; long input saturates.
fn number(s: &str) -> u64 {
    s.bytes().fold(0u64, |n, b| {
        n.saturating_mul(10)
            .saturating_add(u64::from(b.wrapping_sub(b'0')))
    })
}

/// `digits` (an all-digit string) modulo `n`, digit by digit, so a long number needs no big integers.
fn modulo(digits: &str, n: u32) -> u32 {
    digits
        .bytes()
        .fold(0, |r, b| (r * 10 + u32::from(b.wrapping_sub(b'0'))) % n)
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
        assert_eq!(validate("2 55 08 14 168 025 38"), Ok(()));
        assert!(is_valid("2 55 08 14 168 025 38"));
        let id = FranceNumeroDIdentificationAuRepertoire::parse("2 55 08 14 168 025 38").unwrap();
        assert_eq!(id.as_str(), compact("2 55 08 14 168 025 38"));
        assert_eq!(id.as_str(), "255081416802538");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            FranceNumeroDIdentificationAuRepertoire::try_from("2 55 08 14 168 025 38"),
            Ok(id.clone())
        );
        assert_eq!(
            "2 55 08 14 168 025 38".parse::<FranceNumeroDIdentificationAuRepertoire>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("2 55 08 14 168 025 38"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("2 55 08 14 168 025 38"), Ok(()));
        assert_eq!(validate("185072C12345600"), Err(E::Characters));
        assert_eq!(validate("1850775123456"), Err(E::Length));
        assert_eq!(validate("1850775123456x1"), Err(E::Characters));
        assert_eq!(validate("A55081416802538"), Err(E::Structure));
        assert_eq!(validate("055081416802538"), Err(E::Checksum));
        assert_eq!(validate("§ 55 08 14 168 025 38"), Err(E::Characters));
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
        let example: Vec<char> = "2 55 08 14 168 025 38".chars().collect();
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
        let error = validate("§ 55 08 14 168 025 38").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("2 55 08 14 168 025 38", Ok(())),
        ("185072C12345600", Err(Error::Characters)),
        ("1850775123456", Err(Error::Length)),
        ("1850775123456x1", Err(Error::Characters)),
        ("A55081416802538", Err(Error::Structure)),
        ("055081416802538", Err(Error::Checksum)),
        ("§ 55 08 14 168 025 38", Err(Error::Characters)),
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
        assert_eq!(validate("A55081416802538"), Err(E::Structure));
        assert_eq!(validate("055081416802538"), Err(E::Checksum));
    }
}
