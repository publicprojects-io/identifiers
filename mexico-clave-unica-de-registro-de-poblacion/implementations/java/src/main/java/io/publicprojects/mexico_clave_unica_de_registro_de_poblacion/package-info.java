/**
 * Validate the Unique Population Registry Code (CURP) of Mexico (Clave Única de Registro de Población (CURP)).
 *
 * <p>Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth:
 * first letter of the first surname plus its first internal vowel; first letter of the second
 * surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M
 * for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from
 * each of the first surname, second surname, and given name; then a disambiguating character and a
 * trailing check digit. Required to register with IMSS, ISSSTE, and other public health
 * institutions.
 *
 * <p>Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
 * consonant block, a disambiguating character, and a check digit from the position-weighted (18
 * down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
 *   <li>{@link ErrorKind#DATE}: the embedded date of birth is not a real calendar date.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code mexico-clave-unica-de-registro-de-poblacion}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.mexico_clave_unica_de_registro_de_poblacion;
