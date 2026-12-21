// Our patterns as Core Haptics' own. Used on iOS; tests/apple_test.mm tries it on a Mac.
#pragma once
#include "../core/ghp_pattern.h"
#import <CoreHaptics/CoreHaptics.h>

namespace ghp {
// They play together. One is enough unless the pattern has curves or fades (Pattern::bends)
NSArray<CHHapticPattern*>* apple_patterns(const Pattern& p, double strength, double sharper, NSError** error); // nil: error
}
