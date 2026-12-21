// The C++ alone, without GameMaker: bash tests/run.sh
#include "ghp_engine.h"
#include <cmath>
#include <cstdio>
#include <cstring>
#include <limits>
#include <thread>
using namespace ghp;
static int good = 0, bad = 0;
#define OK(x) ((x) ? (void)++good : (void)(++bad, std::printf("FAILED line %d: %s\n", __LINE__, #x)))
namespace ghp { std::shared_ptr<Device> make_device() { return std::make_shared<NoDevice>(); } }

static Voice voice(const Pattern& p, bool loop = false) {
    Voice v;
    v.pattern = std::make_shared<Pattern>(p);
    v.length = loop && p.set_length > 0 ? p.set_length : p.length();
    v.loop = loop; v.heard = true; v.fresh = false;
    return v;
}
static double total(const Order& o) { double t = 0; for (const auto& s : o.steps) t += s.ms; return t; }
static std::string text(const Pattern& p, const Caps& c, bool loop = false, double now = 0) {
    const std::string s = plan({voice(p, loop)}, now, 1, c).order.text();
    return s;
}
static void expect(const std::string& got, const std::string& want, int line) {
    if (got == want) ++good;
    else { ++bad; std::printf("FAILED line %d: \"%s\", expected \"%s\"\n", line, got.c_str(), want.c_str()); }
}
#define SAME(a, b) expect(a, b, __LINE__)
static void pause(int ms) { std::this_thread::sleep_for(std::chrono::milliseconds(ms)); }

static Caps wave, onoff, prim, env;

static void patterns() {
    const double nan = std::numeric_limits<double>::quiet_NaN();
    Pattern p;
    OK(add_tap(p, {0, 2, 0}).code == InvalidArgument);
    OK(add_tap(p, {nan, 1, 0}).code == InvalidArgument);
    OK(add_tap(p, {0, nan, 0}).code == InvalidArgument);
    OK(add_tap(p, {100, 1, 1}).code == Ok && add_tap(p, {0, 0.5, 0}).code == Ok);
    OK(p.taps[0].time == 0 && p.length() == 112);
    Buzz b; b.time = 200; b.length = 100; b.fade_in = 50; b.fade_out = 60;
    OK(add_buzz(p, b).code == InvalidArgument);
    b.fade_out = 50;
    OK(add_buzz(p, b).code == Ok && p.length() == 300);
    b.length = nan;
    OK(add_buzz(p, b).code == InvalidArgument);
    OK(std::fabs(p.at(225).intensity - 0.5) < 1e-9 && std::fabs(p.at(250).intensity - 1) < 1e-9 && p.at(300).intensity == 0 && p.at(-5).intensity == 0 && p.at(nan).intensity == 0);
    OK(read_curve({0, 1, 5}, 0, 1, p.intensity).code && read_curve({5, 1, 4, 1}, 0, 1, p.intensity).code && read_curve({0, 1.5}, 0, 1, p.intensity).code && read_curve({0, nan}, 0, 1, p.intensity).code);
    OK(read_curve({0, 1, 200, 1, 300, 0}, 0, 1, p.intensity).code == Ok);
    OK(std::fabs(p.at(250).intensity - 0.5) < 1e-9);
}

static void plans(bool say) {
    SAME(text(effect(3), wave), "wave 18:179 92:0 18:179");
    SAME(text(effect(3), prim), "ready +0 click 0.70 +98 click 0.70");
    SAME(text(effect(3), onoff), "switch on31 off79 on31");
    SAME(text(effect(19), wave, true), "wave 26:255 144:0 26:166 664:0 repeat");
    SAME(text(effect(19), wave, true, 500), "wave 360:0 26:255 144:0 26:166 304:0 repeat");
    SAME(text(effect(0), wave, false, 1000), "cancel");
    for (int k = 0; k < kEffects; ++k) for (const Caps* c : {&wave, &onoff, &prim, &env}) for (bool loop : {false, true}) {
        const Pattern e = effect(k);
        const Voice v = voice(e, loop);
        const Plan q = plan({v}, 0, 1, *c);
        const auto& s = q.order.steps;
        if (say && !loop) std::printf("%d %s\n", k, q.order.text().substr(0, 260).c_str());
        OK(q.order.kind != Order::Cancel && static_cast<int>(s.size()) <= c->most);
        bool whole = true, turns = true, smooth = true;
        for (std::size_t i = 0; i < s.size(); ++i) {
            whole = whole && s[i].ms >= 0 && s[i].ms == std::round(s[i].ms) && s[i].a >= 0 && s[i].a <= 255;
            turns = turns && (s[i].a > 0) == (i % 2 == 0);
            smooth = smooth && s[i].ms >= 20 && s[i].ms <= 1000 && s[i].a <= 1;
        }
        OK(whole);
        if (q.order.repeat) OK(std::fabs(total(q.order) - v.length) <= 1);
        if (q.order.kind == Order::Switch) OK(turns);
        if (q.order.kind == Order::Envelope) OK(smooth && s.back().a == 0 && std::fabs(total(q.order) - e.length()) <= 2);
    }
    OK(plan({voice(effect(15))}, 0, 1, env).order.kind == Order::Envelope);
    // a tap over a running engine: one order until the tap's end, then the engine again
    Voice engine = voice(effect(18), true), tap = voice(effect(2));
    tap.start = 1000;
    const Plan both = plan({engine, tap}, 1000, 1, wave);
    OK(!both.order.repeat && both.lasts <= 30 && both.order.steps[0].a == 255);
    OK(plan({engine}, 1000, 0, wave).order.kind == Order::Cancel); // strength 0
    Pattern many;
    for (int i = 0; i < 4000; ++i) add_tap(many, {i * 40.0, 1, 1});
    const Plan cutted = plan({voice(many)}, 0, 1, onoff);
    OK(cutted.order.steps.size() <= 99 && cutted.lasts < 10001 && cutted.lasts > 1000);
}

static void ahap(bool say) {
    Pattern a;
    for (const char* wrong : {"{", "", "[1,2]", "{\"Pattern\": 3}", "{\"Pattern\": []} x", "{\"Pattern\": [}", "{\"Pattern\": [-]}", "nul"}) OK(from_ahap(wrong, a).code == InvalidArgument);
    OK(from_ahap(std::string(100000, '['), a).code == InvalidArgument);
    const std::string file =
        R"({"Version":1.0,"Metadata":{"By":"\u00e9 \"x\""},"Pattern":[)"
        R"({"Event":{"Time":0.0,"EventType":"HapticTransient","EventParameters":[{"ParameterID":"HapticIntensity","ParameterValue":0.8},{"ParameterID":"HapticSharpness","ParameterValue":4e-1}]}},)"
        R"({"Event":{"Time":0.015,"EventType":"HapticContinuous","EventDuration":0.25,"EventParameters":[{"ParameterID":"HapticIntensity","ParameterValue":7}]}},)"
        R"({"Event":{"Time":0,"EventType":"AudioCustom","EventWaveformPath":"a.wav"}},{"Parameter":{"ParameterID":"HapticIntensityControl","ParameterValue":0.5,"Time":0.1}},)"
        R"({"ParameterCurve":{"ParameterID":"HapticSharpnessControl","Time":0.1,"ParameterCurveControlPoints":[{"Time":0,"ParameterValue":0},{"Time":0.1,"ParameterValue":-0.5}]}}]})";
    OK(from_ahap(file, a).code == Ok && a.taps.size() == 1 && a.buzzes.size() == 1 && a.skipped == 1);
    OK(std::fabs(a.taps[0].sharpness - 0.4) < 1e-9 && a.buzzes[0].intensity == 1 && a.buzzes[0].time == 15 && a.buzzes[0].length == 250);
    OK(a.at(60).intensity == 1 && std::fabs(a.at(150).intensity - 0.5) < 1e-9 && std::fabs(a.at(150).sharpness - 0.25) < 1e-9);
    for (int k = 0; k < kEffects; ++k) { // there and back
        const Pattern e = effect(k);
        Pattern r;
        OK(from_ahap(to_ahap(e), r).code == Ok && r.taps.size() == e.taps.size() && r.buzzes.size() == e.buzzes.size());
        bool same = true;
        for (double t = 0; t < e.length(); t += 7) same = same && std::fabs(curve_at(r.sharpness, t, 0) - curve_at(e.sharpness, t, 0)) < 0.001;
        OK(same);
    }
    Pattern longer, back;
    for (int i = 0; i < 50; ++i) longer.intensity.push_back({i * 10.0, i % 3 / 2.0});
    Buzz b; b.length = 500;
    add_buzz(longer, b);
    OK(from_ahap(to_ahap(longer), back).code == Ok);
    bool same = true;
    for (double t = 0; t < 500; ++t) same = same && std::fabs(back.at(t).intensity - longer.at(t).intensity) < 0.001;
    OK(same);
    if (say) std::printf("%s", to_ahap(effect(14)).c_str());
    for (std::size_t i = 0; i < file.size(); ++i) { // damaged files
        Pattern x;
        from_ahap(file.substr(0, i), x);
        std::string y = file;
        y[i] = static_cast<char>(y[i] ^ 21);
        from_ahap(y, x);
        if (!x.empty()) plan({voice(x)}, 0, 1, env);
    }
    ++good;
}

static void sound() { // silence, a beat at 500 ms, a tone that fades away
    std::vector<std::int16_t> s(88200);
    for (int i = 22050; i < 66150; ++i) s[static_cast<std::size_t>(i)] = static_cast<std::int16_t>(30000 * std::sin(i * 6.2831853 * 200 / 44100) * (66150 - i) / 44100.0);
    Pattern w;
    const auto* bytes = reinterpret_cast<const std::uint8_t*>(s.data());
    OK(from_sound(bytes, s.size() * 2, 44100, 1, S16, w).code == Ok);
    OK(w.taps.size() == 1 && std::fabs(w.taps[0].time - 500) <= 20 && w.buzzes.size() == 1 && w.length() == 2000);
    OK(w.at(250).intensity == 0 && w.at(540).intensity > 0.9 && w.at(1300).intensity < 0.6 && w.at(1300).intensity > 0.25 && w.at(700).sharpness < 0.4);
    OK(w.intensity.size() < 20);
    OK(from_sound(bytes, 0, 44100, 1, S16, w).code == Ok && w.empty());
    OK(from_sound(bytes, 100, 10, 1, S16, w).code && from_sound(bytes, 100, 44100, 0, S16, w).code && from_sound(bytes, 100, 44100, 1, 9, w).code);
    std::vector<std::uint8_t> f(44 + s.size() * 2);
    const auto put = [&f](std::size_t at, std::uint32_t v, unsigned n) { for (unsigned i = 0; i < n; ++i) f[at + i] = static_cast<std::uint8_t>(v >> 8 * i); };
    std::memcpy(&f[0], "RIFF", 4); std::memcpy(&f[8], "WAVEfmt ", 8); put(16, 16, 4); put(20, 1, 2); put(22, 1, 2); put(24, 44100, 4); put(34, 16, 2);
    std::memcpy(&f[36], "data", 4); put(40, static_cast<std::uint32_t>(s.size() * 2), 4); std::memcpy(&f[44], s.data(), s.size() * 2);
    OK(from_wav(f.data(), f.size(), w).code == Ok && w.taps.size() == 1);
    for (unsigned wide : {3u, 4u}) { // the same with 24 and 32 bits
        std::vector<std::uint8_t> g(f.begin(), f.begin() + 44);
        for (std::int16_t x : s) { for (unsigned i = 2; i < wide; ++i) g.push_back(7); g.push_back(static_cast<std::uint8_t>(x)); g.push_back(static_cast<std::uint8_t>(x >> 8)); }
        g[34] = static_cast<std::uint8_t>(wide * 8);
        for (unsigned i = 0; i < 4; ++i) g[40 + i] = static_cast<std::uint8_t>((s.size() * wide) >> 8 * i);
        OK(from_wav(g.data(), g.size(), w).code == Ok && w.taps.size() == 1 && w.length() == 2000);
    }
    for (std::size_t n = 0; n < 64; ++n) { std::vector<std::uint8_t> part(f.begin(), f.begin() + static_cast<std::ptrdiff_t>(n)); from_wav(part.data(), n, w); }
    std::vector<std::uint8_t> noise(100001);
    unsigned r = 7;
    for (auto& x : noise) { r = r * 1103515245u + 12345u; x = static_cast<std::uint8_t>(r >> 16); }
    for (int k = 0; k < 3; ++k) OK(from_sound(noise.data() + 1, noise.size() - 1, 8000, 3, k, w).code == Ok && plan({voice(w)}, 0, 1, wave).order.steps.size() > 0);
}

static void engine(bool say) {
    Engine& e = Engine::get();
    const auto make = [](int k) { return std::make_shared<Pattern>(effect(k)); };
    OK(e.play(make(0), 1, false) == NotSupported);
    std::vector<Event> heard;
    std::mutex hm;
    const auto got = [&] { std::lock_guard<std::mutex> g(hm); return heard; };
    e.listen([&](const Event& x) { std::lock_guard<std::mutex> g(hm); heard.push_back(x); });
    for (int kind = 1; kind <= 6; ++kind) {
        e.test_device(kind);
        { std::lock_guard<std::mutex> g(hm); heard.clear(); }
        const int once = e.play(make(3), 1, false), loop = e.play(make(18), 1, true);
        OK(once > 0 && loop > once);
        pause(60);
        for (int i = 0; i < 40; ++i) { OK(e.set_voice(loop, i / 40.0, 0) == Ok); pause(5); }
        OK(e.playing(loop) && !e.playing(once) && e.position(once) == -1);
        OK(got().size() == 1 && got()[0].player == once && got()[0].reason == Finished);
        if (kind != 1) OK(e.orders().size() >= 4 && e.orders().size() < 45);
        e.app_left();
        OK(got().size() == 2 && got()[1].reason == AppLeft && e.play(make(0), 1, false) == Unavailable);
        e.app_back();
        pause(30);
        if (kind > 1) OK(e.orders().back().find(kind == 6 ? "stop" : "cancel") != std::string::npos);
        e.test_event(4);
        OK(e.play(make(0), 1, false) > 0);
        pause(40);
        OK(got().size() == 4 && got()[2].type == 1 && got()[3].reason == ByError);
        OK(e.feedback(6) == Ok);
        pause(30);
        if (say) for (const auto& x : e.orders()) std::printf("%d: %s\n", kind, x.substr(0, 200).c_str());
    }
    e.shutdown();
    // from several threads at once
    e.test_device(3);
    std::vector<std::thread> all;
    for (int k = 0; k < 4; ++k) all.emplace_back([&e, &make, k] {
        for (int i = 0; i < 400; ++i) {
            const int v = e.play(make((i + k) % kEffects), 1, i % 2);
            e.set_voice(v > 0 ? v : 1, 0.5, 0); e.output(); e.position(v);
            if (i % 3 == 0) e.stop_all(ByGame); else e.stop(v > 0 ? v : 1);
            if (k == 0 && i % 50 == 0) { e.app_left(); e.app_back(); }
        }
    });
    for (auto& t : all) t.join();
    e.stop_all(ByGame);
    pause(60);
    OK(e.output() == 0);
    e.shutdown();
}

int main(int argc, char**) {
    wave.level = Strength;
    onoff.level = OnOff; onoff.repeats = false; onoff.most = 99;
    prim = wave;
    prim.primitive_ms[Click] = 12; prim.primitive_ms[ghp::Tick] = 5; prim.primitive_ms[LowTick] = 12; prim.primitive_ms[Thud] = 300;
    env = prim;
    env.points = 16;
    patterns();
    plans(argc > 1);
    ahap(argc > 1);
    sound();
    engine(argc > 1);
    std::printf("%d passed, %d failed\n", good, bad);
    return bad != 0;
}
