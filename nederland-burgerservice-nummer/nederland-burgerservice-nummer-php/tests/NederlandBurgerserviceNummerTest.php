<?php

declare(strict_types=1);

namespace PublicProjects\NederlandBurgerserviceNummer\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\NederlandBurgerserviceNummer\ErrorKind;
use PublicProjects\NederlandBurgerserviceNummer\IdentifierException;
use PublicProjects\NederlandBurgerserviceNummer\NederlandBurgerserviceNummer;

final class NederlandBurgerserviceNummerTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['111222333', null],
            ['111222334', ErrorKind::Checksum],
            ['000000000', ErrorKind::Checksum],
            ['11122233', ErrorKind::Length],
            ['11122233a', ErrorKind::Characters],
            ['§11222333', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, NederlandBurgerserviceNummer::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('111222333', null);
        self::assertTrue(NederlandBurgerserviceNummer::isValid('111222333'));
        $id = NederlandBurgerserviceNummer::parse('111222333');
        self::assertSame(NederlandBurgerserviceNummer::compact('111222333'), $id->value());
        self::assertSame('111222333', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = NederlandBurgerserviceNummer::tryParse('111222333');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(NederlandBurgerserviceNummer::parse(NederlandBurgerserviceNummer::compact('111222333'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"111222333"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, NederlandBurgerserviceNummer::isValid($value));
        if ($expected === null) {
            self::assertSame(NederlandBurgerserviceNummer::compact($value), NederlandBurgerserviceNummer::parse($value)->value());
        } else {
            try {
                NederlandBurgerserviceNummer::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(NederlandBurgerserviceNummer::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = NederlandBurgerserviceNummer::compact($value);
        self::assertSame($once, NederlandBurgerserviceNummer::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '111222333', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = NederlandBurgerserviceNummer::validate($value);
            self::assertSame($result === null, NederlandBurgerserviceNummer::isValid($value));
            $once = NederlandBurgerserviceNummer::compact($value);
            self::assertSame($once, NederlandBurgerserviceNummer::compact($once));
            self::assertSame($result, NederlandBurgerserviceNummer::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§11222333', ErrorKind::Characters);
        try {
            NederlandBurgerserviceNummer::parse('§11222333');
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

    public function testChecksElfproefAndRejectsAllZeros(): void
    {
        $this->expect('111222333', null);
        $this->expect('000000000', ErrorKind::Checksum);
        $this->expect('111222334', ErrorKind::Checksum);
    }
}
