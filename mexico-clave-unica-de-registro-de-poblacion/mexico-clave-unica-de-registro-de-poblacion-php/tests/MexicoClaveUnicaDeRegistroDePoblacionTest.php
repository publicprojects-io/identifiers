<?php

declare(strict_types=1);

namespace PublicProjects\MexicoClaveUnicaDeRegistroDePoblacion\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\MexicoClaveUnicaDeRegistroDePoblacion\ErrorKind;
use PublicProjects\MexicoClaveUnicaDeRegistroDePoblacion\IdentifierException;
use PublicProjects\MexicoClaveUnicaDeRegistroDePoblacion\MexicoClaveUnicaDeRegistroDePoblacion;

final class MexicoClaveUnicaDeRegistroDePoblacionTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['GODE561231HDFRRN00', null],
            ['HEGG560427MVZRRL04', null],
            ['GODE561231HDFRRN0', ErrorKind::Length],
            ['0ODE561231HDFRRN00', ErrorKind::Structure],
            ['GODE560231HDFRRN00', ErrorKind::Date],
            ['AODE561231HDFRRN00', ErrorKind::Checksum],
            ['GODE560229XDFRRN04', null],
            ['GODE561231ÑDFRRN00', ErrorKind::Structure],
            ['GODE561231ZDFRRN00', ErrorKind::Structure],
            ['§ODE561231HDFRRN00', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, MexicoClaveUnicaDeRegistroDePoblacion::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('GODE561231HDFRRN00', null);
        self::assertTrue(MexicoClaveUnicaDeRegistroDePoblacion::isValid('GODE561231HDFRRN00'));
        $id = MexicoClaveUnicaDeRegistroDePoblacion::parse('GODE561231HDFRRN00');
        self::assertSame(MexicoClaveUnicaDeRegistroDePoblacion::compact('GODE561231HDFRRN00'), $id->value());
        self::assertSame('GODE561231HDFRRN00', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = MexicoClaveUnicaDeRegistroDePoblacion::tryParse('GODE561231HDFRRN00');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(MexicoClaveUnicaDeRegistroDePoblacion::parse(MexicoClaveUnicaDeRegistroDePoblacion::compact('GODE561231HDFRRN00'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"GODE561231HDFRRN00"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, MexicoClaveUnicaDeRegistroDePoblacion::isValid($value));
        if ($expected === null) {
            self::assertSame(MexicoClaveUnicaDeRegistroDePoblacion::compact($value), MexicoClaveUnicaDeRegistroDePoblacion::parse($value)->value());
        } else {
            try {
                MexicoClaveUnicaDeRegistroDePoblacion::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(MexicoClaveUnicaDeRegistroDePoblacion::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = MexicoClaveUnicaDeRegistroDePoblacion::compact($value);
        self::assertSame($once, MexicoClaveUnicaDeRegistroDePoblacion::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', 'GODE561231HDFRRN00', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = MexicoClaveUnicaDeRegistroDePoblacion::validate($value);
            self::assertSame($result === null, MexicoClaveUnicaDeRegistroDePoblacion::isValid($value));
            $once = MexicoClaveUnicaDeRegistroDePoblacion::compact($value);
            self::assertSame($once, MexicoClaveUnicaDeRegistroDePoblacion::compact($once));
            self::assertSame($result, MexicoClaveUnicaDeRegistroDePoblacion::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§ODE561231HDFRRN00', ErrorKind::Characters);
        try {
            MexicoClaveUnicaDeRegistroDePoblacion::parse('§ODE561231HDFRRN00');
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
        $this->expect('GODE561231HDFRRN0', ErrorKind::Length);
        $this->expect('0ODE561231HDFRRN00', ErrorKind::Structure);
        $this->expect('GODE560231HDFRRN00', ErrorKind::Date);
        $this->expect('AODE561231HDFRRN00', ErrorKind::Checksum);
    }

    public function testChecksSexLetterAndEnye(): void
    {
        $this->expect('GODE560229XDFRRN04', null);
        $this->expect('GODE561231ÑDFRRN00', ErrorKind::Structure);
        $this->expect('GODE561231ZDFRRN00', ErrorKind::Structure);
    }
}
