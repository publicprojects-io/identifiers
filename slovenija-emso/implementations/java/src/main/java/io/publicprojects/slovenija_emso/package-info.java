/**
 * Validate the Unique Master Citizen Number (EMŠO) of Slovenia (Enotna Matična Številka Občana (EMŠO)).
 *
 * <p>Thirteen digits in the form DDMMYYY-RR-GGGC: seven-digit date of birth (last three digits of the
 * year), a two-digit registry/republic code (50/59 for Slovenia after 18 February 1999, with 10–19
 * Bosnia and Herzegovina, 20–29 Montenegro, 30–39 Croatia, 40–49 Macedonia, 70–79 Serbia, 80–89
 * Autonomous Province of Vojvodina, 90–99 Kosovo for pre-1999 issuance), three digits combining sex
 * and serial number (000–499 male, 500–999 female), and a weighted Modulus-11 check digit defined
 * in Article 4 of the Regulation on the way of assigning the personal identification number.
 *
 * <p>Thirteen digits: DDMMYYY (a three-digit year, 2000 to 2099 below 100 and 1000 to 1999 above), a
 * two-digit region, a serial, and a check from weights 7 6 5 4 3 2 7 6 5 4 3 2 modulo 11 (11 minus
 * the remainder; 11 gives 0, and 10 is never issued).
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
 * <p>This package is the Java twin of the Rust crate {@code slovenija-emso}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.slovenija_emso;
