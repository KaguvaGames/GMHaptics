// On a Mac: does Core Haptics accept what the iOS part makes, and do Apple's parser and ours read AHAP files the same way?
// bash tests/apple.sh   (a Mac has no motor for it, so nothing is played)
#import "../source/GMHaptics_gml/extensions/GMHaptics/source/src/platform/ghp_apple_pattern.h"
#import <Foundation/Foundation.h>
#include <algorithm>
#include <cmath>
#include <cstdio>
using namespace ghp;
static int good = 0, bad = 0;
#define OK(x) ((x) ? (void)++good : (void)(++bad, std::printf("FAILED line %d: %s\n", __LINE__, #x)))

static double longest(NSArray<CHHapticPattern*>* list) { double d = 0; for (CHHapticPattern* p in list) d = std::max(d, p.duration * 1000); return d; }

int main() {
    @autoreleasepool {
        for (int k = 0; k < kEffects; ++k) for (double strength : {1.0, 0.3}) {
            const Pattern e = effect(k);
            NSError* error = nil;
            NSArray<CHHapticPattern*>* list = apple_patterns(e, strength, 0.2, &error);
            if (error) std::printf("effect %d: %s\n", k, error.localizedDescription.UTF8String);
            OK(list.count > 0 && !error);
            OK(e.bends() || list.count == 1);
            const std::string text = to_ahap(e);
            NSDictionary* d = [NSJSONSerialization JSONObjectWithData:[NSData dataWithBytes:text.data() length:text.size()] options:0 error:&error];
            OK(d != nil);
            CHHapticPattern* p = [[CHHapticPattern alloc] initWithDictionary:d error:&error];
            if (!p) std::printf("effect %d as AHAP: %s\n", k, error.localizedDescription.UTF8String);
            OK(p != nil);
            // and back: what Apple writes, our reader takes
            NSDictionary* theirs = [p exportDictionaryAndReturnError:&error];
            NSData* json = theirs ? [NSJSONSerialization dataWithJSONObject:theirs options:0 error:&error] : nil;
            OK(json != nil);
            Pattern back;
            OK(json && from_ahap(std::string(static_cast<const char*>(json.bytes), json.length), back).code == Ok && back.taps.size() == e.taps.size() && back.buzzes.size() == e.buzzes.size());
            if (k == 0 && strength == 1) std::printf("Apple says a tap lasts %.0f ms, ours %.0f ms\n", longest(list), e.length());
        }
        // 50 points of a curve, a buzz longer than Apple's 30 s, fades and curves at once
        Pattern p;
        for (int i = 0; i < 50; ++i) p.intensity.push_back({i * 1500.0, (i % 3) / 2.0});
        for (int i = 0; i < 20; ++i) p.sharpness.push_back({i * 100.0 + 50, (i % 5) / 2.0 - 1});
        Buzz b;
        b.length = 70000; b.fade_in = 1000; b.fade_out = 0;
        OK(add_buzz(p, b).code == Ok);
        b.time = 10; b.fade_in = 0;
        OK(add_buzz(p, b).code == Ok && add_tap(p, {5, 1, 1}).code == Ok);
        NSError* error = nil;
        NSArray<CHHapticPattern*>* list = apple_patterns(p, 0.8, -0.3, &error);
        if (error) std::printf("%s\n", error.localizedDescription.UTF8String);
        std::printf("Apple: %lu patterns, %.0f ms\n", static_cast<unsigned long>(list.count), longest(list));
        OK(list.count == 3 && std::fabs(longest(list) - 73500) < 5); // Apple counts the curves too, and the longest ends at 73.5 s
        NSLog(@"motor for Core Haptics here: %d", CHHapticEngine.capabilitiesForHardware.supportsHaptics);
    }
    std::printf("%d passed, %d failed\n", good, bad);
    return bad != 0;
}
