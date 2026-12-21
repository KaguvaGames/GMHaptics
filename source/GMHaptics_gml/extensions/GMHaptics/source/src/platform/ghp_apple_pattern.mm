#import "ghp_apple_pattern.h"
#include <algorithm>
#include <cmath>

// A pattern becomes one or more of Apple's, which start together. Apple's curves change everything in their pattern, but a
// fade belongs to one buzz: so each buzz that fades gets a pattern, and a curve, of its own.
namespace ghp {
namespace {

constexpr double kBuzz = 30000;  // Apple's longest event
constexpr std::size_t kCurve = 16;

CHHapticEventParameter* value(CHHapticEventParameterID id, double v) { return [[CHHapticEventParameter alloc] initWithParameterID:id value:static_cast<float>(v)]; }

void add_curve(NSMutableArray<CHHapticParameterCurve*>* out, CHHapticDynamicParameterID id, const std::vector<Point>& c) {
    for (std::size_t i = 0; i < c.size(); i += kCurve - 1) {
        const std::size_t last = std::min(c.size(), i + kCurve);
        NSMutableArray<CHHapticParameterCurveControlPoint*>* points = [NSMutableArray array];
        for (std::size_t k = i; k < last; ++k)
            [points addObject:[[CHHapticParameterCurveControlPoint alloc] initWithRelativeTime:(c[k].time - c[i].time) / 1000 value:static_cast<float>(c[k].value)]];
        [out addObject:[[CHHapticParameterCurve alloc] initWithParameterID:id controlPoints:points relativeTime:c[i].time / 1000]];
        if (last == c.size()) break;
    }
}
std::vector<Point> scaled(std::vector<Point> c, double none, double factor, double plus, double low) {
    if (!c.empty() && c.front().time > 0) c.insert(c.begin(), {Point{0, none}, Point{c.front().time, none}});
    if (c.empty()) c.push_back({0, none});
    for (Point& p : c) p.value = std::min(1.0, std::max(low, p.value * factor + plus));
    return c;
}
void add_buzz_event(NSMutableArray<CHHapticEvent*>* events, const Buzz& b) {
    for (double at = 0; at < b.length; at += kBuzz) {
        NSMutableArray<CHHapticEventParameter*>* q = [NSMutableArray arrayWithObjects:value(CHHapticEventParameterIDHapticIntensity, b.intensity),
                                                                                        value(CHHapticEventParameterIDHapticSharpness, b.sharpness), nil];
        if (b.shaped) {
            if (at == 0) [q addObject:value(CHHapticEventParameterIDAttackTime, b.attack)];
            if (at + kBuzz >= b.length) [q addObject:value(CHHapticEventParameterIDReleaseTime, b.release)];
            [q addObject:value(CHHapticEventParameterIDDecayTime, b.decay)];
            [q addObject:value(CHHapticEventParameterIDSustained, b.sustained ? 1 : 0)];
        }
        [events addObject:[[CHHapticEvent alloc] initWithEventType:CHHapticEventTypeHapticContinuous
                                                        parameters:q
                                                      relativeTime:(b.time + at) / 1000
                                                          duration:std::min(kBuzz, b.length - at) / 1000]];
        if (b.shaped && !b.sustained) break;
    }
}
bool fades(const Buzz& b) { return !b.shaped && (b.fade_in > 0 || b.fade_out > 0); }

} // namespace

NSArray<CHHapticPattern*>* apple_patterns(const Pattern& p, double strength, double sharper, NSError** error) {
    NSMutableArray<CHHapticPattern*>* out = [NSMutableArray array];
    const bool curved = !p.intensity.empty() || !p.sharpness.empty();
    const auto finish = [&](NSArray<CHHapticEvent*>* events, NSArray<CHHapticParameterCurve*>* curves) {
        if (events.count == 0) return true;
        CHHapticPattern* q = [[CHHapticPattern alloc] initWithEvents:events parameterCurves:curves error:error];
        if (q) [out addObject:q];
        return q != nil;
    };

    NSMutableArray<CHHapticEvent*>* events = [NSMutableArray array];
    for (const Tap& t : p.taps) { // each has the curves' values of its moment
        const double i = t.intensity * curve_at(p.intensity, t.time, 1) * strength;
        const double s = unit(t.sharpness + curve_at(p.sharpness, t.time, 0) + sharper);
        [events addObject:[[CHHapticEvent alloc] initWithEventType:CHHapticEventTypeHapticTransient
                                                        parameters:@[ value(CHHapticEventParameterIDHapticIntensity, i), value(CHHapticEventParameterIDHapticSharpness, s) ]
                                                      relativeTime:t.time / 1000]];
    }
    if (!p.bends()) {
        for (Buzz b : p.buzzes) {
            b.intensity *= strength;
            b.sharpness = unit(b.sharpness + sharper);
            add_buzz_event(events, b);
        }
        return finish(events, @[]) ? out : nil;
    }
    if (!finish(events, @[])) return nil;

    events = [NSMutableArray array];
    for (const Buzz& b : p.buzzes) if (!fades(b)) add_buzz_event(events, b);
    NSMutableArray<CHHapticParameterCurve*>* curves = [NSMutableArray array];
    add_curve(curves, CHHapticDynamicParameterIDHapticIntensityControl, scaled(p.intensity, 1, strength, 0, 0));
    add_curve(curves, CHHapticDynamicParameterIDHapticSharpnessControl, scaled(p.sharpness, 0, 1, sharper, -1));
    if (!finish(events, curves)) return nil;

    for (const Buzz& b : p.buzzes) {
        if (!fades(b)) continue;
        std::vector<double> at{b.time, b.time + b.fade_in, b.end() - b.fade_out, b.end()};
        for (const Point& q : p.intensity) if (q.time > b.time && q.time < b.end()) at.push_back(q.time);
        std::sort(at.begin(), at.end());
        at.erase(std::unique(at.begin(), at.end()), at.end());
        std::vector<Point> line;
        for (std::size_t k = 0; k < at.size(); ++k) {
            const auto put = [&](double t, double look) { line.push_back({t, unit(b.shape(look) * curve_at(p.intensity, look, 1) * strength)}); };
            // just inside of its piece: a buzz without fade_in starts loud, and the curve may have steps
            if (k > 0) put(at[k], std::nextafter(at[k], 0.0));
            if (k + 1 == at.size()) break;
            put(at[k], at[k]);
            if (curved && !p.intensity.empty()) { const double middle = (at[k] + at[k + 1]) / 2; put(middle, middle); } // fade times curve is no line
        }
        line.erase(std::unique(line.begin(), line.end(), [](const Point& a, const Point& c) { return a.time == c.time && a.value == c.value; }), line.end());
        NSMutableArray<CHHapticEvent*>* one = [NSMutableArray array];
        add_buzz_event(one, b);
        curves = [NSMutableArray array];
        add_curve(curves, CHHapticDynamicParameterIDHapticIntensityControl, line);
        add_curve(curves, CHHapticDynamicParameterIDHapticSharpnessControl, scaled(p.sharpness, 0, 1, sharper, -1));
        if (!finish(one, curves)) return nil;
    }
    return out;
}

} // namespace ghp
