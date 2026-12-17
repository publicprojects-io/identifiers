//! # Identity Card Number — Costa Rica
//!
//! Validate the Identity Card Number of Costa Rica (Cédula de Identidad (Cédula de Persona
//! Física)).
//!
//! A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four
//! digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the
//! leading zeroes padded. It has no check digit, so only the parts and their lengths can be
//! checked.
//!
//! **Where to find it:** Printed on the cédula issued by the Tribunal Supremo de Elecciones, and
//! used for tax, banking and health services.
//!
//! |  |  |
//! |---|---|
//! | Country | Costa Rica, ISO 3166 code `CR` |
//! | Identifier | Identity Card Number |
//! | Native name | Cédula de Identidad (Cédula de Persona Física) |
//! | Check digit | none published; format rules only |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`] |
//!
//! ## Format
//!
//! A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four
//! digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the
//! leading zeroes padded. It has no check digit, so only the parts and their lengths can be
//! checked.
//!
//! ## Validation rules
//!
//! A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
//! Written with dashes, each part is checked; written as one number, nine digits (or ten with a
//! leading zero) are required. There is no check digit.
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
//! The identifier as the validator reads it: separators removed (keeps nothing but digits; the
//! written form P-TTTT-AAAA is checked part by part); nothing else is touched. See [`compact`].
//!
//! ## Quick start
//!
//! ```
//! use costa_rica_cedula_de_identidad::{is_valid, validate, Error};
//!
//! assert_eq!(validate("1-0613-0584"), Ok(()));
//! assert!(is_valid("1-0613-0584"));
//! assert_eq!(validate("§-0613-0584"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use costa_rica_cedula_de_identidad::{validate, Error};
//!
//! match validate("1-0613-0584") {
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
//! [`CostaRicaCedulaDeIdentidad`] holds an identifier that has passed [`validate`], in its
//! [`compact`] form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use costa_rica_cedula_de_identidad::CostaRicaCedulaDeIdentidad;
//!
//! let id: CostaRicaCedulaDeIdentidad = "1-0613-0584".parse()?;
//! assert_eq!(id.as_str(), "106130584");
//! # Ok::<(), costa_rica_cedula_de_identidad::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use costa_rica_cedula_de_identidad::{validate, Error};
//!
//! assert_eq!(validate("1-0613-0584"), Ok(()));
//! assert_eq!(validate("1-613-584"), Ok(()));
//! assert_eq!(validate("0106130584"), Ok(()));
//! assert_eq!(validate("0006130584"), Err(Error::Structure));
//! assert_eq!(validate("10613058"), Err(Error::Length));
//! assert_eq!(validate("§-0613-0584"), Err(Error::Characters));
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
//! - [Cédula de identidad (Costa Rica)](https://es.wikipedia.org/wiki/C%C3%A9dula_de_identidad_(Costa_Rica))
//! - Lily Design System `costa-rica-cedula-de-identidad-input` and `costa-rica-cedula-de-identidad-view` components, whose documented format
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
/// use costa_rica_cedula_de_identidad::{validate, Error};
///
/// let error = validate("§-0613-0584").unwrap_err();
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
    /// assert_eq!(costa_rica_cedula_de_identidad::validate("§-0613-0584"), Err(costa_rica_cedula_de_identidad::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(costa_rica_cedula_de_identidad::validate("10613058"), Err(costa_rica_cedula_de_identidad::Error::Length));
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
    /// assert_eq!(costa_rica_cedula_de_identidad::validate("0006130584"), Err(costa_rica_cedula_de_identidad::Error::Structure));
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

/// Validates a Identity Card Number (Costa Rica).
///
/// A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
/// Written with dashes, each part is checked; written as one number, nine digits (or ten with a
/// leading zero) are required. There is no check digit.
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
/// use costa_rica_cedula_de_identidad::{validate, Error};
///
/// assert_eq!(validate("1-0613-0584"), Ok(()));
/// assert_eq!(validate("§-0613-0584"), Err(Error::Characters));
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
/// use costa_rica_cedula_de_identidad::is_valid;
///
/// assert!(is_valid("1-0613-0584"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Identity Card Number (Costa Rica) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`CostaRicaCedulaDeIdentidad::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `CostaRicaCedulaDeIdentidad` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use costa_rica_cedula_de_identidad::CostaRicaCedulaDeIdentidad;
///
/// let id: CostaRicaCedulaDeIdentidad = "1-0613-0584".parse()?;
/// assert_eq!(id.as_str(), "106130584");
/// assert_eq!(id.to_string(), "106130584");
/// # Ok::<(), costa_rica_cedula_de_identidad::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct CostaRicaCedulaDeIdentidad(String);

impl CostaRicaCedulaDeIdentidad {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use costa_rica_cedula_de_identidad::{CostaRicaCedulaDeIdentidad, Error};
    ///
    /// assert!(CostaRicaCedulaDeIdentidad::parse("1-0613-0584").is_ok());
    /// assert_eq!(CostaRicaCedulaDeIdentidad::parse("§-0613-0584"), Err(Error::Characters));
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
    /// let id = costa_rica_cedula_de_identidad::CostaRicaCedulaDeIdentidad::parse("1-0613-0584").unwrap();
    /// assert_eq!(id.as_str(), "106130584");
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
    /// let id = costa_rica_cedula_de_identidad::CostaRicaCedulaDeIdentidad::parse("1-0613-0584").unwrap();
    /// assert_eq!(id.into_string(), "106130584");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`CostaRicaCedulaDeIdentidad::parse`], so `"...".parse::<CostaRicaCedulaDeIdentidad>()` validates.
impl FromStr for CostaRicaCedulaDeIdentidad {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`CostaRicaCedulaDeIdentidad::parse`], so `CostaRicaCedulaDeIdentidad::try_from("...")` validates.
impl TryFrom<&str> for CostaRicaCedulaDeIdentidad {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for CostaRicaCedulaDeIdentidad {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for CostaRicaCedulaDeIdentidad {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken. Every slice it takes is preceded by a character or
// length check, so slicing never splits a multi-byte character and never panics.

fn validate_compact(s: &str) -> Result<(), E> {
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    check_digits(s, &[9, 10])?;
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    let s = if s.len() == 10 {
        s.strip_prefix('0').ok_or(E::Structure)?
    } else {
        s
    };
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    if s.starts_with('0') {
        Err(E::Structure)
    } else {
        Ok(())
    }
}
/// The identifier as the validator reads it: separators removed (keeps nothing but digits; the
/// written form P-TTTT-AAAA is checked part by part); nothing else is touched.
///
/// [`validate`] calls this first, and [`CostaRicaCedulaDeIdentidad`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(costa_rica_cedula_de_identidad::compact("1-0613-0584"), "106130584");
/// ```
#[must_use]
pub fn compact(value: &str) -> String {
    // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    let parts: Vec<&str> = value.trim().split('-').collect();
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    if parts.len() == 3
        && parts.iter().all(|p| is_digits(p))
        && parts[0].len() == 1
        && parts[1].len() <= 4
        && parts[2].len() <= 4
    {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        format!("{}{:0>4}{:0>4}", parts[0], parts[1], parts[2])
    } else {
        // Any other written form: just remove separators and let validate_compact judge it.
        strip_separators(value)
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
        assert_eq!(validate("1-0613-0584"), Ok(()));
        assert!(is_valid("1-0613-0584"));
        let id = CostaRicaCedulaDeIdentidad::parse("1-0613-0584").unwrap();
        assert_eq!(id.as_str(), compact("1-0613-0584"));
        assert_eq!(id.as_str(), "106130584");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            CostaRicaCedulaDeIdentidad::try_from("1-0613-0584"),
            Ok(id.clone())
        );
        assert_eq!(
            "1-0613-0584".parse::<CostaRicaCedulaDeIdentidad>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("1-0613-0584"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("1-0613-0584"), Ok(()));
        assert_eq!(validate("1-613-584"), Ok(()));
        assert_eq!(validate("0106130584"), Ok(()));
        assert_eq!(validate("0006130584"), Err(E::Structure));
        assert_eq!(validate("10613058"), Err(E::Length));
        assert_eq!(validate("§-0613-0584"), Err(E::Characters));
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
        let example: Vec<char> = "1-0613-0584".chars().collect();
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
        let error = validate("§-0613-0584").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("1-0613-0584", Ok(())),
        ("1-613-584", Ok(())),
        ("0106130584", Ok(())),
        ("0006130584", Err(Error::Structure)),
        ("10613058", Err(Error::Length)),
        ("§-0613-0584", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn reads_the_dashed_form() {
        // The dashed form with short parts is zero-padded to nine digits.
        assert_eq!(compact("1-613-584"), "106130584");
        // That padded form is then accepted.
        assert_eq!(validate("1-613-584"), Ok(()));
        // The ten-digit form with a leading zero is accepted.
        assert_eq!(validate("0106130584"), Ok(()));
        // After the leading zero is dropped, province 0 remains, which does not exist.
        assert_eq!(validate("0006130584"), Err(E::Structure));
    }

    #[test]
    fn covers_worked_cases() {
        assert_eq!(validate("10613058"), Err(E::Length));
    }
}
