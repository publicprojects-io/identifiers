<?php

declare(strict_types=1);

namespace PublicProjects\YisraelTeudatZehut\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\YisraelTeudatZehut\ErrorKind;
use PublicProjects\YisraelTeudatZehut\IdentifierException;
use PublicProjects\YisraelTeudatZehut\YisraelTeudatZehut;

final class YisraelTeudatZehutTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['000000018', null],
            ['123456782', null],
            ['123456783', ErrorKind::Checksum],
            ['18', ErrorKind::Length],
            ['12345678x', ErrorKind::Characters],
            ['000000019', ErrorKind::Checksum],
            ['§00000018', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, YisraelTeudatZehut::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('000000018', null);
        self::assertTrue(YisraelTeudatZehut::isValid('000000018'));
        $id = YisraelTeudatZehut::parse('000000018');
        self::assertSame(YisraelTeudatZehut::compact('000000018'), $id->value());
        self::assertSame('000000018', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = YisraelTeudatZehut::tryParse('000000018');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(YisraelTeudatZehut::parse(YisraelTeudatZehut::compact('000000018'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"000000018"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, YisraelTeudatZehut::isValid($value));
        if ($expected === null) {
            self::assertSame(YisraelTeudatZehut::compact($value), YisraelTeudatZehut::parse($value)->value());
        } else {
            try {
                YisraelTeudatZehut::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(YisraelTeudatZehut::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = YisraelTeudatZehut::compact($value);
        self::assertSame($once, YisraelTeudatZehut::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '000000018', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = YisraelTeudatZehut::validate($value);
            self::assertSame($result === null, YisraelTeudatZehut::isValid($value));
            $once = YisraelTeudatZehut::compact($value);
            self::assertSame($once, YisraelTeudatZehut::compact($once));
            self::assertSame($result, YisraelTeudatZehut::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§00000018', ErrorKind::Characters);
        try {
            YisraelTeudatZehut::parse('§00000018');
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

    public function testChecksNineDigitsAndLuhn(): void
    {
        $this->expect('000000018', null);
        $this->expect('18', ErrorKind::Length);
        $this->expect('000000019', ErrorKind::Checksum);
    }
}
