/**
 * Validate the Swiss Social Security Number (AHV/AVS Number) of Switzerland (AHV-Nummer / Numéro AVS).
 *
 * <p>Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It
 * is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the
 * twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV
 * card number on 1 July 2008. Used as the key for Switzerland's mandatory universal
 * health-insurance (Krankenversicherung/assurance-maladie) enrolment as well as pensions.
 *
 * <p>Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).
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
 * <p>This package is the Java twin of the Rust crate {@code schweiz-ahv-nummer}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.schweiz_ahv_nummer;
