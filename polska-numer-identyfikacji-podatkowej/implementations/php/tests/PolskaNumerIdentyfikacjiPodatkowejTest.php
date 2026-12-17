<?php

declare(strict_types=1);

namespace PublicProjects\PolskaNumerIdentyfikacjiPodatkowej\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\PolskaNumerIdentyfikacjiPodatkowej\ErrorKind;
use PublicProjects\PolskaNumerIdentyfikacjiPodatkowej\IdentifierException;
use PublicProjects\PolskaNumerIdentyfikacjiPodatkowej\PolskaNumerIdentyfikacjiPodatkowej;

final class PolskaNumerIdentyfikacjiPodatkowejTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['123-456-32-18', null],
            ['526-025-02-74', null],
            ['526-025-02', ErrorKind::Length],
            ['0234563218', ErrorKind::Checksum],
            ['§23-456-32-18', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, PolskaNumerIdentyfikacjiPodatkowej::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('123-456-32-18', null);
        self::assertTrue(PolskaNumerIdentyfikacjiPodatkowej::isValid('123-456-32-18'));
        $id = PolskaNumerIdentyfikacjiPodatkowej::parse('123-456-32-18');
        self::assertSame(PolskaNumerIdentyfikacjiPodatkowej::compact('123-456-32-18'), $id->value());
        self::assertSame('1234563218', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = PolskaNumerIdentyfikacjiPodatkowej::tryParse('123-456-32-18');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(PolskaNumerIdentyfikacjiPodatkowej::parse(PolskaNumerIdentyfikacjiPodatkowej::compact('123-456-32-18'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"1234563218"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, PolskaNumerIdentyfikacjiPodatkowej::isValid($value));
        if ($expected === null) {
            self::assertSame(PolskaNumerIdentyfikacjiPodatkowej::compact($value), PolskaNumerIdentyfikacjiPodatkowej::parse($value)->value());
        } else {
            try {
                PolskaNumerIdentyfikacjiPodatkowej::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(PolskaNumerIdentyfikacjiPodatkowej::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = PolskaNumerIdentyfikacjiPodatkowej::compact($value);
        self::assertSame($once, PolskaNumerIdentyfikacjiPodatkowej::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '123-456-32-18', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = PolskaNumerIdentyfikacjiPodatkowej::validate($value);
            self::assertSame($result === null, PolskaNumerIdentyfikacjiPodatkowej::isValid($value));
            $once = PolskaNumerIdentyfikacjiPodatkowej::compact($value);
            self::assertSame($once, PolskaNumerIdentyfikacjiPodatkowej::compact($once));
            self::assertSame($result, PolskaNumerIdentyfikacjiPodatkowej::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§23-456-32-18', ErrorKind::Characters);
        try {
            PolskaNumerIdentyfikacjiPodatkowej::parse('§23-456-32-18');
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
        $this->expect('0234563218', ErrorKind::Checksum);
    }
}
