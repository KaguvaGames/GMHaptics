// Patterns: what the game describes, the same on every platform. No GameMaker and no device in here.
#pragma once
#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

namespace ghp {

// The values of spec.gmidl
enum Code { Ok = 0, NotSupported = -1, InvalidArgument = -2, InvalidPattern = -3, SwitchedOff = -4, Unavailable = -5, Failed = -6 };
struct Result { int code = Ok; std::string message; };

constexpr double kLongest = 600000; // ms
constexpr std::size_t kMostEvents = 8192, kMostPoints = 16384;

inline double unit(double v) { return v < 0 ? 0 : v > 1 ? 1 : v; }

struct Tap { double time = 0, intensity = 1, sharpness = 0.5; };
struct Buzz {
    double time = 0, length = 0, intensity = 1, sharpness = 0.5, fade_in = 0, fade_out = 0;
    // Apple's own envelope, when it came from an AHAP file: values of 0 to 1 without a unit. fade_in and fade_out are our
    // estimate of it, for the other platforms
    bool shaped = false, sustained = true;
    double attack = 0, decay = 0, release = 0, decay_ms = 0;
    double end() const { return time + length; }
    double shape(double t) const; // 0 to 1: its fades at the time t of the pattern
};
struct Point { double time = 0, value = 0; };
double curve_at(const std::vector<Point>& c, double t, double none); // none: without a curve, and before its first point

struct Pattern {
    std::vector<Tap> taps;     // sorted by time
    std::vector<Buzz> buzzes;  // sorted by time
    std::vector<Point> intensity, sharpness;
    double set_length = 0;
    int skipped = 0;

    double length() const; // ms
    bool empty() const { return taps.empty() && buzzes.empty(); }
    void sort();
    bool bends() const; // it has curves or fades

    struct Now { double intensity = 0, sharpness = 0; bool tap = false; };
    Now at(double t) const;                  // the strongest thing at this time
    std::vector<double> edges() const;       // where something starts, ends, or bends
};
// How long a tap lasts on motors that can only be switched on for a time
inline double tap_ms(double sharpness) { return 28 - 16 * unit(sharpness); }

Result add_tap(Pattern& p, const Tap& t);
Result add_buzz(Pattern& p, const Buzz& b);
Result read_curve(const std::vector<double>& flat, double low, double high, std::vector<Point>& out);

constexpr int kEffects = 23;
Pattern effect(int kind); // 0 to kEffects - 1

Result from_ahap(const std::string& text, Pattern& out);
std::string to_ahap(const Pattern& p);

enum Samples { S16, F32, U8 };
Result from_sound(const std::uint8_t* data, std::size_t bytes, double rate, int channels, int samples, Pattern& out);
Result from_wav(const std::uint8_t* data, std::size_t bytes, Pattern& out);

} // namespace ghp
