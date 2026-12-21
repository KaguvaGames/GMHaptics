#include "ghp_engine.h"
#include <algorithm>
#include <cmath>
#include <cstdio>

namespace ghp {

namespace {
constexpr const char* kNothing = "nothing here that can vibrate";
constexpr std::size_t kMostVoices = 64, kMostPatterns = 10000;
// The effect that stands in where the system has no feedback of its own
constexpr int kStandIn[] = {1, 0, 2, 12, 0, 1, 4, 5, 6, 0, 1, 2, 1, 0};
constexpr int kFeedbacks = static_cast<int>(sizeof kStandIn / sizeof *kStandIn);
}

struct Engine::TestDevice : Device {
    int kind;
    std::mutex lock;
    bool broken = false;
    explicit TestDevice(int k) : kind(k) {}
    Caps caps() override {
        Caps c;
        c.backend = "test";
        c.level = kind == 1 ? Clicks : kind == 2 ? OnOff : kind >= 5 ? Full : Strength;
        c.mixes = kind == 6;
        if (kind == 2) { c.repeats = false; c.most = 99; }
        if (kind == 4 || kind == 5) { c.primitive_ms[Click] = 12; c.primitive_ms[Tick] = 5; c.primitive_ms[LowTick] = 12; c.primitive_ms[Thud] = 300; }
        if (kind == 5) c.points = 16;
        return c;
    }
    Result answer() {
        std::lock_guard<std::mutex> g(lock);
        if (!broken) return {};
        broken = false;
        return {Failed, "the test device is broken"};
    }
    Result run(const Order&) override { return answer(); }
    Result start(const Voice&, double, double) override { return answer(); }
    Result change(const Voice&, double, double) override { return answer(); }
    Result feedback(int, double) override { return kind <= 2 ? Result{NotSupported, ""} : answer(); }
};

Engine& Engine::get() { static Engine* e = new Engine(); return *e; } // never destroyed: the system's news may come late

Device& Engine::current() {
    if (!real) real = make_device();
    if (!device) device = real;
    return *device;
}
Caps Engine::caps() { std::lock_guard<std::mutex> g(m); return current().caps(); }
std::string Engine::last_error() { std::lock_guard<std::mutex> g(m); return error; }
int Engine::bad(int code, const std::string& why) { error = why; return code; }
int Engine::fail(const Result& r) { std::lock_guard<std::mutex> g(m); return bad(r.code, r.message); }
void Engine::listen(std::function<void(const Event&)> f) { std::lock_guard<std::mutex> g(m); listener = std::move(f); }
bool Engine::enabled() { std::lock_guard<std::mutex> g(m); return on; }
double Engine::strength() { std::lock_guard<std::mutex> g(m); return loud; }

int Engine::ready() {
    if (current().caps().level == None) return bad(NotSupported, kNothing);
    if (!on) return bad(SwitchedOff, "switched off with haptics_set_enabled");
    if (away) return bad(Unavailable, "the player is in another app");
    error.clear();
    return Ok;
}
void Engine::note(const std::string& text) {
    char b[32];
    std::snprintf(b, sizeof b, "%.0f ", now() - log_start);
    if (log.size() >= 200) log.pop_front();
    log.push_back(b + text);
}

// The voice is gone; the thread tells the device
void Engine::end(std::size_t i, Reason why, const std::string& message) {
    const Voice v = voices[i];
    voices.erase(voices.begin() + static_cast<std::ptrdiff_t>(i));
    if (v.heard) gone.push_back({v.id, why == Finished});
    if (v.heard && why != Finished) dirty = urgent = true;
    tell({0, v.id, why, message});
}

void Engine::wake() {
    woken = true;
#ifndef GHP_WEB // there tick() comes every frame
    if (!th.joinable()) th = std::thread([this] { run(); });
    cv.notify_all();
#endif
}

int Engine::prepare() {
    std::lock_guard<std::mutex> g(m);
    if (int e = ready()) return e;
    jobs.push_back([](Device& d) { d.prepare(); return Result{}; });
    wake();
    return Ok;
}
void Engine::set_enabled(bool yes) {
    if (!yes) stop_all(ByGame);
    std::lock_guard<std::mutex> g(m);
    on = yes;
}
int Engine::set_strength(double v) {
    std::lock_guard<std::mutex> g(m);
    if (!(v >= 0 && v <= 1)) return bad(InvalidArgument, "strength goes from 0 to 1");
    error.clear();
    if (v == loud) return Ok;
    loud = v;
    for (Voice& x : voices) x.changed = true;
    if (!voices.empty()) { dirty = true; wake(); }
    return Ok;
}
int Engine::set_usage(int u) {
    std::lock_guard<std::mutex> g(m);
    if (u < 0 || u > 1) return bad(InvalidArgument, "usage is a HapticsUsage");
    error.clear();
    if (current().caps().level == None) return Ok;
    jobs.push_back([u](Device& d) { d.usage(u); return Result{}; });
    wake();
    return Ok;
}
int Engine::while_recording(bool yes) {
    std::shared_ptr<Device> d;
    {
        std::lock_guard<std::mutex> g(m);
        current();
        d = device;
        error.clear();
    }
    const Result r = d->while_recording(yes); // not on the thread: the game wants the answer
    return r.code ? fail(r) : Ok;
}

int Engine::play(std::shared_ptr<const Pattern> p, double strength, bool loop) {
    std::lock_guard<std::mutex> g(m);
    if (!(strength >= 0 && strength <= 1)) return bad(InvalidArgument, "strength goes from 0 to 1");
    if (p->empty()) return bad(InvalidArgument, "the pattern is empty");
    if (int e = ready()) return e;
    if (voices.size() >= kMostVoices) return bad(Failed, "64 are playing already");
    Voice v;
    v.id = next_voice++;
    // a loop is as long as it was set, also when its last event is longer
    v.length = std::max(1.0, loop && p->set_length > 0 ? p->set_length : p->length());
    v.pattern = std::move(p);
    v.start = now();
    v.strength = strength;
    v.loop = loop;
    voices.push_back(v);
    dirty = urgent = true;
    wake();
    return v.id;
}
int Engine::feedback(int kind) {
    std::lock_guard<std::mutex> g(m);
    if (kind < 0 || kind >= kFeedbacks) return bad(InvalidArgument, "feedback is a HapticsFeedback");
    if (int e = ready()) return e;
    jobs.push_back([this, kind](Device& d) {
        double s = 1;
        {
            std::lock_guard<std::mutex> l(m);
            s = loud;
            note("feedback " + std::to_string(kind));
        }
        const Result r = d.feedback(kind, s);
        if (r.code != NotSupported) return r;
        play(std::make_shared<Pattern>(effect(kStandIn[kind])), 1, false);
        return Result{};
    });
    wake();
    return Ok;
}
int Engine::stop(int id, Reason why) {
    std::lock_guard<std::mutex> g(m);
    if (id < 1 || id >= next_voice) return bad(InvalidArgument, "no player had this number");
    error.clear();
    for (std::size_t i = 0; i < voices.size(); ++i) if (voices[i].id == id) { end(i, why); wake(); break; }
    return Ok;
}
void Engine::stop_all(Reason why) {
    std::lock_guard<std::mutex> g(m);
    if (voices.empty()) return;
    while (!voices.empty()) end(voices.size() - 1, why);
    wake();
}
bool Engine::playing(int id) {
    std::lock_guard<std::mutex> g(m);
    return std::any_of(voices.begin(), voices.end(), [id](const Voice& v) { return v.id == id; });
}
int Engine::set_voice(int id, double gain, double sharper) {
    std::lock_guard<std::mutex> g(m);
    if (!(gain >= 0 && gain <= 1)) return bad(InvalidArgument, "intensity goes from 0 to 1");
    if (!(sharper >= -1 && sharper <= 1)) return bad(InvalidArgument, "sharpness goes from -1 to 1");
    if (id < 1 || id >= next_voice) return bad(InvalidArgument, "no player had this number");
    error.clear();
    for (Voice& v : voices) if (v.id == id && (v.gain != gain || v.sharper != sharper)) {
        v.gain = gain;
        v.sharper = sharper;
        v.changed = dirty = true;
        wake();
    }
    return Ok;
}
double Engine::position(int id) {
    std::lock_guard<std::mutex> g(m);
    for (const Voice& v : voices) if (v.id == id) return std::min(v.length, v.at(now()));
    return -1;
}
double Engine::output() {
    std::lock_guard<std::mutex> g(m);
    double most = 0;
    const double t = now();
    for (const Voice& v : voices) if (v.heard) most = std::max(most, v.pattern->at(v.at(t)).intensity * v.strength * v.gain * loud);
    return most;
}

int Engine::create(Pattern&& p) {
    std::lock_guard<std::mutex> g(m);
    if (patterns.size() >= kMostPatterns) return bad(Failed, "10000 patterns exist: haptics_pattern_destroy those that you don't need");
    error.clear();
    patterns[next_pattern] = std::make_shared<Pattern>(std::move(p));
    return next_pattern++;
}
int Engine::destroy(int id) {
    std::lock_guard<std::mutex> g(m);
    if (!patterns.erase(id)) return bad(InvalidPattern, "no pattern has this number");
    error.clear();
    return Ok;
}
std::shared_ptr<const Pattern> Engine::find(int id) {
    std::lock_guard<std::mutex> g(m);
    const auto i = patterns.find(id);
    if (i == patterns.end()) { bad(InvalidPattern, "no pattern has this number"); return nullptr; }
    error.clear();
    return i->second;
}
int Engine::edit(int id, const std::function<Result(Pattern&)>& f) {
    std::lock_guard<std::mutex> g(m);
    const auto i = patterns.find(id);
    if (i == patterns.end()) return bad(InvalidPattern, "no pattern has this number");
    if (i->second.use_count() > 1) i->second = std::make_shared<Pattern>(*i->second); // what plays keeps the old one
    const Result r = f(*i->second);
    if (r.code) return bad(r.code, r.message);
    error.clear();
    return Ok;
}

void Engine::app_left() {
    {
        std::lock_guard<std::mutex> g(m);
        away = true;
    }
    stop_all(AppLeft);
}
void Engine::app_back() { std::lock_guard<std::mutex> g(m); away = false; }
void Engine::device_reset() {
    std::lock_guard<std::mutex> g(m);
    if (voices.empty()) return;
    for (Voice& v : voices) v.fresh = true;
    dirty = urgent = true;
    wake();
}

void Engine::run() {
    std::unique_lock<std::mutex> l(m);
    while (!quit) {
        woken = false;
        const double wait = step(l);
        if (wait > 0 && !woken && !quit) cv.wait_for(l, std::chrono::duration<double, std::milli>(wait), [this] { return woken || quit; });
    }
}
double Engine::tick() {
    std::unique_lock<std::mutex> l(m);
    double wait = 0;
    for (int i = 0; i < 6 && wait <= 0; ++i) wait = step(l);
    return wait;
}

void Engine::failed(const Result& r) {
    error = r.message;
    tell({1, voices.empty() ? 0 : voices.back().id, ByError, r.message});
    while (!voices.empty()) end(voices.size() - 1, ByError, r.message);
}

// One look at what to do now. m is held, except while the device is asked. Returns ms until the next look
double Engine::step(std::unique_lock<std::mutex>& l) {
    current();
    const std::shared_ptr<Device> d = device;
    if (!jobs.empty()) {
        const auto job = std::move(jobs.front());
        jobs.pop_front();
        l.unlock();
        const Result r = job(*d);
        l.lock();
        if (r.code) { error = r.message; tell({1, 0, ByError, r.message}); }
        // on Android the feedback took the place of what plays: that comes back after a moment
        if (sounding && !voices.empty()) { dirty = true; ordered = now() + 200; } // the longest are about that long
        return 0;
    }
    const Caps c = d->caps();
    const double t = now();
    double next = kNever;
    for (std::size_t i = 0; i < voices.size();) {
        const Voice& v = voices[i];
        if (!v.loop && v.heard) {
            if (t - v.start >= v.length) { end(i, Finished); continue; }
            next = std::min(next, v.start + v.length - t);
        }
        ++i;
    }

    if (c.mixes) {
        dirty = urgent = false;
        if (!gone.empty()) {
            const Gone id = gone.back();
            gone.pop_back();
            if (!id.finished) note("stop " + std::to_string(id.id));
            l.unlock();
            d->stop(id.id, id.finished);
            l.lock();
            return 0;
        }
        for (Voice& v : voices) {
            if (!v.fresh && !v.changed) continue;
            const bool begins = v.fresh;
            const double gap = v.live() ? 8 : 60; // live changes: not too often, and less often when the device has to start anew
            if (!begins && t - ordered < gap) { next = std::min(next, gap - (t - ordered)); continue; }
            if (begins && !v.heard) v.start = t;
            v.fresh = v.changed = false;
            v.heard = true;
            if (!begins) ordered = t;
            const Voice copy = v;
            const double s = v.strength * loud, offset = v.at(t);
            char b[96];
            std::snprintf(b, sizeof b, "%s %d x%.2f s%+.2f at %.0f%s", begins ? "start" : "change", v.id, s * v.gain, v.sharper, offset, v.loop ? " loop" : "");
            note(b);
            l.unlock();
            const Result r = begins ? d->start(copy, s, offset) : d->change(copy, s, offset);
            l.lock();
            if (d == device && r.code) failed(r);
            return 0;
        }
        return next;
    }

    gone.clear();
    for (Voice& v : voices) if (v.fresh) { // its first moment is now
        if (!v.heard) v.start = t;
        v.fresh = false;
        v.heard = true;
    }
    if (c.level == Clicks) {
        if (!voices.empty()) return click(l, t);
        dirty = urgent = false;
        looked = t;
        return kNever;
    }

    if (voices.empty() && !dirty) { sounding = false; renew = kNever * 1000; return kNever; }
    if (!dirty && t < renew) return std::min(next, renew - t);
    if (dirty && !urgent && t - ordered < c.gap) return std::min(next, c.gap - (t - ordered));
    dirty = urgent = false;
    for (Voice& v : voices) v.changed = false;
    const std::vector<Voice> copy = voices;
    const double s = loud;
    const bool was = sounding;
    l.unlock();
    const Plan p = plan(copy, t, s, c);
    const bool ask = p.order.kind != Order::Cancel || was;
    const Result r = ask ? d->run(p.order) : Result{};
    l.lock();
    if (d != device) return 0;
    if (ask) note(p.order.text());
    ordered = t;
    renew = p.lasts >= kNever ? kNever * 1000 : t + p.lasts;
    sounding = p.order.kind != Order::Cancel;
    if (r.code) {
        failed(r);
        dirty = urgent = sounding = false;
    }
    return 0;
}

// A trackpad knows only clicks: each tap is one, and a buzz is a row of them, closer together when it is stronger
double Engine::click(std::unique_lock<std::mutex>& l, double t) {
    double tap = 0, buzz = 0;
    for (const Voice& v : voices) {
        const double gain = v.strength * v.gain * loud, to = v.at(t);
        const double from = looked < v.start ? -1 : v.at(looked);
        for (const Tap& x : v.pattern->taps) {
            if (x.time >= v.length) break;
            const bool due = from <= to ? x.time > from && x.time <= to : x.time > from || x.time <= to; // else it went round
            if (due) tap = std::max(tap, x.intensity * curve_at(v.pattern->intensity, x.time, 1) * gain);
        }
        const Pattern::Now n = v.pattern->at(to);
        if (!n.tap) buzz = std::max(buzz, n.intensity * gain);
    }
    looked = t;
    dirty = urgent = false;
    const bool knock = tap > 0.02;
    const double i = knock ? tap : buzz > 0.04 && t >= next_click ? buzz : 0;
    if (i <= 0) return 4;
    next_click = t + 110 - 75 * unit(knock ? std::max(buzz, 0.5) : buzz);
    Order o;
    o.kind = Order::Trackpad;
    o.steps.push_back({0, i < 0.4 ? 0.0 : i < 0.75 ? 1.0 : 2.0, 0});
    note(o.text());
    const std::shared_ptr<Device> d = device;
    l.unlock();
    const Result r = d->run(o);
    l.lock();
    if (d == device && r.code) failed(r);
    return 4;
}

// Silence, and the thread is gone
void Engine::forget(std::unique_lock<std::mutex>& l) {
    while (!voices.empty()) end(voices.size() - 1, ByGame);
    quit = true;
    cv.notify_all();
    std::thread t = std::move(th);
    l.unlock();
    if (t.joinable()) t.join();
    l.lock();
    quit = false;
    if (device) {
        if (device->caps().mixes) for (const Gone& x : gone) device->stop(x.id, false);
        else if (sounding) device->run({});
    }
    gone.clear();
    jobs.clear();
    dirty = urgent = sounding = false;
    ordered = -1000;
}
void Engine::shutdown() {
    std::unique_lock<std::mutex> l(m);
    listener = nullptr;
    forget(l);
    if (test) { test.reset(); device = real; away = false; }
    patterns.clear();
    on = true;
    loud = 1;
    if (real) real->usage(0);
    error.clear();
}

int Engine::test_device(int kind) {
    std::unique_lock<std::mutex> l(m);
    if (kind < 0 || kind > 6) return bad(InvalidArgument, "device is a HapticsTestDevice");
    current();
    forget(l);
    if (test) away = false;
    test = kind ? std::make_shared<TestDevice>(kind) : nullptr;
    if (test) device = test;
    else device = real;
    log.clear();
    log_start = now();
    error.clear();
    return Ok;
}
int Engine::test_event(int what) {
    {
        std::lock_guard<std::mutex> g(m);
        if (!test) return bad(InvalidArgument, "haptics_test_device first");
        if (what < 0 || what > 4) return bad(InvalidArgument, "event is a HapticsTestEvent");
        error.clear();
        if (what == 4) {
            std::lock_guard<std::mutex> t(test->lock);
            test->broken = true;
        }
    }
    if (what == 0) app_left();
    if (what == 1) app_back();
    if (what == 2) system_stopped();
    if (what == 3) device_reset();
    return Ok;
}
std::vector<std::string> Engine::orders() { std::lock_guard<std::mutex> g(m); return {log.begin(), log.end()}; }

} // namespace ghp
