<?php

declare(strict_types=1);

namespace PublicProjects\AlKuwaytAlRaqmAlMadani\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\AlKuwaytAlRaqmAlMadani\ErrorKind;
use PublicProjects\AlKuwaytAlRaqmAlMadani\IdentifierException;
use PublicProjects\AlKuwaytAlRaqmAlMadani\AlKuwaytAlRaqmAlMadani;

final class AlKuwaytAlRaqmAlMadaniTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['290011501239', null],
            ['29001150123', ErrorKind::Length],
            ['190011501239', ErrorKind::Structure],
            ['290013501239', ErrorKind::Date],
            ['290011501238', ErrorKind::Checksum],
            ['290011501247', null],
            ['000000000027', ErrorKind::Structure],
            ['§90011501239', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, AlKuwaytAlRaqmAlMadani::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('290011501239', null);
        self::assertTrue(AlKuwaytAlRaqmAlMadani::isValid('290011501239'));
        $id = AlKuwaytAlRaqmAlMadani::parse('290011501239');
        self::assertSame(AlKuwaytAlRaqmAlMadani::compact('290011501239'), $id->value());
        self::assertSame('290011501239', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = AlKuwaytAlRaqmAlMadani::tryParse('290011501239');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(AlKuwaytAlRaqmAlMadani::parse(AlKuwaytAlRaqmAlMadani::compact('290011501239'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"290011501239"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, AlKuwaytAlRaqmAlMadani::isValid($value));
        if ($expected === null) {
            self::assertSame(AlKuwaytAlRaqmAlMadani::compact($value), AlKuwaytAlRaqmAlMadani::parse($value)->value());
        } else {
            try {
                AlKuwaytAlRaqmAlMadani::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(AlKuwaytAlRaqmAlMadani::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = AlKuwaytAlRaqmAlMadani::compact($value);
        self::assertSame($once, AlKuwaytAlRaqmAlMadani::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '290011501239', -1, PREG_SPLIT_NO_EMPTY);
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
            $result = AlKuwaytAlRaqmAlMadani::validate($value);
            self::assertSame($result === null, AlKuwaytAlRaqmAlMadani::isValid($value));
            $once = AlKuwaytAlRaqmAlMadani::compact($value);
            self::assertSame($once, AlKuwaytAlRaqmAlMadani::compact($once));
            self::assertSame($result, AlKuwaytAlRaqmAlMadani::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§90011501239', ErrorKind::Characters);
        try {
            AlKuwaytAlRaqmAlMadani::parse('§90011501239');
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
        $this->expect('29001150123', ErrorKind::Length);
        $this->expect('190011501239', ErrorKind::Structure);
        $this->expect('290013501239', ErrorKind::Date);
        $this->expect('290011501238', ErrorKind::Checksum);
        $this->expect('290011501247', null);
        $this->expect('000000000027', ErrorKind::Structure);
    }
}
