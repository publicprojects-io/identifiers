/**
 * Validate the National Identification Number (NIN) of Uganda (National Identification Number (NIN)).
 *
 * <p>Fourteen characters issued by the National Identification and Registration Authority (NIRA): two
 * letters (such as CM or CF, citizen male or female), eight digits beginning with the last two
 * digits of the year of birth, and four letters or digits. No check algorithm is published.
 *
 * <p>Fourteen characters issued by the National Identification and Registration Authority: two letters
 * (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of
 * the year of birth, and four letters or digits. No check algorithm is published.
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
 * <p>This package is the Java twin of the Rust crate {@code uganda-national-identification-number}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.uganda_national_identification_number;
