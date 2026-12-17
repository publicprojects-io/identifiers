<?php

declare(strict_types=1);

namespace PublicProjects\IndonesiaNomorIndukKependudukan\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\IndonesiaNomorIndukKependudukan\ErrorKind;
use PublicProjects\IndonesiaNomorIndukKependudukan\IdentifierException;
use PublicProjects\IndonesiaNomorIndukKependudukan\IndonesiaNomorIndukKependudukan;

final class IndonesiaNomorIndukKependudukanTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['3171 0145 0180 0001', null],
            ['3171010110800001', null],
            ['3171015110800001', null],
            ['3171013110800001', null],
            ['3171011113800001', ErrorKind::Date],
            ['317101011080000', ErrorKind::Length],
            ['0071014501800001', ErrorKind::Structure],
            ['§171 0145 0180 0001', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, IndonesiaNomorIndukKependudukan::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('3171 0145 0180 0001', null);
        self::assertTrue(IndonesiaNomorIndukKependudukan::isValid('3171 0145 0180 0001'));
        $id = IndonesiaNomorIndukKependudukan::parse('3171 0145 0180 0001');
        self::assertSame(IndonesiaNomorIndukKependudukan::compact('3171 0145 0180 0001'), $id->value());
        self::assertSame('3171014501800001', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = IndonesiaNomorIndukKependudukan::tryParse('3171 0145 0180 0001');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(IndonesiaNomorIndukKependudukan::parse(IndonesiaNomorIndukKependudukan::compact('3171 0145 0180 0001'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"3171014501800001"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, IndonesiaNomorIndukKependudukan::isValid($value));
        if ($expected === null) {
            self::assertSame(IndonesiaNomorIndukKependudukan::compact($value), IndonesiaNomorIndukKependudukan::parse($value)->value());
        } else {
            try {
                IndonesiaNomorIndukKependudukan::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(IndonesiaNomorIndukKependudukan::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = IndonesiaNomorIndukKependudukan::compact($value);
        self::assertSame($once, IndonesiaNomorIndukKependudukan::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '3171 0145 0180 0001', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = IndonesiaNomorIndukKependudukan::validate($value);
            self::assertSame($result === null, IndonesiaNomorIndukKependudukan::isValid($value));
            $once = IndonesiaNomorIndukKependudukan::compact($value);
            self::assertSame($once, IndonesiaNomorIndukKependudukan::compact($once));
            self::assertSame($result, IndonesiaNomorIndukKependudukan::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§171 0145 0180 0001', ErrorKind::Characters);
        try {
            IndonesiaNomorIndukKependudukan::parse('§171 0145 0180 0001');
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
        $this->expect('0071014501800001', ErrorKind::Structure);
    }
}
