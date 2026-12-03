<?php

declare(strict_types=1);

namespace PublicProjects\LietuvaAsmensKodas\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\LietuvaAsmensKodas\ErrorKind;
use PublicProjects\LietuvaAsmensKodas\IdentifierException;
use PublicProjects\LietuvaAsmensKodas\LietuvaAsmensKodas;

final class LietuvaAsmensKodasTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['33309240064', null],
            ['39001010841', null],
            ['39001010590', null],
            ['3900101000', ErrorKind::Length],
            ['3900101000x', ErrorKind::Characters],
            ['03309240064', ErrorKind::Structure],
            ['33319240064', ErrorKind::Date],
            ['13309240064', ErrorKind::Checksum],
            ['§3309240064', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, LietuvaAsmensKodas::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('33309240064', null);
        self::assertTrue(LietuvaAsmensKodas::isValid('33309240064'));
        $id = LietuvaAsmensKodas::parse('33309240064');
        self::assertSame(LietuvaAsmensKodas::compact('33309240064'), $id->value());
        self::assertSame('33309240064', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = LietuvaAsmensKodas::tryParse('33309240064');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(LietuvaAsmensKodas::parse(LietuvaAsmensKodas::compact('33309240064'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"33309240064"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, LietuvaAsmensKodas::isValid($value));
        if ($expected === null) {
            self::assertSame(LietuvaAsmensKodas::compact($value), LietuvaAsmensKodas::parse($value)->value());
        } else {
            try {
                LietuvaAsmensKodas::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(LietuvaAsmensKodas::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = LietuvaAsmensKodas::compact($value);
        self::assertSame($once, LietuvaAsmensKodas::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '33309240064', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = LietuvaAsmensKodas::validate($value);
            self::assertSame($result === null, LietuvaAsmensKodas::isValid($value));
            $once = LietuvaAsmensKodas::compact($value);
            self::assertSame($once, LietuvaAsmensKodas::compact($once));
            self::assertSame($result, LietuvaAsmensKodas::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§3309240064', ErrorKind::Characters);
        try {
            LietuvaAsmensKodas::parse('§3309240064');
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
        $this->expect('03309240064', ErrorKind::Structure);
        $this->expect('33319240064', ErrorKind::Date);
        $this->expect('13309240064', ErrorKind::Checksum);
    }
}
