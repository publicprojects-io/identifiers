<?php

declare(strict_types=1);

namespace PublicProjects\BharatPermanentAccountNumber\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\BharatPermanentAccountNumber\ErrorKind;
use PublicProjects\BharatPermanentAccountNumber\IdentifierException;
use PublicProjects\BharatPermanentAccountNumber\BharatPermanentAccountNumber;

final class BharatPermanentAccountNumberTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['ABCPE1234F', null],
            ['ABCPE1234', ErrorKind::Length],
            ['ABCPE12345', ErrorKind::Structure],
            ['ABCXE1234F', ErrorKind::Structure],
            ['ABCPE0000F', ErrorKind::Structure],
            ['ABCCE1234F', null],
            ['§BCPE1234F', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, BharatPermanentAccountNumber::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('ABCPE1234F', null);
        self::assertTrue(BharatPermanentAccountNumber::isValid('ABCPE1234F'));
        $id = BharatPermanentAccountNumber::parse('ABCPE1234F');
        self::assertSame(BharatPermanentAccountNumber::compact('ABCPE1234F'), $id->value());
        self::assertSame('ABCPE1234F', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = BharatPermanentAccountNumber::tryParse('ABCPE1234F');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(BharatPermanentAccountNumber::parse(BharatPermanentAccountNumber::compact('ABCPE1234F'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"ABCPE1234F"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, BharatPermanentAccountNumber::isValid($value));
        if ($expected === null) {
            self::assertSame(BharatPermanentAccountNumber::compact($value), BharatPermanentAccountNumber::parse($value)->value());
        } else {
            try {
                BharatPermanentAccountNumber::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(BharatPermanentAccountNumber::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = BharatPermanentAccountNumber::compact($value);
        self::assertSame($once, BharatPermanentAccountNumber::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', 'ABCPE1234F', -1, PREG_SPLIT_NO_EMPTY);
        self::assertIsArray($chars);
        $n = count($chars);
        $values = [];
        for ($i = 0; $i < $n; $i++) {
            foreach (['é', '€', '𝟘', "\0", 'a', 'Z', '-', ' '] as $replacement) {
                $copy = $chars;
                $copy[$i] = $replacement;
                $values[] = implode('', $copy);
            }
        }
        for ($i = 0; $i + 1 < $n; $i++) {
            foreach (['é', 'ß', 'Ñ', '𝟘'] as $replacement) {
                $values[] = implode('', array_slice($chars, 0, $i)) . $replacement . implode('', array_slice($chars, $i + 2));
            }
        }
        for ($k = 0; $k < 40; $k++) {
            foreach (['0', '9', 'A', 'é', '€', '§'] as $c) {
                $values[] = str_repeat($c, $k);
            }
        }
        // Invalid UTF-8 is a PHP string too.
        $values[] = "\xff\xfe";
        foreach ($values as $value) {
            $result = BharatPermanentAccountNumber::validate($value);
            self::assertSame($result === null, BharatPermanentAccountNumber::isValid($value));
            $once = BharatPermanentAccountNumber::compact($value);
            self::assertSame($once, BharatPermanentAccountNumber::compact($once));
            self::assertSame($result, BharatPermanentAccountNumber::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§BCPE1234F', ErrorKind::Characters);
        try {
            BharatPermanentAccountNumber::parse('§BCPE1234F');
            self::fail('parse accepted an invalid value');
        } catch (IdentifierException $e) {
            self::assertSame(ErrorKind::Characters, $e->kind());
            self::assertSame(ErrorKind::Characters->description(), $e->getMessage());
            self::assertStringNotContainsString('§', $e->getMessage());
        }
        self::assertSame('the check digit or check letter does not match', ErrorKind::Checksum->description());
        self::assertSame(
            [ErrorKind::Characters, ErrorKind::Length, ErrorKind::Checksum, ErrorKind::Date, ErrorKind::Structure],
            ErrorKind::cases(),
        );
        foreach (ErrorKind::cases() as $kind) {
            self::assertSame($kind->name, $kind->value);
        }
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    public function testCoversWorkedCases(): void
    {
        $this->expect('ABCPE1234', ErrorKind::Length);
        $this->expect('ABCPE12345', ErrorKind::Structure);
        $this->expect('ABCXE1234F', ErrorKind::Structure);
        $this->expect('ABCPE0000F', ErrorKind::Structure);
        $this->expect('ABCCE1234F', null);
    }
}
