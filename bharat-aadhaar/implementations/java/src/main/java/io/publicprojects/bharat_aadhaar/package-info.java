/**
 * Validate the Aadhaar of India (आधार (Aadhaar)).
 *
 * <p>Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed
 * with the Verhoeff algorithm, a checksum that (unlike a simple weighted sum) detects every
 * single-digit error and every adjacent-digit transposition. Issued by the Unique Identification
 * Authority of India (UIDAI); increasingly required to enrol in government health schemes such as
 * Ayushman Bharat.
 *
 * <p>Twelve digits, the first 2 to 9, the last a Verhoeff check digit.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code bharat-aadhaar}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.bharat_aadhaar;
