<?php

declare(strict_types=1);

namespace PublicProjects\NederlandPaspoortNummer\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\NederlandPaspoortNummer\ErrorKind;
use PublicProjects\NederlandPaspoortNummer\IdentifierException;
use PublicProjects\NederlandPaspoortNummer\NederlandPaspoortNummer;

final class NederlandPaspoortNummerTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['SPECI2014', null],
            ['SPOCI2014', ErrorKind::Structure],
            ['S1ECI2014', ErrorKind::Structure],
            ['SPECI201X', ErrorKind::Structure],
            ['SPECI201', ErrorKind::Length],
            ['§PECI2014', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, NederlandPaspoortNummer::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('SPECI2014', null);
        self::assertTrue(NederlandPaspoortNummer::isValid('SPECI2014'));
        $id = NederlandPaspoortNummer::parse('SPECI2014');
        self::assertSame(NederlandPaspoortNummer::compact('SPECI2014'), $id->value());
        self::assertSame('SPECI2014', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = NederlandPaspoortNummer::tryParse('SPECI2014');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(NederlandPaspoortNummer::parse(NederlandPaspoortNummer::compact('SPECI2014'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"SPECI2014"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, NederlandPaspoortNummer::isValid($value));
        if ($expected === null) {
            self::assertSame(NederlandPaspoortNummer::compact($value), NederlandPaspoortNummer::parse($value)->value());
        } else {
            try {
                NederlandPaspoortNummer::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(NederlandPaspoortNummer::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = NederlandPaspoortNummer::compact($value);
        self::assertSame($once, NederlandPaspoortNummer::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', 'SPECI2014', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = NederlandPaspoortNummer::validate($value);
            self::assertSame($result === null, NederlandPaspoortNummer::isValid($value));
            $once = NederlandPaspoortNummer::compact($value);
            self::assertSame($once, NederlandPaspoortNummer::compact($once));
            self::assertSame($result, NederlandPaspoortNummer::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§PECI2014', ErrorKind::Characters);
        try {
            NederlandPaspoortNummer::parse('§PECI2014');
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

    public function testRejectsTheLetterO(): void
    {
        // The letter O is never used in a document number.
        $this->expect('SPOCI2014', ErrorKind::Structure);
        // The second character must be a letter, not a digit.
        $this->expect('S1ECI2014', ErrorKind::Structure);
        // The last character must be a digit.
        $this->expect('SPECI201X', ErrorKind::Structure);
    }

    public function testCoversWorkedCases(): void
    {
        $this->expect('SPECI201', ErrorKind::Length);
    }
}
