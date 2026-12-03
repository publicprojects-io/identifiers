<?php

declare(strict_types=1);

namespace PublicProjects\PrathetThaiLekPrajamTuaPrachachon\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\PrathetThaiLekPrajamTuaPrachachon\ErrorKind;
use PublicProjects\PrathetThaiLekPrajamTuaPrachachon\IdentifierException;
use PublicProjects\PrathetThaiLekPrajamTuaPrachachon\PrathetThaiLekPrajamTuaPrachachon;

final class PrathetThaiLekPrajamTuaPrachachonTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['1-1017-00203-51-4', null],
            ['1-1017-00207-03-0', null],
            ['1-1017-00207-03', ErrorKind::Length],
            ['0101700203514', ErrorKind::Checksum],
            ['§-1017-00203-51-4', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, PrathetThaiLekPrajamTuaPrachachon::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('1-1017-00203-51-4', null);
        self::assertTrue(PrathetThaiLekPrajamTuaPrachachon::isValid('1-1017-00203-51-4'));
        $id = PrathetThaiLekPrajamTuaPrachachon::parse('1-1017-00203-51-4');
        self::assertSame(PrathetThaiLekPrajamTuaPrachachon::compact('1-1017-00203-51-4'), $id->value());
        self::assertSame('1101700203514', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = PrathetThaiLekPrajamTuaPrachachon::tryParse('1-1017-00203-51-4');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(PrathetThaiLekPrajamTuaPrachachon::parse(PrathetThaiLekPrajamTuaPrachachon::compact('1-1017-00203-51-4'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"1101700203514"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, PrathetThaiLekPrajamTuaPrachachon::isValid($value));
        if ($expected === null) {
            self::assertSame(PrathetThaiLekPrajamTuaPrachachon::compact($value), PrathetThaiLekPrajamTuaPrachachon::parse($value)->value());
        } else {
            try {
                PrathetThaiLekPrajamTuaPrachachon::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(PrathetThaiLekPrajamTuaPrachachon::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = PrathetThaiLekPrajamTuaPrachachon::compact($value);
        self::assertSame($once, PrathetThaiLekPrajamTuaPrachachon::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '1-1017-00203-51-4', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = PrathetThaiLekPrajamTuaPrachachon::validate($value);
            self::assertSame($result === null, PrathetThaiLekPrajamTuaPrachachon::isValid($value));
            $once = PrathetThaiLekPrajamTuaPrachachon::compact($value);
            self::assertSame($once, PrathetThaiLekPrajamTuaPrachachon::compact($once));
            self::assertSame($result, PrathetThaiLekPrajamTuaPrachachon::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§-1017-00203-51-4', ErrorKind::Characters);
        try {
            PrathetThaiLekPrajamTuaPrachachon::parse('§-1017-00203-51-4');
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
        $this->expect('0101700203514', ErrorKind::Checksum);
    }
}
