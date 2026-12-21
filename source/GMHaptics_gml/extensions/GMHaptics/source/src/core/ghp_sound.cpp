// A pattern from a sound: buzzes follow the loudness, taps mark sudden starts, and bright sounds get a higher sharpness.
#include "ghp_pattern.h"
#include <algorithm>
#include <cmath>
#include <cstring>
#include <tuple>
#include <vector>

namespace ghp {
namespace {

constexpr double kFrame = 20; // ms
constexpr double kQuiet = 0.08;

double sample(const std::uint8_t* p, int kind) {
    if (kind == U8) return (*p - 128) / 128.0;
    if (kind == S16) return static_cast<std::int16_t>(p[0] | p[1] << 8) / 32768.0;
    float f;
    std::memcpy(&f, p, 4);
    return std::isfinite(f) ? std::min(4.0f, std::max(-4.0f, f)) : 0;
}

// Leaves out the points that lie on the line between their neighbours, within the tolerance
void thin(const std::vector<Point>& c, std::size_t a, std::size_t b, double off, std::vector<bool>& keep) {
    std::vector<std::pair<std::size_t, std::size_t>> todo{{a, b}};
    while (!todo.empty()) {
        const auto [from, to] = todo.back();
        todo.pop_back();
        double worst = off;
        std::size_t at = 0;
        for (std::size_t i = from + 1; i < to; ++i) {
            const double line = c[from].value + (c[to].value - c[from].value) * (c[i].time - c[from].time) / (c[to].time - c[from].time);
            const double d = std::fabs(c[i].value - line);
            if (d > worst) { worst = d; at = i; }
        }
        if (!at) continue;
        keep[at] = true;
        todo.push_back({from, at});
        todo.push_back({at, to});
    }
}

std::uint32_t u32(const std::uint8_t* p) { return p[0] | p[1] << 8 | p[2] << 16 | static_cast<std::uint32_t>(p[3]) << 24; }

} // namespace

Result from_sound(const std::uint8_t* data, std::size_t bytes, double rate, int channels, int kind, Pattern& out) {
    if (!(rate >= 1000 && rate <= 384000)) return {InvalidArgument, "sample_rate goes from 1000 to 384000"};
    if (channels < 1 || channels > 8) return {InvalidArgument, "channels go from 1 to 8"};
    if (kind < 0 || kind > 2) return {InvalidArgument, "samples is a HapticsSamples"};
    const std::size_t one = kind == S16 ? 2 : kind == F32 ? 4 : 1, step = one * static_cast<std::size_t>(channels), total = bytes / step;
    if (total / rate * 1000 > kLongest) return {InvalidArgument, "the sound is longer than 10 minutes"};

    struct Frame { double loud = 0, bright = 0; };
    std::vector<Frame> f;
    double top = 0, before = 0;
    for (std::size_t k = 0;; ++k) {
        const std::size_t from = static_cast<std::size_t>(k * kFrame / 1000 * rate), to = std::min(total, static_cast<std::size_t>((k + 1) * kFrame / 1000 * rate));
        if (from >= to) break;
        double sum = 0;
        int crossed = 0;
        for (std::size_t i = from; i < to; ++i) {
            double v = 0;
            for (int c = 0; c < channels; ++c) v += sample(data + i * step + static_cast<std::size_t>(c) * one, kind);
            v /= channels;
            sum += v * v;
            if ((v < 0) != (before < 0)) ++crossed;
            before = v;
        }
        const double hz = crossed / 2.0 * rate / static_cast<double>(to - from);
        // 80 Hz is a round 0, 4000 Hz a crisp 1
        f.push_back({std::sqrt(sum / static_cast<double>(to - from)), hz <= 80 ? 0 : unit(std::log(hz / 80) / std::log(50.0))});
        top = std::max(top, f.back().loud);
    }
    Pattern p;
    p.set_length = total / rate * 1000;
    if (top < 0.001) { out = p; return {}; } // silence
    for (Frame& x : f) { x.loud = std::sqrt(x.loud / top); if (x.loud < kQuiet) x.loud = 0; } // a hand feels loudness less steeply

    for (std::size_t i = 0; i < f.size(); ++i) {
        const double last = i ? f[i - 1].loud : 0;
        if (f[i].loud - last > 0.25 && (p.taps.empty() || i * kFrame - p.taps.back().time >= 60) && p.taps.size() < kMostEvents / 2) {
            const double peak = i + 1 < f.size() ? std::max(f[i].loud, f[i + 1].loud) : f[i].loud;
            p.taps.push_back({i * kFrame, peak, f[i].bright});
        }
    }
    std::vector<Point> loud, sharp;
    for (std::size_t i = 0; i < f.size();) {
        if (f[i].loud == 0) { ++i; continue; }
        std::size_t e = i;
        double mean = 0, weight = 0;
        for (; e < f.size() && f[e].loud > 0; ++e) { mean += f[e].bright * f[e].loud; weight += f[e].loud; }
        if (p.buzzes.size() >= kMostEvents / 2) break;
        Buzz b;
        b.time = i * kFrame; b.length = std::min(static_cast<double>(e - i) * kFrame, p.set_length - b.time); b.sharpness = mean / weight;
        if (b.length <= 0) break;
        p.buzzes.push_back(b);
        std::vector<Point> l{{b.time, f[i].loud}}, s{{b.time, f[i].bright - b.sharpness}};
        for (std::size_t k = i; k < e; ++k) {
            const double mid = std::min((k + 0.5) * kFrame, b.end());
            l.push_back({mid, f[k].loud});
            s.push_back({mid, f[k].bright - b.sharpness});
        }
        for (auto [from, to, off] : {std::tuple{&l, &loud, 0.06}, std::tuple{&s, &sharp, 0.12}}) {
            std::vector<bool> keep(from->size());
            keep.front() = keep.back() = true;
            thin(*from, 0, from->size() - 1, off, keep);
            for (std::size_t k = 0; k < from->size(); ++k) if (keep[k]) to->push_back((*from)[k]);
        }
        i = e;
    }
    if (loud.size() > kMostPoints || sharp.size() > kMostPoints) return {InvalidArgument, "the sound is too long and lively for one pattern: use a part of it"};
    p.intensity = std::move(loud);
    p.sharpness = std::move(sharp);
    // the taps have their final strength already: undo the curve's part
    for (Tap& t : p.taps) {
        const double c = curve_at(p.intensity, t.time, 1);
        t.intensity = c > 0 ? unit(t.intensity / c) : 0;
        t.sharpness = unit(t.sharpness - curve_at(p.sharpness, t.time, 0));
    }
    out = std::move(p);
    return {};
}

Result from_wav(const std::uint8_t* d, std::size_t bytes, Pattern& out) {
    if (bytes < 12 || std::memcmp(d, "RIFF", 4) || std::memcmp(d + 8, "WAVE", 4)) return {InvalidArgument, "not a WAV file"};
    int format = 0, channels = 0, bits = 0;
    double rate = 0;
    for (std::size_t at = 12; bytes - at >= 8;) {
        const std::size_t size = std::min<std::size_t>(u32(d + at + 4), bytes - at - 8);
        const std::uint8_t* c = d + at + 8;
        if (!std::memcmp(d + at, "fmt ", 4) && size >= 16) {
            format = c[0] | c[1] << 8;
            channels = c[2] | c[3] << 8;
            rate = u32(c + 4);
            bits = c[14] | c[15] << 8;
            if (format == 0xFFFE && size >= 26) format = c[24] | c[25] << 8; // "extensible"
        } else if (!std::memcmp(d + at, "data", 4)) {
            if (format == 1 && bits == 16) return from_sound(c, size, rate, channels, S16, out);
            if (format == 1 && bits == 8) return from_sound(c, size, rate, channels, U8, out);
            if (format == 3 && bits == 32) return from_sound(c, size, rate, channels, F32, out);
            if (format == 1 && (bits == 24 || bits == 32)) { // the upper 16 bits are enough
                const std::size_t wide = static_cast<std::size_t>(bits) / 8;
                std::vector<std::uint8_t> two;
                two.reserve(size / wide * 2);
                for (std::size_t i = 0; i + wide <= size; i += wide) { two.push_back(c[i + wide - 2]); two.push_back(c[i + wide - 1]); }
                return from_sound(two.data(), two.size(), rate, channels, S16, out);
            }
            return {InvalidArgument, format ? "only WAV files with 8, 16, 24 or 32 bits, not packed" : "the WAV file has no format in front of its sound"};
        }
        const std::size_t whole = 8 + size + (size & 1);
        if (whole > bytes - at) break;
        at += whole;
    }
    return {InvalidArgument, "the WAV file has no sound"};
}

} // namespace ghp
