<?php

declare(strict_types=1);

namespace PublicProjects\PilipinasPhilhealthIdentificationNumber\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\PilipinasPhilhealthIdentificationNumber\ErrorKind;
use PublicProjects\PilipinasPhilhealthIdentificationNumber\IdentifierException;
use PublicProjects\PilipinasPhilhealthIdentificationNumber\PilipinasPhilhealthIdentificationNumber;

final class PilipinasPhilhealthIdentificationNumberTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['12-345678901-2', null],
            ['12345678901', ErrorKind::Length],
            ['§2-345678901-2', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, PilipinasPhilhealthIdentificationNumber::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('12-345678901-2', null);
        self::assertTrue(PilipinasPhilhealthIdentificationNumber::isValid('12-345678901-2'));
        $id = PilipinasPhilhealthIdentificationNumber::parse('12-345678901-2');
        self::assertSame(PilipinasPhilhealthIdentificationNumber::compact('12-345678901-2'), $id->value());
        self::assertSame('123456789012', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = PilipinasPhilhealthIdentificationNumber::tryParse('12-345678901-2');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(PilipinasPhilhealthIdentificationNumber::parse(PilipinasPhilhealthIdentificationNumber::compact('12-345678901-2'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"123456789012"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, PilipinasPhilhealthIdentificationNumber::isValid($value));
        if ($expected === null) {
            self::assertSame(PilipinasPhilhealthIdentificationNumber::compact($value), PilipinasPhilhealthIdentificationNumber::parse($value)->value());
        } else {
            try {
                PilipinasPhilhealthIdentificationNumber::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(PilipinasPhilhealthIdentificationNumber::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = PilipinasPhilhealthIdentificationNumber::compact($value);
        self::assertSame($once, PilipinasPhilhealthIdentificationNumber::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '12-345678901-2', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = PilipinasPhilhealthIdentificationNumber::validate($value);
            self::assertSame($result === null, PilipinasPhilhealthIdentificationNumber::isValid($value));
            $once = PilipinasPhilhealthIdentificationNumber::compact($value);
            self::assertSame($once, PilipinasPhilhealthIdentificationNumber::compact($once));
            self::assertSame($result, PilipinasPhilhealthIdentificationNumber::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§2-345678901-2', ErrorKind::Characters);
        try {
            PilipinasPhilhealthIdentificationNumber::parse('§2-345678901-2');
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
        $this->expect('12345678901', ErrorKind::Length);
    }
}
