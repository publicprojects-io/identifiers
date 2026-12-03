<?php

declare(strict_types=1);

namespace PublicProjects\PortugalNumeroDeIdentificacaoFiscal\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\PortugalNumeroDeIdentificacaoFiscal\ErrorKind;
use PublicProjects\PortugalNumeroDeIdentificacaoFiscal\IdentifierException;
use PublicProjects\PortugalNumeroDeIdentificacaoFiscal\PortugalNumeroDeIdentificacaoFiscal;

final class PortugalNumeroDeIdentificacaoFiscalTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['123456789', null],
            ['123456788', ErrorKind::Checksum],
            ['12345678', ErrorKind::Length],
            ['12345678x', ErrorKind::Characters],
            ['200000080', null],
            ['200000020', null],
            ['123456780', ErrorKind::Checksum],
            ['§23456789', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, PortugalNumeroDeIdentificacaoFiscal::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('123456789', null);
        self::assertTrue(PortugalNumeroDeIdentificacaoFiscal::isValid('123456789'));
        $id = PortugalNumeroDeIdentificacaoFiscal::parse('123456789');
        self::assertSame(PortugalNumeroDeIdentificacaoFiscal::compact('123456789'), $id->value());
        self::assertSame('123456789', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = PortugalNumeroDeIdentificacaoFiscal::tryParse('123456789');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(PortugalNumeroDeIdentificacaoFiscal::parse(PortugalNumeroDeIdentificacaoFiscal::compact('123456789'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"123456789"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, PortugalNumeroDeIdentificacaoFiscal::isValid($value));
        if ($expected === null) {
            self::assertSame(PortugalNumeroDeIdentificacaoFiscal::compact($value), PortugalNumeroDeIdentificacaoFiscal::parse($value)->value());
        } else {
            try {
                PortugalNumeroDeIdentificacaoFiscal::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(PortugalNumeroDeIdentificacaoFiscal::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = PortugalNumeroDeIdentificacaoFiscal::compact($value);
        self::assertSame($once, PortugalNumeroDeIdentificacaoFiscal::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '123456789', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = PortugalNumeroDeIdentificacaoFiscal::validate($value);
            self::assertSame($result === null, PortugalNumeroDeIdentificacaoFiscal::isValid($value));
            $once = PortugalNumeroDeIdentificacaoFiscal::compact($value);
            self::assertSame($once, PortugalNumeroDeIdentificacaoFiscal::compact($once));
            self::assertSame($result, PortugalNumeroDeIdentificacaoFiscal::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§23456789', ErrorKind::Characters);
        try {
            PortugalNumeroDeIdentificacaoFiscal::parse('§23456789');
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

    public function testChecksTenAndElevenMapToZero(): void
    {
        $this->expect('123456789', null);
        $this->expect('200000080', null);
        $this->expect('200000020', null);
        $this->expect('123456780', ErrorKind::Checksum);
    }
}
