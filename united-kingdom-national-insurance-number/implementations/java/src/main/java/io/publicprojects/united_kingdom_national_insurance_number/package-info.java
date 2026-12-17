/**
 * Validate the National Insurance Number (NINO) of United Kingdom (National Insurance Number (NINO)).
 *
 * <p>Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A.
 * The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O
 * is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO,
 * CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.
 *
 * <p>Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the
 * rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes
 * BG, GB, KN, NK, NT, TN and ZZ, which are never issued.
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
 * <p>This package is the Java twin of the Rust crate {@code united-kingdom-national-insurance-number}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.united_kingdom_national_insurance_number;
