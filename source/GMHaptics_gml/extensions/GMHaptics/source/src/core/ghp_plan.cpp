// From patterns to one order for a device that plays only one thing at a time
#include "ghp_engine.h"
#include <algorithm>
#include <cmath>
#include <cstdio>

namespace ghp {
namespace {

using Step = Order::Step;
struct Now { double i = 0, s = 0; };

// Everything that plays, strongest first
class Mix {
public:
    Mix(const std::vector<Voice>& v, double t, double loud) : voices(v), begin(t), strength(loud) {}
    Now at(double w, int only = 0) const { // w: ms from the start of the order. only: 1 = taps, 2 = buzzes
        Now n;
        for (const Voice& v : voices) {
            const double pos = place(v, w);
            if (pos < 0) continue;
            const Pattern::Now p = v.pattern->at(pos);
            if (only && p.tap != (only == 1)) continue;
            const double i = p.intensity * v.strength * v.gain * strength;
            if (i > n.i) n = {i, unit(p.sharpness + v.sharper)};
        }
        n.i = unit(n.i);
        return n;
    }
    // Calls f(ms from the start of the order, voice, thing) for each of these things of a pattern before the end of the order
    template <class T, class F> void each(const Voice& v, const std::vector<T>& things, double window, F f) const {
        if (v.length <= 0) return;
        const double here = v.at(begin);
        for (double round = 0;; ++round) {
            const double base = round * v.length - here;
            if (base >= window) return;
            for (const T& t : things) {
                const double w = base + time_of(t);
                if (w >= window || (v.loop && time_of(t) >= v.length)) break;
                if (w > -30) f(w, v, t);
            }
            if (!v.loop) return;
        }
    }
    const std::vector<Voice>& voices;
    double begin, strength;

private:
    static double time_of(double t) { return t; }
    static double time_of(const Tap& t) { return t.time; }
    double place(const Voice& v, double w) const {
        const double p = v.at(begin) + w;
        if (!v.loop) return p < v.length ? p : -1;
        return std::fmod(p, v.length);
    }
};

std::vector<double> edges(const Mix& mix, double window) {
    std::vector<double> e{0, window};
    for (const Voice& v : mix.voices) {
        const auto add = [&](double w, const Voice&, double) { if (w > 0) e.push_back(std::round(w)); };
        mix.each(v, v.pattern->edges(), window, add);
        if (v.loop) mix.each(v, std::vector<double>{0}, window, add);
    }
    std::sort(e.begin(), e.end());
    e.erase(std::unique(e.begin(), e.end()), e.end());
    while (e.back() > window) e.pop_back();
    if (e.back() < window) e.push_back(window);
    return e;
}

// Cuts an order that is too long for the device: the rest comes with the next one
void cut(Plan& p, const Caps& caps) {
    double all = 0;
    std::size_t n = 0;
    const std::size_t most = static_cast<std::size_t>(caps.most);
    while (n < p.order.steps.size() && n < most) all += p.order.steps[n++].ms;
    if (n == p.order.steps.size()) return;
    p.order.steps.resize(n);
    p.order.repeat = false;
    p.lasts = all;
}

void wave(const Mix& mix, double window, std::vector<Step>& out) {
    const std::vector<double> e = edges(mix, window);
    const auto level = [&](double w) { const double i = mix.at(w).i; return i <= 0.002 ? 0 : std::max(1.0, std::round(i * 255)); };
    const auto put = [&](double ms, double a) {
        if (ms <= 0) return;
        if (!out.empty() && out.back().a == a) out.back().ms += ms;
        else out.push_back({ms, a, 0});
    };
    for (std::size_t k = 0; k + 1 < e.size(); ++k) {
        const double from = e[k], to = e[k + 1];
        const double middle = level((from + to) / 2);
        // edges are whole milliseconds, the pattern's own needn't be: look a little inside
        const double in = std::min(0.6, (to - from) / 4);
        if (level(from + in) == middle && level(to - in) == middle) { put(to - from, middle); continue; }
        const double parts = std::ceil((to - from) / 20); // it changes: a new value every 20 ms
        double at = from;
        for (double i = 1; i <= parts; ++i) {
            const double next = i == parts ? to : std::round(from + (to - from) * i / parts);
            put(next - at, level((at + next) / 2));
            at = next;
        }
    }
}

// Only on and off: weaker taps are shorter, weaker buzzes are pulses
void switched(const Mix& mix, double window, bool repeat, std::vector<Step>& out) {
    struct Span { double from, to; };
    std::vector<Span> on;
    for (const Voice& v : mix.voices)
        mix.each(v, v.pattern->taps, window, [&](double w, const Voice& x, const Tap& t) {
            const double i = unit(t.intensity * curve_at(x.pattern->intensity, t.time, 1) * x.strength * x.gain * mix.strength), to = w + 10 + 30 * i;
            // the last tap is as long as the others, also when the pattern is over before
            if (i > 0.02 && to > 0) on.push_back({std::max(0.0, w), repeat ? std::min(window, to) : to});
        });
    constexpr double kPulse = 50;
    const std::vector<double> e = edges(mix, window);
    for (std::size_t k = 0; k + 1 < e.size(); ++k) {
        for (double at = e[k]; at < e[k + 1];) {
            const double start = std::floor(at / kPulse + 1e-9) * kPulse, next = std::min(e[k + 1], start + kPulse);
            const double i = mix.at((at + next) / 2, 2).i;
            if (i >= 0.85) on.push_back({at, next});
            else if (i > 0.04) { // the pulse belongs to the grid, so that edges in between don't make more of them
                const double stop = start + 12 + (kPulse - 12) * i * 0.85;
                if (at < stop) on.push_back({at, std::min(next, stop)});
            }
            at = next;
        }
    }
    std::sort(on.begin(), on.end(), [](const Span& a, const Span& b) { return a.from < b.from; });
    double at = 0;
    const auto off = [&](double until) {
        if (out.empty()) out.push_back({0, 1, 0}); // it starts with "on"
        out.push_back({until - at, 0, 0});
        at = until;
    };
    for (const Span& s : on) {
        double from = std::round(s.from);
        const double to = std::round(s.to);
        if (to <= at) continue;
        if (from - at < 6 && !out.empty()) from = at; // a motor doesn't notice such a pause
        if (from > at) off(from);
        if (!out.empty() && out.back().a == 1) out.back().ms += to - at;
        else out.push_back({to - at, 1, 0});
        at = to;
    }
    if (at < window) off(window);
}

// The phone's own clicks, for a pattern of taps only
bool ready_clicks(const Mix& mix, const Caps& caps, std::vector<Step>& out) {
    if (caps.primitive_ms[Click] <= 0 || mix.voices.size() != 1) return false;
    const Voice& v = mix.voices[0];
    const std::vector<Tap>& taps = v.pattern->taps;
    if (v.loop || v.at(mix.begin) > 5 || !v.pattern->buzzes.empty() || taps.size() > 16) return false;
    double at = 0;
    for (std::size_t k = 0; k < taps.size(); ++k) {
        const double i = unit(taps[k].intensity * curve_at(v.pattern->intensity, taps[k].time, 1) * v.strength * v.gain * mix.strength);
        const double s = unit(taps[k].sharpness + curve_at(v.pattern->sharpness, taps[k].time, 0) + v.sharper);
        if (i <= 0.02) continue;
        const double room = k + 1 < taps.size() ? taps[k + 1].time - taps[k].time : kNever;
        int kind = Click;
        const auto fits = [&](int p) { return caps.primitive_ms[p] > 0 && caps.primitive_ms[p] <= room; };
        if (s < 0.3 && i >= 0.75 && fits(Thud)) kind = Thud;
        else if (s < 0.3 && i < 0.5 && fits(LowTick)) kind = LowTick;
        else if (s >= 0.7 && i < 0.5 && fits(Tick)) kind = ghp::Tick;
        const double pause = std::round(taps[k].time - at);
        if (pause < 0) return false;
        out.push_back({pause, i, static_cast<double>(kind)});
        at += pause + caps.primitive_ms[kind];
    }
    return !out.empty();
}

// Smooth lines of strength and sharpness, for buzzes that change
bool envelope(const Mix& mix, double window, const Caps& caps, Order& o) {
    if (caps.points <= 0 || window < caps.point_min * 3) return false;
    for (const Voice& v : mix.voices) {
        bool taps = false;
        mix.each(v, v.pattern->taps, window, [&](double, const Voice&, const Tap&) { taps = true; });
        if (taps) return false;
    }
    std::vector<double> t{0};
    for (double x : edges(mix, window)) if (x - t.back() >= caps.point_min * 2 && window - x >= caps.point_min * 2) t.push_back(x);
    t.push_back(window);
    double at = 0, i = 0, s = mix.at(0.6).s;
    bool bends = false;
    o.sharpness = s;
    const auto to = [&](double time, double intensity, double sharp) {
        const double ms = time - at;
        const double parts = std::ceil(ms / caps.point_max);
        double before = std::round(at);
        for (double k = 1; k <= parts; ++k) {
            const double next = std::round(at + ms * k / parts);
            o.steps.push_back({next - before, unit(i + (intensity - i) * k / parts), unit(s + (sharp - s) * k / parts)});
            before = next;
        }
        at = time; i = intensity; s = sharp;
    };
    for (std::size_t k = 0; k + 1 < t.size(); ++k) {
        const auto look = [&](double w) { Now n = mix.at(w); if (n.i <= 0) n.s = s; return n; }; // silence isn't sharp or dull
        const Now a = look(t[k] + 0.6), b = look(t[k + 1] - 0.6);
        if (std::fabs(a.i - i) > 0.02 || std::fabs(a.s - s) > 0.02) { // a jump takes as long as the shortest line
            const Now there = look(t[k] + caps.point_min);
            to(t[k] + caps.point_min, there.i, there.s);
        }
        if (std::fabs(a.i - b.i) > 0.02 || std::fabs(a.s - b.s) > 0.02) bends = true;
        to(k + 2 == t.size() ? window - caps.point_min : t[k + 1], b.i, b.s);
    }
    to(window, 0, s); // it must end with 0
    return bends && static_cast<int>(o.steps.size()) <= caps.points;
}

} // namespace

double Voice::at(double now) const {
    const double p = std::max(0.0, now - start);
    return loop && length > 0 ? std::fmod(p, length) : p;
}

Plan plan(const std::vector<Voice>& voices, double now, double strength, const Caps& caps) {
    Plan p;
    p.lasts = kNever;
    if (voices.empty()) return p;
    const Mix mix(voices, now, strength);
    double rest = 0;
    std::size_t loops = 0;
    for (const Voice& v : voices) {
        if (v.loop) ++loops;
        else rest = std::max(rest, v.length - v.at(now));
    }
    double window = std::ceil(rest);
    bool repeat = false;
    if (rest <= 0 && loops) {
        repeat = loops == 1 && caps.repeats && voices.size() == 1 && voices[0].length <= caps.window;
        window = repeat ? std::round(voices[0].length) : caps.window;
    }
    window = std::max(1.0, std::min(window, caps.window));
    if (!repeat) p.lasts = window;

    if (caps.level == OnOff) {
        p.order.kind = Order::Switch;
        switched(mix, window, repeat, p.order.steps);
    } else {
        Order ready, smooth;
        if (!repeat && ready_clicks(mix, caps, ready.steps)) {
            ready.kind = Order::Ready;
            p.order = std::move(ready);
            return p;
        }
        if (!repeat && envelope(mix, window, caps, smooth)) {
            smooth.kind = Order::Envelope;
            p.order = std::move(smooth);
            return p;
        }
        p.order.kind = Order::Wave;
        wave(mix, window, p.order.steps);
    }
    p.order.repeat = repeat;
    cut(p, caps);
    // silence at the end needs no order, and only silence is none at all
    if (!p.order.repeat) while (!p.order.steps.empty() && p.order.steps.back().a == 0) p.order.steps.pop_back();
    if (std::none_of(p.order.steps.begin(), p.order.steps.end(), [](const Step& s) { return s.a > 0 && s.ms > 0; })) p.order = {};
    return p;
}

std::string Order::text() const {
    static const char* const names[] = {"cancel", "wave", "switch", "ready", "envelope", "trackpad"};
    static const char* const ready[] = {"click", "tick", "lowtick", "thud"};
    static const char* const pad[] = {"alignment", "generic", "level"};
    std::string s = names[kind];
    char b[96];
    if (kind == Envelope) { std::snprintf(b, sizeof b, " from %.2f", sharpness); s += b; }
    for (std::size_t i = 0; i < steps.size() && s.size() < 1500; ++i) {
        const Step& x = steps[i];
        if (kind == Ready) std::snprintf(b, sizeof b, " +%.0f %s %.2f", x.ms, ready[static_cast<int>(x.s)], x.a);
        else if (kind == Envelope) std::snprintf(b, sizeof b, " %.0f:%.2f/%.2f", x.ms, x.a, x.s);
        else if (kind == Trackpad) std::snprintf(b, sizeof b, " %s", pad[static_cast<int>(x.a)]);
        else if (kind == Switch) std::snprintf(b, sizeof b, " %s%.0f", x.a > 0 ? "on" : "off", x.ms);
        else std::snprintf(b, sizeof b, " %.0f:%.0f", x.ms, x.a);
        s += b;
    }
    return repeat ? s + " repeat" : s;
}

} // namespace ghp
