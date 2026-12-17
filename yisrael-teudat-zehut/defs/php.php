// ==== yisrael-teudat-zehut
private static function validateCompact(string $s): ?ErrorKind
{
    // The full nine-digit form, including leading zeros, is required.
    $e = self::checkDigits($s, [9]);
    if ($e !== null) {
        return $e;
    }
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    $total = 0;
    foreach (self::digitsOf($s) as $i => $n) {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        $product = $n * ($i % 2 === 0 ? 1 : 2);
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        $total += $product > 9 ? $product - 9 : $product;
    }
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    return $total % 10 === 0 ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksNineDigitsAndLuhn(): void
{
    $this->expect('000000018', null);
    $this->expect('18', ErrorKind::Length);
    $this->expect('000000019', ErrorKind::Checksum);
}
