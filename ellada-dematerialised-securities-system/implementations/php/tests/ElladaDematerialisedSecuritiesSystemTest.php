<?php

declare(strict_types=1);

namespace PublicProjects\ElladaDematerialisedSecuritiesSystem\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\ElladaDematerialisedSecuritiesSystem\ErrorKind;
use PublicProjects\ElladaDematerialisedSecuritiesSystem\IdentifierException;
use PublicProjects\ElladaDematerialisedSecuritiesSystem\ElladaDematerialisedSecuritiesSystem;

final class ElladaDematerialisedSecuritiesSystemTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['1234567890', null],
            ['123456789', ErrorKind::Length],
            ['§234567890', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, ElladaDematerialisedSecuritiesSystem::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('1234567890', null);
        self::assertTrue(ElladaDematerialisedSecuritiesSystem::isValid('1234567890'));
        $id = ElladaDematerialisedSecuritiesSystem::parse('1234567890');
        self::assertSame(ElladaDematerialisedSecuritiesSystem::compact('1234567890'), $id->value());
        self::assertSame('1234567890', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = ElladaDematerialisedSecuritiesSystem::tryParse('1234567890');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(ElladaDematerialisedSecuritiesSystem::parse(ElladaDematerialisedSecuritiesSystem::compact('1234567890'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"1234567890"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, ElladaDematerialisedSecuritiesSystem::isValid($value));
        if ($expected === null) {
            self::assertSame(ElladaDematerialisedSecuritiesSystem::compact($value), ElladaDematerialisedSecuritiesSystem::parse($value)->value());
        } else {
            try {
                ElladaDematerialisedSecuritiesSystem::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(ElladaDematerialisedSecuritiesSystem::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = ElladaDematerialisedSecuritiesSystem::compact($value);
        self::assertSame($once, ElladaDematerialisedSecuritiesSystem::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '1234567890', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = ElladaDematerialisedSecuritiesSystem::validate($value);
            self::assertSame($result === null, ElladaDematerialisedSecuritiesSystem::isValid($value));
            $once = ElladaDematerialisedSecuritiesSystem::compact($value);
            self::assertSame($once, ElladaDematerialisedSecuritiesSystem::compact($once));
            self::assertSame($result, ElladaDematerialisedSecuritiesSystem::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§234567890', ErrorKind::Characters);
        try {
            ElladaDematerialisedSecuritiesSystem::parse('§234567890');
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
        $this->expect('123456789', ErrorKind::Length);
    }
}
