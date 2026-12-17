<?php

declare(strict_types=1);

namespace PublicProjects\SenegalCarteDIdentiteBiometriqueCedeao\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\SenegalCarteDIdentiteBiometriqueCedeao\ErrorKind;
use PublicProjects\SenegalCarteDIdentiteBiometriqueCedeao\IdentifierException;
use PublicProjects\SenegalCarteDIdentiteBiometriqueCedeao\SenegalCarteDIdentiteBiometriqueCedeao;

final class SenegalCarteDIdentiteBiometriqueCedeaoTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['1 01 19800115 12345 6', null],
            ['1011980011512345', ErrorKind::Length],
            ['30119800115123456', ErrorKind::Structure],
            ['10119800230123456', ErrorKind::Date],
            ['21420000229000011', null],
            ['§ 01 19800115 12345 6', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, SenegalCarteDIdentiteBiometriqueCedeao::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('1 01 19800115 12345 6', null);
        self::assertTrue(SenegalCarteDIdentiteBiometriqueCedeao::isValid('1 01 19800115 12345 6'));
        $id = SenegalCarteDIdentiteBiometriqueCedeao::parse('1 01 19800115 12345 6');
        self::assertSame(SenegalCarteDIdentiteBiometriqueCedeao::compact('1 01 19800115 12345 6'), $id->value());
        self::assertSame('10119800115123456', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = SenegalCarteDIdentiteBiometriqueCedeao::tryParse('1 01 19800115 12345 6');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(SenegalCarteDIdentiteBiometriqueCedeao::parse(SenegalCarteDIdentiteBiometriqueCedeao::compact('1 01 19800115 12345 6'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"10119800115123456"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, SenegalCarteDIdentiteBiometriqueCedeao::isValid($value));
        if ($expected === null) {
            self::assertSame(SenegalCarteDIdentiteBiometriqueCedeao::compact($value), SenegalCarteDIdentiteBiometriqueCedeao::parse($value)->value());
        } else {
            try {
                SenegalCarteDIdentiteBiometriqueCedeao::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(SenegalCarteDIdentiteBiometriqueCedeao::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = SenegalCarteDIdentiteBiometriqueCedeao::compact($value);
        self::assertSame($once, SenegalCarteDIdentiteBiometriqueCedeao::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '1 01 19800115 12345 6', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = SenegalCarteDIdentiteBiometriqueCedeao::validate($value);
            self::assertSame($result === null, SenegalCarteDIdentiteBiometriqueCedeao::isValid($value));
            $once = SenegalCarteDIdentiteBiometriqueCedeao::compact($value);
            self::assertSame($once, SenegalCarteDIdentiteBiometriqueCedeao::compact($once));
            self::assertSame($result, SenegalCarteDIdentiteBiometriqueCedeao::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§ 01 19800115 12345 6', ErrorKind::Characters);
        try {
            SenegalCarteDIdentiteBiometriqueCedeao::parse('§ 01 19800115 12345 6');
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
        $this->expect('1011980011512345', ErrorKind::Length);
        $this->expect('30119800115123456', ErrorKind::Structure);
        $this->expect('10119800230123456', ErrorKind::Date);
        $this->expect('21420000229000011', null);
    }
}
