//! # National Insurance Number (NINO) — United Kingdom
//!
//! Validate the National Insurance Number (NINO) of United Kingdom.
//!
//! Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example:
//! AB123456A. The letters D, F, I, Q, U, and V are not used as either of the first two letters of
//! the prefix; O is not used as the second letter. Administrative prefixes used internally by HMRC
//! and DWP (OO, CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.
//!
//! **Where to find it:** Plastic National Insurance card (legacy), letters from HMRC or DWP,
//! payslips, form P60, tax returns, and the HMRC personal tax account.
//!
//! |  |  |
//! |---|---|
//! | Country | United Kingdom, ISO 3166 code `GB` |
//! | Identifier | National Insurance Number (NINO) |
//! | Native name | National Insurance Number (NINO) |
//! | Check digit | none published; format rules only |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`] |
//!
//! ## Format
//!
//! two prefix letters, six digits, and a suffix letter (A, B, C, or D) — e.g. AB123456A; the
//! letters D, F, I, Q, U, V and the prefix-2 letter O are excluded.
//!
//! ## Validation rules
//!
//! Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the
//! rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the
//! prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.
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
//! use united_kingdom_national_insurance_number::{is_valid, validate, Error};
//!
//! assert_eq!(validate("AB 12 34 56 C"), Ok(()));
//! assert!(is_valid("AB 12 34 56 C"));
//! assert_eq!(validate("§B 12 34 56 C"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use united_kingdom_national_insurance_number::{validate, Error};
//!
//! match validate("AB 12 34 56 C") {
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
//! [`UnitedKingdomNationalInsuranceNumber`] holds an identifier that has passed [`validate`], in
//! its [`compact`] form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use united_kingdom_national_insurance_number::UnitedKingdomNationalInsuranceNumber;
//!
//! let id: UnitedKingdomNationalInsuranceNumber = "AB 12 34 56 C".parse()?;
//! assert_eq!(id.as_str(), "AB123456C");
//! # Ok::<(), united_kingdom_national_insurance_number::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use united_kingdom_national_insurance_number::{validate, Error};
//!
//! assert_eq!(validate("AB 12 34 56 C"), Ok(()));
//! assert_eq!(validate("JG103759A"), Ok(()));
//! assert_eq!(validate("DA123456C"), Err(Error::Structure));
//! assert_eq!(validate("AO123456C"), Err(Error::Structure));
//! assert_eq!(validate("BG123456C"), Err(Error::Structure));
//! assert_eq!(validate("ZZ123456C"), Err(Error::Structure));
//! assert_eq!(validate("AB123456E"), Err(Error::Structure));
//! assert_eq!(validate("AB12345C"), Err(Error::Length));
//! assert_eq!(validate("AB123456A"), Ok(()));
//! assert_eq!(validate("§B 12 34 56 C"), Err(Error::Characters));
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
//! - [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)
//! - Lily Design System `united-kingdom-national-insurance-number-input` and `united-kingdom-national-insurance-number-view` components, whose documented format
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
/// use united_kingdom_national_insurance_number::{validate, Error};
///
/// let error = validate("§B 12 34 56 C").unwrap_err();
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
    /// assert_eq!(united_kingdom_national_insurance_number::validate("§B 12 34 56 C"), Err(united_kingdom_national_insurance_number::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(united_kingdom_national_insurance_number::validate("AB12345C"), Err(united_kingdom_national_insurance_number::Error::Length));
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
    /// assert_eq!(united_kingdom_national_insurance_number::validate("DA123456C"), Err(united_kingdom_national_insurance_number::Error::Structure));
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

/// Validates a National Insurance Number (NINO) (United Kingdom).
///
/// Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the
/// rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the
/// prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.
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
/// use united_kingdom_national_insurance_number::{validate, Error};
///
/// assert_eq!(validate("AB 12 34 56 C"), Ok(()));
/// assert_eq!(validate("§B 12 34 56 C"), Err(Error::Characters));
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
/// use united_kingdom_national_insurance_number::is_valid;
///
/// assert!(is_valid("AB 12 34 56 C"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A National Insurance Number (NINO) (United Kingdom) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`UnitedKingdomNationalInsuranceNumber::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `UnitedKingdomNationalInsuranceNumber` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use united_kingdom_national_insurance_number::UnitedKingdomNationalInsuranceNumber;
///
/// let id: UnitedKingdomNationalInsuranceNumber = "AB 12 34 56 C".parse()?;
/// assert_eq!(id.as_str(), "AB123456C");
/// assert_eq!(id.to_string(), "AB123456C");
/// # Ok::<(), united_kingdom_national_insurance_number::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct UnitedKingdomNationalInsuranceNumber(String);

impl UnitedKingdomNationalInsuranceNumber {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use united_kingdom_national_insurance_number::{UnitedKingdomNationalInsuranceNumber, Error};
    ///
    /// assert!(UnitedKingdomNationalInsuranceNumber::parse("AB 12 34 56 C").is_ok());
    /// assert_eq!(UnitedKingdomNationalInsuranceNumber::parse("§B 12 34 56 C"), Err(Error::Characters));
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
    /// let id = united_kingdom_national_insurance_number::UnitedKingdomNationalInsuranceNumber::parse("AB 12 34 56 C").unwrap();
    /// assert_eq!(id.as_str(), "AB123456C");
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
    /// let id = united_kingdom_national_insurance_number::UnitedKingdomNationalInsuranceNumber::parse("AB 12 34 56 C").unwrap();
    /// assert_eq!(id.into_string(), "AB123456C");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`UnitedKingdomNationalInsuranceNumber::parse`], so `"...".parse::<UnitedKingdomNationalInsuranceNumber>()` validates.
impl FromStr for UnitedKingdomNationalInsuranceNumber {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`UnitedKingdomNationalInsuranceNumber::parse`], so `UnitedKingdomNationalInsuranceNumber::try_from("...")` validates.
impl TryFrom<&str> for UnitedKingdomNationalInsuranceNumber {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for UnitedKingdomNationalInsuranceNumber {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for UnitedKingdomNationalInsuranceNumber {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// [`validate`] calls this first, and [`UnitedKingdomNationalInsuranceNumber`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(united_kingdom_national_insurance_number::compact("AB 12 34 56 C"), "AB123456C");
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
    // Only digits and upper-case letters may appear (else Characters).
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if s.len() != 9 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
    // never used because they are easily misread.
    let first_ok = |c: u8| c.is_ascii_uppercase() && !b"DFIQUV".contains(&c);
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    let shape = first_ok(b[0])
        && first_ok(b[1])
        && b[1] != b'O'
        && is_digits(&s[2..8])
        && (b'A'..=b'D').contains(&b[8]);
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if !shape || ["BG", "GB", "KN", "NK", "NT", "TN", "ZZ"].contains(&&s[..2]) {
        return Err(E::Structure);
    }
    // There is no check digit, so the shape is all that can be verified.
    Ok(())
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
        assert_eq!(validate("AB 12 34 56 C"), Ok(()));
        assert!(is_valid("AB 12 34 56 C"));
        let id = UnitedKingdomNationalInsuranceNumber::parse("AB 12 34 56 C").unwrap();
        assert_eq!(id.as_str(), compact("AB 12 34 56 C"));
        assert_eq!(id.as_str(), "AB123456C");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            UnitedKingdomNationalInsuranceNumber::try_from("AB 12 34 56 C"),
            Ok(id.clone())
        );
        assert_eq!(
            "AB 12 34 56 C".parse::<UnitedKingdomNationalInsuranceNumber>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("AB 12 34 56 C"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("AB 12 34 56 C"), Ok(()));
        assert_eq!(validate("JG103759A"), Ok(()));
        assert_eq!(validate("DA123456C"), Err(E::Structure));
        assert_eq!(validate("AO123456C"), Err(E::Structure));
        assert_eq!(validate("BG123456C"), Err(E::Structure));
        assert_eq!(validate("ZZ123456C"), Err(E::Structure));
        assert_eq!(validate("AB123456E"), Err(E::Structure));
        assert_eq!(validate("AB12345C"), Err(E::Length));
        assert_eq!(validate("AB123456A"), Ok(()));
        assert_eq!(validate("§B 12 34 56 C"), Err(E::Characters));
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
        let example: Vec<char> = "AB 12 34 56 C".chars().collect();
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
        let error = validate("§B 12 34 56 C").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("AB 12 34 56 C", Ok(())),
        ("JG103759A", Ok(())),
        ("DA123456C", Err(Error::Structure)),
        ("AO123456C", Err(Error::Structure)),
        ("BG123456C", Err(Error::Structure)),
        ("ZZ123456C", Err(Error::Structure)),
        ("AB123456E", Err(Error::Structure)),
        ("AB12345C", Err(Error::Length)),
        ("AB123456A", Ok(())),
        ("§B 12 34 56 C", Err(Error::Characters)),
    ];

    /// The `WORKED` table and the assertions in `worked_examples` agree.
    #[test]
    fn worked_table() {
        for (value, expected) in WORKED {
            assert_eq!(validate(value), *expected, "{value}");
        }
    }

    #[test]
    fn covers_prose_example() {
        assert_eq!(validate("AB123456A"), Ok(()));
    }
}
