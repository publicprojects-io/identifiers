<?php

declare(strict_types=1);

namespace PublicProjects\LatvijaPersonasKods\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\LatvijaPersonasKods\ErrorKind;
use PublicProjects\LatvijaPersonasKods\IdentifierException;
use PublicProjects\LatvijaPersonasKods\LatvijaPersonasKods;

final class LatvijaPersonasKodsTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['161175-19997', null],
            ['32123456789', null],
            ['161175-19998', ErrorKind::Checksum],
            ['311175-19997', ErrorKind::Date],
            ['161175-39997', ErrorKind::Structure],
            ['161175-1999', ErrorKind::Length],
            ['161175-1999x', ErrorKind::Characters],
            ['32009999999', null],
            ['290200-20017', null],
            ['290200-00017', ErrorKind::Date],
            ['§61175-19997', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, LatvijaPersonasKods::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('161175-19997', null);
        self::assertTrue(LatvijaPersonasKods::isValid('161175-19997'));
        $id = LatvijaPersonasKods::parse('161175-19997');
        self::assertSame(LatvijaPersonasKods::compact('161175-19997'), $id->value());
        self::assertSame('16117519997', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = LatvijaPersonasKods::tryParse('161175-19997');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(LatvijaPersonasKods::parse(LatvijaPersonasKods::compact('161175-19997'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"16117519997"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, LatvijaPersonasKods::isValid($value));
        if ($expected === null) {
            self::assertSame(LatvijaPersonasKods::compact($value), LatvijaPersonasKods::parse($value)->value());
        } else {
            try {
                LatvijaPersonasKods::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(LatvijaPersonasKods::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = LatvijaPersonasKods::compact($value);
        self::assertSame($once, LatvijaPersonasKods::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '161175-19997', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = LatvijaPersonasKods::validate($value);
            self::assertSame($result === null, LatvijaPersonasKods::isValid($value));
            $once = LatvijaPersonasKods::compact($value);
            self::assertSame($once, LatvijaPersonasKods::compact($once));
            self::assertSame($result, LatvijaPersonasKods::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§61175-19997', ErrorKind::Characters);
        try {
            LatvijaPersonasKods::parse('§61175-19997');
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

    public function testChecksModernPrefixAndLegacyCentury(): void
    {
        $this->expect('32009999999', null);
        $this->expect('290200-20017', null);
        $this->expect('290200-00017', ErrorKind::Date);
        $this->expect('161175-39997', ErrorKind::Structure);
        $this->expect('161175-19998', ErrorKind::Checksum);
    }
}
