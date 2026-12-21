// GMHaptics extension: the GML functions (declarations generated from spec.gmidl in code_gen/native). The work is in src/core.
#include "GMHaptics_native.h"
#include "ghp_engine.h"
#include <cmath>

using ghp::Engine;
using ghp::Pattern;

namespace {
int make(const ghp::Result& r, Pattern&& p) { return r.code ? Engine::get().fail(r) : Engine::get().create(std::move(p)); }
int start(Pattern&& p, double strength, bool loop) { return Engine::get().play(std::make_shared<Pattern>(std::move(p)), strength, loop); }
int no_effect() { return Engine::get().fail({ghp::InvalidArgument, "effect is a HapticsEffect"}); }
}

std::string haptics_get_version() { return "1.0.0"; }
bool haptics_is_supported() { return Engine::get().caps().level != ghp::None; }
gm_structs::HapticsInfo haptics_get_info() {
    const ghp::Caps c = Engine::get().caps();
    gm_structs::HapticsInfo i{};
    i.supported = c.level != ghp::None;
    i.level = static_cast<gm_enums::HapticsLevel>(c.level);
    i.mixes = c.mixes;
    i.primitives = c.primitive_ms[ghp::Click] > 0;
    i.envelopes = c.points > 0;
    i.touch_setting = c.touch_setting;
    i.resonance = c.resonance;
    i.backend = c.backend;
    return i;
}
std::string haptics_last_error() { return Engine::get().last_error(); }
void haptics_set_callback(const gm::wire::GMFunction& callback) {
    Engine::get().listen([cb = callback](const ghp::Event& e) {
        gm_structs::HapticsEvent g{};
        g.type = static_cast<gm_enums::HapticsEventType>(e.type);
        g.player = e.player;
        g.reason = static_cast<gm_enums::HapticsReason>(e.reason);
        g.message = e.message;
        cb.call(g);
    });
}
void haptics_clear_callback() { Engine::get().listen(nullptr); }
std::int32_t haptics_prepare() { return Engine::get().prepare(); }

void haptics_set_enabled(bool enabled) { Engine::get().set_enabled(enabled); }
bool haptics_get_enabled() { return Engine::get().enabled(); }
std::int32_t haptics_set_strength(double strength) { return Engine::get().set_strength(strength); }
double haptics_get_strength() { return Engine::get().strength(); }
std::int32_t haptics_set_usage(std::int32_t usage) { return Engine::get().set_usage(usage); }
std::int32_t haptics_allow_while_recording(bool allow) { return Engine::get().while_recording(allow); }

std::int32_t haptics_tap(double intensity, double sharpness) {
    Pattern p;
    const ghp::Result r = add_tap(p, {0, intensity, sharpness});
    return r.code ? Engine::get().fail(r) : start(std::move(p), 1, false);
}
std::int32_t haptics_buzz(double length, double intensity, double sharpness) {
    Pattern p;
    ghp::Buzz b;
    b.length = length; b.intensity = intensity; b.sharpness = sharpness;
    const ghp::Result r = add_buzz(p, b);
    return r.code ? Engine::get().fail(r) : start(std::move(p), 1, false);
}
std::int32_t haptics_play_effect(std::int32_t effect, double strength, bool loop) {
    return effect < 0 || effect >= ghp::kEffects ? no_effect() : start(ghp::effect(effect), strength, loop);
}
std::int32_t haptics_feedback(std::int32_t feedback) { return Engine::get().feedback(feedback); }
std::int32_t haptics_play(std::int32_t pattern, double strength, bool loop) {
    auto p = Engine::get().find(pattern);
    return p ? Engine::get().play(std::move(p), strength, loop) : static_cast<int>(ghp::InvalidPattern);
}
std::int32_t haptics_stop(std::int32_t player) { return Engine::get().stop(player); }
void haptics_stop_all() { Engine::get().stop_all(ghp::ByGame); }
bool haptics_is_playing(std::int32_t player) { return Engine::get().playing(player); }
std::int32_t haptics_set_player(std::int32_t player, double intensity, double sharpness) { return Engine::get().set_voice(player, intensity, sharpness); }
double haptics_get_position(std::int32_t player) { return Engine::get().position(player); }
double haptics_get_output() { return Engine::get().output(); }

std::int32_t haptics_pattern_create() { return Engine::get().create({}); }
std::int32_t haptics_pattern_destroy(std::int32_t pattern) { return Engine::get().destroy(pattern); }
std::int32_t haptics_pattern_add_tap(std::int32_t pattern, double time, double intensity, double sharpness) {
    return Engine::get().edit(pattern, [&](Pattern& p) { return add_tap(p, {time, intensity, sharpness}); });
}
std::int32_t haptics_pattern_add_buzz(std::int32_t pattern, double time, double length, double intensity, double sharpness, double fade_in, double fade_out) {
    ghp::Buzz b;
    b.time = time; b.length = length; b.intensity = intensity; b.sharpness = sharpness; b.fade_in = fade_in; b.fade_out = fade_out;
    return Engine::get().edit(pattern, [&](Pattern& p) { return add_buzz(p, b); });
}
std::int32_t haptics_pattern_set_intensity_curve(std::int32_t pattern, const std::vector<double>& points) {
    return Engine::get().edit(pattern, [&](Pattern& p) { return ghp::read_curve(points, 0, 1, p.intensity); });
}
std::int32_t haptics_pattern_set_sharpness_curve(std::int32_t pattern, const std::vector<double>& points) {
    return Engine::get().edit(pattern, [&](Pattern& p) { return ghp::read_curve(points, -1, 1, p.sharpness); });
}
std::int32_t haptics_pattern_set_length(std::int32_t pattern, double length) {
    return Engine::get().edit(pattern, [&](Pattern& p) -> ghp::Result {
        if (!(length >= 0 && length <= ghp::kLongest)) return {ghp::InvalidArgument, "length goes from 0 to 600000 ms"};
        p.set_length = length;
        return {};
    });
}
std::optional<gm_structs::HapticsPatternInfo> haptics_pattern_get_info(std::int32_t pattern) {
    const auto p = Engine::get().find(pattern);
    if (!p) return std::nullopt;
    gm_structs::HapticsPatternInfo i{};
    i.length = p->length();
    i.taps = static_cast<std::int32_t>(p->taps.size());
    i.buzzes = static_cast<std::int32_t>(p->buzzes.size());
    i.skipped = p->skipped;
    return i;
}
double haptics_pattern_get_intensity(std::int32_t pattern, double time) {
    const auto p = Engine::get().find(pattern);
    return p ? p->at(time).intensity : -1;
}
double haptics_pattern_get_sharpness(std::int32_t pattern, double time) {
    const auto p = Engine::get().find(pattern);
    return p ? p->at(time).sharpness : -1;
}
std::int32_t haptics_pattern_from_effect(std::int32_t effect) {
    return effect < 0 || effect >= ghp::kEffects ? no_effect() : Engine::get().create(ghp::effect(effect));
}
std::int32_t haptics_pattern_from_ahap(std::string_view text) {
    Pattern p;
    const ghp::Result r = ghp::from_ahap(std::string(text), p);
    return make(r, std::move(p));
}
std::string haptics_pattern_to_ahap(std::int32_t pattern) {
    const auto p = Engine::get().find(pattern);
    return p ? ghp::to_ahap(*p) : "";
}
std::int32_t haptics_pattern_from_sound(gm::wire::GMBuffer buffer, double offset, double size, double sample_rate, std::int32_t channels, std::int32_t samples) {
    const double all = static_cast<double>(buffer.length());
    if (!(offset >= 0 && offset <= all && offset == std::floor(offset))) return Engine::get().fail({ghp::InvalidArgument, "offset is outside of the buffer"});
    if (!(size <= all - offset)) return Engine::get().fail({ghp::InvalidArgument, "the buffer is shorter than that"}); // NaN too
    if (size < 0) size = all - offset;
    Pattern p;
    const auto* data = reinterpret_cast<const std::uint8_t*>(buffer.data()) + static_cast<std::size_t>(offset);
    const ghp::Result r = ghp::from_sound(data, static_cast<std::size_t>(size), sample_rate, channels, samples, p);
    return make(r, std::move(p));
}
std::int32_t haptics_pattern_from_wav(gm::wire::GMBuffer buffer) {
    Pattern p;
    const ghp::Result r = ghp::from_wav(reinterpret_cast<const std::uint8_t*>(buffer.data()), static_cast<std::size_t>(buffer.length()), p);
    return make(r, std::move(p));
}
void haptics_shutdown() { Engine::get().shutdown(); }

std::int32_t haptics_test_device(std::int32_t device) { return Engine::get().test_device(device); }
std::int32_t haptics_test_event(std::int32_t event) { return Engine::get().test_event(event); }
std::vector<std::string> haptics_test_get_orders() { return Engine::get().orders(); }
