<?php

declare(strict_types=1);

namespace PublicProjects\MalaysiaKadPengenalan\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\MalaysiaKadPengenalan\ErrorKind;
use PublicProjects\MalaysiaKadPengenalan\IdentifierException;
use PublicProjects\MalaysiaKadPengenalan\MalaysiaKadPengenalan;

final class MalaysiaKadPengenalanTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['800101-14-5678', null],
            ['801301-14-5678', ErrorKind::Date],
            ['800431-14-5678', ErrorKind::Date],
            ['800101-14-567', ErrorKind::Length],
            ['800101-14-567x', ErrorKind::Characters],
            ['990229-14-5678', null],
            ['800230-14-5678', ErrorKind::Date],
            ['§00101-14-5678', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, MalaysiaKadPengenalan::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('800101-14-5678', null);
        self::assertTrue(MalaysiaKadPengenalan::isValid('800101-14-5678'));
        $id = MalaysiaKadPengenalan::parse('800101-14-5678');
        self::assertSame(MalaysiaKadPengenalan::compact('800101-14-5678'), $id->value());
        self::assertSame('800101145678', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = MalaysiaKadPengenalan::tryParse('800101-14-5678');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(MalaysiaKadPengenalan::parse(MalaysiaKadPengenalan::compact('800101-14-5678'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"800101145678"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, MalaysiaKadPengenalan::isValid($value));
        if ($expected === null) {
            self::assertSame(MalaysiaKadPengenalan::compact($value), MalaysiaKadPengenalan::parse($value)->value());
        } else {
            try {
                MalaysiaKadPengenalan::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(MalaysiaKadPengenalan::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = MalaysiaKadPengenalan::compact($value);
        self::assertSame($once, MalaysiaKadPengenalan::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '800101-14-5678', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = MalaysiaKadPengenalan::validate($value);
            self::assertSame($result === null, MalaysiaKadPengenalan::isValid($value));
            $once = MalaysiaKadPengenalan::compact($value);
            self::assertSame($once, MalaysiaKadPengenalan::compact($once));
            self::assertSame($result, MalaysiaKadPengenalan::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§00101-14-5678', ErrorKind::Characters);
        try {
            MalaysiaKadPengenalan::parse('§00101-14-5678');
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

    public function testChecksMonthDayAndLeapDay(): void
    {
        $this->expect('800101-14-5678', null);
        $this->expect('990229-14-5678', null);
        $this->expect('800230-14-5678', ErrorKind::Date);
    }
}
