#include "ghp_pattern.h"
#include <algorithm>
#include <cmath>

namespace ghp {

namespace {
bool is_unit(double v) { return v >= 0 && v <= 1; } // false for NaN too
bool is_time(double v) { return v >= 0 && v <= kLongest; }
template <class T> bool earlier(const T& a, const T& b) { return a.time < b.time; }
}

double Buzz::shape(double t) const {
    if (t < time || t >= end()) return 0;
    const double in = t - time, out = end() - t;
    double v = 1;
    if (fade_in > 0) v = std::min(v, in / fade_in);
    if (!sustained) return in < fade_in ? v : decay_ms > 0 ? std::max(0.0, 1 - (in - fade_in) / decay_ms) : 0;
    if (fade_out > 0) v = std::min(v, out / fade_out);
    return v;
}

double curve_at(const std::vector<Point>& c, double t, double none) {
    if (c.empty() || t < c.front().time) return none;
    // the last of several points at one time counts: that is how a step is written
    const auto next = std::upper_bound(c.begin(), c.end(), t, [](double v, const Point& p) { return v < p.time; });
    const Point& a = *(next - 1);
    if (next == c.end()) return a.value;
    return a.value + (next->value - a.value) * (t - a.time) / (next->time - a.time);
}

double Pattern::length() const {
    double l = 0;
    for (const Tap& t : taps) l = std::max(l, t.time + tap_ms(t.sharpness));
    for (const Buzz& b : buzzes) l = std::max(l, b.end());
    return std::max(l, set_length);
}
void Pattern::sort() {
    std::stable_sort(taps.begin(), taps.end(), earlier<Tap>);
    std::stable_sort(buzzes.begin(), buzzes.end(), earlier<Buzz>);
}

bool Pattern::bends() const {
    return !intensity.empty() || !sharpness.empty() ||
           std::any_of(buzzes.begin(), buzzes.end(), [](const Buzz& b) { return !b.shaped && (b.fade_in > 0 || b.fade_out > 0); });
}

Pattern::Now Pattern::at(double t) const {
    Now n;
    const auto take = [&n](double i, double s, bool tap) {
        if (i > n.intensity || (i == n.intensity && tap && i > 0)) n = {i, s, tap};
    };
    // a tap has the curve's values of the moment it starts
    for (auto i = std::upper_bound(taps.begin(), taps.end(), t, [](double v, const Tap& p) { return v < p.time; }); i != taps.begin();) {
        --i;
        if (t - i->time > 28) break;
        if (t < i->time + tap_ms(i->sharpness))
            take(i->intensity * curve_at(intensity, i->time, 1), unit(i->sharpness + curve_at(sharpness, i->time, 0)), true);
    }
    const double gain = curve_at(intensity, t, 1), sharper = curve_at(sharpness, t, 0);
    for (const Buzz& b : buzzes) {
        if (b.time > t) break;
        if (t < b.end()) take(b.intensity * b.shape(t) * gain, unit(b.sharpness + sharper), false);
    }
    return n;
}

std::vector<double> Pattern::edges() const {
    std::vector<double> e;
    for (const Tap& t : taps) { e.push_back(t.time); e.push_back(t.time + tap_ms(t.sharpness)); }
    for (const Buzz& b : buzzes) {
        e.push_back(b.time);
        e.push_back(b.end());
        if (b.fade_in > 0) e.push_back(std::min(b.end(), b.time + b.fade_in));
        if (b.fade_out > 0 && b.sustained) e.push_back(std::max(b.time, b.end() - b.fade_out));
        if (!b.sustained) e.push_back(std::min(b.end(), b.time + b.fade_in + b.decay_ms));
    }
    for (const Point& p : intensity) e.push_back(p.time);
    for (const Point& p : sharpness) e.push_back(p.time);
    std::sort(e.begin(), e.end());
    e.erase(std::unique(e.begin(), e.end()), e.end());
    return e;
}

Result add_tap(Pattern& p, const Tap& t) {
    if (!is_time(t.time)) return {InvalidArgument, "time goes from 0 to 600000 ms"};
    if (!is_unit(t.intensity) || !is_unit(t.sharpness)) return {InvalidArgument, "intensity and sharpness go from 0 to 1"};
    if (p.taps.size() + p.buzzes.size() >= kMostEvents) return {InvalidArgument, "a pattern holds 8192 events at most"};
    p.taps.insert(std::upper_bound(p.taps.begin(), p.taps.end(), t, earlier<Tap>), t);
    return {};
}
Result add_buzz(Pattern& p, const Buzz& b) {
    if (!is_time(b.time)) return {InvalidArgument, "time goes from 0 to 600000 ms"};
    if (!(b.length > 0 && b.end() <= kLongest)) return {InvalidArgument, "length must be more than 0, and the pattern end before 600000 ms"};
    if (!is_unit(b.intensity) || !is_unit(b.sharpness)) return {InvalidArgument, "intensity and sharpness go from 0 to 1"};
    if (!(b.fade_in >= 0 && b.fade_out >= 0 && b.fade_in + b.fade_out <= b.length)) return {InvalidArgument, "fade_in and fade_out must fit into the length"};
    if (p.taps.size() + p.buzzes.size() >= kMostEvents) return {InvalidArgument, "a pattern holds 8192 events at most"};
    p.buzzes.insert(std::upper_bound(p.buzzes.begin(), p.buzzes.end(), b, earlier<Buzz>), b);
    return {};
}
Result read_curve(const std::vector<double>& flat, double low, double high, std::vector<Point>& out) {
    if (flat.size() % 2) return {InvalidArgument, "points are pairs: [time, value, time, value...]"};
    if (flat.size() / 2 > kMostPoints) return {InvalidArgument, "a curve holds 16384 points at most"};
    std::vector<Point> c;
    for (std::size_t i = 0; i < flat.size(); i += 2) {
        if (!is_time(flat[i])) return {InvalidArgument, "time goes from 0 to 600000 ms"};
        if (!c.empty() && flat[i] < c.back().time) return {InvalidArgument, "the times of the points must go up"};
        if (!(flat[i + 1] >= low && flat[i + 1] <= high)) return {InvalidArgument, low < 0 ? "values go from -1 to 1" : "values go from 0 to 1"};
        c.push_back({flat[i], flat[i + 1]});
    }
    out = std::move(c);
    return {};
}

} // namespace ghp
