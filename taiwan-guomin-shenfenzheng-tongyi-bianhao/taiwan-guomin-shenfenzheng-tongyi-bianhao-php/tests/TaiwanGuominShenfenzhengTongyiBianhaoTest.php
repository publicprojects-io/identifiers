<?php

declare(strict_types=1);

namespace PublicProjects\TaiwanGuominShenfenzhengTongyiBianhao\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\TaiwanGuominShenfenzhengTongyiBianhao\ErrorKind;
use PublicProjects\TaiwanGuominShenfenzhengTongyiBianhao\IdentifierException;
use PublicProjects\TaiwanGuominShenfenzhengTongyiBianhao\TaiwanGuominShenfenzhengTongyiBianhao;

final class TaiwanGuominShenfenzhengTongyiBianhaoTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['A123456789', null],
            ['A12345678', ErrorKind::Length],
            ['0123456789', ErrorKind::Structure],
            ['B123456789', ErrorKind::Checksum],
            ['§123456789', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, TaiwanGuominShenfenzhengTongyiBianhao::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('A123456789', null);
        self::assertTrue(TaiwanGuominShenfenzhengTongyiBianhao::isValid('A123456789'));
        $id = TaiwanGuominShenfenzhengTongyiBianhao::parse('A123456789');
        self::assertSame(TaiwanGuominShenfenzhengTongyiBianhao::compact('A123456789'), $id->value());
        self::assertSame('A123456789', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = TaiwanGuominShenfenzhengTongyiBianhao::tryParse('A123456789');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(TaiwanGuominShenfenzhengTongyiBianhao::parse(TaiwanGuominShenfenzhengTongyiBianhao::compact('A123456789'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"A123456789"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, TaiwanGuominShenfenzhengTongyiBianhao::isValid($value));
        if ($expected === null) {
            self::assertSame(TaiwanGuominShenfenzhengTongyiBianhao::compact($value), TaiwanGuominShenfenzhengTongyiBianhao::parse($value)->value());
        } else {
            try {
                TaiwanGuominShenfenzhengTongyiBianhao::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(TaiwanGuominShenfenzhengTongyiBianhao::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = TaiwanGuominShenfenzhengTongyiBianhao::compact($value);
        self::assertSame($once, TaiwanGuominShenfenzhengTongyiBianhao::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', 'A123456789', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = TaiwanGuominShenfenzhengTongyiBianhao::validate($value);
            self::assertSame($result === null, TaiwanGuominShenfenzhengTongyiBianhao::isValid($value));
            $once = TaiwanGuominShenfenzhengTongyiBianhao::compact($value);
            self::assertSame($once, TaiwanGuominShenfenzhengTongyiBianhao::compact($once));
            self::assertSame($result, TaiwanGuominShenfenzhengTongyiBianhao::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§123456789', ErrorKind::Characters);
        try {
            TaiwanGuominShenfenzhengTongyiBianhao::parse('§123456789');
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
        $this->expect('0123456789', ErrorKind::Structure);
        $this->expect('B123456789', ErrorKind::Checksum);
    }
}
