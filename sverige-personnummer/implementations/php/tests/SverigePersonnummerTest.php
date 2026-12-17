<?php

declare(strict_types=1);

namespace PublicProjects\SverigePersonnummer\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\SverigePersonnummer\ErrorKind;
use PublicProjects\SverigePersonnummer\IdentifierException;
use PublicProjects\SverigePersonnummer\SverigePersonnummer;

final class SverigePersonnummerTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['811218-9876', null],
            ['811228-9874', null],
            ['19811228-9874', null],
            ['198112289874', null],
            ['198102909874', ErrorKind::Date],
            ['811228-9875', ErrorKind::Checksum],
            ['19810230-9874', ErrorKind::Date],
            ['811228-987', ErrorKind::Length],
            ['81122x-9874', ErrorKind::Characters],
            ['811218+9876', null],
            ['811278-9873', null],
            ['20000229-2399', null],
            ['19000229-2399', ErrorKind::Date],
            ['19811218-9877', ErrorKind::Checksum],
            ['§11218-9876', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, SverigePersonnummer::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('811218-9876', null);
        self::assertTrue(SverigePersonnummer::isValid('811218-9876'));
        $id = SverigePersonnummer::parse('811218-9876');
        self::assertSame(SverigePersonnummer::compact('811218-9876'), $id->value());
        self::assertSame('8112189876', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = SverigePersonnummer::tryParse('811218-9876');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(SverigePersonnummer::parse(SverigePersonnummer::compact('811218-9876'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"8112189876"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, SverigePersonnummer::isValid($value));
        if ($expected === null) {
            self::assertSame(SverigePersonnummer::compact($value), SverigePersonnummer::parse($value)->value());
        } else {
            try {
                SverigePersonnummer::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(SverigePersonnummer::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = SverigePersonnummer::compact($value);
        self::assertSame($once, SverigePersonnummer::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '811218-9876', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = SverigePersonnummer::validate($value);
            self::assertSame($result === null, SverigePersonnummer::isValid($value));
            $once = SverigePersonnummer::compact($value);
            self::assertSame($once, SverigePersonnummer::compact($once));
            self::assertSame($result, SverigePersonnummer::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§11218-9876', ErrorKind::Characters);
        try {
            SverigePersonnummer::parse('§11218-9876');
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

    public function testChecksPlusCoordinationAndLeapYears(): void
    {
        $this->expect('811218+9876', null);
        $this->expect('811278-9873', null);
        $this->expect('20000229-2399', null);
        $this->expect('19000229-2399', ErrorKind::Date);
        $this->expect('19811218-9877', ErrorKind::Checksum);
    }
}
