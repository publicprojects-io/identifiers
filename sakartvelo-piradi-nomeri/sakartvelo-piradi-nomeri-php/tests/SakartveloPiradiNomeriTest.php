<?php

declare(strict_types=1);

namespace PublicProjects\SakartveloPiradiNomeri\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\SakartveloPiradiNomeri\ErrorKind;
use PublicProjects\SakartveloPiradiNomeri\IdentifierException;
use PublicProjects\SakartveloPiradiNomeri\SakartveloPiradiNomeri;

final class SakartveloPiradiNomeriTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['01001012345', null],
            ['0100101234', ErrorKind::Length],
            ['§1001012345', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, SakartveloPiradiNomeri::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('01001012345', null);
        self::assertTrue(SakartveloPiradiNomeri::isValid('01001012345'));
        $id = SakartveloPiradiNomeri::parse('01001012345');
        self::assertSame(SakartveloPiradiNomeri::compact('01001012345'), $id->value());
        self::assertSame('01001012345', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = SakartveloPiradiNomeri::tryParse('01001012345');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(SakartveloPiradiNomeri::parse(SakartveloPiradiNomeri::compact('01001012345'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"01001012345"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, SakartveloPiradiNomeri::isValid($value));
        if ($expected === null) {
            self::assertSame(SakartveloPiradiNomeri::compact($value), SakartveloPiradiNomeri::parse($value)->value());
        } else {
            try {
                SakartveloPiradiNomeri::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(SakartveloPiradiNomeri::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = SakartveloPiradiNomeri::compact($value);
        self::assertSame($once, SakartveloPiradiNomeri::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '01001012345', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = SakartveloPiradiNomeri::validate($value);
            self::assertSame($result === null, SakartveloPiradiNomeri::isValid($value));
            $once = SakartveloPiradiNomeri::compact($value);
            self::assertSame($once, SakartveloPiradiNomeri::compact($once));
            self::assertSame($result, SakartveloPiradiNomeri::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§1001012345', ErrorKind::Characters);
        try {
            SakartveloPiradiNomeri::parse('§1001012345');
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
        $this->expect('0100101234', ErrorKind::Length);
    }
}
