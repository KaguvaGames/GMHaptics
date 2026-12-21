// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMHapticsInternal : NSObject
- (char*)__EXT_NATIVE__haptics_get_version;
- (double)__EXT_NATIVE__haptics_is_supported;
- (double)__EXT_NATIVE__haptics_get_info:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (char*)__EXT_NATIVE__haptics_last_error;
- (double)__EXT_NATIVE__haptics_set_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__haptics_clear_callback;
- (double)__EXT_NATIVE__haptics_prepare;
- (double)__EXT_NATIVE__haptics_set_enabled:(double)enabled;
- (double)__EXT_NATIVE__haptics_get_enabled;
- (double)__EXT_NATIVE__haptics_set_strength:(double)strength;
- (double)__EXT_NATIVE__haptics_get_strength;
- (double)__EXT_NATIVE__haptics_set_usage:(double)usage;
- (double)__EXT_NATIVE__haptics_allow_while_recording:(double)allow;
- (double)__EXT_NATIVE__haptics_tap:(double)intensity arg1:(double)sharpness;
- (double)__EXT_NATIVE__haptics_buzz:(double)length arg1:(double)intensity arg2:(double)sharpness;
- (double)__EXT_NATIVE__haptics_play_effect:(double)effect arg1:(double)strength arg2:(double)loop;
- (double)__EXT_NATIVE__haptics_feedback:(double)feedback;
- (double)__EXT_NATIVE__haptics_play:(double)pattern arg1:(double)strength arg2:(double)loop;
- (double)__EXT_NATIVE__haptics_stop:(double)player;
- (double)__EXT_NATIVE__haptics_stop_all;
- (double)__EXT_NATIVE__haptics_is_playing:(double)player;
- (double)__EXT_NATIVE__haptics_set_player:(double)player arg1:(double)intensity arg2:(double)sharpness;
- (double)__EXT_NATIVE__haptics_get_position:(double)player;
- (double)__EXT_NATIVE__haptics_get_output;
- (double)__EXT_NATIVE__haptics_pattern_create;
- (double)__EXT_NATIVE__haptics_pattern_destroy:(double)pattern;
- (double)__EXT_NATIVE__haptics_pattern_add_tap:(double)pattern arg1:(double)time arg2:(double)intensity arg3:(double)sharpness;
- (double)__EXT_NATIVE__haptics_pattern_add_buzz:(double)pattern arg1:(double)time arg2:(double)length arg3:(double)intensity arg4:(double)sharpness arg5:(double)fade_in arg6:(double)fade_out;
- (double)__EXT_NATIVE__haptics_pattern_set_intensity_curve:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__haptics_pattern_set_sharpness_curve:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__haptics_pattern_set_length:(double)pattern arg1:(double)length;
- (double)__EXT_NATIVE__haptics_pattern_get_info:(double)pattern arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__haptics_pattern_get_intensity:(double)pattern arg1:(double)time;
- (double)__EXT_NATIVE__haptics_pattern_get_sharpness:(double)pattern arg1:(double)time;
- (double)__EXT_NATIVE__haptics_pattern_from_effect:(double)effect;
- (double)__EXT_NATIVE__haptics_pattern_from_ahap:(char*)text;
- (char*)__EXT_NATIVE__haptics_pattern_to_ahap:(double)pattern;
- (double)__EXT_NATIVE__haptics_pattern_from_sound:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__haptics_pattern_from_wav:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__haptics_shutdown;
- (double)__EXT_NATIVE__haptics_test_device:(double)device;
- (double)__EXT_NATIVE__haptics_test_event:(double)event;
- (double)__EXT_NATIVE__haptics_test_get_orders:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMHaptics_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMHaptics_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

