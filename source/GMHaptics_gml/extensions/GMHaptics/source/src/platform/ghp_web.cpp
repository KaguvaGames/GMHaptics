// Browsers: navigator.vibrate, by tools/web/browser.js
#include "../core/ghp_engine.h"
#include <emscripten/emscripten.h>

// 1 = the browser accepted it. n = 0: silence
extern "C" __attribute__((import_module("env"), import_name("ghp_web_vibrate"))) int ghp_web_vibrate(const int* ms, int n);

namespace ghp {
namespace {
bool g_supported = false;
struct Browser : Device {
    Caps caps() override {
        Caps c;
        c.level = g_supported ? OnOff : None;
        c.repeats = false;
        c.most = 99; // Chrome cuts longer ones
        c.gap = 80;
        c.backend = g_supported ? "navigator.vibrate" : "none";
        return c;
    }
    Result run(const Order& o) override {
        std::vector<int> ms;
        for (const Order::Step& s : o.steps) ms.push_back(static_cast<int>(s.ms));
        if (ghp_web_vibrate(ms.data(), static_cast<int>(ms.size())) || ms.empty()) return {};
        return {Unavailable, "the browser refused: it wants a tap on the page first, and no page of another site around the game"};
    }
};
} // namespace
std::shared_ptr<Device> make_device() { return std::make_shared<Browser>(); }
} // namespace ghp

extern "C" {
EMSCRIPTEN_KEEPALIVE void ghp_web_supported(int yes) { ghp::g_supported = yes != 0; }
EMSCRIPTEN_KEEPALIVE void ghp_web_frame() { ghp::Engine::get().tick(); }
EMSCRIPTEN_KEEPALIVE void ghp_web_away(int yes) { yes ? ghp::Engine::get().app_left() : ghp::Engine::get().app_back(); }
}
