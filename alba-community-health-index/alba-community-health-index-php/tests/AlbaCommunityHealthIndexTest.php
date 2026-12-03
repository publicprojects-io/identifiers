<?php

declare(strict_types=1);

namespace PublicProjects\AlbaCommunityHealthIndex\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\AlbaCommunityHealthIndex\ErrorKind;
use PublicProjects\AlbaCommunityHealthIndex\IdentifierException;
use PublicProjects\AlbaCommunityHealthIndex\AlbaCommunityHealthIndex;

final class AlbaCommunityHealthIndexTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['010180 1238', null],
            ['0101801239', ErrorKind::Checksum],
            ['3201801238', ErrorKind::Date],
            ['010101001', ErrorKind::Length],
            ['§10180 1238', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, AlbaCommunityHealthIndex::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('010180 1238', null);
        self::assertTrue(AlbaCommunityHealthIndex::isValid('010180 1238'));
        $id = AlbaCommunityHealthIndex::parse('010180 1238');
        self::assertSame(AlbaCommunityHealthIndex::compact('010180 1238'), $id->value());
        self::assertSame('0101801238', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = AlbaCommunityHealthIndex::tryParse('010180 1238');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(AlbaCommunityHealthIndex::parse(AlbaCommunityHealthIndex::compact('010180 1238'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"0101801238"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, AlbaCommunityHealthIndex::isValid($value));
        if ($expected === null) {
            self::assertSame(AlbaCommunityHealthIndex::compact($value), AlbaCommunityHealthIndex::parse($value)->value());
        } else {
            try {
                AlbaCommunityHealthIndex::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(AlbaCommunityHealthIndex::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = AlbaCommunityHealthIndex::compact($value);
        self::assertSame($once, AlbaCommunityHealthIndex::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '010180 1238', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = AlbaCommunityHealthIndex::validate($value);
            self::assertSame($result === null, AlbaCommunityHealthIndex::isValid($value));
            $once = AlbaCommunityHealthIndex::compact($value);
            self::assertSame($once, AlbaCommunityHealthIndex::compact($once));
            self::assertSame($result, AlbaCommunityHealthIndex::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§10180 1238', ErrorKind::Characters);
        try {
            AlbaCommunityHealthIndex::parse('§10180 1238');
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

    public function testRejectsWrongCheckAndBadDate(): void
    {
        // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
        $this->expect('0101801239', ErrorKind::Checksum);
        // Day 32 does not exist in any month, so the date rule fires before the checksum.
        $this->expect('3201801238', ErrorKind::Date);
        // Nine digits is one short of the required ten.
        $this->expect('010101001', ErrorKind::Length);
    }
}
