/**
 * Validate the Israeli Identity Number of Israel (תעודת זהות (Teudat Zehut)).
 *
 * <p>Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check
 * digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has
 * its own two digits summed, and the total must be a multiple of 10. Every resident registers with
 * a Kupat Cholim (statutory health fund) against this number.
 *
 * <p>Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's digits
 * added, the total divisible by 10.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code yisrael-teudat-zehut}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.yisrael_teudat_zehut;
