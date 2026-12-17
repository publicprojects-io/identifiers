<?php

declare(strict_types=1);

namespace PublicProjects\GuatemalaCodigoUnicoDeIdentificacion\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\GuatemalaCodigoUnicoDeIdentificacion\ErrorKind;
use PublicProjects\GuatemalaCodigoUnicoDeIdentificacion\IdentifierException;
use PublicProjects\GuatemalaCodigoUnicoDeIdentificacion\GuatemalaCodigoUnicoDeIdentificacion;

final class GuatemalaCodigoUnicoDeIdentificacionTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['2643 13860 0101', null],
            ['2643138602301', ErrorKind::Structure],
            ['2643138600118', ErrorKind::Structure],
            ['2643138600117', null],
            ['264313860010', ErrorKind::Length],
            ['§643 13860 0101', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, GuatemalaCodigoUnicoDeIdentificacion::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('2643 13860 0101', null);
        self::assertTrue(GuatemalaCodigoUnicoDeIdentificacion::isValid('2643 13860 0101'));
        $id = GuatemalaCodigoUnicoDeIdentificacion::parse('2643 13860 0101');
        self::assertSame(GuatemalaCodigoUnicoDeIdentificacion::compact('2643 13860 0101'), $id->value());
        self::assertSame('2643138600101', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = GuatemalaCodigoUnicoDeIdentificacion::tryParse('2643 13860 0101');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(GuatemalaCodigoUnicoDeIdentificacion::parse(GuatemalaCodigoUnicoDeIdentificacion::compact('2643 13860 0101'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"2643138600101"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, GuatemalaCodigoUnicoDeIdentificacion::isValid($value));
        if ($expected === null) {
            self::assertSame(GuatemalaCodigoUnicoDeIdentificacion::compact($value), GuatemalaCodigoUnicoDeIdentificacion::parse($value)->value());
        } else {
            try {
                GuatemalaCodigoUnicoDeIdentificacion::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(GuatemalaCodigoUnicoDeIdentificacion::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = GuatemalaCodigoUnicoDeIdentificacion::compact($value);
        self::assertSame($once, GuatemalaCodigoUnicoDeIdentificacion::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '2643 13860 0101', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = GuatemalaCodigoUnicoDeIdentificacion::validate($value);
            self::assertSame($result === null, GuatemalaCodigoUnicoDeIdentificacion::isValid($value));
            $once = GuatemalaCodigoUnicoDeIdentificacion::compact($value);
            self::assertSame($once, GuatemalaCodigoUnicoDeIdentificacion::compact($once));
            self::assertSame($result, GuatemalaCodigoUnicoDeIdentificacion::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§643 13860 0101', ErrorKind::Characters);
        try {
            GuatemalaCodigoUnicoDeIdentificacion::parse('§643 13860 0101');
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

    public function testChecksDepartmentAndMunicipality(): void
    {
        // Department 23 does not exist.
        $this->expect('2643138602301', ErrorKind::Structure);
        // Department 01 has only 17 municipalities, so 18 is out of range.
        $this->expect('2643138600118', ErrorKind::Structure);
        // Municipality 17, the last one in department 01, is accepted.
        $this->expect('2643138600117', null);
    }

    public function testCoversWorkedCases(): void
    {
        $this->expect('264313860010', ErrorKind::Length);
    }
}
