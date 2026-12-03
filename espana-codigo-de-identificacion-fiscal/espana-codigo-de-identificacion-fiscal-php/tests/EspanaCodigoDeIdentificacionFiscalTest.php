<?php

declare(strict_types=1);

namespace PublicProjects\EspanaCodigoDeIdentificacionFiscal\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\EspanaCodigoDeIdentificacionFiscal\ErrorKind;
use PublicProjects\EspanaCodigoDeIdentificacionFiscal\IdentifierException;
use PublicProjects\EspanaCodigoDeIdentificacionFiscal\EspanaCodigoDeIdentificacionFiscal;

final class EspanaCodigoDeIdentificacionFiscalTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['12345678Z', null],
            ['00000000T', null],
            ['00000022E', null],
            ['12345678A', ErrorKind::Checksum],
            ['12345678U', ErrorKind::Checksum],
            ['1234567Z', ErrorKind::Length],
            ['12345678z', ErrorKind::Characters],
            ['X2345678Z', ErrorKind::Structure],
            ['99111222J', null],
            ['99111222M', ErrorKind::Checksum],
            ['§2345678Z', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, EspanaCodigoDeIdentificacionFiscal::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('12345678Z', null);
        self::assertTrue(EspanaCodigoDeIdentificacionFiscal::isValid('12345678Z'));
        $id = EspanaCodigoDeIdentificacionFiscal::parse('12345678Z');
        self::assertSame(EspanaCodigoDeIdentificacionFiscal::compact('12345678Z'), $id->value());
        self::assertSame('12345678Z', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = EspanaCodigoDeIdentificacionFiscal::tryParse('12345678Z');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(EspanaCodigoDeIdentificacionFiscal::parse(EspanaCodigoDeIdentificacionFiscal::compact('12345678Z'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"12345678Z"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, EspanaCodigoDeIdentificacionFiscal::isValid($value));
        if ($expected === null) {
            self::assertSame(EspanaCodigoDeIdentificacionFiscal::compact($value), EspanaCodigoDeIdentificacionFiscal::parse($value)->value());
        } else {
            try {
                EspanaCodigoDeIdentificacionFiscal::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(EspanaCodigoDeIdentificacionFiscal::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = EspanaCodigoDeIdentificacionFiscal::compact($value);
        self::assertSame($once, EspanaCodigoDeIdentificacionFiscal::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '12345678Z', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = EspanaCodigoDeIdentificacionFiscal::validate($value);
            self::assertSame($result === null, EspanaCodigoDeIdentificacionFiscal::isValid($value));
            $once = EspanaCodigoDeIdentificacionFiscal::compact($value);
            self::assertSame($once, EspanaCodigoDeIdentificacionFiscal::compact($once));
            self::assertSame($result, EspanaCodigoDeIdentificacionFiscal::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§2345678Z', ErrorKind::Characters);
        try {
            EspanaCodigoDeIdentificacionFiscal::parse('§2345678Z');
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
        $this->expect('99111222J', null);
        $this->expect('99111222M', ErrorKind::Checksum);
    }
}
