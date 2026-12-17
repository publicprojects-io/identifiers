/**
 * Validate the Social Security Number (SSN) of United States (Social Security Number (SSN)).
 *
 * <p>Nine-digit number in XXX-XX-XXXX format issued by the Social Security Administration since 1936
 * to track workers' earnings; randomised since 2011. Now a de facto national identifier in the
 * United States.
 *
 * <p>Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an area
 * of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.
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
 * <p>This package is the Java twin of the Rust crate {@code united-states-social-security-number}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.united_states_social_security_number;
