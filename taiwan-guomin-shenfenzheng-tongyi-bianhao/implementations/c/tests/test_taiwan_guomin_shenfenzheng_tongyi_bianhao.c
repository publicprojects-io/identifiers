/*
 * Tests for taiwan_guomin_shenfenzheng_tongyi_bianhao: worked examples, compaction, totality, the README examples and the scheme's own
 * cases. A plain C program with no framework: it prints every failed check and exits non-zero.
 */
#undef NDEBUG
#include <assert.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "taiwan_guomin_shenfenzheng_tongyi_bianhao.h"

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

static const char *name_of(taiwan_guomin_shenfenzheng_tongyi_bianhao_result result) {
    return (unsigned)result < 6 ? result_names[result] : "?";
}

static void expect_at(const char *value, taiwan_guomin_shenfenzheng_tongyi_bianhao_result want, int line) {
    taiwan_guomin_shenfenzheng_tongyi_bianhao_result got = taiwan_guomin_shenfenzheng_tongyi_bianhao_validate(value);
    if (got != want) {
        fprintf(stderr, "line %d: validate(\"%s\") = %s, want %s\n", line, value, name_of(got), name_of(want));
        failures++;
    }
}

/* expect(value, want) asserts the result of validation for one value. */
#define expect(value, want) expect_at((value), (want), __LINE__)

static void expect_compact_at(const char *value, const char *want, int line) {
    char out[1024];
    size_t n = taiwan_guomin_shenfenzheng_tongyi_bianhao_compact(value, out, sizeof out);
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
    taiwan_guomin_shenfenzheng_tongyi_bianhao_result want;
} worked[] = {
    {"A123456789", TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK},
    {"A12345678", TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_LENGTH},
    {"0123456789", TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_STRUCTURE},
    {"B123456789", TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHECKSUM},
    {"§123456789", TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS},
};

#define WORKED_COUNT (sizeof worked / sizeof worked[0])

static void test_example_is_valid_and_every_constructor_agrees(void) {
    expect("A123456789", TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK);
    CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_is_valid("A123456789"));
    taiwan_guomin_shenfenzheng_tongyi_bianhao_value id;
    CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_parse("A123456789", &id) == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK);
    CHECK(strcmp(id.compact, "A123456789") == 0);
    taiwan_guomin_shenfenzheng_tongyi_bianhao_value again;
    CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_parse(id.compact, &again) == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK);
    CHECK(strcmp(id.compact, again.compact) == 0);
    CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_parse("A123456789", NULL) == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS);
    CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_parse(NULL, NULL) == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS);
    CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_parse(NULL, &again) == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS && again.compact[0] == '\0');
}

static void test_worked_examples(void) {
    for (size_t i = 0; i < WORKED_COUNT; i++) {
        const char *value = worked[i].value;
        taiwan_guomin_shenfenzheng_tongyi_bianhao_result want = worked[i].want;
        expect(value, want);
        CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_is_valid(value) == (want == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK));
        taiwan_guomin_shenfenzheng_tongyi_bianhao_value id;
        CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_parse(value, &id) == want);
        if (want == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK) {
            char out[1024];
            taiwan_guomin_shenfenzheng_tongyi_bianhao_compact(value, out, sizeof out);
            CHECK(strcmp(id.compact, out) == 0);
        } else {
            CHECK(id.compact[0] == '\0');
        }
    }
}

static void test_compact_is_idempotent(void) {
    expect_compact("A123456789", "A123456789");
    for (size_t i = 0; i < WORKED_COUNT; i++) {
        char once[1024];
        char twice[1024];
        taiwan_guomin_shenfenzheng_tongyi_bianhao_compact(worked[i].value, once, sizeof once);
        taiwan_guomin_shenfenzheng_tongyi_bianhao_compact(once, twice, sizeof twice);
        CHECK(strcmp(once, twice) == 0);
        expect(once, worked[i].want);
    }
}

static void test_compact_behaves_like_snprintf(void) {
    for (size_t i = 0; i < WORKED_COUNT; i++) {
        const char *value = worked[i].value;
        char full[1024];
        size_t n = taiwan_guomin_shenfenzheng_tongyi_bianhao_compact(value, full, sizeof full);
        CHECK(n == strlen(full));
        CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_compact(value, NULL, 0) == n);
        for (size_t size = 1; size <= n + 2; size++) {
            char out[1040];
            memset(out, '#', sizeof out);
            CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_compact(value, out, size) == n);
            size_t kept = n < size ? n : size - 1;
            CHECK(strncmp(out, full, kept) == 0 && out[kept] == '\0');
            CHECK(out[size] == '#');
        }
    }
    char out[4] = "###";
    CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_compact(NULL, out, sizeof out) == 0 && out[0] == '\0');
    CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_compact("A123456789", NULL, 8) == strlen("A123456789"));
    CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_compact_n("A123456789", strlen("A123456789"), NULL, 8) == strlen("A123456789"));
    CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_validate(NULL) == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS && !taiwan_guomin_shenfenzheng_tongyi_bianhao_is_valid(NULL));
}

/* Validates and compacts one value; the results must be in range and agree with each other. */
static void exercise(const char *value) {
    taiwan_guomin_shenfenzheng_tongyi_bianhao_result result = taiwan_guomin_shenfenzheng_tongyi_bianhao_validate(value);
    CHECK((unsigned)result <= (unsigned)TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_STRUCTURE);
    CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_is_valid(value) == (result == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK));
    char small[8];
    size_t n = taiwan_guomin_shenfenzheng_tongyi_bianhao_compact(value, small, sizeof small);
    char *full = malloc(n + 1);
    CHECK(full != NULL);
    if (full != NULL) {
        CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_compact(value, full, n + 1) == n && strlen(full) <= n);
        CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_validate(full) == result);
        free(full);
    }
}

static void test_validation_is_total(void) {
    static const char *const singles[] = {"\xc3\xa9", "\xe2\x82\xac", "\xf0\x9d\x9f\x98", "\001", "a", "Z", "-", " "};
    static const char *const doubles[] = {"\xc3\xa9", "\xc3\x9f", "\xc3\x91", "\xf0\x9d\x9f\x98"};
    const char *example = "A123456789";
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
    static const char *const units[] = {"0", "1-", "A ", "\xc3\xa9", "A123456789"};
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
    taiwan_guomin_shenfenzheng_tongyi_bianhao_result nul_res = taiwan_guomin_shenfenzheng_tongyi_bianhao_validate_n("A123456789" "\0", 11);
    CHECK(nul_res != TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK && (unsigned)nul_res <= (unsigned)TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_STRUCTURE);
    CHECK(!taiwan_guomin_shenfenzheng_tongyi_bianhao_is_valid_n("A123456789" "\0", 11));
    CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_validate_n(NULL, 0) == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS && !taiwan_guomin_shenfenzheng_tongyi_bianhao_is_valid_n(NULL, 0));
    CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_validate_n("A123456789", strlen("A123456789")) == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK);
    CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_is_valid_n("A123456789", strlen("A123456789")));
    char nul_out[8];
    CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_compact_n("\0", 1, nul_out, sizeof nul_out) == 1 && nul_out[0] == '\0');
    /* Invalid UTF-8 is a string too. */
    exercise("\xff\xfe");
    exercise("\x80");
    exercise("");
}

static void test_errors_name_the_rule_and_never_echo_the_input(void) {
    CHECK(taiwan_guomin_shenfenzheng_tongyi_bianhao_validate("§123456789") == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS);
    const char *text = taiwan_guomin_shenfenzheng_tongyi_bianhao_describe(taiwan_guomin_shenfenzheng_tongyi_bianhao_validate("§123456789"));
    CHECK(strcmp(text, "characters that cannot appear in this identifier") == 0);
    CHECK(strstr(text, "\xc2\xa7") == NULL);
    CHECK(strcmp(taiwan_guomin_shenfenzheng_tongyi_bianhao_describe(TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHECKSUM), "the check digit or check letter does not match") == 0);
    CHECK(strcmp(taiwan_guomin_shenfenzheng_tongyi_bianhao_describe(TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK), "valid") == 0);
    CHECK(strcmp(taiwan_guomin_shenfenzheng_tongyi_bianhao_describe((taiwan_guomin_shenfenzheng_tongyi_bianhao_result)99), "unknown result") == 0);
    CHECK(TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK == 0 && TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS == 1 && TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_LENGTH == 2 && TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHECKSUM == 3 && TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_DATE == 4 && TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_STRUCTURE == 5);
}

/* ---------------------------------------------------------------------------------------------
 * The README's code examples, compiled and run here so that the README cannot drift from the
 * code. Generated from the same snippets as the README. */

/* README: 1. Validate what the user typed */
#include <assert.h>
#include "taiwan_guomin_shenfenzheng_tongyi_bianhao.h"

void example_validate(void) {
    const char *typed = "A123456789";
    if (taiwan_guomin_shenfenzheng_tongyi_bianhao_validate(typed) == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK) {
        /* Accept the value. */
    }
    assert(taiwan_guomin_shenfenzheng_tongyi_bianhao_is_valid(typed));
}

/* README: 2. Tell the user what is wrong */
#include <assert.h>
#include <string.h>
#include "taiwan_guomin_shenfenzheng_tongyi_bianhao.h"

static const char *message(taiwan_guomin_shenfenzheng_tongyi_bianhao_result result) {
    switch (result) {
    case TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK:
        return "";
    case TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_LENGTH:
        return "This number has the wrong number of characters.";
    case TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_DATE:
        return "The date of birth in this number is not a real date.";
    case TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(taiwan_guomin_shenfenzheng_tongyi_bianhao_validate("§123456789")), "This number contains characters that are not allowed.") == 0);
}

/* README: 3. Keep the validated value */
#include <assert.h>
#include <string.h>
#include "taiwan_guomin_shenfenzheng_tongyi_bianhao.h"

void example_parse(void) {
    taiwan_guomin_shenfenzheng_tongyi_bianhao_value id;
    if (taiwan_guomin_shenfenzheng_tongyi_bianhao_parse("A123456789", &id) == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "A123456789") == 0);
    }
}

/* README: 4. Normalize before storing */
#include <assert.h>
#include <string.h>
#include "taiwan_guomin_shenfenzheng_tongyi_bianhao.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = taiwan_guomin_shenfenzheng_tongyi_bianhao_compact("A123456789", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "A123456789") == 0);
}

/* README: 5. Check many values at once */
#include <assert.h>
#include "taiwan_guomin_shenfenzheng_tongyi_bianhao.h"

void example_many(void) {
    const char *inputs[] = {"A123456789", "§123456789", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (taiwan_guomin_shenfenzheng_tongyi_bianhao_is_valid(inputs[i])) {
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
#include "taiwan_guomin_shenfenzheng_tongyi_bianhao.h"

void example_describe(void) {
    taiwan_guomin_shenfenzheng_tongyi_bianhao_result result = taiwan_guomin_shenfenzheng_tongyi_bianhao_validate("§123456789");
    assert(result == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(taiwan_guomin_shenfenzheng_tongyi_bianhao_describe(result), "characters that cannot appear in this identifier") == 0);
}

/* ---------------------------------------------------------------------------------------------
 * Scheme-specific cases, ported from the Rust crate's tests. */

static void test_covers_worked_cases(void) {
    expect("0123456789", TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_STRUCTURE);
    expect("B123456789", TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHECKSUM);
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
        fprintf(stderr, "taiwan_guomin_shenfenzheng_tongyi_bianhao: %d check(s) failed\n", failures);
        return EXIT_FAILURE;
    }
    printf("taiwan_guomin_shenfenzheng_tongyi_bianhao: all tests passed\n");
    return EXIT_SUCCESS;
}
