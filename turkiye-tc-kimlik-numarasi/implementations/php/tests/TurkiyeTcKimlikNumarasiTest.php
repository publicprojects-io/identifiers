<?php

declare(strict_types=1);

namespace PublicProjects\TurkiyeTcKimlikNumarasi\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\TurkiyeTcKimlikNumarasi\ErrorKind;
use PublicProjects\TurkiyeTcKimlikNumarasi\IdentifierException;
use PublicProjects\TurkiyeTcKimlikNumarasi\TurkiyeTcKimlikNumarasi;

final class TurkiyeTcKimlikNumarasiTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['10000000146', null],
            ['1234567890', ErrorKind::Length],
            ['1234567890x', ErrorKind::Characters],
            ['00000000146', ErrorKind::Structure],
            ['20000000146', ErrorKind::Checksum],
            ['§0000000146', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, TurkiyeTcKimlikNumarasi::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('10000000146', null);
        self::assertTrue(TurkiyeTcKimlikNumarasi::isValid('10000000146'));
        $id = TurkiyeTcKimlikNumarasi::parse('10000000146');
        self::assertSame(TurkiyeTcKimlikNumarasi::compact('10000000146'), $id->value());
        self::assertSame('10000000146', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = TurkiyeTcKimlikNumarasi::tryParse('10000000146');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(TurkiyeTcKimlikNumarasi::parse(TurkiyeTcKimlikNumarasi::compact('10000000146'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"10000000146"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, TurkiyeTcKimlikNumarasi::isValid($value));
        if ($expected === null) {
            self::assertSame(TurkiyeTcKimlikNumarasi::compact($value), TurkiyeTcKimlikNumarasi::parse($value)->value());
        } else {
            try {
                TurkiyeTcKimlikNumarasi::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(TurkiyeTcKimlikNumarasi::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = TurkiyeTcKimlikNumarasi::compact($value);
        self::assertSame($once, TurkiyeTcKimlikNumarasi::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '10000000146', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = TurkiyeTcKimlikNumarasi::validate($value);
            self::assertSame($result === null, TurkiyeTcKimlikNumarasi::isValid($value));
            $once = TurkiyeTcKimlikNumarasi::compact($value);
            self::assertSame($once, TurkiyeTcKimlikNumarasi::compact($once));
            self::assertSame($result, TurkiyeTcKimlikNumarasi::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§0000000146', ErrorKind::Characters);
        try {
            TurkiyeTcKimlikNumarasi::parse('§0000000146');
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
        $this->expect('00000000146', ErrorKind::Structure);
        $this->expect('20000000146', ErrorKind::Checksum);
    }
}
