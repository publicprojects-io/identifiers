/**
 * Validate the Identity Card Number of Costa Rica (Cédula de Identidad (Cédula de Persona Física)).
 *
 * <p>A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four
 * digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading
 * zeroes padded. It has no check digit, so only the parts and their lengths can be checked.
 *
 * <p>A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
 * Written with dashes, each part is checked; written as one number, nine digits (or ten with a
 * leading zero) are required. There is no check digit.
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
 * <p>This package is the Java twin of the Rust crate {@code costa-rica-cedula-de-identidad}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.costa_rica_cedula_de_identidad;
