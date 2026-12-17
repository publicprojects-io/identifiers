/*
 * Tests for sakartvelo_piradi_nomeri: worked examples, compaction, totality, the README examples and the scheme's own
 * cases. A plain C program with no framework: it prints every failed check and exits non-zero.
 */
#undef NDEBUG
#include <assert.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "sakartvelo_piradi_nomeri.h"

static int failures = 0;

static void check_at(bool ok, const char *what, int line) {
    if (!ok) {
        fprintf(stderr, "line %d: check failed: %s\n", line, what);
        failures++;
    }
}

/* CHECK(condition) records a failure, with its line, when the condition is false. */
#define CHECK(condition) check_at((condition), #condition, __LINE__)

static const char *const result_names[] = {"Ok", "Characters", "Length", "Checksum", "Date", "Structure"};

static const char *name_of(sakartvelo_piradi_nomeri_result result) {
    return (unsigned)result < 6 ? result_names[result] : "?";
}

static void expect_at(const char *value, sakartvelo_piradi_nomeri_result want, int line) {
    sakartvelo_piradi_nomeri_result got = sakartvelo_piradi_nomeri_validate(value);
    if (got != want) {
        fprintf(stderr, "line %d: validate(\"%s\") = %s, want %s\n", line, value, name_of(got), name_of(want));
        failures++;
    }
}

/* expect(value, want) asserts the result of validation for one value. */
#define expect(value, want) expect_at((value), (want), __LINE__)

static void expect_compact_at(const char *value, const char *want, int line) {
    char out[1024];
    size_t n = sakartvelo_piradi_nomeri_compact(value, out, sizeof out);
    if (n != strlen(want) || strcmp(out, want) != 0) {
        fprintf(stderr, "line %d: compact(\"%s\") = \"%s\", want \"%s\"\n", line, value, out, want);
        failures++;
    }
}

/* expect_compact(value, want) asserts the compact form of one value. */
#define expect_compact(value, want) expect_compact_at((value), (want), __LINE__)

/* Every worked example in spec/index.md, with its documented result. */
static const struct {
    const char *value;
    sakartvelo_piradi_nomeri_result want;
} worked[] = {
    {"01001012345", SAKARTVELO_PIRADI_NOMERI_OK},
    {"0100101234", SAKARTVELO_PIRADI_NOMERI_LENGTH},
    {"§1001012345", SAKARTVELO_PIRADI_NOMERI_CHARACTERS},
};

#define WORKED_COUNT (sizeof worked / sizeof worked[0])

static void test_example_is_valid_and_every_constructor_agrees(void) {
    expect("01001012345", SAKARTVELO_PIRADI_NOMERI_OK);
    CHECK(sakartvelo_piradi_nomeri_is_valid("01001012345"));
    sakartvelo_piradi_nomeri_value id;
    CHECK(sakartvelo_piradi_nomeri_parse("01001012345", &id) == SAKARTVELO_PIRADI_NOMERI_OK);
    CHECK(strcmp(id.compact, "01001012345") == 0);
    sakartvelo_piradi_nomeri_value again;
    CHECK(sakartvelo_piradi_nomeri_parse(id.compact, &again) == SAKARTVELO_PIRADI_NOMERI_OK);
    CHECK(strcmp(id.compact, again.compact) == 0);
    CHECK(sakartvelo_piradi_nomeri_parse("01001012345", NULL) == SAKARTVELO_PIRADI_NOMERI_CHARACTERS);
    CHECK(sakartvelo_piradi_nomeri_parse(NULL, NULL) == SAKARTVELO_PIRADI_NOMERI_CHARACTERS);
    CHECK(sakartvelo_piradi_nomeri_parse(NULL, &again) == SAKARTVELO_PIRADI_NOMERI_CHARACTERS && again.compact[0] == '\0');
}

static void test_worked_examples(void) {
    for (size_t i = 0; i < WORKED_COUNT; i++) {
        const char *value = worked[i].value;
        sakartvelo_piradi_nomeri_result want = worked[i].want;
        expect(value, want);
        CHECK(sakartvelo_piradi_nomeri_is_valid(value) == (want == SAKARTVELO_PIRADI_NOMERI_OK));
        sakartvelo_piradi_nomeri_value id;
        CHECK(sakartvelo_piradi_nomeri_parse(value, &id) == want);
        if (want == SAKARTVELO_PIRADI_NOMERI_OK) {
            char out[1024];
            sakartvelo_piradi_nomeri_compact(value, out, sizeof out);
            CHECK(strcmp(id.compact, out) == 0);
        } else {
            CHECK(id.compact[0] == '\0');
        }
    }
}

static void test_compact_is_idempotent(void) {
    expect_compact("01001012345", "01001012345");
    for (size_t i = 0; i < WORKED_COUNT; i++) {
        char once[1024];
        char twice[1024];
        sakartvelo_piradi_nomeri_compact(worked[i].value, once, sizeof once);
        sakartvelo_piradi_nomeri_compact(once, twice, sizeof twice);
        CHECK(strcmp(once, twice) == 0);
        expect(once, worked[i].want);
    }
}

static void test_compact_behaves_like_snprintf(void) {
    for (size_t i = 0; i < WORKED_COUNT; i++) {
        const char *value = worked[i].value;
        char full[1024];
        size_t n = sakartvelo_piradi_nomeri_compact(value, full, sizeof full);
        CHECK(n == strlen(full));
        CHECK(sakartvelo_piradi_nomeri_compact(value, NULL, 0) == n);
        for (size_t size = 1; size <= n + 2; size++) {
            char out[1040];
            memset(out, '#', sizeof out);
            CHECK(sakartvelo_piradi_nomeri_compact(value, out, size) == n);
            size_t kept = n < size ? n : size - 1;
            CHECK(strncmp(out, full, kept) == 0 && out[kept] == '\0');
            CHECK(out[size] == '#');
        }
    }
    char out[4] = "###";
    CHECK(sakartvelo_piradi_nomeri_compact(NULL, out, sizeof out) == 0 && out[0] == '\0');
    CHECK(sakartvelo_piradi_nomeri_compact("01001012345", NULL, 8) == strlen("01001012345"));
    CHECK(sakartvelo_piradi_nomeri_compact_n("01001012345", strlen("01001012345"), NULL, 8) == strlen("01001012345"));
    CHECK(sakartvelo_piradi_nomeri_validate(NULL) == SAKARTVELO_PIRADI_NOMERI_CHARACTERS && !sakartvelo_piradi_nomeri_is_valid(NULL));
}

/* Validates and compacts one value; the results must be in range and agree with each other. */
static void exercise(const char *value) {
    sakartvelo_piradi_nomeri_result result = sakartvelo_piradi_nomeri_validate(value);
    CHECK((unsigned)result <= (unsigned)SAKARTVELO_PIRADI_NOMERI_STRUCTURE);
    CHECK(sakartvelo_piradi_nomeri_is_valid(value) == (result == SAKARTVELO_PIRADI_NOMERI_OK));
    char small[8];
    size_t n = sakartvelo_piradi_nomeri_compact(value, small, sizeof small);
    char *full = malloc(n + 1);
    CHECK(full != NULL);
    if (full != NULL) {
        CHECK(sakartvelo_piradi_nomeri_compact(value, full, n + 1) == n && strlen(full) <= n);
        CHECK(sakartvelo_piradi_nomeri_validate(full) == result);
        free(full);
    }
}

static void test_validation_is_total(void) {
    static const char *const singles[] = {"\xc3\xa9", "\xe2\x82\xac", "\xf0\x9d\x9f\x98", "\001", "a", "Z", "-", " "};
    static const char *const doubles[] = {"\xc3\xa9", "\xc3\x9f", "\xc3\x91", "\xf0\x9d\x9f\x98"};
    const char *example = "01001012345";
    size_t n = strlen(example);
    char buf[512];
    /* Replace each character (code point) of the example, and each pair, by multi-byte ones. */
    for (size_t i = 0; i < n;) {
        size_t len = 1;
        while (i + len < n && ((unsigned char)example[i + len] & 0xC0u) == 0x80u) {
            len++;
        }
        for (size_t k = 0; k < sizeof singles / sizeof singles[0]; k++) {
            snprintf(buf, sizeof buf, "%.*s%s%s", (int)i, example, singles[k], example + i + len);
            exercise(buf);
        }
        size_t next = i + len;
        if (next < n) {
            size_t len2 = 1;
            while (next + len2 < n && ((unsigned char)example[next + len2] & 0xC0u) == 0x80u) {
                len2++;
            }
            for (size_t k = 0; k < sizeof doubles / sizeof doubles[0]; k++) {
                snprintf(buf, sizeof buf, "%.*s%s%s", (int)i, example, doubles[k], example + next + len2);
                exercise(buf);
            }
        }
        i = next;
    }
    /* Repeated characters of every length up to 40. */
    static const char *const fills[] = {"0", "9", "A", "\xc3\xa9", "\xe2\x82\xac", "\xc2\xa7"};
    for (size_t k = 0; k < sizeof fills / sizeof fills[0]; k++) {
        buf[0] = '\0';
        for (size_t count = 0; count < 40; count++) {
            exercise(buf);
            strcat(buf, fills[k]);
        }
    }
    /* Very long strings, with and without separators: the heap path of validation. */
    static const char *const units[] = {"0", "1-", "A ", "\xc3\xa9", "01001012345"};
    for (size_t k = 0; k < sizeof units / sizeof units[0]; k++) {
        size_t unit = strlen(units[k]);
        size_t total = 300000 / unit * unit;
        char *big = malloc(total + 1);
        CHECK(big != NULL);
        if (big == NULL) {
            continue;
        }
        for (size_t at = 0; at < total; at += unit) {
            memcpy(big + at, units[k], unit);
        }
        big[total] = '\0';
        exercise(big);
        free(big);
    }
    /* A NUL byte inside a string given with its length. */
    sakartvelo_piradi_nomeri_result nul_res = sakartvelo_piradi_nomeri_validate_n("01001012345" "\0", 12);
    CHECK(nul_res != SAKARTVELO_PIRADI_NOMERI_OK && (unsigned)nul_res <= (unsigned)SAKARTVELO_PIRADI_NOMERI_STRUCTURE);
    CHECK(!sakartvelo_piradi_nomeri_is_valid_n("01001012345" "\0", 12));
    CHECK(sakartvelo_piradi_nomeri_validate_n(NULL, 0) == SAKARTVELO_PIRADI_NOMERI_CHARACTERS && !sakartvelo_piradi_nomeri_is_valid_n(NULL, 0));
    CHECK(sakartvelo_piradi_nomeri_validate_n("01001012345", strlen("01001012345")) == SAKARTVELO_PIRADI_NOMERI_OK);
    CHECK(sakartvelo_piradi_nomeri_is_valid_n("01001012345", strlen("01001012345")));
    char nul_out[8];
    CHECK(sakartvelo_piradi_nomeri_compact_n("\0", 1, nul_out, sizeof nul_out) == 1 && nul_out[0] == '\0');
    /* Invalid UTF-8 is a string too. */
    exercise("\xff\xfe");
    exercise("\x80");
    exercise("");
}

static void test_errors_name_the_rule_and_never_echo_the_input(void) {
    CHECK(sakartvelo_piradi_nomeri_validate("§1001012345") == SAKARTVELO_PIRADI_NOMERI_CHARACTERS);
    const char *text = sakartvelo_piradi_nomeri_describe(sakartvelo_piradi_nomeri_validate("§1001012345"));
    CHECK(strcmp(text, "characters that cannot appear in this identifier") == 0);
    CHECK(strstr(text, "\xc2\xa7") == NULL);
    CHECK(strcmp(sakartvelo_piradi_nomeri_describe(SAKARTVELO_PIRADI_NOMERI_CHECKSUM), "the check digit or check letter does not match") == 0);
    CHECK(strcmp(sakartvelo_piradi_nomeri_describe(SAKARTVELO_PIRADI_NOMERI_OK), "valid") == 0);
    CHECK(strcmp(sakartvelo_piradi_nomeri_describe((sakartvelo_piradi_nomeri_result)99), "unknown result") == 0);
    CHECK(SAKARTVELO_PIRADI_NOMERI_OK == 0 && SAKARTVELO_PIRADI_NOMERI_CHARACTERS == 1 && SAKARTVELO_PIRADI_NOMERI_LENGTH == 2 && SAKARTVELO_PIRADI_NOMERI_CHECKSUM == 3 && SAKARTVELO_PIRADI_NOMERI_DATE == 4 && SAKARTVELO_PIRADI_NOMERI_STRUCTURE == 5);
}

/* ---------------------------------------------------------------------------------------------
 * The README's code examples, compiled and run here so that the README cannot drift from the
 * code. Generated from the same snippets as the README. */

/* README: 1. Validate what the user typed */
#include <assert.h>
#include "sakartvelo_piradi_nomeri.h"

void example_validate(void) {
    const char *typed = "01001012345";
    if (sakartvelo_piradi_nomeri_validate(typed) == SAKARTVELO_PIRADI_NOMERI_OK) {
        /* Accept the value. */
    }
    assert(sakartvelo_piradi_nomeri_is_valid(typed));
}

/* README: 2. Tell the user what is wrong */
#include <assert.h>
#include <string.h>
#include "sakartvelo_piradi_nomeri.h"

static const char *message(sakartvelo_piradi_nomeri_result result) {
    switch (result) {
    case SAKARTVELO_PIRADI_NOMERI_OK:
        return "";
    case SAKARTVELO_PIRADI_NOMERI_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case SAKARTVELO_PIRADI_NOMERI_LENGTH:
        return "This number has the wrong number of characters.";
    case SAKARTVELO_PIRADI_NOMERI_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case SAKARTVELO_PIRADI_NOMERI_DATE:
        return "The date of birth in this number is not a real date.";
    case SAKARTVELO_PIRADI_NOMERI_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(sakartvelo_piradi_nomeri_validate("§1001012345")), "This number contains characters that are not allowed.") == 0);
}

/* README: 3. Keep the validated value */
#include <assert.h>
#include <string.h>
#include "sakartvelo_piradi_nomeri.h"

void example_parse(void) {
    sakartvelo_piradi_nomeri_value id;
    if (sakartvelo_piradi_nomeri_parse("01001012345", &id) == SAKARTVELO_PIRADI_NOMERI_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "01001012345") == 0);
    }
}

/* README: 4. Normalize before storing */
#include <assert.h>
#include <string.h>
#include "sakartvelo_piradi_nomeri.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = sakartvelo_piradi_nomeri_compact("01001012345", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "01001012345") == 0);
}

/* README: 5. Check many values at once */
#include <assert.h>
#include "sakartvelo_piradi_nomeri.h"

void example_many(void) {
    const char *inputs[] = {"01001012345", "§1001012345", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (sakartvelo_piradi_nomeri_is_valid(inputs[i])) {
            accepted++;
        } else {
            problems++;
        }
    }
    assert(accepted == 1 && problems == 2);
}

/* README: 6. Describe an invalid value */
#include <assert.h>
#include <string.h>
#include "sakartvelo_piradi_nomeri.h"

void example_describe(void) {
    sakartvelo_piradi_nomeri_result result = sakartvelo_piradi_nomeri_validate("§1001012345");
    assert(result == SAKARTVELO_PIRADI_NOMERI_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(sakartvelo_piradi_nomeri_describe(result), "characters that cannot appear in this identifier") == 0);
}

/* ---------------------------------------------------------------------------------------------
 * Scheme-specific cases, ported from the Rust crate's tests. */

static void test_covers_worked_cases(void) {
    expect("0100101234", SAKARTVELO_PIRADI_NOMERI_LENGTH);
}

int main(void) {
    test_example_is_valid_and_every_constructor_agrees();
    test_worked_examples();
    test_compact_is_idempotent();
    test_compact_behaves_like_snprintf();
    test_validation_is_total();
    test_errors_name_the_rule_and_never_echo_the_input();
    example_validate();
    example_message();
    example_parse();
    example_compact();
    example_many();
    example_describe();
    test_covers_worked_cases();
    if (failures != 0) {
        fprintf(stderr, "sakartvelo_piradi_nomeri: %d check(s) failed\n", failures);
        return EXIT_FAILURE;
    }
    printf("sakartvelo_piradi_nomeri: all tests passed\n");
    return EXIT_SUCCESS;
}
