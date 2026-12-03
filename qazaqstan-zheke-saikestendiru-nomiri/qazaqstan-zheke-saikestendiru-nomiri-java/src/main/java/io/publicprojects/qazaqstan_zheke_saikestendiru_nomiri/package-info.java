/**
 * Validate the Individual Identification Number (IIN) of Kazakhstan (Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı)).
 *
 * <p>Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and
 * a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11,
 * modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is
 * 10 again the number is not issued.
 *
 * <p>Twelve digits: YYMMDD, a century-and-sex digit 1 to 6 (1 and 2 the 1800s, 3 and 4 the 1900s, 5
 * and 6 the 2000s), four more digits, and a check: the first eleven digits times 1 to 11 modulo 11,
 * or when that is 10 times 3 to 11, 1, 2 modulo 11; a check of 10 again is never issued.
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
 * <p>This package is the Java twin of the Rust crate {@code qazaqstan-zheke-saikestendiru-nomiri}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.qazaqstan_zheke_saikestendiru_nomiri;
