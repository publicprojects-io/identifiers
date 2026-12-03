#!/bin/sh
# Lint (php -l), analyse (PHPStan, level max with strict rules, warnings as errors) and test
# (PHPUnit, failing on any warning, notice or deprecation) generated PHP packages, inside one
# php:8.3-cli container. PHP need not be installed on the host; Docker (or Podman) must be.
# PHPUnit and PHPStan are installed once, with the composer:2 image, into $PHP_TOOLS.
# Usage: generator/php/check.sh package-dir...
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../.." && pwd)
DOCKER=${DOCKER:-docker}
IMAGE=${PHP_IMAGE:-php:8.3-cli}
PHP_TOOLS=${PHP_TOOLS:-$ROOT/target/php-tools}
if [ ! -x "$PHP_TOOLS/vendor/bin/phpunit" ] || [ ! -x "$PHP_TOOLS/vendor/bin/phpstan" ]; then
    mkdir -p "$PHP_TOOLS"
    "$DOCKER" run --rm -v "$PHP_TOOLS":/tools -w /tools composer:2 sh -c \
        'echo {} > composer.json && composer config platform.php 8.1.0 && composer require --dev -q --no-interaction --no-progress "phpunit/phpunit:^10.5 || ^11.5" phpstan/phpstan:^2.1 phpstan/phpstan-strict-rules:^2.0' >/dev/null || exit 2
fi
pkgs=""
for pkg in "$@"; do pkgs="$pkgs $(cd "$pkg" && pwd)"; done
# Package directories outside ROOT are mounted at their own paths too.
mounts="-v $ROOT:$ROOT -v $PHP_TOOLS:$PHP_TOOLS"
for pkg in $pkgs; do
    case "$pkg" in "$ROOT"/*) ;; *) mounts="$mounts -v $pkg:$pkg" ;; esac
done
# shellcheck disable=SC2086
"$DOCKER" run --rm $mounts -e PHP_TOOLS="$PHP_TOOLS" -e HERE="$HERE" "$IMAGE" sh -c '
fail=0; n=0
cat > /tmp/phpstan.neon <<NEON
includes:
    - $PHP_TOOLS/vendor/phpstan/phpstan-strict-rules/rules.neon
parameters:
    level: max
    reportUnmatchedIgnoredErrors: true
    tmpDir: /tmp/phpstan
NEON
for pkg in "$@"; do
    n=$((n+1)); log=/tmp/log
    : > $log
    ok=1
    for f in "$pkg"/src/*.php "$pkg"/tests/*.php; do
        php -d error_reporting=-1 -l "$f" >/dev/null 2>>$log || ok=0
    done
    if [ $ok = 1 ]; then
        (cd "$pkg" && PHP_PACKAGE="$pkg" php -d memory_limit=1G "$PHP_TOOLS/vendor/bin/phpstan" analyse --no-progress --error-format=raw \
            -c /tmp/phpstan.neon -a "$HERE/check-bootstrap.php" src tests >>$log 2>&1) || ok=0
    fi
    if [ $ok = 1 ]; then
        (cd "$pkg" && PHP_PACKAGE="$pkg" php -d error_reporting=-1 -d zend.assertions=1 "$PHP_TOOLS/vendor/bin/phpunit" \
            --configuration phpunit.xml.dist --bootstrap "$HERE/check-bootstrap.php" --no-progress --do-not-cache-result >>$log 2>&1) || ok=0
    fi
    rm -rf "$pkg/.phpunit.cache" "$pkg/.phpunit.result.cache"
    if [ $ok = 0 ]; then
        echo "FAIL $(basename "$pkg")"; grep -v "^\s*$" $log | head -25; fail=$((fail+1))
    fi
done
echo "packages failing: $fail of $n"
[ "$fail" -eq 0 ]
' check $pkgs
