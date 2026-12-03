/**
 * Validate the French Social Security Number (NIR) of France (Numéro d'Identification au Répertoire (NIR)).
 *
 * <p>Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire
 * National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female),
 * year and month of birth, INSEE département and commune of birth, and a serial number; commonly
 * called the French social security number.
 *
 * <p>Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
 * order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo
 * 97, with 2A read as 19 and 2B as 18.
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
 * <p>This package is the Java twin of the Rust crate {@code france-numero-d-identification-au-repertoire}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.france_numero_d_identification_au_repertoire;
