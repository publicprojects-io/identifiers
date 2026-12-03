/**
 * Validate the National Identification Number of Thailand (เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon)).
 *
 * <p>Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province
 * office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number;
 * digit 13 is a Modulus-11 check digit computed over the first twelve digits.
 *
 * <p>Thirteen digits, the last (11 minus the first twelve times 13 down to 2, modulo 11) modulo 10.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code prathet-thai-lek-prajam-tua-prachachon}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.prathet_thai_lek_prajam_tua_prachachon;
