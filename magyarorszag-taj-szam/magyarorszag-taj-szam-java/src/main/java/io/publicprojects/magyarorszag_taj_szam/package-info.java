/**
 * Validate the Social Security Identification Sign (TAJ) of Hungary (Társadalombiztosítási Azonosító Jel (TAJ)).
 *
 * <p>Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial
 * number; the ninth is a check digit computed by multiplying the first eight digits by alternating
 * weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to
 * Hungary, distinct from Luhn.
 *
 * <p>Nine digits, the ninth the sum of the first eight times 3 and 7 alternately, modulo 10.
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
 * <p>This package is the Java twin of the Rust crate {@code magyarorszag-taj-szam}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.magyarorszag_taj_szam;
