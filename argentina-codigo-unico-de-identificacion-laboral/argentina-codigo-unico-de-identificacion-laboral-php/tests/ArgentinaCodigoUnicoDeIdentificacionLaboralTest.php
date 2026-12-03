<?php

declare(strict_types=1);

namespace PublicProjects\ArgentinaCodigoUnicoDeIdentificacionLaboral\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\ArgentinaCodigoUnicoDeIdentificacionLaboral\ErrorKind;
use PublicProjects\ArgentinaCodigoUnicoDeIdentificacionLaboral\IdentifierException;
use PublicProjects\ArgentinaCodigoUnicoDeIdentificacionLaboral\ArgentinaCodigoUnicoDeIdentificacionLaboral;

final class ArgentinaCodigoUnicoDeIdentificacionLaboralTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['20-12345678-6', null],
            ['2012345678', ErrorKind::Length],
            ['00123456786', ErrorKind::Structure],
            ['30123456786', ErrorKind::Checksum],
            ['§0-12345678-6', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, ArgentinaCodigoUnicoDeIdentificacionLaboral::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('20-12345678-6', null);
        self::assertTrue(ArgentinaCodigoUnicoDeIdentificacionLaboral::isValid('20-12345678-6'));
        $id = ArgentinaCodigoUnicoDeIdentificacionLaboral::parse('20-12345678-6');
        self::assertSame(ArgentinaCodigoUnicoDeIdentificacionLaboral::compact('20-12345678-6'), $id->value());
        self::assertSame('20123456786', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = ArgentinaCodigoUnicoDeIdentificacionLaboral::tryParse('20-12345678-6');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(ArgentinaCodigoUnicoDeIdentificacionLaboral::parse(ArgentinaCodigoUnicoDeIdentificacionLaboral::compact('20-12345678-6'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"20123456786"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, ArgentinaCodigoUnicoDeIdentificacionLaboral::isValid($value));
        if ($expected === null) {
            self::assertSame(ArgentinaCodigoUnicoDeIdentificacionLaboral::compact($value), ArgentinaCodigoUnicoDeIdentificacionLaboral::parse($value)->value());
        } else {
            try {
                ArgentinaCodigoUnicoDeIdentificacionLaboral::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(ArgentinaCodigoUnicoDeIdentificacionLaboral::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = ArgentinaCodigoUnicoDeIdentificacionLaboral::compact($value);
        self::assertSame($once, ArgentinaCodigoUnicoDeIdentificacionLaboral::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '20-12345678-6', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = ArgentinaCodigoUnicoDeIdentificacionLaboral::validate($value);
            self::assertSame($result === null, ArgentinaCodigoUnicoDeIdentificacionLaboral::isValid($value));
            $once = ArgentinaCodigoUnicoDeIdentificacionLaboral::compact($value);
            self::assertSame($once, ArgentinaCodigoUnicoDeIdentificacionLaboral::compact($once));
            self::assertSame($result, ArgentinaCodigoUnicoDeIdentificacionLaboral::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§0-12345678-6', ErrorKind::Characters);
        try {
            ArgentinaCodigoUnicoDeIdentificacionLaboral::parse('§0-12345678-6');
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
        $this->expect('2012345678', ErrorKind::Length);
        $this->expect('00123456786', ErrorKind::Structure);
        $this->expect('30123456786', ErrorKind::Checksum);
    }
}
