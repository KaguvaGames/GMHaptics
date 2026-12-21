package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMHapticsBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMHapticsInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMHaptics_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMHaptics_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMHaptics_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMHaptics_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__haptics_get_version()
    {
        return __EXT_JNI__haptics_get_version();
    }
    public double __EXT_NATIVE__haptics_is_supported()
    {
        return __EXT_JNI__haptics_is_supported();
    }
    public double __EXT_NATIVE__haptics_get_info(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__haptics_get_info(__ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__haptics_last_error()
    {
        return __EXT_JNI__haptics_last_error();
    }
    public double __EXT_NATIVE__haptics_set_callback(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__haptics_set_callback(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__haptics_clear_callback()
    {
        return __EXT_JNI__haptics_clear_callback();
    }
    public double __EXT_NATIVE__haptics_prepare()
    {
        return __EXT_JNI__haptics_prepare();
    }
    public double __EXT_NATIVE__haptics_set_enabled(double enabled)
    {
        return __EXT_JNI__haptics_set_enabled(enabled);
    }
    public double __EXT_NATIVE__haptics_get_enabled()
    {
        return __EXT_JNI__haptics_get_enabled();
    }
    public double __EXT_NATIVE__haptics_set_strength(double strength)
    {
        return __EXT_JNI__haptics_set_strength(strength);
    }
    public double __EXT_NATIVE__haptics_get_strength()
    {
        return __EXT_JNI__haptics_get_strength();
    }
    public double __EXT_NATIVE__haptics_set_usage(double usage)
    {
        return __EXT_JNI__haptics_set_usage(usage);
    }
    public double __EXT_NATIVE__haptics_allow_while_recording(double allow)
    {
        return __EXT_JNI__haptics_allow_while_recording(allow);
    }
    public double __EXT_NATIVE__haptics_tap(double intensity, double sharpness)
    {
        return __EXT_JNI__haptics_tap(intensity, sharpness);
    }
    public double __EXT_NATIVE__haptics_buzz(double length, double intensity, double sharpness)
    {
        return __EXT_JNI__haptics_buzz(length, intensity, sharpness);
    }
    public double __EXT_NATIVE__haptics_play_effect(double effect, double strength, double loop)
    {
        return __EXT_JNI__haptics_play_effect(effect, strength, loop);
    }
    public double __EXT_NATIVE__haptics_feedback(double feedback)
    {
        return __EXT_JNI__haptics_feedback(feedback);
    }
    public double __EXT_NATIVE__haptics_play(double pattern, double strength, double loop)
    {
        return __EXT_JNI__haptics_play(pattern, strength, loop);
    }
    public double __EXT_NATIVE__haptics_stop(double player)
    {
        return __EXT_JNI__haptics_stop(player);
    }
    public double __EXT_NATIVE__haptics_stop_all()
    {
        return __EXT_JNI__haptics_stop_all();
    }
    public double __EXT_NATIVE__haptics_is_playing(double player)
    {
        return __EXT_JNI__haptics_is_playing(player);
    }
    public double __EXT_NATIVE__haptics_set_player(double player, double intensity, double sharpness)
    {
        return __EXT_JNI__haptics_set_player(player, intensity, sharpness);
    }
    public double __EXT_NATIVE__haptics_get_position(double player)
    {
        return __EXT_JNI__haptics_get_position(player);
    }
    public double __EXT_NATIVE__haptics_get_output()
    {
        return __EXT_JNI__haptics_get_output();
    }
    public double __EXT_NATIVE__haptics_pattern_create()
    {
        return __EXT_JNI__haptics_pattern_create();
    }
    public double __EXT_NATIVE__haptics_pattern_destroy(double pattern)
    {
        return __EXT_JNI__haptics_pattern_destroy(pattern);
    }
    public double __EXT_NATIVE__haptics_pattern_add_tap(double pattern, double time, double intensity, double sharpness)
    {
        return __EXT_JNI__haptics_pattern_add_tap(pattern, time, intensity, sharpness);
    }
    public double __EXT_NATIVE__haptics_pattern_add_buzz(double pattern, double time, double length, double intensity, double sharpness, double fade_in, double fade_out)
    {
        return __EXT_JNI__haptics_pattern_add_buzz(pattern, time, length, intensity, sharpness, fade_in, fade_out);
    }
    public double __EXT_NATIVE__haptics_pattern_set_intensity_curve(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__haptics_pattern_set_intensity_curve(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__haptics_pattern_set_sharpness_curve(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__haptics_pattern_set_sharpness_curve(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__haptics_pattern_set_length(double pattern, double length)
    {
        return __EXT_JNI__haptics_pattern_set_length(pattern, length);
    }
    public double __EXT_NATIVE__haptics_pattern_get_info(double pattern, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__haptics_pattern_get_info(pattern, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__haptics_pattern_get_intensity(double pattern, double time)
    {
        return __EXT_JNI__haptics_pattern_get_intensity(pattern, time);
    }
    public double __EXT_NATIVE__haptics_pattern_get_sharpness(double pattern, double time)
    {
        return __EXT_JNI__haptics_pattern_get_sharpness(pattern, time);
    }
    public double __EXT_NATIVE__haptics_pattern_from_effect(double effect)
    {
        return __EXT_JNI__haptics_pattern_from_effect(effect);
    }
    public double __EXT_NATIVE__haptics_pattern_from_ahap(String text)
    {
        return __EXT_JNI__haptics_pattern_from_ahap(text);
    }
    public String __EXT_NATIVE__haptics_pattern_to_ahap(double pattern)
    {
        return __EXT_JNI__haptics_pattern_to_ahap(pattern);
    }
    public double __EXT_NATIVE__haptics_pattern_from_sound(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__haptics_pattern_from_sound(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__haptics_pattern_from_wav(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__haptics_pattern_from_wav(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__haptics_shutdown()
    {
        return __EXT_JNI__haptics_shutdown();
    }
    public double __EXT_NATIVE__haptics_test_device(double device)
    {
        return __EXT_JNI__haptics_test_device(device);
    }
    public double __EXT_NATIVE__haptics_test_event(double event)
    {
        return __EXT_JNI__haptics_test_event(event);
    }
    public double __EXT_NATIVE__haptics_test_get_orders(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__haptics_test_get_orders(__ret_buffer, __ret_buffer_length);
    }
}