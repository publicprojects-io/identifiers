/**
 * Validate the South African Identity Number of South Africa (South African Identity Number).
 *
 * <p>Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four
 * encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0
 * citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern
 * cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.
 *
 * <p>Thirteen digits: YYMMDD, a four-digit sequence, a citizenship digit (0 or 1), a further digit,
 * and a Luhn check digit.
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
 * <p>This package is the Java twin of the Rust crate {@code south-africa-identity-number}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.south_africa_identity_number;
