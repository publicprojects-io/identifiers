// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    if let e = checkDigits(s, 10) {
        return e
    }
    // Signed integers, because the first weight is negative (Swift's Int is already signed).
    let d = digitsOf(s)
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (only nine weights are given).
    let sum = weightedSum(d, [-1, 5, 7, 9, 4, 6, 10, 5, 7])
    // The Euclidean remainder keeps the result in 0 to 10 even for a negative sum; then modulo 10
    // turns 10 into 0. The result must equal the tenth digit, else Checksum.
    return ((sum % 11) + 11) % 11 % 10 == d[9] ? nil : .checksum
}
// TESTS
func testCoversWorkedCases() {
    expect("300632185", .length)
    expect("0006321856", .checksum)
}
