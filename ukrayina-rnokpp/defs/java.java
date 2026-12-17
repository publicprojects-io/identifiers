// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
private static ErrorKind validateCompact(String s) {
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    ErrorKind shape = checkDigits(s, 10);
    if (shape != null) {
        return shape;
    }
    // Java ints are signed, so the negative first weight needs no special type.
    int[] d = digitsOf(s);
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (the sum stops after nine weights).
    int sum = weightedSum(d, new int[] {-1, 5, 7, 9, 4, 6, 10, 5, 7});
    // A Euclidean remainder keeps the result in 0 to 10 even for a negative sum; then modulo 10
    // turns 10 into 0. The result must equal the tenth digit, else Checksum.
    return Math.floorMod(sum, 11) % 10 == d[9] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("300632185", ErrorKind.LENGTH);
    expect("0006321856", ErrorKind.CHECKSUM);
}
