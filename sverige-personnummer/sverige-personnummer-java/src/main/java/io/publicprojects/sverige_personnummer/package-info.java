/**
 * Validate the Personal Identity Number of Sweden (Personnummer).
 *
 * <p>National identification number issued by Skatteverket since 1947, twelve digits CCYYMMDDZZZQ in
 * automated data (or ten digits when the century is implicit). CCYYMMDD is the date of birth, ZZZ
 * is the individual serial number whose third digit is odd for males and even for females, and Q is
 * a Luhn check digit.
 *
 * <p>Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit
 * form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that
 * marks someone aged 100 or more is a separator here.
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
 * <p>This package is the Java twin of the Rust crate {@code sverige-personnummer}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.sverige_personnummer;
