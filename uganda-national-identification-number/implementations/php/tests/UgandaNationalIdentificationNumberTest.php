<?php

declare(strict_types=1);

namespace PublicProjects\UgandaNationalIdentificationNumber\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\UgandaNationalIdentificationNumber\ErrorKind;
use PublicProjects\UgandaNationalIdentificationNumber\IdentifierException;
use PublicProjects\UgandaNationalIdentificationNumber\UgandaNationalIdentificationNumber;

final class UgandaNationalIdentificationNumberTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['CM90123456ABCD', null],
            ['CM90123456ABC', ErrorKind::Length],
            ['C190123456ABCD', ErrorKind::Structure],
            ['CM9012345AABCD', ErrorKind::Structure],
            ['CF85012345678X', null],
            ['§M90123456ABCD', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, UgandaNationalIdentificationNumber::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('CM90123456ABCD', null);
        self::assertTrue(UgandaNationalIdentificationNumber::isValid('CM90123456ABCD'));
        $id = UgandaNationalIdentificationNumber::parse('CM90123456ABCD');
        self::assertSame(UgandaNationalIdentificationNumber::compact('CM90123456ABCD'), $id->value());
        self::assertSame('CM90123456ABCD', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = UgandaNationalIdentificationNumber::tryParse('CM90123456ABCD');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(UgandaNationalIdentificationNumber::parse(UgandaNationalIdentificationNumber::compact('CM90123456ABCD'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"CM90123456ABCD"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, UgandaNationalIdentificationNumber::isValid($value));
        if ($expected === null) {
            self::assertSame(UgandaNationalIdentificationNumber::compact($value), UgandaNationalIdentificationNumber::parse($value)->value());
        } else {
            try {
                UgandaNationalIdentificationNumber::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(UgandaNationalIdentificationNumber::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = UgandaNationalIdentificationNumber::compact($value);
        self::assertSame($once, UgandaNationalIdentificationNumber::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', 'CM90123456ABCD', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = UgandaNationalIdentificationNumber::validate($value);
            self::assertSame($result === null, UgandaNationalIdentificationNumber::isValid($value));
            $once = UgandaNationalIdentificationNumber::compact($value);
            self::assertSame($once, UgandaNationalIdentificationNumber::compact($once));
            self::assertSame($result, UgandaNationalIdentificationNumber::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§M90123456ABCD', ErrorKind::Characters);
        try {
            UgandaNationalIdentificationNumber::parse('§M90123456ABCD');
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
        $this->expect('CM90123456ABC', ErrorKind::Length);
        $this->expect('C190123456ABCD', ErrorKind::Structure);
        $this->expect('CM9012345AABCD', ErrorKind::Structure);
        $this->expect('CF85012345678X', null);
    }
}
