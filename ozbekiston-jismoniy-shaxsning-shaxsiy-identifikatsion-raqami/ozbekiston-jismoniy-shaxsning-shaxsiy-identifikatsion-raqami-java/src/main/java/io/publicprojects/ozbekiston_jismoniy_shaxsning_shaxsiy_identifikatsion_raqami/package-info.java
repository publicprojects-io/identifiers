/**
 * Validate the Personal Identification Number of an Individual (PINFL) of Uzbekistan (Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR)).
 *
 * <p>Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit
 * from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing
 * district, a three-digit sequence and a final check digit. The check-digit formula is not
 * published, so check the length, the digits and the first digit's range.
 *
 * <p>Fourteen digits: a first digit from 1 to 6 for sex and century of birth, then the date of birth,
 * the issuing district, a sequence and a check digit. The check-digit formula is not published, so
 * the length, the digits and the first digit's range are checked.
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
 * <p>This package is the Java twin of the Rust crate {@code ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami;
