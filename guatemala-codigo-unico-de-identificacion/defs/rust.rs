// ==== guatemala-codigo-unico-de-identificacion
// EXAMPLE: "2643 13860 0101"
/// Thirteen digits: eight assigned in sequence, a check digit, a two-digit department (01 to
/// 22) and a two-digit municipality within it. RENAP does not publish the check-digit formula,
/// so the department and the municipality are checked, not the check digit.
fn validate_compact(s: &str) -> Result<(), E> {
    // Number of municipalities in each of the 22 departments, indexed by department code
    // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    const MUNICIPALITIES: [u32; 22] = [17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17];
    // Digits only (else Characters), thirteen of them (else Length).
    check_digits(s, &[13])?;
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    let department = field(&s[9..11]);
    let municipality = field(&s[11..13]);
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    let Some(&count) = usize::try_from(department).ok().and_then(|d| d.checked_sub(1)).and_then(|i| MUNICIPALITIES.get(i)) else {
        return Err(E::Structure);
    };
    // The municipality must be 01 up to that department's count, else Structure.
    if (1..=count).contains(&municipality) { Ok(()) } else { Err(E::Structure) }
}
// TESTS
#[test]
fn checks_department_and_municipality() {
    // Department 23 does not exist.
    assert_eq!(validate("2643138602301"), Err(E::Structure));
    // Department 01 has only 17 municipalities, so 18 is out of range.
    assert_eq!(validate("2643138600118"), Err(E::Structure));
    // Municipality 17, the last one in department 01, is accepted.
    assert_eq!(validate("2643138600117"), Ok(()));
}

#[test]
fn covers_worked_cases() {
    assert_eq!(validate("264313860010"), Err(E::Length));
}
