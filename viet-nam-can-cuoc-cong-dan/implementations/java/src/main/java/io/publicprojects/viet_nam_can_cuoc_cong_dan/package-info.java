/**
 * Validate the Citizen Identification Number (CCCD) of Viet Nam (Số căn cước công dân (CCCD)).
 *
 * <p>Twelve digits: a three-digit code for the province or country of registration, one digit for
 * gender and century of birth (0 male and 1 female for the 1900s, 2 male and 3 female for the
 * 2000s, and so on in pairs), the last two digits of the year of birth, and six random digits.
 * There is no published check digit.
 *
 * <p>Twelve digits: a three-digit province or country code, a sex-and-century digit, the last two
 * digits of the year of birth, and six random digits. No check digit is published.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code viet-nam-can-cuoc-cong-dan}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.viet_nam_can_cuoc_cong_dan;
