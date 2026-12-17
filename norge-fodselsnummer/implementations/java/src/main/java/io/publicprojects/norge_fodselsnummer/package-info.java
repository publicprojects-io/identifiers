/**
 * Validate the Birth Number / 11-digit Personal ID of Norway (Fødselsnummer).
 *
 * <p>Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a
 * personal/serial number — odd for males, even for females. The final two digits are check digits
 * computed using a weighted Modulus-11.
 *
 * <p>Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights 3
 * 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be 10
 * is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the first
 * digit of the month. The century comes from the individual number and the year.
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
 * <p>This package is the Java twin of the Rust crate {@code norge-fodselsnummer}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.norge_fodselsnummer;
