//! # Unique Identification Code (CUI) — Guatemala
//!
//! Validate the Unique Identification Code (CUI) of Guatemala (Código Único de Identificación
//! (CUI)).
//!
//! Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit,
//! then two for the department and two for the municipality of birth (RENAP). RENAP does not
//! publish the check-digit formula; open-source validators use weights 2 to 9 over the first eight
//! digits, modulo 11, but that is not confirmed by the registry.
//!
//! **Where to find it:** Printed on the front of the Documento Personal de Identificación (DPI)
//! issued by RENAP, and given at birth registration.
//!
//! |  |  |
//! |---|---|
//! | Country | Guatemala, ISO 3166 code `GT` |
//! | Identifier | Unique Identification Code (CUI) |
//! | Native name | Código Único de Identificación (CUI) |
//! | Check digit | none published; format rules only |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`] |
//!
//! ## Format
//!
//! Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit,
//! then two for the department and two for the municipality of birth (RENAP). RENAP does not
//! publish the check-digit formula; open-source validators use weights 2 to 9 over the first eight
//! digits, modulo 11, but that is not confirmed by the registry.
//!
//! ## Validation rules
//!
//! Thirteen digits: eight assigned in sequence, a check digit, a two-digit department (01 to 22)
//! and a two-digit municipality within it. RENAP does not publish the check-digit formula, so the
//! department and the municipality are checked, not the check digit.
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
//! use guatemala_codigo_unico_de_identificacion::{is_valid, validate, Error};
//!
//! assert_eq!(validate("2643 13860 0101"), Ok(()));
//! assert!(is_valid("2643 13860 0101"));
//! assert_eq!(validate("§643 13860 0101"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use guatemala_codigo_unico_de_identificacion::{validate, Error};
//!
//! match validate("2643 13860 0101") {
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
//! [`GuatemalaCodigoUnicoDeIdentificacion`] holds an identifier that has passed [`validate`], in
//! its [`compact`] form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use guatemala_codigo_unico_de_identificacion::GuatemalaCodigoUnicoDeIdentificacion;
//!
//! let id: GuatemalaCodigoUnicoDeIdentificacion = "2643 13860 0101".parse()?;
//! assert_eq!(id.as_str(), "2643138600101");
//! # Ok::<(), guatemala_codigo_unico_de_identificacion::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use guatemala_codigo_unico_de_identificacion::{validate, Error};
//!
//! assert_eq!(validate("2643 13860 0101"), Ok(()));
//! assert_eq!(validate("2643138602301"), Err(Error::Structure));
//! assert_eq!(validate("2643138600118"), Err(Error::Structure));
//! assert_eq!(validate("2643138600117"), Ok(()));
//! assert_eq!(validate("264313860010"), Err(Error::Length));
//! assert_eq!(validate("§643 13860 0101"), Err(Error::Characters));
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
//! - [RENAP: ¿Qué es el CUI?](https://www.renap.gob.gt/sites/default/files/boletines-publicaciones/inforenap_163_-_08042021_-_que_es_el_cui.pdf)
//! - Lily Design System `guatemala-codigo-unico-de-identificacion-input` and `guatemala-codigo-unico-de-identificacion-view` components, whose documented format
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
/// use guatemala_codigo_unico_de_identificacion::{validate, Error};
///
/// let error = validate("§643 13860 0101").unwrap_err();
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
    /// assert_eq!(guatemala_codigo_unico_de_identificacion::validate("§643 13860 0101"), Err(guatemala_codigo_unico_de_identificacion::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(guatemala_codigo_unico_de_identificacion::validate("264313860010"), Err(guatemala_codigo_unico_de_identificacion::Error::Length));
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
    /// assert_eq!(guatemala_codigo_unico_de_identificacion::validate("2643138602301"), Err(guatemala_codigo_unico_de_identificacion::Error::Structure));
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

/// Validates a Unique Identification Code (CUI) (Guatemala).
///
/// Thirteen digits: eight assigned in sequence, a check digit, a two-digit department (01 to 22)
/// and a two-digit municipality within it. RENAP does not publish the check-digit formula, so the
/// department and the municipality are checked, not the check digit.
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
/// use guatemala_codigo_unico_de_identificacion::{validate, Error};
///
/// assert_eq!(validate("2643 13860 0101"), Ok(()));
/// assert_eq!(validate("§643 13860 0101"), Err(Error::Characters));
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
/// use guatemala_codigo_unico_de_identificacion::is_valid;
///
/// assert!(is_valid("2643 13860 0101"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Unique Identification Code (CUI) (Guatemala) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`GuatemalaCodigoUnicoDeIdentificacion::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `GuatemalaCodigoUnicoDeIdentificacion` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use guatemala_codigo_unico_de_identificacion::GuatemalaCodigoUnicoDeIdentificacion;
///
/// let id: GuatemalaCodigoUnicoDeIdentificacion = "2643 13860 0101".parse()?;
/// assert_eq!(id.as_str(), "2643138600101");
/// assert_eq!(id.to_string(), "2643138600101");
/// # Ok::<(), guatemala_codigo_unico_de_identificacion::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct GuatemalaCodigoUnicoDeIdentificacion(String);

impl GuatemalaCodigoUnicoDeIdentificacion {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use guatemala_codigo_unico_de_identificacion::{GuatemalaCodigoUnicoDeIdentificacion, Error};
    ///
    /// assert!(GuatemalaCodigoUnicoDeIdentificacion::parse("2643 13860 0101").is_ok());
    /// assert_eq!(GuatemalaCodigoUnicoDeIdentificacion::parse("§643 13860 0101"), Err(Error::Characters));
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
    /// let id = guatemala_codigo_unico_de_identificacion::GuatemalaCodigoUnicoDeIdentificacion::parse("2643 13860 0101").unwrap();
    /// assert_eq!(id.as_str(), "2643138600101");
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
    /// let id = guatemala_codigo_unico_de_identificacion::GuatemalaCodigoUnicoDeIdentificacion::parse("2643 13860 0101").unwrap();
    /// assert_eq!(id.into_string(), "2643138600101");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`GuatemalaCodigoUnicoDeIdentificacion::parse`], so `"...".parse::<GuatemalaCodigoUnicoDeIdentificacion>()` validates.
impl FromStr for GuatemalaCodigoUnicoDeIdentificacion {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`GuatemalaCodigoUnicoDeIdentificacion::parse`], so `GuatemalaCodigoUnicoDeIdentificacion::try_from("...")` validates.
impl TryFrom<&str> for GuatemalaCodigoUnicoDeIdentificacion {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for GuatemalaCodigoUnicoDeIdentificacion {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for GuatemalaCodigoUnicoDeIdentificacion {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`GuatemalaCodigoUnicoDeIdentificacion`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(guatemala_codigo_unico_de_identificacion::compact("2643 13860 0101"), "2643138600101");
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
    // Number of municipalities in each of the 22 departments, indexed by department code
    // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    const MUNICIPALITIES: [u32; 22] = [
        17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17,
    ];
    // Digits only (else Characters), thirteen of them (else Length).
    check_digits(s, &[13])?;
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    let department = field(&s[9..11]);
    let municipality = field(&s[11..13]);
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    let Some(&count) = usize::try_from(department)
        .ok()
        .and_then(|d| d.checked_sub(1))
        .and_then(|i| MUNICIPALITIES.get(i))
    else {
        return Err(E::Structure);
    };
    // The municipality must be 01 up to that department's count, else Structure.
    if (1..=count).contains(&municipality) {
        Ok(())
    } else {
        Err(E::Structure)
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
        assert_eq!(validate("2643 13860 0101"), Ok(()));
        assert!(is_valid("2643 13860 0101"));
        let id = GuatemalaCodigoUnicoDeIdentificacion::parse("2643 13860 0101").unwrap();
        assert_eq!(id.as_str(), compact("2643 13860 0101"));
        assert_eq!(id.as_str(), "2643138600101");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            GuatemalaCodigoUnicoDeIdentificacion::try_from("2643 13860 0101"),
            Ok(id.clone())
        );
        assert_eq!(
            "2643 13860 0101".parse::<GuatemalaCodigoUnicoDeIdentificacion>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("2643 13860 0101"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("2643 13860 0101"), Ok(()));
        assert_eq!(validate("2643138602301"), Err(E::Structure));
        assert_eq!(validate("2643138600118"), Err(E::Structure));
        assert_eq!(validate("2643138600117"), Ok(()));
        assert_eq!(validate("264313860010"), Err(E::Length));
        assert_eq!(validate("§643 13860 0101"), Err(E::Characters));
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
        let example: Vec<char> = "2643 13860 0101".chars().collect();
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
        let error = validate("§643 13860 0101").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("2643 13860 0101", Ok(())),
        ("2643138602301", Err(Error::Structure)),
        ("2643138600118", Err(Error::Structure)),
        ("2643138600117", Ok(())),
        ("264313860010", Err(Error::Length)),
        ("§643 13860 0101", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn checks_department_and_municipality() {
        // Department 23 does not exist.
        assert_eq!(validate("2643138602301"), Err(E::Structure));
        // Department 01 has only 17 municipalities, so 18 is out of range.
        assert_eq!(validate("2643138600118"), Err(E::Structure));
        // Municipality 17, the last one in department 01, is accepted.
        assert_eq!(validate("2643138600117"), Ok(()));
    }

    #[test]
    fn covers_worked_cases() {
        assert_eq!(validate("264313860010"), Err(E::Length));
    }
}
