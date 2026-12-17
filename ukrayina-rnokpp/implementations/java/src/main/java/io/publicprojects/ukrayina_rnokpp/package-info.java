/**
 * Validate the Taxpayer Registration Card Number (RNOKPP) of Ukraine (Реєстраційний номер облікової картки платника податків (РНОКПП)).
 *
 * <p>Ten digits. The first five encode date of birth as the number of days elapsed since 1 January
 * 1900; the next four are a registration sequence number, whose own last digit's parity encodes sex
 * (odd male, even female); the tenth digit is a check digit computed with a weighted-sum algorithm
 * over the first nine digits.
 *
 * <p>Ten digits, the tenth the first nine times -1 5 7 9 4 6 10 5 7 modulo 11, modulo 10.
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
 * <p>This package is the Java twin of the Rust crate {@code ukrayina-rnokpp}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.ukrayina_rnokpp;
