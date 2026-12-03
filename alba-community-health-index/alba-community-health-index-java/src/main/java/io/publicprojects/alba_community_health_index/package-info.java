/**
 * Validate the Community Health Index (CHI) Number of Scotland (Community Health Index (CHI) Number).
 *
 * <p>Ten-digit number identifying every patient registered with NHS Scotland; encodes the date of
 * birth (DDMMYY), two random digits, a sex digit (odd male, even female), and a Modulus-11 check
 * digit.
 *
 * <p>Ten digits: the date of birth as DDMMYY (the century is not encoded, so 29 February is always
 * allowed), two digits, a sex digit, and a Modulus-11 check digit over the first nine with weights
 * 10 down to 2, the same check as the NHS number; a check of 10 is never issued.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#DATE}: the embedded date of birth is not a real calendar date.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code alba-community-health-index}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.alba_community_health_index;
