<?php

declare(strict_types=1);

namespace PublicProjects\LuxembourgMatricule\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\LuxembourgMatricule\ErrorKind;
use PublicProjects\LuxembourgMatricule\IdentifierException;
use PublicProjects\LuxembourgMatricule\LuxembourgMatricule;

final class LuxembourgMatriculeTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['1893 1201 05732', null],
            ['1893120105742', ErrorKind::Checksum],
            ['1893120105733', ErrorKind::Checksum],
            ['1893130105732', ErrorKind::Date],
            ['189312010573', ErrorKind::Length],
            ['§893 1201 05732', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, LuxembourgMatricule::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('1893 1201 05732', null);
        self::assertTrue(LuxembourgMatricule::isValid('1893 1201 05732'));
        $id = LuxembourgMatricule::parse('1893 1201 05732');
        self::assertSame(LuxembourgMatricule::compact('1893 1201 05732'), $id->value());
        self::assertSame('1893120105732', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = LuxembourgMatricule::tryParse('1893 1201 05732');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(LuxembourgMatricule::parse(LuxembourgMatricule::compact('1893 1201 05732'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"1893120105732"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, LuxembourgMatricule::isValid($value));
        if ($expected === null) {
            self::assertSame(LuxembourgMatricule::compact($value), LuxembourgMatricule::parse($value)->value());
        } else {
            try {
                LuxembourgMatricule::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(LuxembourgMatricule::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = LuxembourgMatricule::compact($value);
        self::assertSame($once, LuxembourgMatricule::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '1893 1201 05732', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = LuxembourgMatricule::validate($value);
            self::assertSame($result === null, LuxembourgMatricule::isValid($value));
            $once = LuxembourgMatricule::compact($value);
            self::assertSame($once, LuxembourgMatricule::compact($once));
            self::assertSame($result, LuxembourgMatricule::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§893 1201 05732', ErrorKind::Characters);
        try {
            LuxembourgMatricule::parse('§893 1201 05732');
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

    public function testRejectsEachCheckDigit(): void
    {
        // The example with its Luhn digit (position 12) changed from 3 to 4.
        $this->expect('1893120105742', ErrorKind::Checksum);
        // The example with its Verhoeff digit (position 13) changed from 2 to 3.
        $this->expect('1893120105733', ErrorKind::Checksum);
        // Month 13 does not exist, so the date rule fires before either check digit.
        $this->expect('1893130105732', ErrorKind::Date);
    }

    public function testCoversWorkedCases(): void
    {
        $this->expect('189312010573', ErrorKind::Length);
    }
}
