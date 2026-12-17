// ==== guatemala-codigo-unico-de-identificacion
private static function validateCompact(string $s): ?ErrorKind
{
    // Number of municipalities in each of the 22 departments, indexed by department code
    // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    $municipalities = [17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17];
    // Digits only (else Characters), thirteen of them (else Length).
    $e = self::checkDigits($s, [13]);
    if ($e !== null) {
        return $e;
    }
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    $department = self::field(substr($s, 9, 2));
    $municipality = self::field(substr($s, 11, 2));
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    if ($department < 1 || $department > count($municipalities)) {
        return ErrorKind::Structure;
    }
    $count = $municipalities[$department - 1];
    // The municipality must be 01 up to that department's count, else Structure.
    return $municipality >= 1 && $municipality <= $count ? null : ErrorKind::Structure;
}
// TESTS
public function testChecksDepartmentAndMunicipality(): void
{
    // Department 23 does not exist.
    $this->expect('2643138602301', ErrorKind::Structure);
    // Department 01 has only 17 municipalities, so 18 is out of range.
    $this->expect('2643138600118', ErrorKind::Structure);
    // Municipality 17, the last one in department 01, is accepted.
    $this->expect('2643138600117', null);
}

public function testCoversWorkedCases(): void
{
    $this->expect('264313860010', ErrorKind::Length);
}
