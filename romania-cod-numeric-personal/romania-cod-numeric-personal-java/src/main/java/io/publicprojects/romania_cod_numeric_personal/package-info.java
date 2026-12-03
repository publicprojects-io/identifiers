/**
 * Validate the Personal Numerical Code (CNP) of Romania (Cod Numeric Personal (CNP)).
 *
 * <p>Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male
 * 1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident,
 * 9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for
 * non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a
 * check digit computed by weighted multiplication with the constant 279146358279 modulo 11
 * (remainder 10 maps to 1).
 *
 * <p>Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52) and
 * a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A resident's
 * century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the 2000s); a
 * foreign resident's (7, 8, 9) is not encoded.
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
 * <p>This package is the Java twin of the Rust crate {@code romania-cod-numeric-personal}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.romania_cod_numeric_personal;
