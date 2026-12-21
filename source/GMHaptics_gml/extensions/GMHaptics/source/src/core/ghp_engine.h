// What plays, and what is asked of the device. The platform's part is a Device (src/platform).
#pragma once
#include "ghp_pattern.h"
#include <chrono>
#include <condition_variable>
#include <deque>
#include <functional>
#include <map>
#include <memory>
#include <mutex>
#include <thread>

namespace ghp {

enum Level { None, Clicks, OnOff, Strength, Full };
enum Reason { Finished, ByGame, AppLeft, BySystem, ByError };
enum Primitive { Click, Tick, LowTick, Thud, kPrimitives };
struct Event { int type = 0, player = 0; Reason reason = Finished; std::string message; }; // type: 0 = ended, 1 = failed

struct Caps {
    Level level = None;
    bool mixes = false;                    // start / change / stop. Otherwise the engine mixes, and uses run
    double primitive_ms[kPrimitives] = {}; // how long the phone's ready clicks are, 0 = doesn't have it
    int points = 0;                        // of an envelope, 0 = no envelopes
    double point_min = 20, point_max = 1000;
    double gap = 40;                       // ms between two live changes
    double window = 10000;                 // the longest order in ms
    int most = 1000;                       // the longest order in steps
    bool repeats = true;                   // an order can go round for ever
    int touch_setting = -1;
    double resonance = 0;
    std::string backend = "none";
};

// One order for a device that doesn't mix
struct Order {
    enum Kind { Cancel, Wave, Switch, Ready, Envelope, Trackpad } kind = Cancel;
    struct Step { double ms = 0, a = 0, s = 0; };
    // Wave: ms, a = 0 to 255.  Switch: ms, a = 0 or 1, in turns, starting with 1.  Envelope: ms, intensity, sharpness
    // Ready: ms = pause before it, a = strength, s = Primitive.  Trackpad: one step, a = 0 weak, 1 middle, 2 strong
    std::vector<Step> steps;
    double sharpness = 0;                  // Envelope: at its start
    bool repeat = false;
    std::string text() const;
};

struct Voice {
    int id = 0;
    std::shared_ptr<const Pattern> pattern;
    double start = 0, length = 0, strength = 1, gain = 1, sharper = 0;
    bool loop = false, fresh = true, changed = false, heard = false;
    double at(double now) const;           // place in the pattern
    // A device that mixes can change it while it plays. Else it starts anew where it was
    bool live() const { return loop && !pattern->bends(); }
};

struct Device {
    virtual ~Device() = default;
    // Everything here is called on the engine's thread, one at a time (browsers: the game's thread)
    virtual Caps caps() = 0;               // this one: any thread
    virtual Result run(const Order&) { return {NotSupported, ""}; }
    virtual Result start(const Voice&, double strength, double offset) { (void)strength; (void)offset; return {NotSupported, ""}; }
    virtual Result change(const Voice&, double strength, double offset) { (void)strength; (void)offset; return {NotSupported, ""}; }
    virtual void stop(int id, bool finished) { (void)id; (void)finished; }
    virtual void prepare() {}
    // NotSupported: the engine plays a pattern instead
    virtual Result feedback(int kind, double strength) { (void)kind; (void)strength; return {NotSupported, ""}; }
    virtual void usage(int) {}
    virtual Result while_recording(bool) { return {}; }
};
struct NoDevice : Device { Caps caps() override { return {}; } };
std::shared_ptr<Device> make_device(); // the platform's: src/platform

// The orders for what plays at one moment
struct Plan { Order order; double lasts = 0; }; // lasts: ms until the next order is needed, if something still plays then
constexpr double kNever = 3600000;
Plan plan(const std::vector<Voice>& voices, double now, double strength, const Caps& caps);

class Engine {
public:
    static Engine& get();
    Caps caps();
    std::string last_error();
    int fail(const Result& r);             // writes the message down
    void listen(std::function<void(const Event&)> f);
    int prepare();
    void set_enabled(bool on);
    bool enabled();
    int set_strength(double v);
    double strength();
    int set_usage(int u);
    int while_recording(bool on);

    int play(std::shared_ptr<const Pattern> p, double strength, bool loop);
    int feedback(int kind);
    int stop(int id, Reason why = ByGame);
    void stop_all(Reason why);
    bool playing(int id);
    int set_voice(int id, double gain, double sharper);
    double position(int id);
    double output();

    int create(Pattern&& p);
    int destroy(int id);
    std::shared_ptr<const Pattern> find(int id);
    int edit(int id, const std::function<Result(Pattern&)>& f);
    void shutdown();

    // the platform's news, from any thread
    void app_left();
    void app_back();
    void system_stopped() { stop_all(BySystem); }
    void device_reset();                   // everything that still goes on must be asked for again

    int test_device(int kind);
    int test_event(int what);
    std::vector<std::string> orders();
    double tick();                         // browsers: every frame instead of the thread

private:
    using Clock = std::chrono::steady_clock;
    struct TestDevice;
    std::mutex m;
    std::condition_variable cv;
    std::thread th;
    bool quit = false, woken = false;
    std::shared_ptr<Device> real, device;
    std::shared_ptr<TestDevice> test;
    std::map<int, std::shared_ptr<Pattern>> patterns;
    std::vector<Voice> voices;
    struct Gone { int id; bool finished; };
    std::vector<Gone> gone;                // for devices that mix: still to be stopped there
    int next_pattern = 1, next_voice = 1;
    bool on = true, away = false;
    double loud = 1;
    bool dirty = false, urgent = false, sounding = false;
    double ordered = -1000, renew = 0;     // times of the last order, and of the next one that is needed anyway
    double next_click = 0, looked = 0;     // trackpads
    std::deque<std::function<Result(Device&)>> jobs;
    std::deque<std::string> log;
    double log_start = 0;
    std::string error;
    std::function<void(const Event&)> listener;
    const Clock::time_point zero = Clock::now();

    // all of these with m held
    double now() const { return std::chrono::duration<double, std::milli>(Clock::now() - zero).count(); }
    Device& current();
    int bad(int code, const std::string& why);
    int ready();
    void tell(const Event& e) { if (listener) listener(e); }
    void end(std::size_t i, Reason why, const std::string& message = "");
    void wake();
    void note(const std::string& text);
    double step(std::unique_lock<std::mutex>& l);
    double click(std::unique_lock<std::mutex>& l, double t);
    void failed(const Result& r);
    void forget(std::unique_lock<std::mutex>& l);
    void run();
};

} // namespace ghp
