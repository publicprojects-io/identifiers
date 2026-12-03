<?php

declare(strict_types=1);

namespace PublicProjects\UnitedKingdomNationalHealthServiceNumber\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\UnitedKingdomNationalHealthServiceNumber\ErrorKind;
use PublicProjects\UnitedKingdomNationalHealthServiceNumber\IdentifierException;
use PublicProjects\UnitedKingdomNationalHealthServiceNumber\UnitedKingdomNationalHealthServiceNumber;

final class UnitedKingdomNationalHealthServiceNumberTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['943 476 5919', null],
            ['9434765919', null],
            ['943 476 5900', null],
            ['999 999 9999', null],
            ['943 476 5918', ErrorKind::Checksum],
            ['943 476 5960', ErrorKind::Checksum],
            ['943 476 591', ErrorKind::Length],
            ['943 476 59190', ErrorKind::Length],
            ['943 476 591X', ErrorKind::Characters],
            ['', ErrorKind::Characters],
            ['9434765080', null],
            ['9434765030', ErrorKind::Checksum],
            ['9434765918', ErrorKind::Checksum],
            ['§43 476 5919', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, UnitedKingdomNationalHealthServiceNumber::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('943 476 5919', null);
        self::assertTrue(UnitedKingdomNationalHealthServiceNumber::isValid('943 476 5919'));
        $id = UnitedKingdomNationalHealthServiceNumber::parse('943 476 5919');
        self::assertSame(UnitedKingdomNationalHealthServiceNumber::compact('943 476 5919'), $id->value());
        self::assertSame('9434765919', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = UnitedKingdomNationalHealthServiceNumber::tryParse('943 476 5919');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(UnitedKingdomNationalHealthServiceNumber::parse(UnitedKingdomNationalHealthServiceNumber::compact('943 476 5919'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"9434765919"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, UnitedKingdomNationalHealthServiceNumber::isValid($value));
        if ($expected === null) {
            self::assertSame(UnitedKingdomNationalHealthServiceNumber::compact($value), UnitedKingdomNationalHealthServiceNumber::parse($value)->value());
        } else {
            try {
                UnitedKingdomNationalHealthServiceNumber::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(UnitedKingdomNationalHealthServiceNumber::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = UnitedKingdomNationalHealthServiceNumber::compact($value);
        self::assertSame($once, UnitedKingdomNationalHealthServiceNumber::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '943 476 5919', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = UnitedKingdomNationalHealthServiceNumber::validate($value);
            self::assertSame($result === null, UnitedKingdomNationalHealthServiceNumber::isValid($value));
            $once = UnitedKingdomNationalHealthServiceNumber::compact($value);
            self::assertSame($once, UnitedKingdomNationalHealthServiceNumber::compact($once));
            self::assertSame($result, UnitedKingdomNationalHealthServiceNumber::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§43 476 5919', ErrorKind::Characters);
        try {
            UnitedKingdomNationalHealthServiceNumber::parse('§43 476 5919');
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

    public function testChecksModulus11AndUnissuedTen(): void
    {
        $this->expect('9434765080', null);
        $this->expect('9434765030', ErrorKind::Checksum);
        $this->expect('9434765918', ErrorKind::Checksum);
    }
}
