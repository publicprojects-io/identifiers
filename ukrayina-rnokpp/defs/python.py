# ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
def _validate_compact(s: str) -> ErrorKind | None:
    # The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    # 31 December 1899 (the birth date), but that is not checked here.
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # Python integers are signed, so the negative first weight needs no special type.
    d = _digits_of(s)
    # The first nine digits weighted -1 5 7 9 4 6 10 5 7 (the sum stops after nine weights).
    total = _weighted_sum(d, [-1, 5, 7, 9, 4, 6, 10, 5, 7])
    # Python % with a positive divisor keeps the remainder in 0 to 10 even for a negative sum
    # (as Rust rem_euclid does); then modulo 10 turns 10 into 0. The result must equal the
    # tenth digit, else Checksum.
    return None if total % 11 % 10 == d[9] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("300632185", ErrorKind.LENGTH)
    expect("0006321856", ErrorKind.CHECKSUM)
