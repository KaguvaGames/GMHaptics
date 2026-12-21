// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMHapticsInternal_native.h"
#include "GMHapticsInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMHaptics_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMHaptics_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__haptics_get_version()
{
    static std::string __result;
    __result = haptics_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__haptics_is_supported()
{
    auto&& __result = haptics_is_supported();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_get_info(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = haptics_get_info();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct HapticsInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT char* __EXT_NATIVE__haptics_last_error()
{
    static std::string __result;
    __result = haptics_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__haptics_set_callback(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    haptics_set_callback(callback);
    return 0;
}

GMEXPORT double __EXT_NATIVE__haptics_clear_callback()
{
    haptics_clear_callback();
    return 0;
}

GMEXPORT double __EXT_NATIVE__haptics_prepare()
{
    auto&& __result = haptics_prepare();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_set_enabled(double enabled)
{
    haptics_set_enabled(static_cast<bool>(enabled));
    return 0;
}

GMEXPORT double __EXT_NATIVE__haptics_get_enabled()
{
    auto&& __result = haptics_get_enabled();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_set_strength(double strength)
{
    auto&& __result = haptics_set_strength(static_cast<double>(strength));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_get_strength()
{
    auto&& __result = haptics_get_strength();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_set_usage(double usage)
{
    auto&& __result = haptics_set_usage(static_cast<std::int32_t>(usage));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_allow_while_recording(double allow)
{
    auto&& __result = haptics_allow_while_recording(static_cast<bool>(allow));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_tap(double intensity, double sharpness)
{
    auto&& __result = haptics_tap(static_cast<double>(intensity), static_cast<double>(sharpness));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_buzz(double length, double intensity, double sharpness)
{
    auto&& __result = haptics_buzz(static_cast<double>(length), static_cast<double>(intensity), static_cast<double>(sharpness));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_play_effect(double effect, double strength, double loop)
{
    auto&& __result = haptics_play_effect(static_cast<std::int32_t>(effect), static_cast<double>(strength), static_cast<bool>(loop));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_feedback(double feedback)
{
    auto&& __result = haptics_feedback(static_cast<std::int32_t>(feedback));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_play(double pattern, double strength, double loop)
{
    auto&& __result = haptics_play(static_cast<std::int32_t>(pattern), static_cast<double>(strength), static_cast<bool>(loop));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_stop(double player)
{
    auto&& __result = haptics_stop(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_stop_all()
{
    haptics_stop_all();
    return 0;
}

GMEXPORT double __EXT_NATIVE__haptics_is_playing(double player)
{
    auto&& __result = haptics_is_playing(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_set_player(double player, double intensity, double sharpness)
{
    auto&& __result = haptics_set_player(static_cast<std::int32_t>(player), static_cast<double>(intensity), static_cast<double>(sharpness));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_get_position(double player)
{
    auto&& __result = haptics_get_position(static_cast<std::int32_t>(player));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_get_output()
{
    auto&& __result = haptics_get_output();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_pattern_create()
{
    auto&& __result = haptics_pattern_create();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_pattern_destroy(double pattern)
{
    auto&& __result = haptics_pattern_destroy(static_cast<std::int32_t>(pattern));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_pattern_add_tap(double pattern, double time, double intensity, double sharpness)
{
    auto&& __result = haptics_pattern_add_tap(static_cast<std::int32_t>(pattern), static_cast<double>(time), static_cast<double>(intensity), static_cast<double>(sharpness));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_pattern_add_buzz(double pattern, double time, double length, double intensity, double sharpness, double fade_in, double fade_out)
{
    auto&& __result = haptics_pattern_add_buzz(static_cast<std::int32_t>(pattern), static_cast<double>(time), static_cast<double>(length), static_cast<double>(intensity), static_cast<double>(sharpness), static_cast<double>(fade_in), static_cast<double>(fade_out));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_pattern_set_intensity_curve(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: pattern, type: Int32
    std::int32_t pattern = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: points, type: Float64[]
    std::vector<double> points = gm::wire::codec::readVector<double>(__br);

    auto&& __result = haptics_pattern_set_intensity_curve(pattern, points);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_pattern_set_sharpness_curve(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: pattern, type: Int32
    std::int32_t pattern = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: points, type: Float64[]
    std::vector<double> points = gm::wire::codec::readVector<double>(__br);

    auto&& __result = haptics_pattern_set_sharpness_curve(pattern, points);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_pattern_set_length(double pattern, double length)
{
    auto&& __result = haptics_pattern_set_length(static_cast<std::int32_t>(pattern), static_cast<double>(length));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_pattern_get_info(double pattern, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = haptics_pattern_get_info(static_cast<std::int32_t>(pattern));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct HapticsPatternInfo>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__haptics_pattern_get_intensity(double pattern, double time)
{
    auto&& __result = haptics_pattern_get_intensity(static_cast<std::int32_t>(pattern), static_cast<double>(time));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_pattern_get_sharpness(double pattern, double time)
{
    auto&& __result = haptics_pattern_get_sharpness(static_cast<std::int32_t>(pattern), static_cast<double>(time));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_pattern_from_effect(double effect)
{
    auto&& __result = haptics_pattern_from_effect(static_cast<std::int32_t>(effect));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_pattern_from_ahap(char* text)
{
    auto&& __result = haptics_pattern_from_ahap(text);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__haptics_pattern_to_ahap(double pattern)
{
    static std::string __result;
    __result = haptics_pattern_to_ahap(static_cast<std::int32_t>(pattern));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__haptics_pattern_from_sound(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: sample_rate, type: Float64
    double sample_rate = gm::wire::codec::readValue<double>(__br);

    // field: channels, type: Int32
    std::int32_t channels = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: samples, type: Int32
    std::int32_t samples = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = haptics_pattern_from_sound(buffer, offset, size, sample_rate, channels, samples);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_pattern_from_wav(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    auto&& __result = haptics_pattern_from_wav(buffer);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_shutdown()
{
    haptics_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__haptics_test_device(double device)
{
    auto&& __result = haptics_test_device(static_cast<std::int32_t>(device));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_test_event(double event)
{
    auto&& __result = haptics_test_event(static_cast<std::int32_t>(event));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__haptics_test_get_orders(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = haptics_test_get_orders();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: String[]
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

