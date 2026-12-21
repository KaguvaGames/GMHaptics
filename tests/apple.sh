#!/bin/bash
# See apple_test.mm. Needs a Mac with Xcode
set -e
cd "$(dirname "$0")"
S=../source/GMHaptics_gml/extensions/GMHaptics/source/src
O="${OUT:-$(mktemp -d)}"; mkdir -p "$O"
clang++ -std=c++17 -fobjc-arc -g -Wall -Wextra -Wshadow -fsanitize=address,undefined apple_test.mm $S/platform/ghp_apple_pattern.mm \
    $S/core/ghp_pattern.cpp $S/core/ghp_effects.cpp $S/core/ghp_ahap.cpp $S/core/ghp_sound.cpp -framework Foundation -framework CoreHaptics -o "$O/apple_test"
"$O/apple_test"
