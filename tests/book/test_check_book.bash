#!/usr/bin/env bash
# Tests check_book.pl on pages that this test writes, one tree for each check.
#
# usage: test_check_book.bash --output NEW_DIRECTORY [--program FILE]
#
# --program names the checker (default: check_book.pl beside this test), so that a changed copy can be tested.
# Exit status: 0 when every check passed, 1 when one failed, 2 when the test could not run.
set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly HERE
declare -i PASSED=0 FAILED=0
OUTPUT=""
PROGRAM="${HERE}/check_book.pl"

function die {
    printf "test_check_book: %s\n" "$1" >&2
    exit 2
}

# Writes one page of a tree: tree, path below it, body.
function page {
    mkdir -p "$(dirname "${OUTPUT}/$1/$2")" || die "cannot create a page directory"
    printf '<!DOCTYPE html>\n<html><body>\n%s\n</body></html>\n' "$3" > "${OUTPUT}/$1/$2"
}

# Runs the checker on a tree and compares its exit status and whole output.
function check {
    local name="$1" status="$2" expected="$3" actual rc
    actual="$(perl "${PROGRAM}" "${OUTPUT}/${name}" 2>&1)"
    rc=$?
    if [[ "${rc}" == "${status}" && "${actual}" == "${expected}" ]]; then
        PASSED+=1
        printf "[ PASS ] %s\n" "${name}"
        return 0
    fi
    FAILED+=1
    printf "[ FAIL ] %s\n" "${name}"
    printf "  Expected : status %s, %s\n" "${status}" "${expected//$'\n'/ | }"
    printf "  Actual   : status %s, %s\n" "${rc}" "${actual//$'\n'/ | }"
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --output) OUTPUT="${2:-}"; shift 2 ;;
        --program) PROGRAM="${2:-}"; shift 2 ;;
        *) die "usage: test_check_book.bash --output NEW_DIRECTORY [--program FILE]" ;;
    esac
done
[[ -n "${OUTPUT}" ]] || die "--output is required"
[[ -r "${PROGRAM}" ]] || die "cannot read the checker"
mkdir "${OUTPUT}" || die "cannot create ${OUTPUT}"

page missing-page index.html '<a href="gone.html">x</a>'
check missing-page 1 $'index.html: gone.html: missing file\n1 pages, 1 links, 1 broken'

page missing-anchor index.html '<a href="b.html#gone">x</a>'
page missing-anchor b.html '<h2 id="here"><a href="#here">B</a></h2>'
check missing-anchor 1 $'index.html: b.html#gone: missing anchor\n2 pages, 2 links, 1 broken'

page missing-file index.html '<img src="gone.png">'
check missing-file 1 $'index.html: gone.png: missing file\n1 pages, 1 links, 1 broken'

page relative-link sub/a.html '<a href="b.html">b</a> <a href="../top.html#here">t</a>'
page relative-link sub/b.html '<p id="b">b</p>'
page relative-link top.html '<p id="here">t</p>'
check relative-link 0 '3 pages, 2 links, 0 broken'

page same-page-anchor sub/a.html '<h2 id="sec">A</h2> <a href="#sec">s</a>'
check same-page-anchor 0 '1 pages, 1 links, 0 broken'

page other-site sub/a.html '<a href="https://example.org/x.html#y">o</a> <a href="a.html">a</a>'
check other-site 0 '1 pages, 1 links, 0 broken'

page counts a.html '<a href="b.html">b</a> <a href="b.html">again</a> <a href="a.html">a</a>'
page counts b.html '<a href="a.html">a</a>'
check counts 0 '2 pages, 4 links, 0 broken'

mkdir "${OUTPUT}/nothing-read" || die "cannot create the empty tree"
check nothing-read 3 $'0 pages, 0 links, 0 broken\nnothing was read'

printf "%d passed, %d failed\n" "${PASSED}" "${FAILED}"
[[ ${FAILED} -eq 0 ]]
