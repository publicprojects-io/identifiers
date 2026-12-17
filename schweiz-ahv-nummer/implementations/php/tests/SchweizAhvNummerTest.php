<?php

declare(strict_types=1);

namespace PublicProjects\SchweizAhvNummer\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\SchweizAhvNummer\ErrorKind;
use PublicProjects\SchweizAhvNummer\IdentifierException;
use PublicProjects\SchweizAhvNummer\SchweizAhvNummer;

final class SchweizAhvNummerTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['756.9217.0769.85', null],
            ['756.9217.0769.84', ErrorKind::Checksum],
            ['757.9217.0769.85', ErrorKind::Structure],
            ['756.9217.0769.8', ErrorKind::Length],
            ['756.9217.0769.8x', ErrorKind::Characters],
            ['756.9217.0706.00', null],
            ['755.9217.0769.85', ErrorKind::Structure],
            ['§56.9217.0769.85', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, SchweizAhvNummer::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('756.9217.0769.85', null);
        self::assertTrue(SchweizAhvNummer::isValid('756.9217.0769.85'));
        $id = SchweizAhvNummer::parse('756.9217.0769.85');
        self::assertSame(SchweizAhvNummer::compact('756.9217.0769.85'), $id->value());
        self::assertSame('7569217076985', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = SchweizAhvNummer::tryParse('756.9217.0769.85');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(SchweizAhvNummer::parse(SchweizAhvNummer::compact('756.9217.0769.85'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"7569217076985"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, SchweizAhvNummer::isValid($value));
        if ($expected === null) {
            self::assertSame(SchweizAhvNummer::compact($value), SchweizAhvNummer::parse($value)->value());
        } else {
            try {
                SchweizAhvNummer::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(SchweizAhvNummer::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = SchweizAhvNummer::compact($value);
        self::assertSame($once, SchweizAhvNummer::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '756.9217.0769.85', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = SchweizAhvNummer::validate($value);
            self::assertSame($result === null, SchweizAhvNummer::isValid($value));
            $once = SchweizAhvNummer::compact($value);
            self::assertSame($once, SchweizAhvNummer::compact($once));
            self::assertSame($result, SchweizAhvNummer::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§56.9217.0769.85', ErrorKind::Characters);
        try {
            SchweizAhvNummer::parse('§56.9217.0769.85');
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

    public function testChecksCountryPrefixAndEan13(): void
    {
        $this->expect('756.9217.0706.00', null);
        $this->expect('755.9217.0769.85', ErrorKind::Structure);
        $this->expect('756.9217.0769.84', ErrorKind::Checksum);
    }
}
