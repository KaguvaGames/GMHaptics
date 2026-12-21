#!/bin/bash
# Copies the repo's sources (no build outputs) from this laptop to the Ubuntu VM (~/Github/GMHaptics).
# sync.sh core copies only the C++ sources and the tests.
set -e
cd "$(dirname "$0")/../../.."
FROM=GMHaptics
[ "$1" = core ] && FROM="GMHaptics/tests GMHaptics/source/GMHaptics_gml/extensions/GMHaptics/source/src"
# (m: the time of now, as ninja waits for ever when the clocks of the two machines differ)
tar cf - --exclude=out --exclude='_work*' --exclude='*.dll' --exclude='*.dylib' --exclude='*.so' --exclude='*.zip' \
  --exclude='*.xcframework' --exclude='*.wasm' --exclude=.git $FROM | ssh ubuntuvm 'mkdir -p ~/Github && cd ~/Github && tar xmf -' 2>/dev/null
