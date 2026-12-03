<?php

declare(strict_types=1);

namespace PublicProjects\SlovenskoPas\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\SlovenskoPas\ErrorKind;
use PublicProjects\SlovenskoPas\IdentifierException;
use PublicProjects\SlovenskoPas\SlovenskoPas;

final class SlovenskoPasTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['AB1234567', null],
            ['AB123456', ErrorKind::Length],
            ['0B1234567', ErrorKind::Structure],
            ['§B1234567', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, SlovenskoPas::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('AB1234567', null);
        self::assertTrue(SlovenskoPas::isValid('AB1234567'));
        $id = SlovenskoPas::parse('AB1234567');
        self::assertSame(SlovenskoPas::compact('AB1234567'), $id->value());
        self::assertSame('AB1234567', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = SlovenskoPas::tryParse('AB1234567');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(SlovenskoPas::parse(SlovenskoPas::compact('AB1234567'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"AB1234567"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, SlovenskoPas::isValid($value));
        if ($expected === null) {
            self::assertSame(SlovenskoPas::compact($value), SlovenskoPas::parse($value)->value());
        } else {
            try {
                SlovenskoPas::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(SlovenskoPas::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = SlovenskoPas::compact($value);
        self::assertSame($once, SlovenskoPas::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', 'AB1234567', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = SlovenskoPas::validate($value);
            self::assertSame($result === null, SlovenskoPas::isValid($value));
            $once = SlovenskoPas::compact($value);
            self::assertSame($once, SlovenskoPas::compact($once));
            self::assertSame($result, SlovenskoPas::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§B1234567', ErrorKind::Characters);
        try {
            SlovenskoPas::parse('§B1234567');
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
        $this->expect('AB123456', ErrorKind::Length);
        $this->expect('0B1234567', ErrorKind::Structure);
    }
}
