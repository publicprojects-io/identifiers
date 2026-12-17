<?php

declare(strict_types=1);

namespace PublicProjects\FranceNumeroDIdentificationAuRepertoire\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\FranceNumeroDIdentificationAuRepertoire\ErrorKind;
use PublicProjects\FranceNumeroDIdentificationAuRepertoire\IdentifierException;
use PublicProjects\FranceNumeroDIdentificationAuRepertoire\FranceNumeroDIdentificationAuRepertoire;

final class FranceNumeroDIdentificationAuRepertoireTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['2 55 08 14 168 025 38', null],
            ['185072C12345600', ErrorKind::Characters],
            ['1850775123456', ErrorKind::Length],
            ['1850775123456x1', ErrorKind::Characters],
            ['A55081416802538', ErrorKind::Structure],
            ['055081416802538', ErrorKind::Checksum],
            ['§ 55 08 14 168 025 38', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, FranceNumeroDIdentificationAuRepertoire::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('2 55 08 14 168 025 38', null);
        self::assertTrue(FranceNumeroDIdentificationAuRepertoire::isValid('2 55 08 14 168 025 38'));
        $id = FranceNumeroDIdentificationAuRepertoire::parse('2 55 08 14 168 025 38');
        self::assertSame(FranceNumeroDIdentificationAuRepertoire::compact('2 55 08 14 168 025 38'), $id->value());
        self::assertSame('255081416802538', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = FranceNumeroDIdentificationAuRepertoire::tryParse('2 55 08 14 168 025 38');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(FranceNumeroDIdentificationAuRepertoire::parse(FranceNumeroDIdentificationAuRepertoire::compact('2 55 08 14 168 025 38'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"255081416802538"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, FranceNumeroDIdentificationAuRepertoire::isValid($value));
        if ($expected === null) {
            self::assertSame(FranceNumeroDIdentificationAuRepertoire::compact($value), FranceNumeroDIdentificationAuRepertoire::parse($value)->value());
        } else {
            try {
                FranceNumeroDIdentificationAuRepertoire::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(FranceNumeroDIdentificationAuRepertoire::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = FranceNumeroDIdentificationAuRepertoire::compact($value);
        self::assertSame($once, FranceNumeroDIdentificationAuRepertoire::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '2 55 08 14 168 025 38', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = FranceNumeroDIdentificationAuRepertoire::validate($value);
            self::assertSame($result === null, FranceNumeroDIdentificationAuRepertoire::isValid($value));
            $once = FranceNumeroDIdentificationAuRepertoire::compact($value);
            self::assertSame($once, FranceNumeroDIdentificationAuRepertoire::compact($once));
            self::assertSame($result, FranceNumeroDIdentificationAuRepertoire::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§ 55 08 14 168 025 38', ErrorKind::Characters);
        try {
            FranceNumeroDIdentificationAuRepertoire::parse('§ 55 08 14 168 025 38');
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
        $this->expect('A55081416802538', ErrorKind::Structure);
        $this->expect('055081416802538', ErrorKind::Checksum);
    }
}
