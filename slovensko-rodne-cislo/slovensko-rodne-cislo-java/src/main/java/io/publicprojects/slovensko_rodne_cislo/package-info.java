/**
 * Validate the Birth Number / Personal Number of Slovakia (Rodné číslo (RČ)).
 *
 * <p>Ten-digit code in the form YYMMDDCCCX: the first six digits are the date of birth (with month
 * offset of +50 for women, so MM is 01–12 for men and 51–62 for women), CCC is a serial number
 * distinguishing persons born on the same date, and X is a check digit such that the entire number
 * is divisible by 11.
 *
 * <p>YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number
 * divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985).
 * The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
 *   <li>{@link ErrorKind#DATE}: the embedded date of birth is not a real calendar date.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code slovensko-rodne-cislo}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.slovensko_rodne_cislo;
