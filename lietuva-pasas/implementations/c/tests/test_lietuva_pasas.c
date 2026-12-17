/*
 * Tests for lietuva_pasas: worked examples, compaction, totality, the README examples and the scheme's own
 * cases. A plain C program with no framework: it prints every failed check and exits non-zero.
 */
#undef NDEBUG
#include <assert.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "lietuva_pasas.h"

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

static const char *name_of(lietuva_pasas_result result) {
    return (unsigned)result < 6 ? result_names[result] : "?";
}

static void expect_at(const char *value, lietuva_pasas_result want, int line) {
    lietuva_pasas_result got = lietuva_pasas_validate(value);
    if (got != want) {
        fprintf(stderr, "line %d: validate(\"%s\") = %s, want %s\n", line, value, name_of(got), name_of(want));
        failures++;
    }
}

/* expect(value, want) asserts the result of validation for one value. */
#define expect(value, want) expect_at((value), (want), __LINE__)

static void expect_compact_at(const char *value, const char *want, int line) {
    char out[1024];
    size_t n = lietuva_pasas_compact(value, out, sizeof out);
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
    lietuva_pasas_result want;
} worked[] = {
    {"12345678", LIETUVA_PASAS_OK},
    {"1234567", LIETUVA_PASAS_LENGTH},
    {"§2345678", LIETUVA_PASAS_CHARACTERS},
};

#define WORKED_COUNT (sizeof worked / sizeof worked[0])

static void test_example_is_valid_and_every_constructor_agrees(void) {
    expect("12345678", LIETUVA_PASAS_OK);
    CHECK(lietuva_pasas_is_valid("12345678"));
    lietuva_pasas_value id;
    CHECK(lietuva_pasas_parse("12345678", &id) == LIETUVA_PASAS_OK);
    CHECK(strcmp(id.compact, "12345678") == 0);
    lietuva_pasas_value again;
    CHECK(lietuva_pasas_parse(id.compact, &again) == LIETUVA_PASAS_OK);
    CHECK(strcmp(id.compact, again.compact) == 0);
    CHECK(lietuva_pasas_parse("12345678", NULL) == LIETUVA_PASAS_CHARACTERS);
    CHECK(lietuva_pasas_parse(NULL, NULL) == LIETUVA_PASAS_CHARACTERS);
    CHECK(lietuva_pasas_parse(NULL, &again) == LIETUVA_PASAS_CHARACTERS && again.compact[0] == '\0');
}

static void test_worked_examples(void) {
    for (size_t i = 0; i < WORKED_COUNT; i++) {
        const char *value = worked[i].value;
        lietuva_pasas_result want = worked[i].want;
        expect(value, want);
        CHECK(lietuva_pasas_is_valid(value) == (want == LIETUVA_PASAS_OK));
        lietuva_pasas_value id;
        CHECK(lietuva_pasas_parse(value, &id) == want);
        if (want == LIETUVA_PASAS_OK) {
            char out[1024];
            lietuva_pasas_compact(value, out, sizeof out);
            CHECK(strcmp(id.compact, out) == 0);
        } else {
            CHECK(id.compact[0] == '\0');
        }
    }
}

static void test_compact_is_idempotent(void) {
    expect_compact("12345678", "12345678");
    for (size_t i = 0; i < WORKED_COUNT; i++) {
        char once[1024];
        char twice[1024];
        lietuva_pasas_compact(worked[i].value, once, sizeof once);
        lietuva_pasas_compact(once, twice, sizeof twice);
        CHECK(strcmp(once, twice) == 0);
        expect(once, worked[i].want);
    }
}

static void test_compact_behaves_like_snprintf(void) {
    for (size_t i = 0; i < WORKED_COUNT; i++) {
        const char *value = worked[i].value;
        char full[1024];
        size_t n = lietuva_pasas_compact(value, full, sizeof full);
        CHECK(n == strlen(full));
        CHECK(lietuva_pasas_compact(value, NULL, 0) == n);
        for (size_t size = 1; size <= n + 2; size++) {
            char out[1040];
            memset(out, '#', sizeof out);
            CHECK(lietuva_pasas_compact(value, out, size) == n);
            size_t kept = n < size ? n : size - 1;
            CHECK(strncmp(out, full, kept) == 0 && out[kept] == '\0');
            CHECK(out[size] == '#');
        }
    }
    char out[4] = "###";
    CHECK(lietuva_pasas_compact(NULL, out, sizeof out) == 0 && out[0] == '\0');
    CHECK(lietuva_pasas_compact("12345678", NULL, 8) == strlen("12345678"));
    CHECK(lietuva_pasas_compact_n("12345678", strlen("12345678"), NULL, 8) == strlen("12345678"));
    CHECK(lietuva_pasas_validate(NULL) == LIETUVA_PASAS_CHARACTERS && !lietuva_pasas_is_valid(NULL));
}

/* Validates and compacts one value; the results must be in range and agree with each other. */
static void exercise(const char *value) {
    lietuva_pasas_result result = lietuva_pasas_validate(value);
    CHECK((unsigned)result <= (unsigned)LIETUVA_PASAS_STRUCTURE);
    CHECK(lietuva_pasas_is_valid(value) == (result == LIETUVA_PASAS_OK));
    char small[8];
    size_t n = lietuva_pasas_compact(value, small, sizeof small);
    char *full = malloc(n + 1);
    CHECK(full != NULL);
    if (full != NULL) {
        CHECK(lietuva_pasas_compact(value, full, n + 1) == n && strlen(full) <= n);
        CHECK(lietuva_pasas_validate(full) == result);
        free(full);
    }
}

static void test_validation_is_total(void) {
    static const char *const singles[] = {"\xc3\xa9", "\xe2\x82\xac", "\xf0\x9d\x9f\x98", "\001", "a", "Z", "-", " "};
    static const char *const doubles[] = {"\xc3\xa9", "\xc3\x9f", "\xc3\x91", "\xf0\x9d\x9f\x98"};
    const char *example = "12345678";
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
    static const char *const units[] = {"0", "1-", "A ", "\xc3\xa9", "12345678"};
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
    lietuva_pasas_result nul_res = lietuva_pasas_validate_n("12345678" "\0", 9);
    CHECK(nul_res != LIETUVA_PASAS_OK && (unsigned)nul_res <= (unsigned)LIETUVA_PASAS_STRUCTURE);
    CHECK(!lietuva_pasas_is_valid_n("12345678" "\0", 9));
    CHECK(lietuva_pasas_validate_n(NULL, 0) == LIETUVA_PASAS_CHARACTERS && !lietuva_pasas_is_valid_n(NULL, 0));
    CHECK(lietuva_pasas_validate_n("12345678", strlen("12345678")) == LIETUVA_PASAS_OK);
    CHECK(lietuva_pasas_is_valid_n("12345678", strlen("12345678")));
    char nul_out[8];
    CHECK(lietuva_pasas_compact_n("\0", 1, nul_out, sizeof nul_out) == 1 && nul_out[0] == '\0');
    /* Invalid UTF-8 is a string too. */
    exercise("\xff\xfe");
    exercise("\x80");
    exercise("");
}

static void test_errors_name_the_rule_and_never_echo_the_input(void) {
    CHECK(lietuva_pasas_validate("§2345678") == LIETUVA_PASAS_CHARACTERS);
    const char *text = lietuva_pasas_describe(lietuva_pasas_validate("§2345678"));
    CHECK(strcmp(text, "characters that cannot appear in this identifier") == 0);
    CHECK(strstr(text, "\xc2\xa7") == NULL);
    CHECK(strcmp(lietuva_pasas_describe(LIETUVA_PASAS_CHECKSUM), "the check digit or check letter does not match") == 0);
    CHECK(strcmp(lietuva_pasas_describe(LIETUVA_PASAS_OK), "valid") == 0);
    CHECK(strcmp(lietuva_pasas_describe((lietuva_pasas_result)99), "unknown result") == 0);
    CHECK(LIETUVA_PASAS_OK == 0 && LIETUVA_PASAS_CHARACTERS == 1 && LIETUVA_PASAS_LENGTH == 2 && LIETUVA_PASAS_CHECKSUM == 3 && LIETUVA_PASAS_DATE == 4 && LIETUVA_PASAS_STRUCTURE == 5);
}

/* ---------------------------------------------------------------------------------------------
 * The README's code examples, compiled and run here so that the README cannot drift from the
 * code. Generated from the same snippets as the README. */

/* README: 1. Validate what the user typed */
#include <assert.h>
#include "lietuva_pasas.h"

void example_validate(void) {
    const char *typed = "12345678";
    if (lietuva_pasas_validate(typed) == LIETUVA_PASAS_OK) {
        /* Accept the value. */
    }
    assert(lietuva_pasas_is_valid(typed));
}

/* README: 2. Tell the user what is wrong */
#include <assert.h>
#include <string.h>
#include "lietuva_pasas.h"

static const char *message(lietuva_pasas_result result) {
    switch (result) {
    case LIETUVA_PASAS_OK:
        return "";
    case LIETUVA_PASAS_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case LIETUVA_PASAS_LENGTH:
        return "This number has the wrong number of characters.";
    case LIETUVA_PASAS_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case LIETUVA_PASAS_DATE:
        return "The date of birth in this number is not a real date.";
    case LIETUVA_PASAS_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(lietuva_pasas_validate("§2345678")), "This number contains characters that are not allowed.") == 0);
}

/* README: 3. Keep the validated value */
#include <assert.h>
#include <string.h>
#include "lietuva_pasas.h"

void example_parse(void) {
    lietuva_pasas_value id;
    if (lietuva_pasas_parse("12345678", &id) == LIETUVA_PASAS_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "12345678") == 0);
    }
}

/* README: 4. Normalize before storing */
#include <assert.h>
#include <string.h>
#include "lietuva_pasas.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = lietuva_pasas_compact("12345678", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "12345678") == 0);
}

/* README: 5. Check many values at once */
#include <assert.h>
#include "lietuva_pasas.h"

void example_many(void) {
    const char *inputs[] = {"12345678", "§2345678", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (lietuva_pasas_is_valid(inputs[i])) {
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
#include "lietuva_pasas.h"

void example_describe(void) {
    lietuva_pasas_result result = lietuva_pasas_validate("§2345678");
    assert(result == LIETUVA_PASAS_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(lietuva_pasas_describe(result), "characters that cannot appear in this identifier") == 0);
}

/* ---------------------------------------------------------------------------------------------
 * Scheme-specific cases, ported from the Rust crate's tests. */

static void test_covers_worked_cases(void) {
    expect("1234567", LIETUVA_PASAS_LENGTH);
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
        fprintf(stderr, "lietuva_pasas: %d check(s) failed\n", failures);
        return EXIT_FAILURE;
    }
    printf("lietuva_pasas: all tests passed\n");
    return EXIT_SUCCESS;
}
