<?php

declare(strict_types=1);

namespace PublicProjects\EcuadorCedulaDeIdentidad\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\EcuadorCedulaDeIdentidad\ErrorKind;
use PublicProjects\EcuadorCedulaDeIdentidad\IdentifierException;
use PublicProjects\EcuadorCedulaDeIdentidad\EcuadorCedulaDeIdentidad;

final class EcuadorCedulaDeIdentidadTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['1710034065', null],
            ['1710034066', ErrorKind::Checksum],
            ['9910034065', ErrorKind::Structure],
            ['1760034065', ErrorKind::Structure],
            ['171003406', ErrorKind::Length],
            ['171003406x', ErrorKind::Characters],
            ['3010034068', null],
            ['2510034065', ErrorKind::Structure],
            ['§710034065', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, EcuadorCedulaDeIdentidad::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('1710034065', null);
        self::assertTrue(EcuadorCedulaDeIdentidad::isValid('1710034065'));
        $id = EcuadorCedulaDeIdentidad::parse('1710034065');
        self::assertSame(EcuadorCedulaDeIdentidad::compact('1710034065'), $id->value());
        self::assertSame('1710034065', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = EcuadorCedulaDeIdentidad::tryParse('1710034065');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(EcuadorCedulaDeIdentidad::parse(EcuadorCedulaDeIdentidad::compact('1710034065'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"1710034065"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, EcuadorCedulaDeIdentidad::isValid($value));
        if ($expected === null) {
            self::assertSame(EcuadorCedulaDeIdentidad::compact($value), EcuadorCedulaDeIdentidad::parse($value)->value());
        } else {
            try {
                EcuadorCedulaDeIdentidad::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(EcuadorCedulaDeIdentidad::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = EcuadorCedulaDeIdentidad::compact($value);
        self::assertSame($once, EcuadorCedulaDeIdentidad::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '1710034065', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = EcuadorCedulaDeIdentidad::validate($value);
            self::assertSame($result === null, EcuadorCedulaDeIdentidad::isValid($value));
            $once = EcuadorCedulaDeIdentidad::compact($value);
            self::assertSame($once, EcuadorCedulaDeIdentidad::compact($once));
            self::assertSame($result, EcuadorCedulaDeIdentidad::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§710034065', ErrorKind::Characters);
        try {
            EcuadorCedulaDeIdentidad::parse('§710034065');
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

    public function testChecksProvinceAbroadAndPersonDigit(): void
    {
        $this->expect('1710034065', null);
        $this->expect('3010034068', null);
        $this->expect('2510034065', ErrorKind::Structure);
        $this->expect('1760034065', ErrorKind::Structure);
        $this->expect('1710034066', ErrorKind::Checksum);
    }
}
