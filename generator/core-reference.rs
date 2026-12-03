//! # National identifier core
//!
//! Shared building blocks for the national personal identifier crates in this workspace: the
//! [`IdentifierError`] every validator returns, separator stripping, and the check-digit and
//! calendar primitives several identifier schemes have in common.
//!
//! Every function here is pure: no I/O, no locale, no allocation beyond the returned value.
//!
//! The rules, shared by every identifier crate:
//!
//! - A validator takes the identifier as typed. Spaces, dots, dashes and slashes are separators
//!   and are ignored (some schemes ignore fewer, and say so).
//! - A string that breaks a rule is invalid data, so it is reported, never repaired: nothing is
//!   trimmed to length, padded, re-cased or guessed.
//! - Only algorithms that are published and checkable against a worked example are applied. A
//!   scheme with no published check digit gets its format rules only.
//!
//! ## Example
//!
//! ```
//! use national_identifier_core::{luhn_valid, verhoeff_valid, IdentifierError};
//!
//! assert!(luhn_valid("79927398713"));
//! assert!(verhoeff_valid("2363"));
//! assert_eq!(IdentifierError::Checksum.to_string(), "the check digit or check letter does not match");
//! ```
#![forbid(unsafe_code)]

use core::fmt;

/// Why an identifier failed validation: which rule it broke.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub enum IdentifierError {
    /// Characters that cannot appear in this identifier.
    Characters,
    /// The wrong number of characters.
    Length,
    /// The check digit or check letter does not match.
    Checksum,
    /// An embedded date of birth that is not a real calendar date.
    Date,
    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an
    /// impossible serial).
    Structure,
}

impl fmt::Display for IdentifierError {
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

impl std::error::Error for IdentifierError {}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
///
/// ```
/// assert_eq!(national_identifier_core::strip_separators("943 476-5919.x/y"), "9434765919xy");
/// ```
#[must_use]
pub fn strip_separators(value: &str) -> String {
    value
        .chars()
        .filter(|c| !matches!(c, ' ' | '.' | '-' | '/'))
        .collect()
}

/// True when `s` is non-empty and every character is an ASCII digit.
#[must_use]
pub fn is_digits(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit())
}

/// True when `s` is non-empty and every character is an ASCII upper-case letter.
#[must_use]
pub fn is_upper(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_uppercase())
}

/// True when `s` is non-empty and every character is an ASCII digit or upper-case letter.
#[must_use]
pub fn is_upper_alnum(s: &str) -> bool {
    !s.is_empty()
        && s
            .bytes()
            .all(|b| b.is_ascii_digit() || b.is_ascii_uppercase())
}

/// The first two rules of most identifiers: every character a digit (else
/// [`IdentifierError::Characters`]), and one of the allowed lengths (else
/// [`IdentifierError::Length`]).
///
/// # Errors
///
/// [`IdentifierError::Characters`] for an empty string or a non-digit, then
/// [`IdentifierError::Length`] for a length not in `lengths`.
///
/// ```
/// use national_identifier_core::{check_digits, IdentifierError};
/// assert_eq!(check_digits("123", &[3]), Ok(()));
/// assert_eq!(check_digits("12", &[3]), Err(IdentifierError::Length));
/// assert_eq!(check_digits("12a", &[3]), Err(IdentifierError::Characters));
/// ```
pub fn check_digits(s: &str, lengths: &[usize]) -> Result<(), IdentifierError> {
    if !is_digits(s) {
        return Err(IdentifierError::Characters);
    }
    if !lengths.contains(&s.len()) {
        return Err(IdentifierError::Length);
    }
    Ok(())
}

/// The value of each character of an all-digit string. Non-digits are not expected; callers
/// check with [`is_digits`] first.
#[must_use]
pub fn digits_of(s: &str) -> Vec<u32> {
    s.bytes().map(|b| u32::from(b.wrapping_sub(b'0'))).collect()
}

/// The decimal value of an all-digit string, which callers have checked with [`is_digits`].
/// Intended for short fields (a day, a month, a year, a serial); long input saturates.
#[must_use]
pub fn number(s: &str) -> u64 {
    s.bytes().fold(0u64, |n, b| {
        n.saturating_mul(10)
            .saturating_add(u64::from(b.wrapping_sub(b'0')))
    })
}

/// The decimal value of a short all-digit field as `u32` (a day, a month, a year).
#[must_use]
pub fn field(s: &str) -> u32 {
    u32::try_from(number(s)).unwrap_or(u32::MAX)
}

/// The sum of each digit times its weight, over as many digits as there are weights.
#[must_use]
pub fn weighted_sum(digits: &[u32], weights: &[u32]) -> u32 {
    digits.iter().zip(weights).map(|(d, w)| d * w).sum()
}

/// `digits` (an all-digit string) modulo `n`, digit by digit, so a long number needs no big
/// integers.
#[must_use]
pub fn modulo(digits: &str, n: u32) -> u32 {
    digits
        .bytes()
        .fold(0, |r, b| (r * 10 + u32::from(b.wrapping_sub(b'0'))) % n)
}

/// True when `digits` (the whole number, check digit last) passes the Luhn check
/// (ISO/IEC 7812-1).
#[must_use]
pub fn luhn_valid(digits: &str) -> bool {
    if !is_digits(digits) {
        return false;
    }
    let sum: u32 = digits
        .bytes()
        .rev()
        .enumerate()
        .map(|(i, b)| {
            let d = u32::from(b - b'0');
            if i % 2 == 1 {
                let doubled = d * 2;
                if doubled > 9 { doubled - 9 } else { doubled }
            } else {
                d
            }
        })
        .sum();
    sum % 10 == 0
}

const VERHOEFF_D: [[u8; 10]; 10] = [
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
    [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
    [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
    [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
    [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
    [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
    [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
    [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
    [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
];

const VERHOEFF_P: [[u8; 10]; 8] = [
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
    [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
    [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
    [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
    [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
    [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
    [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
];

/// True when `digits` (check digit last) passes the Verhoeff check.
#[must_use]
pub fn verhoeff_valid(digits: &str) -> bool {
    if !is_digits(digits) {
        return false;
    }
    let mut c = 0usize;
    for (i, b) in digits.bytes().rev().enumerate() {
        let d = usize::from(b - b'0');
        c = usize::from(VERHOEFF_D[c][usize::from(VERHOEFF_P[i % 8][d])]);
    }
    c == 0
}

/// True when `year` is a leap year in the proleptic Gregorian calendar.
#[must_use]
pub fn is_leap_year(year: u32) -> bool {
    (year.is_multiple_of(4) && !year.is_multiple_of(100)) || year.is_multiple_of(400)
}

/// True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
#[must_use]
pub fn is_calendar_date(year: u32, month: u32, day: u32) -> bool {
    if !(1..=12).contains(&month) || day < 1 {
        return false;
    }
    let last = match month {
        2 if is_leap_year(year) => 29,
        2 => 28,
        4 | 6 | 9 | 11 => 30,
        _ => 31,
    };
    day <= last
}

/// True when month (1 to 12) and day could be a real day in some year: February allows 29,
/// because the century of a two-digit year is not always known.
#[must_use]
pub fn is_month_day(month: u32, day: u32) -> bool {
    is_calendar_date(2000, month, day)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn strips_only_separators() {
        assert_eq!(strip_separators("943 476-5919.x/y"), "9434765919xy");
    }

    #[test]
    fn luhn() {
        assert!(luhn_valid("79927398713"));
        assert!(!luhn_valid("79927398710"));
        assert!(!luhn_valid(""));
        assert!(!luhn_valid("7992739871a"));
    }

    #[test]
    fn verhoeff() {
        assert!(verhoeff_valid("2363"));
        assert!(!verhoeff_valid("2364"));
        assert!(!verhoeff_valid(""));
    }

    #[test]
    fn dates() {
        assert!(is_calendar_date(2000, 2, 29));
        assert!(!is_calendar_date(1900, 2, 29));
        assert!(is_calendar_date(2024, 2, 29));
        assert!(!is_calendar_date(2023, 2, 29));
        assert!(!is_calendar_date(2023, 13, 1));
        assert!(!is_calendar_date(2023, 4, 31));
        assert!(!is_calendar_date(2023, 1, 0));
        assert!(is_month_day(2, 29));
        assert!(!is_month_day(2, 30));
    }

    #[test]
    fn arithmetic() {
        assert_eq!(weighted_sum(&[1, 2, 3], &[3, 2, 1]), 10);
        assert_eq!(modulo("1234567890123", 97), 1_234_567_890_123 % 97);
        assert_eq!(number("0042"), 42);
        assert_eq!(field("12"), 12);
        assert_eq!(digits_of("907"), vec![9, 0, 7]);
        assert!(is_digits("0123") && !is_digits("") && !is_digits("1a"));
        assert!(is_upper("AB") && !is_upper("Ab"));
        assert!(is_upper_alnum("A1") && !is_upper_alnum("a1"));
    }

    #[test]
    fn error_display() {
        assert_eq!(IdentifierError::Length.to_string(), "the wrong number of characters");
    }
}
