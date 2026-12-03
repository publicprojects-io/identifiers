//! # Italian Fiscal Code (CF) — Italy
//!
//! Validate the Italian Fiscal Code (CF) of Italy (Codice Fiscale (CF)).
//!
//! Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3
//! letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40
//! for women), place of birth (4-character Belfiore code), and a final check letter. Example:
//! RSSMRA62B25E205I.
//!
//! **Where to find it:** Codice Fiscale paper card or Tessera Sanitaria (national health-service
//! card), which carries the fiscal code on a magnetic stripe.
//!
//! |  |  |
//! |---|---|
//! | Country | Italy (Italia), ISO 3166 code `IT` |
//! | Identifier | Italian Fiscal Code (CF) |
//! | Native name | Codice Fiscale (CF) |
//! | Check digit | yes, verified by this crate |
//! | Errors this crate can report | [`Error::Characters`], [`Error::Length`], [`Error::Structure`], [`Error::Date`], [`Error::Checksum`] |
//!
//! ## Format
//!
//! 16 alphanumeric characters: 3 from the surname, 3 from the given name, 5 encoding date of birth
//! and sex, 4 encoding place of birth, and 1 check character.
//!
//! ## Validation rules
//!
//! Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST),
//! the day (plus 40 for a woman), the place code, and a check letter from the odd and even position
//! tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read
//! back before the date is checked.
//!
//! The rules are tried in order and the first one broken is reported:
//!
//! - [`Error::Characters`]: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
//! - [`Error::Length`]: too few or too many characters once separators are removed.
//! - [`Error::Structure`]: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
//! - [`Error::Date`]: the embedded date of birth is not a real calendar date.
//! - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
//!
//! A string that breaks a rule is invalid data, so it is reported, never repaired: nothing is
//! trimmed to length, padded, re-cased or guessed. A value that passes is well formed; it does not
//! prove that the identifier was issued, or that it belongs to the person presenting it.
//!
//! ## Normalization
//!
//! The identifier as the validator reads it: separators removed (removes spaces only); nothing else
//! is touched. See [`compact`].
//!
//! ## Quick start
//!
//! ```
//! use italia_codice_fiscale::{is_valid, validate, Error};
//!
//! assert_eq!(validate("RSSMRA85T10A562S"), Ok(()));
//! assert!(is_valid("RSSMRA85T10A562S"));
//! assert_eq!(validate("§SSMRA85T10A562S"), Err(Error::Characters));
//! ```
//!
//! ## Handling errors
//!
//! Every [`Error`] variant names the rule that failed, so a form can say exactly what is wrong.
//!
//! ```
//! use italia_codice_fiscale::{validate, Error};
//!
//! match validate("RSSMRA85T10A562S") {
//!     Ok(()) => println!("valid"),
//!     Err(Error::Characters) => println!("characters: {error_text}", error_text = Error::Characters),
//!     Err(Error::Length) => println!("length: {error_text}", error_text = Error::Length),
//!     Err(Error::Structure) => println!("structure: {error_text}", error_text = Error::Structure),
//!     Err(Error::Date) => println!("date: {error_text}", error_text = Error::Date),
//!     Err(Error::Checksum) => println!("checksum: {error_text}", error_text = Error::Checksum),
//!     Err(other) => println!("invalid: {other}"),
//! }
//! ```
//!
//! ## Keeping a validated value
//!
//! [`ItaliaCodiceFiscale`] holds an identifier that has passed [`validate`], in its [`compact`]
//! form, so code that
//! receives one never needs to validate it again.
//!
//! ```
//! use italia_codice_fiscale::ItaliaCodiceFiscale;
//!
//! let id: ItaliaCodiceFiscale = "RSSMRA85T10A562S".parse()?;
//! assert_eq!(id.as_str(), "RSSMRA85T10A562S");
//! # Ok::<(), italia_codice_fiscale::Error>(())
//! ```
//!
//! ## Worked examples
//!
//! ```
//! use italia_codice_fiscale::{validate, Error};
//!
//! assert_eq!(validate("RSSMRA85T10A562S"), Ok(()));
//! assert_eq!(validate("RSSMRA85T10A562T"), Err(Error::Checksum));
//! assert_eq!(validate("RSSMRA85F10A562S"), Err(Error::Date));
//! assert_eq!(validate("RSSMRA85T32A562S"), Err(Error::Date));
//! assert_eq!(validate("1SSMRA85T10A562S"), Err(Error::Structure));
//! assert_eq!(validate("RSSMRA85T10A562"), Err(Error::Length));
//! assert_eq!(validate("rssmra85t10a562s"), Err(Error::Characters));
//! assert_eq!(validate("RSSMRA62B25E205I"), Ok(()));
//! assert_eq!(validate("RSSMRA62B25E205Y"), Err(Error::Checksum));
//! assert_eq!(validate("RSSMRA85T50A562W"), Ok(()));
//! assert_eq!(validate("RSSMRA85T10A56NH"), Ok(()));
//! assert_eq!(validate("RSSMRA85G10A562S"), Err(Error::Date));
//! assert_eq!(validate("RSSMRA85B70A562S"), Err(Error::Date));
//! assert_eq!(validate("RSSMRA85T101562S"), Err(Error::Structure));
//! assert_eq!(validate("§SSMRA85T10A562S"), Err(Error::Characters));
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
//! - [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)
//! - Lily Design System `italia-codice-fiscale-input` and `italia-codice-fiscale-view` components, whose documented format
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
/// use italia_codice_fiscale::{validate, Error};
///
/// let error = validate("§SSMRA85T10A562S").unwrap_err();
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
    /// assert_eq!(italia_codice_fiscale::validate("rssmra85t10a562s"), Err(italia_codice_fiscale::Error::Characters));
    /// ```
    Characters,

    /// The wrong number of characters. This crate reports it for too few or too many characters
    /// once separators are removed.
    ///
    /// ```
    /// assert_eq!(italia_codice_fiscale::validate("RSSMRA85T10A562"), Err(italia_codice_fiscale::Error::Length));
    /// ```
    Length,

    /// The check digit or check letter does not match. This crate reports it for the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    ///
    /// ```
    /// assert_eq!(italia_codice_fiscale::validate("RSSMRA85T10A562T"), Err(italia_codice_fiscale::Error::Checksum));
    /// ```
    Checksum,

    /// An embedded date of birth that is not a real calendar date. This crate reports it for the
    /// embedded date of birth is not a real calendar date.
    ///
    /// ```
    /// assert_eq!(italia_codice_fiscale::validate("RSSMRA85F10A562S"), Err(italia_codice_fiscale::Error::Date));
    /// ```
    Date,

    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). This crate reports it for a rule of the scheme is broken, such as an unassigned
    /// prefix, a reserved block, a region code that does not exist, or a serial that is never
    /// issued.
    ///
    /// ```
    /// assert_eq!(italia_codice_fiscale::validate("1SSMRA85T10A562S"), Err(italia_codice_fiscale::Error::Structure));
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

/// Validates a Italian Fiscal Code (CF) (Italy).
///
/// Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST),
/// the day (plus 40 for a woman), the place code, and a check letter from the odd and even position
/// tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read
/// back before the date is checked.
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
/// - [`Error::Checksum`]: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
///
/// # Examples
///
/// ```
/// use italia_codice_fiscale::{validate, Error};
///
/// assert_eq!(validate("RSSMRA85T10A562S"), Ok(()));
/// assert_eq!(validate("§SSMRA85T10A562S"), Err(Error::Characters));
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
/// use italia_codice_fiscale::is_valid;
///
/// assert!(is_valid("RSSMRA85T10A562S"));
/// assert!(!is_valid(""));
/// ```
#[must_use]
pub fn is_valid(value: &str) -> bool {
    validate(value).is_ok()
}

/// A Italian Fiscal Code (CF) (Italy) that has passed [`validate`], held in its
/// [`compact`] form.
///
/// The only ways to make one are [`ItaliaCodiceFiscale::parse`], [`str::parse`] and [`TryFrom<&str>`], and each
/// validates first, so holding a `ItaliaCodiceFiscale` proves the value is well formed. Equality, ordering
/// and hashing use the compact form, so two spellings of the same identifier compare equal.
///
/// # Examples
///
/// ```
/// use italia_codice_fiscale::ItaliaCodiceFiscale;
///
/// let id: ItaliaCodiceFiscale = "RSSMRA85T10A562S".parse()?;
/// assert_eq!(id.as_str(), "RSSMRA85T10A562S");
/// assert_eq!(id.to_string(), "RSSMRA85T10A562S");
/// # Ok::<(), italia_codice_fiscale::Error>(())
/// ```
#[derive(Debug, Clone, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct ItaliaCodiceFiscale(String);

impl ItaliaCodiceFiscale {
    /// Validates the identifier and keeps its [`compact`] form.
    ///
    /// # Errors
    ///
    /// The first rule the identifier breaks, as an [`Error`]; see [`validate`].
    ///
    /// # Examples
    ///
    /// ```
    /// use italia_codice_fiscale::{ItaliaCodiceFiscale, Error};
    ///
    /// assert!(ItaliaCodiceFiscale::parse("RSSMRA85T10A562S").is_ok());
    /// assert_eq!(ItaliaCodiceFiscale::parse("§SSMRA85T10A562S"), Err(Error::Characters));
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
    /// let id = italia_codice_fiscale::ItaliaCodiceFiscale::parse("RSSMRA85T10A562S").unwrap();
    /// assert_eq!(id.as_str(), "RSSMRA85T10A562S");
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
    /// let id = italia_codice_fiscale::ItaliaCodiceFiscale::parse("RSSMRA85T10A562S").unwrap();
    /// assert_eq!(id.into_string(), "RSSMRA85T10A562S");
    /// ```
    #[must_use]
    pub fn into_string(self) -> String {
        self.0
    }
}

/// Parses with [`ItaliaCodiceFiscale::parse`], so `"...".parse::<ItaliaCodiceFiscale>()` validates.
impl FromStr for ItaliaCodiceFiscale {
    type Err = Error;

    fn from_str(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Converts with [`ItaliaCodiceFiscale::parse`], so `ItaliaCodiceFiscale::try_from("...")` validates.
impl TryFrom<&str> for ItaliaCodiceFiscale {
    type Error = Error;

    fn try_from(value: &str) -> Result<Self, Error> {
        Self::parse(value)
    }
}

/// Writes the [`compact`] form, without separators.
impl fmt::Display for ItaliaCodiceFiscale {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.0)
    }
}

/// Borrows the [`compact`] form.
impl AsRef<str> for ItaliaCodiceFiscale {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

// ---------------------------------------------------------------------------------------------
// The validator. It receives the compact form and applies the scheme's rules in order,
// returning the first rule broken. Every slice it takes is preceded by a character or
// length check, so slicing never splits a multi-byte character and never panics.

fn validate_compact(s: &str) -> Result<(), E> {
    // Omocodia: when two people would get the same code, digits are replaced (from the right)
    // by these letters, L standing for 0, M for 1, ... V for 9.
    const OMOCODIA: &[u8] = b"LMNPQRSTUV";
    // Month letters: A January, B February, C March, D April, E May, H June, L July,
    // M August, P September, R October, S November, T December.
    const MONTHS: &[u8] = b"ABCDEHLMPRST";
    // Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
    // value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
    // letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
    // fixed by the decree that defines the code. Even positions use the plain value.
    const ODD: [u32; 26] = [
        1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24,
        23,
    ];
    // Only digits and upper-case letters may appear (else Characters).
    if !is_upper_alnum(s) {
        return Err(E::Characters);
    }
    // Always sixteen characters (else Length).
    if s.len() != 16 {
        return Err(E::Length);
    }
    let b = s.as_bytes();
    // A "numeric" position holds a digit or, after omocodia, its replacement letter.
    let numeric = |c: u8| c.is_ascii_digit() || OMOCODIA.contains(&c);
    // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
    // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
    // A letter where a number belongs, or vice versa, is a Structure error.
    let shape = b[..6].iter().all(u8::is_ascii_uppercase)
        && numeric(b[6])
        && numeric(b[7])
        && b[8].is_ascii_uppercase()
        && numeric(b[9])
        && numeric(b[10])
        && b[11].is_ascii_uppercase()
        && b[12..15].iter().all(|&c| numeric(c))
        && b[15].is_ascii_uppercase();
    if !shape {
        return Err(E::Structure);
    }
    // Read a numeric position back as its digit, undoing any omocodia replacement. The
    // position is always below 10, so the fallback to 0 is never used.
    let digit = |c: u8| match OMOCODIA.iter().position(|&o| o == c) {
        Some(i) => u32::try_from(i).unwrap_or(0),
        None => u32::from(c - b'0'),
    };
    // Position 9 must be one of the twelve month letters; any other letter is Date.
    let Some(month) = MONTHS.iter().position(|&m| m == b[8]) else {
        return Err(E::Date);
    };
    // Positions 10-11 are the day of birth.
    let mut day = digit(b[9]) * 10 + digit(b[10]);
    // Women have 40 added to the day (41-71); remove it to get the real day.
    if day > 40 {
        day -= 40;
    }
    // The year in positions 7-8 has no century, so the month (index + 1) and day only need
    // to exist in some year, 29 February included (else Date).
    if !is_month_day(u32::try_from(month).unwrap_or(0) + 1, day) {
        return Err(E::Date);
    }
    // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
    // through the ODD table and even positions (index 1, 3, ...) at their plain value. The
    // check is computed on the characters as written, omocodia letters included.
    let sum: u32 = b[..15]
        .iter()
        .enumerate()
        .map(|(i, &c)| {
            // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
            let value = if c.is_ascii_digit() {
                c - b'0'
            } else {
                c - b'A'
            };
            if i % 2 == 0 {
                ODD[usize::from(value)]
            } else {
                u32::from(value)
            }
        })
        .sum();
    // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
    if u32::from(b[15] - b'A') == sum % 26 {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}
/// The identifier as the validator reads it: separators removed (removes spaces only); nothing else
/// is touched.
///
/// [`validate`] calls this first, and [`ItaliaCodiceFiscale`] stores its result. It never fails and never
/// panics: validation, not normalization, decides whether the value is acceptable. Applying it
/// twice gives the same result as applying it once.
///
/// # Examples
///
/// ```
/// assert_eq!(italia_codice_fiscale::compact("RSSMRA85T10A562S"), "RSSMRA85T10A562S");
/// ```
#[must_use]
pub fn compact(value: &str) -> String {
    // Only spaces are removed; letters are not re-cased, so lower case is reported later.
    value.replace(' ', "")
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier crate carries its own copy of the helpers it uses, so the
// crates share no code and have no dependencies.

/// True when `s` is non-empty and every character is an ASCII digit or upper-case letter.
fn is_upper_alnum(s: &str) -> bool {
    !s.is_empty()
        && s.bytes()
            .all(|b| b.is_ascii_digit() || b.is_ascii_uppercase())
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

/// True when month and day could be a real day in some year: February allows 29, because the
/// century of a two-digit year is not always known.
fn is_month_day(month: u32, day: u32) -> bool {
    is_calendar_date(2000, month, day)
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
        assert_eq!(validate("RSSMRA85T10A562S"), Ok(()));
        assert!(is_valid("RSSMRA85T10A562S"));
        let id = ItaliaCodiceFiscale::parse("RSSMRA85T10A562S").unwrap();
        assert_eq!(id.as_str(), compact("RSSMRA85T10A562S"));
        assert_eq!(id.as_str(), "RSSMRA85T10A562S");
        assert_eq!(id.to_string(), id.as_ref());
        assert_eq!(
            ItaliaCodiceFiscale::try_from("RSSMRA85T10A562S"),
            Ok(id.clone())
        );
        assert_eq!(
            "RSSMRA85T10A562S".parse::<ItaliaCodiceFiscale>(),
            Ok(id.clone())
        );
        assert_eq!(id.into_string(), compact("RSSMRA85T10A562S"));
    }

    /// Every worked example in the spec gives the documented result.
    #[test]
    fn worked_examples() {
        assert_eq!(validate("RSSMRA85T10A562S"), Ok(()));
        assert_eq!(validate("RSSMRA85T10A562T"), Err(E::Checksum));
        assert_eq!(validate("RSSMRA85F10A562S"), Err(E::Date));
        assert_eq!(validate("RSSMRA85T32A562S"), Err(E::Date));
        assert_eq!(validate("1SSMRA85T10A562S"), Err(E::Structure));
        assert_eq!(validate("RSSMRA85T10A562"), Err(E::Length));
        assert_eq!(validate("rssmra85t10a562s"), Err(E::Characters));
        assert_eq!(validate("RSSMRA62B25E205I"), Ok(()));
        assert_eq!(validate("RSSMRA62B25E205Y"), Err(E::Checksum));
        assert_eq!(validate("RSSMRA85T50A562W"), Ok(()));
        assert_eq!(validate("RSSMRA85T10A56NH"), Ok(()));
        assert_eq!(validate("RSSMRA85G10A562S"), Err(E::Date));
        assert_eq!(validate("RSSMRA85B70A562S"), Err(E::Date));
        assert_eq!(validate("RSSMRA85T101562S"), Err(E::Structure));
        assert_eq!(validate("§SSMRA85T10A562S"), Err(E::Characters));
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
        let example: Vec<char> = "RSSMRA85T10A562S".chars().collect();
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
        let error = validate("§SSMRA85T10A562S").unwrap_err();
        assert_eq!(error, E::Characters);
        assert!(!error.to_string().contains('§'));
        assert_eq!(
            E::Checksum.to_string(),
            "the check digit or check letter does not match"
        );
    }

    /// The worked examples, shared by the tests above.
    const WORKED: &[(&str, Result<(), Error>)] = &[
        ("RSSMRA85T10A562S", Ok(())),
        ("RSSMRA85T10A562T", Err(Error::Checksum)),
        ("RSSMRA85F10A562S", Err(Error::Date)),
        ("RSSMRA85T32A562S", Err(Error::Date)),
        ("1SSMRA85T10A562S", Err(Error::Structure)),
        ("RSSMRA85T10A562", Err(Error::Length)),
        ("rssmra85t10a562s", Err(Error::Characters)),
        ("RSSMRA62B25E205I", Ok(())),
        ("RSSMRA62B25E205Y", Err(Error::Checksum)),
        ("RSSMRA85T50A562W", Ok(())),
        ("RSSMRA85T10A56NH", Ok(())),
        ("RSSMRA85G10A562S", Err(Error::Date)),
        ("RSSMRA85B70A562S", Err(Error::Date)),
        ("RSSMRA85T101562S", Err(Error::Structure)),
        ("§SSMRA85T10A562S", Err(Error::Characters)),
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
        assert_eq!(validate("RSSMRA62B25E205I"), Ok(()));
        assert_eq!(validate("RSSMRA62B25E205Y"), Err(E::Checksum));
    }

    #[test]
    fn checks_female_day_and_omocodia() {
        assert_eq!(validate("RSSMRA85T50A562W"), Ok(()));
        assert_eq!(validate("RSSMRA85T10A56NH"), Ok(()));
        assert_eq!(validate("RSSMRA85G10A562S"), Err(E::Date));
        assert_eq!(validate("RSSMRA85B70A562S"), Err(E::Date));
        assert_eq!(validate("RSSMRA85T101562S"), Err(E::Structure));
    }
}
