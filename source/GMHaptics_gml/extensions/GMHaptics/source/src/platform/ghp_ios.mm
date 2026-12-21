// iOS: Core Haptics for patterns, UIKit for the system's own feedback
#include "../core/ghp_engine.h"
#import "ghp_apple_pattern.h"
#import <AVFoundation/AVFoundation.h>
#import <UIKit/UIKit.h>
#include <map>
#include <mutex>

namespace ghp {
namespace {

Result failure(NSError* e, const char* what) { return {Failed, std::string(what) + (e ? std::string(": ") + e.localizedDescription.UTF8String : "")}; }

struct Phone : Device {
    struct Playing { NSArray<id<CHHapticAdvancedPatternPlayer>>* players; bool live; };
    std::mutex lock;
    CHHapticEngine* engine = nil;
    bool running = false;
    std::map<int, Playing> playing;
    const bool found = CHHapticEngine.capabilitiesForHardware.supportsHaptics;

    Phone() {
        NSNotificationCenter* c = NSNotificationCenter.defaultCenter;
        [c addObserverForName:UIApplicationDidEnterBackgroundNotification object:nil queue:nil usingBlock:^(NSNotification*) { Engine::get().app_left(); }];
        [c addObserverForName:UIApplicationWillEnterForegroundNotification object:nil queue:nil usingBlock:^(NSNotification*) { Engine::get().app_back(); }];
    }
    Caps caps() override {
        Caps c;
        c.level = found ? Full : None;
        c.mixes = true;
        c.backend = found ? "Core Haptics" : "none";
        return c;
    }

    // The engine runs. With lock held
    Result ready() {
        NSError* e = nil;
        if (!engine) {
            engine = [[CHHapticEngine alloc] initAndReturnError:&e];
            if (!engine) return failure(e, "Core Haptics did not start");
            engine.playsHapticsOnly = YES; // leaves the game's sound alone, and is quicker
            engine.autoShutdownEnabled = YES; // sleeps by itself when nothing plays
            engine.stoppedHandler = ^(CHHapticEngineStoppedReason reason) {
                { std::lock_guard<std::mutex> g(lock); running = false; }
                if (reason == CHHapticEngineStoppedReasonAudioSessionInterrupt || reason == CHHapticEngineStoppedReasonSystemError) Engine::get().system_stopped();
            };
            engine.resetHandler = ^{ // the system's haptic server started again: players from before are of no use
                { std::lock_guard<std::mutex> g(lock); running = false; playing.clear(); }
                Engine::get().device_reset();
            };
        }
        if (!running) {
            if (![engine startAndReturnError:&e]) return failure(e, "Core Haptics did not start");
            running = true;
        }
        return {};
    }
    void prepare() override { std::lock_guard<std::mutex> g(lock); (void)ready(); }

    void silence(int player) {
        const auto i = playing.find(player);
        if (i == playing.end()) return;
        for (id<CHHapticAdvancedPatternPlayer> p in i->second.players) [p stopAtTime:CHHapticTimeImmediate error:nil];
        playing.erase(i);
    }
    static NSArray<CHHapticDynamicParameter*>* controls(double strength, double sharper) {
        return @[ [[CHHapticDynamicParameter alloc] initWithParameterID:CHHapticDynamicParameterIDHapticIntensityControl value:static_cast<float>(unit(strength)) relativeTime:0],
                  [[CHHapticDynamicParameter alloc] initWithParameterID:CHHapticDynamicParameterIDHapticSharpnessControl value:static_cast<float>(sharper) relativeTime:0] ];
    }
    Result start(const Voice& v, double strength, double offset) override {
        std::lock_guard<std::mutex> g(lock);
        Result r = begin(v, strength * v.gain, offset);
        if (r.code) { // the engine may have fallen asleep at this moment: wake it, once
            running = false;
            r = begin(v, strength * v.gain, offset);
        }
        return r;
    }
    Result begin(const Voice& v, double strength, double offset) { // with lock held
        @autoreleasepool {
            const Result r = ready();
            if (r.code) return r;
            NSError* e = nil;
            const bool live = v.live(); // else strength is part of the pattern: a tap at its start can't wait for a control
            NSArray<CHHapticPattern*>* patterns = apple_patterns(*v.pattern, live ? 1 : strength, live ? 0 : v.sharper, &e);
            if (!patterns) return failure(e, "Core Haptics refused the pattern");
            NSMutableArray<id<CHHapticAdvancedPatternPlayer>>* players = [NSMutableArray array];
            for (CHHapticPattern* q in patterns) {
                id<CHHapticAdvancedPatternPlayer> p = [engine createAdvancedPlayerWithPattern:q error:&e];
                if (!p) return failure(e, "Core Haptics made no player");
                if (v.loop) { p.loopEnd = v.length / 1000; p.loopEnabled = YES; }
                [players addObject:p];
            }
            silence(v.id); // the one before, when this is a change
            // several start at one moment, not one after the other
            const NSTimeInterval at = players.count > 1 ? engine.currentTime + 0.004 : CHHapticTimeImmediate;
            for (id<CHHapticAdvancedPatternPlayer> p in players) {
                if (live) [p sendParameters:controls(strength, v.sharper) atTime:CHHapticTimeImmediate error:nil];
                if (![p startAtTime:at error:&e]) {
                    for (id<CHHapticAdvancedPatternPlayer> q in players) [q stopAtTime:CHHapticTimeImmediate error:nil];
                    return failure(e, "Core Haptics did not play");
                }
                if (offset > 1) [p seekToOffset:offset / 1000 error:nil];
                if (live) [p sendParameters:controls(strength, v.sharper) atTime:CHHapticTimeImmediate error:nil]; // before the start it may not count
            }
            playing[v.id] = {players, live};
            return {};
        }
    }
    Result change(const Voice& v, double strength, double offset) override {
        {
            std::lock_guard<std::mutex> g(lock);
            const auto i = playing.find(v.id);
            if (i == playing.end()) return {};
            if (i->second.live) {
                NSError* e = nil;
                for (id<CHHapticAdvancedPatternPlayer> p in i->second.players)
                    if (![p sendParameters:controls(strength * v.gain, v.sharper) atTime:CHHapticTimeImmediate error:&e]) return failure(e, "Core Haptics did not change the pattern");
                return {};
            }
        }
        return start(v, strength, offset);
    }
    void stop(int id, bool finished) override {
        std::lock_guard<std::mutex> g(lock);
        if (!finished) { silence(id); return; }
        const auto i = playing.find(id);
        if (i == playing.end()) return;
        NSArray* players = i->second.players; // the last tap may still swing: let go of them later
        playing.erase(i);
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{ (void)players.count; });
    }

    Result feedback(int kind, double strength) override {
        if (strength <= 0) return {};
        dispatch_async(dispatch_get_main_queue(), ^{
            static UISelectionFeedbackGenerator* selection = [UISelectionFeedbackGenerator new];
            static UINotificationFeedbackGenerator* notes = [UINotificationFeedbackGenerator new];
            static NSMutableDictionary<NSNumber*, UIImpactFeedbackGenerator*>* impacts = [NSMutableDictionary dictionary];
            const auto hit = [&](UIImpactFeedbackStyle style, double s) {
                UIImpactFeedbackGenerator* g = impacts[@(style)];
                if (!g) impacts[@(style)] = g = [[UIImpactFeedbackGenerator alloc] initWithStyle:style];
                [g impactOccurredWithIntensity:s * strength];
                [g prepare]; // the next one comes quicker
            };
            switch (kind) {
            case 0: hit(UIImpactFeedbackStyleLight, 1); break;
            case 1: hit(UIImpactFeedbackStyleMedium, 1); break;
            case 2: hit(UIImpactFeedbackStyleHeavy, 1); break;
            case 3: hit(UIImpactFeedbackStyleSoft, 1); break;
            case 4: hit(UIImpactFeedbackStyleRigid, 1); break;
            case 5: [selection selectionChanged]; [selection prepare]; break;
            case 6: [notes notificationOccurred:UINotificationFeedbackTypeSuccess]; break;
            case 7: [notes notificationOccurred:UINotificationFeedbackTypeWarning]; break;
            case 8: [notes notificationOccurred:UINotificationFeedbackTypeError]; break;
            case 9: hit(UIImpactFeedbackStyleRigid, 0.8); break;  // ToggleOn: from here on iOS has no feedback of that name
            case 10: hit(UIImpactFeedbackStyleRigid, 0.5); break; // ToggleOff
            case 11: hit(UIImpactFeedbackStyleMedium, 1); break;  // LongPress
            case 12: hit(UIImpactFeedbackStyleLight, 0.7); break; // KeyPress
            default: hit(UIImpactFeedbackStyleSoft, 0.8); break;  // DragStart
            }
        });
        return {};
    }
    Result while_recording(bool on) override {
        NSError* e = nil;
        return [AVAudioSession.sharedInstance setAllowHapticsAndSystemSoundsDuringRecording:on error:&e] ? Result{} : failure(e, "the audio session refused it");
    }
};

} // namespace
std::shared_ptr<Device> make_device() { return std::make_shared<Phone>(); }
} // namespace ghp
