// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class HapticsError : std::int32_t
    {
        Ok = 0,
        NotSupported = -1,
        InvalidArgument = -2,
        InvalidPattern = -3,
        SwitchedOff = -4,
        Unavailable = -5,
        Failed = -6
    };

    enum class HapticsLevel : std::int32_t
    {
        None = 0,
        Clicks = 1,
        OnOff = 2,
        Strength = 3,
        Full = 4
    };

    enum class HapticsEffect : std::int32_t
    {
        Tap = 0,
        LightTap = 1,
        HeavyTap = 2,
        DoubleTap = 3,
        Success = 4,
        Warning = 5,
        Error = 6,
        HeavyHit = 7,
        Explosion = 8,
        Gunshot = 9,
        Laser = 10,
        Footstep = 11,
        Landing = 12,
        Coin = 13,
        PowerUp = 14,
        PowerDown = 15,
        GlassBreak = 16,
        Countdown = 17,
        Engine = 18,
        Heartbeat = 19,
        Rain = 20,
        Purr = 21,
        Alarm = 22
    };

    enum class HapticsFeedback : std::int32_t
    {
        ImpactLight = 0,
        ImpactMedium = 1,
        ImpactHeavy = 2,
        ImpactSoft = 3,
        ImpactRigid = 4,
        Selection = 5,
        Success = 6,
        Warning = 7,
        Error = 8,
        ToggleOn = 9,
        ToggleOff = 10,
        LongPress = 11,
        KeyPress = 12,
        DragStart = 13
    };

    enum class HapticsUsage : std::int32_t
    {
        Game = 0,
        Touch = 1
    };

    enum class HapticsEventType : std::int32_t
    {
        Ended = 0,
        Failed = 1
    };

    enum class HapticsReason : std::int32_t
    {
        Finished = 0,
        Game = 1,
        AppLeft = 2,
        System = 3,
        Error = 4
    };

    enum class HapticsSamples : std::int32_t
    {
        S16 = 0,
        F32 = 1,
        U8 = 2
    };

    enum class HapticsTestDevice : std::int32_t
    {
        None = 0,
        Clicks = 1,
        OnOff = 2,
        Strength = 3,
        Primitives = 4,
        Envelopes = 5,
        Full = 6
    };

    enum class HapticsTestEvent : std::int32_t
    {
        AppLeft = 0,
        AppBack = 1,
        Stopped = 2,
        Reset = 3,
        Broken = 4
    };

}


namespace gm_structs
{
    struct HapticsInfo;
    struct HapticsPatternInfo;
    struct HapticsEvent;

    struct HapticsInfo
    {
        bool supported;
        gm_enums::HapticsLevel level;
        bool mixes;
        bool primitives;
        bool envelopes;
        std::int32_t touch_setting;
        double resonance;
        std::string backend;
    };

    struct HapticsPatternInfo
    {
        double length;
        std::int32_t taps;
        std::int32_t buzzes;
        std::int32_t skipped;
    };

    struct HapticsEvent
    {
        gm_enums::HapticsEventType type;
        std::int32_t player;
        gm_enums::HapticsReason reason;
        std::string message;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::HapticsInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::HapticsInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.supported);
        gm::wire::codec::writeValue(_buf, obj.level);
        gm::wire::codec::writeValue(_buf, obj.mixes);
        gm::wire::codec::writeValue(_buf, obj.primitives);
        gm::wire::codec::writeValue(_buf, obj.envelopes);
        gm::wire::codec::writeValue(_buf, obj.touch_setting);
        gm::wire::codec::writeValue(_buf, obj.resonance);
        gm::wire::codec::writeValue(_buf, obj.backend);
    }

    template<>
    inline gm_structs::HapticsInfo readValue<gm_structs::HapticsInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::HapticsInfo obj;
        obj.supported = gm::wire::codec::readValue<bool>(_buf);
        obj.level = gm::wire::codec::readValue<gm_enums::HapticsLevel>(_buf);
        obj.mixes = gm::wire::codec::readValue<bool>(_buf);
        obj.primitives = gm::wire::codec::readValue<bool>(_buf);
        obj.envelopes = gm::wire::codec::readValue<bool>(_buf);
        obj.touch_setting = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.resonance = gm::wire::codec::readValue<double>(_buf);
        obj.backend = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::HapticsPatternInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::HapticsPatternInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.length);
        gm::wire::codec::writeValue(_buf, obj.taps);
        gm::wire::codec::writeValue(_buf, obj.buzzes);
        gm::wire::codec::writeValue(_buf, obj.skipped);
    }

    template<>
    inline gm_structs::HapticsPatternInfo readValue<gm_structs::HapticsPatternInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::HapticsPatternInfo obj;
        obj.length = gm::wire::codec::readValue<double>(_buf);
        obj.taps = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.buzzes = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.skipped = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::HapticsEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::HapticsEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.player);
        gm::wire::codec::writeValue(_buf, obj.reason);
        gm::wire::codec::writeValue(_buf, obj.message);
    }

    template<>
    inline gm_structs::HapticsEvent readValue<gm_structs::HapticsEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::HapticsEvent obj;
        obj.type = gm::wire::codec::readValue<gm_enums::HapticsEventType>(_buf);
        obj.player = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.reason = gm::wire::codec::readValue<gm_enums::HapticsReason>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::HapticsInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::HapticsPatternInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::HapticsEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

}

std::string haptics_get_version();
bool haptics_is_supported();
gm_structs::HapticsInfo haptics_get_info();
std::string haptics_last_error();
void haptics_set_callback(const gm::wire::GMFunction& callback);
void haptics_clear_callback();
std::int32_t haptics_prepare();
void haptics_set_enabled(bool enabled);
bool haptics_get_enabled();
std::int32_t haptics_set_strength(double strength);
double haptics_get_strength();
std::int32_t haptics_set_usage(std::int32_t usage);
std::int32_t haptics_allow_while_recording(bool allow);
std::int32_t haptics_tap(double intensity, double sharpness);
std::int32_t haptics_buzz(double length, double intensity, double sharpness);
std::int32_t haptics_play_effect(std::int32_t effect, double strength, bool loop);
std::int32_t haptics_feedback(std::int32_t feedback);
std::int32_t haptics_play(std::int32_t pattern, double strength, bool loop);
std::int32_t haptics_stop(std::int32_t player);
void haptics_stop_all();
bool haptics_is_playing(std::int32_t player);
std::int32_t haptics_set_player(std::int32_t player, double intensity, double sharpness);
double haptics_get_position(std::int32_t player);
double haptics_get_output();
std::int32_t haptics_pattern_create();
std::int32_t haptics_pattern_destroy(std::int32_t pattern);
std::int32_t haptics_pattern_add_tap(std::int32_t pattern, double time, double intensity, double sharpness);
std::int32_t haptics_pattern_add_buzz(std::int32_t pattern, double time, double length, double intensity, double sharpness, double fade_in, double fade_out);
std::int32_t haptics_pattern_set_intensity_curve(std::int32_t pattern, const std::vector<double>& points);
std::int32_t haptics_pattern_set_sharpness_curve(std::int32_t pattern, const std::vector<double>& points);
std::int32_t haptics_pattern_set_length(std::int32_t pattern, double length);
std::optional<gm_structs::HapticsPatternInfo> haptics_pattern_get_info(std::int32_t pattern);
double haptics_pattern_get_intensity(std::int32_t pattern, double time);
double haptics_pattern_get_sharpness(std::int32_t pattern, double time);
std::int32_t haptics_pattern_from_effect(std::int32_t effect);
std::int32_t haptics_pattern_from_ahap(std::string_view text);
std::string haptics_pattern_to_ahap(std::int32_t pattern);
std::int32_t haptics_pattern_from_sound(gm::wire::GMBuffer buffer, double offset, double size, double sample_rate, std::int32_t channels, std::int32_t samples);
std::int32_t haptics_pattern_from_wav(gm::wire::GMBuffer buffer);
void haptics_shutdown();
std::int32_t haptics_test_device(std::int32_t device);
std::int32_t haptics_test_event(std::int32_t event);
std::vector<std::string> haptics_test_get_orders();
