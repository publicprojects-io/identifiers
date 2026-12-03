/**
 * Validate the Population Identification Number (NIK) of Indonesia (Nomor Induk Kependudukan (NIK)).
 *
 * <p>Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province,
 * regency/city, and sub-district of first registration; the next six encode date of birth (with 40
 * added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four
 * digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published
 * check digit.
 *
 * <p>Sixteen digits: a region code (not 00 for the province), DDMMYY with 40 added to the day for a
 * woman, and a four-digit sequence. No published check digit, so the date is the only other rule.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#STRUCTURE}: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</li>
 *   <li>{@link ErrorKind#DATE}: the embedded date of birth is not a real calendar date.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code indonesia-nomor-induk-kependudukan}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.indonesia_nomor_induk_kependudukan;
