// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
private static function validateCompact(string $s): ?ErrorKind
{
    // A VOEN is ten digits.
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    return in_array($s[9], ['1', '2'], true) ? null : ErrorKind::Structure;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('140005742', ErrorKind::Length);
    $this->expect('1400057423', ErrorKind::Structure);
    $this->expect('1525855852', null);
}
