/**
 * Validate the Hong Kong Identity Card Number of Hong Kong (香港身份證號碼).
 *
 * <p>One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check
 * digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a
 * space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check
 * digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the
 * result is 10).
 *
 * <p>One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single
 * letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo
 * 11 (10 is A, 11 is 0).
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code hong-kong-identity-card}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.hong_kong_identity_card;
