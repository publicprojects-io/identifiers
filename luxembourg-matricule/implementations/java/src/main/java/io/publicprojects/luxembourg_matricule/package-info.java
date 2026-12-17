/**
 * Validate the National Identification Number (Matricule) of Luxembourg (Numéro d'Identification Nationale (Matricule)).
 *
 * <p>Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth
 * (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check
 * digit computed over the first eleven digits; the thirteenth digit is a second, independent check
 * digit computed with the Verhoeff algorithm over the first eleven digits.
 *
 * <p>Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the
 * first eleven digits, and a Verhoeff check digit over the same eleven digits.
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
 * <p>This package is the Java twin of the Rust crate {@code luxembourg-matricule}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.luxembourg_matricule;
