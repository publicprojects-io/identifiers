<?php

declare(strict_types=1);

namespace PublicProjects\UnitedStatesSocialSecurityNumber\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\UnitedStatesSocialSecurityNumber\ErrorKind;
use PublicProjects\UnitedStatesSocialSecurityNumber\IdentifierException;
use PublicProjects\UnitedStatesSocialSecurityNumber\UnitedStatesSocialSecurityNumber;

final class UnitedStatesSocialSecurityNumberTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['123-45-6789', null],
            ['899-99-9999', null],
            ['000-12-3456', ErrorKind::Structure],
            ['666-12-3456', ErrorKind::Structure],
            ['900-12-3456', ErrorKind::Structure],
            ['123-00-6789', ErrorKind::Structure],
            ['123-45-0000', ErrorKind::Structure],
            ['123-45-678', ErrorKind::Length],
            ['123-45-678x', ErrorKind::Characters],
            ['000-45-6789', ErrorKind::Structure],
            ['666-45-6789', ErrorKind::Structure],
            ['900-45-6789', ErrorKind::Structure],
            ['§23-45-6789', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, UnitedStatesSocialSecurityNumber::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('123-45-6789', null);
        self::assertTrue(UnitedStatesSocialSecurityNumber::isValid('123-45-6789'));
        $id = UnitedStatesSocialSecurityNumber::parse('123-45-6789');
        self::assertSame(UnitedStatesSocialSecurityNumber::compact('123-45-6789'), $id->value());
        self::assertSame('123456789', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = UnitedStatesSocialSecurityNumber::tryParse('123-45-6789');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(UnitedStatesSocialSecurityNumber::parse(UnitedStatesSocialSecurityNumber::compact('123-45-6789'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"123456789"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, UnitedStatesSocialSecurityNumber::isValid($value));
        if ($expected === null) {
            self::assertSame(UnitedStatesSocialSecurityNumber::compact($value), UnitedStatesSocialSecurityNumber::parse($value)->value());
        } else {
            try {
                UnitedStatesSocialSecurityNumber::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(UnitedStatesSocialSecurityNumber::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = UnitedStatesSocialSecurityNumber::compact($value);
        self::assertSame($once, UnitedStatesSocialSecurityNumber::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '123-45-6789', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = UnitedStatesSocialSecurityNumber::validate($value);
            self::assertSame($result === null, UnitedStatesSocialSecurityNumber::isValid($value));
            $once = UnitedStatesSocialSecurityNumber::compact($value);
            self::assertSame($once, UnitedStatesSocialSecurityNumber::compact($once));
            self::assertSame($result, UnitedStatesSocialSecurityNumber::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§23-45-6789', ErrorKind::Characters);
        try {
            UnitedStatesSocialSecurityNumber::parse('§23-45-6789');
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

    public function testChecksExcludedAreaGroupAndSerial(): void
    {
        $this->expect('123-45-6789', null);
        $this->expect('000-45-6789', ErrorKind::Structure);
        $this->expect('666-45-6789', ErrorKind::Structure);
        $this->expect('900-45-6789', ErrorKind::Structure);
        $this->expect('123-00-6789', ErrorKind::Structure);
        $this->expect('123-45-0000', ErrorKind::Structure);
    }
}
