// ==== australia-individual-healthcare-identifier
private static function validateCompact(string $s): ?ErrorKind
{
    // An IHI is sixteen digits, in the same format as a card number.
    $e = self::checkDigits($s, [16]);
    if ($e !== null) {
        return $e;
    }
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if (!str_starts_with($s, '800360')) {
        return ErrorKind::Structure;
    }
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    return self::luhnValid($s) ? null : ErrorKind::Checksum;
}
// TESTS
public function testCoversWorkedCases(): void
{
    $this->expect('800360876543210', ErrorKind::Length);
    $this->expect('0003608765432109', ErrorKind::Structure);
    $this->expect('8003600765432109', ErrorKind::Checksum);
}
