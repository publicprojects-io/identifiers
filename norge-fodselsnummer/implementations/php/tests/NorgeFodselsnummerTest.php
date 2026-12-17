<?php

declare(strict_types=1);

namespace PublicProjects\NorgeFodselsnummer\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\NorgeFodselsnummer\ErrorKind;
use PublicProjects\NorgeFodselsnummer\IdentifierException;
use PublicProjects\NorgeFodselsnummer\NorgeFodselsnummer;

final class NorgeFodselsnummerTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['01010750160', null],
            ['0101851000', ErrorKind::Length],
            ['0101851000x', ErrorKind::Characters],
            ['81010750160', ErrorKind::Date],
            ['11010750160', ErrorKind::Checksum],
            ['§1010750160', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, NorgeFodselsnummer::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('01010750160', null);
        self::assertTrue(NorgeFodselsnummer::isValid('01010750160'));
        $id = NorgeFodselsnummer::parse('01010750160');
        self::assertSame(NorgeFodselsnummer::compact('01010750160'), $id->value());
        self::assertSame('01010750160', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = NorgeFodselsnummer::tryParse('01010750160');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(NorgeFodselsnummer::parse(NorgeFodselsnummer::compact('01010750160'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"01010750160"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, NorgeFodselsnummer::isValid($value));
        if ($expected === null) {
            self::assertSame(NorgeFodselsnummer::compact($value), NorgeFodselsnummer::parse($value)->value());
        } else {
            try {
                NorgeFodselsnummer::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(NorgeFodselsnummer::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = NorgeFodselsnummer::compact($value);
        self::assertSame($once, NorgeFodselsnummer::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '01010750160', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = NorgeFodselsnummer::validate($value);
            self::assertSame($result === null, NorgeFodselsnummer::isValid($value));
            $once = NorgeFodselsnummer::compact($value);
            self::assertSame($once, NorgeFodselsnummer::compact($once));
            self::assertSame($result, NorgeFodselsnummer::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§1010750160', ErrorKind::Characters);
        try {
            NorgeFodselsnummer::parse('§1010750160');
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
        $this->expect('81010750160', ErrorKind::Date);
        $this->expect('11010750160', ErrorKind::Checksum);
    }
}
