// macOS: the clicks of a Force Touch trackpad. The system leaves them out while no finger rests on it.
#include "../core/ghp_engine.h"
#import <AppKit/AppKit.h>
#import <IOKit/IOKitLib.h>

namespace ghp {
namespace {

// AppKit doesn't say whether there is a trackpad that can click. Its driver does
bool can_click() {
    io_iterator_t list = 0;
    if (IOServiceGetMatchingServices(MACH_PORT_NULL, IOServiceMatching("AppleMultitouchDevice"), &list) != KERN_SUCCESS) return false;
    bool found = false;
    while (io_service_t s = IOIteratorNext(list)) {
        CFTypeRef v = IORegistryEntryCreateCFProperty(s, CFSTR("ActuationSupported"), kCFAllocatorDefault, 0);
        if (v) {
            found = found || (CFGetTypeID(v) == CFBooleanGetTypeID() && CFBooleanGetValue(static_cast<CFBooleanRef>(v)));
            CFRelease(v);
        }
        IOObjectRelease(s);
    }
    IOObjectRelease(list);
    return found;
}
void click(NSHapticFeedbackPattern p) {
    dispatch_async(dispatch_get_main_queue(), ^{ [NSHapticFeedbackManager.defaultPerformer performFeedbackPattern:p performanceTime:NSHapticFeedbackPerformanceTimeNow]; });
}

struct Trackpad : Device {
    // A trackpad can come later: looks again now and then
    std::chrono::steady_clock::time_point looked{};
    bool found = false;
    Caps caps() override {
        const auto t = std::chrono::steady_clock::now();
        if (looked.time_since_epoch().count() == 0 || t - looked > std::chrono::seconds(5)) { looked = t; found = can_click(); }
        Caps c;
        c.level = found ? Clicks : None;
        c.backend = found ? "NSHapticFeedbackManager" : "none";
        return c;
    }
    Result run(const Order& o) override {
        if (o.kind == Order::Trackpad)
            click(o.steps[0].a < 1 ? NSHapticFeedbackPatternAlignment : o.steps[0].a < 2 ? NSHapticFeedbackPatternGeneric : NSHapticFeedbackPatternLevelChange);
        return {};
    }
};

} // namespace
std::shared_ptr<Device> make_device() { return std::make_shared<Trackpad>(); }
} // namespace ghp
