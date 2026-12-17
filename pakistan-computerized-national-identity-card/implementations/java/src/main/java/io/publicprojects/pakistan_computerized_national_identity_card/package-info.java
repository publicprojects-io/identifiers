/**
 * Validate the Computerized National Identity Card Number (CNIC) of Pakistan (قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number)).
 *
 * <p>Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division,
 * district and tehsil), a seven-digit family number, and a final digit that is odd for a male and
 * even for a female. There is no check digit.
 *
 * <p>Thirteen digits: a five-digit locality code (its first digit, the province, is 1 to 7), a
 * seven-digit family number, and a final digit that is odd for a male and even for a female. There
 * is no check digit.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code pakistan-computerized-national-identity-card}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.pakistan_computerized_national_identity_card;
