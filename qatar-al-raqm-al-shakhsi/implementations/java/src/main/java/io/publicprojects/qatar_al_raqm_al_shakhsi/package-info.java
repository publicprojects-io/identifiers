/**
 * Validate the Qatar ID Number (QID) of Qatar (الرقم الشخصي (al-Raqm al-Shakhṣī)).
 *
 * <p>Eleven digits issued by the Ministry of Interior: a century digit (2 for the 1900s, 3 for the
 * 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial.
 * No check digit is published.
 *
 * <p>Eleven digits, the Qatar ID (QID) personal number: a century digit (2 for the 1900s, 3 for the
 * 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial.
 * No check digit is published.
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
 * <p>This package is the Java twin of the Rust crate {@code qatar-al-raqm-al-shakhsi}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.qatar_al_raqm_al_shakhsi;
