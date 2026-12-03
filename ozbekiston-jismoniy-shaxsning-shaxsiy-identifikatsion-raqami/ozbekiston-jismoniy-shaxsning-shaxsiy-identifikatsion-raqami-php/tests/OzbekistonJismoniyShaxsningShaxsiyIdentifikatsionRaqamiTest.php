<?php

declare(strict_types=1);

namespace PublicProjects\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami\ErrorKind;
use PublicProjects\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami\IdentifierException;
use PublicProjects\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami\OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami;

final class OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqamiTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['31234567890123', null],
            ['3123456789012', ErrorKind::Length],
            ['01234567890123', ErrorKind::Structure],
            ['§1234567890123', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('31234567890123', null);
        self::assertTrue(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::isValid('31234567890123'));
        $id = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::parse('31234567890123');
        self::assertSame(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::compact('31234567890123'), $id->value());
        self::assertSame('31234567890123', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::tryParse('31234567890123');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::parse(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::compact('31234567890123'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"31234567890123"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::isValid($value));
        if ($expected === null) {
            self::assertSame(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::compact($value), OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::parse($value)->value());
        } else {
            try {
                OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::compact($value);
        self::assertSame($once, OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '31234567890123', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::validate($value);
            self::assertSame($result === null, OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::isValid($value));
            $once = OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::compact($value);
            self::assertSame($once, OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::compact($once));
            self::assertSame($result, OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§1234567890123', ErrorKind::Characters);
        try {
            OzbekistonJismoniyShaxsningShaxsiyIdentifikatsionRaqami::parse('§1234567890123');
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
        $this->expect('3123456789012', ErrorKind::Length);
        $this->expect('01234567890123', ErrorKind::Structure);
    }
}
