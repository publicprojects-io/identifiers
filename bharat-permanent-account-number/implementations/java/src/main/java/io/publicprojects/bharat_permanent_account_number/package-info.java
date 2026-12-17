/**
 * Validate the Permanent Account Number (PAN) of India (Permanent Account Number (PAN)).
 *
 * <p>Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter
 * for the holder's status (P for an individual), the first letter of the surname or name, a
 * four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.
 *
 * <p>Ten characters, AAAAA9999A: a three-letter series, a letter for the holder's status (P
 * individual, C company, H Hindu undivided family, F firm, A association of persons, T trust, B
 * body of individuals, L local authority, J artificial juridical person, G government), the first
 * letter of the surname or name, a serial from 0001 to 9999 and a check letter whose algorithm is
 * not published.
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
 * <p>This package is the Java twin of the Rust crate {@code bharat-permanent-account-number}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.bharat_permanent_account_number;
