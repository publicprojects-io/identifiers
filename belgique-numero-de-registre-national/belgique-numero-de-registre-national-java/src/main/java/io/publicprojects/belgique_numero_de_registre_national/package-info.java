/**
 * Validate the National Register Number (NRN) of Belgium (Numéro de Registre National / Rijksregisternummer (NRN)).
 *
 * <p>Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial
 * ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.
 *
 * <p>Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check
 * equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in
 * 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for
 * an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never
 * issued.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#DATE}: the embedded date of birth is not a real calendar date.</li>
 *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code belgique-numero-de-registre-national}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.belgique_numero_de_registre_national;
