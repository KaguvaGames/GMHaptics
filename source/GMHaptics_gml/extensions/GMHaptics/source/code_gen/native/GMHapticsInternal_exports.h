// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMHaptics_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMHaptics_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__haptics_get_version();
GMEXPORT double __EXT_NATIVE__haptics_is_supported();
GMEXPORT double __EXT_NATIVE__haptics_get_info(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT char* __EXT_NATIVE__haptics_last_error();
GMEXPORT double __EXT_NATIVE__haptics_set_callback(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__haptics_clear_callback();
GMEXPORT double __EXT_NATIVE__haptics_prepare();
GMEXPORT double __EXT_NATIVE__haptics_set_enabled(double enabled);
GMEXPORT double __EXT_NATIVE__haptics_get_enabled();
GMEXPORT double __EXT_NATIVE__haptics_set_strength(double strength);
GMEXPORT double __EXT_NATIVE__haptics_get_strength();
GMEXPORT double __EXT_NATIVE__haptics_set_usage(double usage);
GMEXPORT double __EXT_NATIVE__haptics_allow_while_recording(double allow);
GMEXPORT double __EXT_NATIVE__haptics_tap(double intensity, double sharpness);
GMEXPORT double __EXT_NATIVE__haptics_buzz(double length, double intensity, double sharpness);
GMEXPORT double __EXT_NATIVE__haptics_play_effect(double effect, double strength, double loop);
GMEXPORT double __EXT_NATIVE__haptics_feedback(double feedback);
GMEXPORT double __EXT_NATIVE__haptics_play(double pattern, double strength, double loop);
GMEXPORT double __EXT_NATIVE__haptics_stop(double player);
GMEXPORT double __EXT_NATIVE__haptics_stop_all();
GMEXPORT double __EXT_NATIVE__haptics_is_playing(double player);
GMEXPORT double __EXT_NATIVE__haptics_set_player(double player, double intensity, double sharpness);
GMEXPORT double __EXT_NATIVE__haptics_get_position(double player);
GMEXPORT double __EXT_NATIVE__haptics_get_output();
GMEXPORT double __EXT_NATIVE__haptics_pattern_create();
GMEXPORT double __EXT_NATIVE__haptics_pattern_destroy(double pattern);
GMEXPORT double __EXT_NATIVE__haptics_pattern_add_tap(double pattern, double time, double intensity, double sharpness);
GMEXPORT double __EXT_NATIVE__haptics_pattern_add_buzz(double pattern, double time, double length, double intensity, double sharpness, double fade_in, double fade_out);
GMEXPORT double __EXT_NATIVE__haptics_pattern_set_intensity_curve(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__haptics_pattern_set_sharpness_curve(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__haptics_pattern_set_length(double pattern, double length);
GMEXPORT double __EXT_NATIVE__haptics_pattern_get_info(double pattern, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__haptics_pattern_get_intensity(double pattern, double time);
GMEXPORT double __EXT_NATIVE__haptics_pattern_get_sharpness(double pattern, double time);
GMEXPORT double __EXT_NATIVE__haptics_pattern_from_effect(double effect);
GMEXPORT double __EXT_NATIVE__haptics_pattern_from_ahap(char* text);
GMEXPORT char* __EXT_NATIVE__haptics_pattern_to_ahap(double pattern);
GMEXPORT double __EXT_NATIVE__haptics_pattern_from_sound(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__haptics_pattern_from_wav(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__haptics_shutdown();
GMEXPORT double __EXT_NATIVE__haptics_test_device(double device);
GMEXPORT double __EXT_NATIVE__haptics_test_event(double event);
GMEXPORT double __EXT_NATIVE__haptics_test_get_orders(char* __ret_buffer, double __ret_buffer_length);

