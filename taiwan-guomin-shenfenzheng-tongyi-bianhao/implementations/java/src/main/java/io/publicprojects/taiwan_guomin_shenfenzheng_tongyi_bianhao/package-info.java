/**
 * Validate the National Identification Card Number of Taiwan (國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào)).
 *
 * <p>One uppercase letter for the household-registration office, then nine digits. The first digit is
 * 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a
 * check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official
 * order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights
 * 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.
 *
 * <p>A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The
 * letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the
 * eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.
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
 * <p>This package is the Java twin of the Rust crate {@code taiwan-guomin-shenfenzheng-tongyi-bianhao}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.taiwan_guomin_shenfenzheng_tongyi_bianhao;
