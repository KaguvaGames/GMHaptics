#!/bin/bash
# The C++ alone. SAN=1: address and undefined behaviour sanitizers, SAN=thread: thread sanitizer (not with MinGW).
# Any argument: also print what each effect turns into
set -e
cd "$(dirname "$0")"
S=../source/GMHaptics_gml/extensions/GMHaptics/source/src/core
F="-std=c++17 -O1 -g -Wall -Wextra -Wshadow -pthread -I$S"
[ "${SAN:-}" = 1 ] && F="$F -fsanitize=address,undefined"
[ "${SAN:-}" = thread ] && F="$F -fsanitize=thread"
O="${OUT:-$(mktemp -d)}"; mkdir -p "$O"
${CXX:-g++} $F core_test.cpp $S/*.cpp -o "$O/core_test"
"$O/core_test" "$@"
