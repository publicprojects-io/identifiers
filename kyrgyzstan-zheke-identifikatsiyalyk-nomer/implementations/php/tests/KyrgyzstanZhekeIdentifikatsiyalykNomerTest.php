<?php

declare(strict_types=1);

namespace PublicProjects\KyrgyzstanZhekeIdentifikatsiyalykNomer\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\KyrgyzstanZhekeIdentifikatsiyalykNomer\ErrorKind;
use PublicProjects\KyrgyzstanZhekeIdentifikatsiyalykNomer\IdentifierException;
use PublicProjects\KyrgyzstanZhekeIdentifikatsiyalykNomer\KyrgyzstanZhekeIdentifikatsiyalykNomer;

final class KyrgyzstanZhekeIdentifikatsiyalykNomerTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['21501199010012', null],
            ['2150119901001', ErrorKind::Length],
            ['01501199010012', ErrorKind::Structure],
            ['23002199010012', ErrorKind::Date],
            ['12902200050011', null],
            ['§1501199010012', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, KyrgyzstanZhekeIdentifikatsiyalykNomer::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('21501199010012', null);
        self::assertTrue(KyrgyzstanZhekeIdentifikatsiyalykNomer::isValid('21501199010012'));
        $id = KyrgyzstanZhekeIdentifikatsiyalykNomer::parse('21501199010012');
        self::assertSame(KyrgyzstanZhekeIdentifikatsiyalykNomer::compact('21501199010012'), $id->value());
        self::assertSame('21501199010012', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = KyrgyzstanZhekeIdentifikatsiyalykNomer::tryParse('21501199010012');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(KyrgyzstanZhekeIdentifikatsiyalykNomer::parse(KyrgyzstanZhekeIdentifikatsiyalykNomer::compact('21501199010012'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"21501199010012"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, KyrgyzstanZhekeIdentifikatsiyalykNomer::isValid($value));
        if ($expected === null) {
            self::assertSame(KyrgyzstanZhekeIdentifikatsiyalykNomer::compact($value), KyrgyzstanZhekeIdentifikatsiyalykNomer::parse($value)->value());
        } else {
            try {
                KyrgyzstanZhekeIdentifikatsiyalykNomer::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(KyrgyzstanZhekeIdentifikatsiyalykNomer::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = KyrgyzstanZhekeIdentifikatsiyalykNomer::compact($value);
        self::assertSame($once, KyrgyzstanZhekeIdentifikatsiyalykNomer::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '21501199010012', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = KyrgyzstanZhekeIdentifikatsiyalykNomer::validate($value);
            self::assertSame($result === null, KyrgyzstanZhekeIdentifikatsiyalykNomer::isValid($value));
            $once = KyrgyzstanZhekeIdentifikatsiyalykNomer::compact($value);
            self::assertSame($once, KyrgyzstanZhekeIdentifikatsiyalykNomer::compact($once));
            self::assertSame($result, KyrgyzstanZhekeIdentifikatsiyalykNomer::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§1501199010012', ErrorKind::Characters);
        try {
            KyrgyzstanZhekeIdentifikatsiyalykNomer::parse('§1501199010012');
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
        $this->expect('2150119901001', ErrorKind::Length);
        $this->expect('01501199010012', ErrorKind::Structure);
        $this->expect('23002199010012', ErrorKind::Date);
        $this->expect('12902200050011', null);
    }
}
