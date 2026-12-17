/**
 * Validate the Individual Healthcare Identifier (IHI) of Australia (Individual Healthcare Identifier (IHI)).
 *
 * <p>Unique 16-digit number assigned by the Healthcare Identifiers Service to each person receiving
 * healthcare in Australia, used to link records in My Health Record and other national digital
 * health services.
 *
 * <p>Sixteen digits beginning 800360 (the individual identifier prefix) and a Luhn check.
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
 * <p>This package is the Java twin of the Rust crate {@code australia-individual-healthcare-identifier}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.australia_individual_healthcare_identifier;
