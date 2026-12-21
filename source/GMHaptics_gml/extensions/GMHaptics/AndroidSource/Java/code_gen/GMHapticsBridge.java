package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMHapticsBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMHaptics");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMHaptics_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMHaptics_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__haptics_get_version();
    public static native double __EXT_JNI__haptics_is_supported();
    public static native double __EXT_JNI__haptics_get_info(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI__haptics_last_error();
    public static native double __EXT_JNI__haptics_set_callback(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__haptics_clear_callback();
    public static native double __EXT_JNI__haptics_prepare();
    public static native double __EXT_JNI__haptics_set_enabled(double enabled);
    public static native double __EXT_JNI__haptics_get_enabled();
    public static native double __EXT_JNI__haptics_set_strength(double strength);
    public static native double __EXT_JNI__haptics_get_strength();
    public static native double __EXT_JNI__haptics_set_usage(double usage);
    public static native double __EXT_JNI__haptics_allow_while_recording(double allow);
    public static native double __EXT_JNI__haptics_tap(double intensity, double sharpness);
    public static native double __EXT_JNI__haptics_buzz(double length, double intensity, double sharpness);
    public static native double __EXT_JNI__haptics_play_effect(double effect, double strength, double loop);
    public static native double __EXT_JNI__haptics_feedback(double feedback);
    public static native double __EXT_JNI__haptics_play(double pattern, double strength, double loop);
    public static native double __EXT_JNI__haptics_stop(double player);
    public static native double __EXT_JNI__haptics_stop_all();
    public static native double __EXT_JNI__haptics_is_playing(double player);
    public static native double __EXT_JNI__haptics_set_player(double player, double intensity, double sharpness);
    public static native double __EXT_JNI__haptics_get_position(double player);
    public static native double __EXT_JNI__haptics_get_output();
    public static native double __EXT_JNI__haptics_pattern_create();
    public static native double __EXT_JNI__haptics_pattern_destroy(double pattern);
    public static native double __EXT_JNI__haptics_pattern_add_tap(double pattern, double time, double intensity, double sharpness);
    public static native double __EXT_JNI__haptics_pattern_add_buzz(double pattern, double time, double length, double intensity, double sharpness, double fade_in, double fade_out);
    public static native double __EXT_JNI__haptics_pattern_set_intensity_curve(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__haptics_pattern_set_sharpness_curve(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__haptics_pattern_set_length(double pattern, double length);
    public static native double __EXT_JNI__haptics_pattern_get_info(double pattern, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__haptics_pattern_get_intensity(double pattern, double time);
    public static native double __EXT_JNI__haptics_pattern_get_sharpness(double pattern, double time);
    public static native double __EXT_JNI__haptics_pattern_from_effect(double effect);
    public static native double __EXT_JNI__haptics_pattern_from_ahap(String text);
    public static native String __EXT_JNI__haptics_pattern_to_ahap(double pattern);
    public static native double __EXT_JNI__haptics_pattern_from_sound(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__haptics_pattern_from_wav(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__haptics_shutdown();
    public static native double __EXT_JNI__haptics_test_device(double device);
    public static native double __EXT_JNI__haptics_test_event(double event);
    public static native double __EXT_JNI__haptics_test_get_orders(ByteBuffer __ret_buffer, double __ret_buffer_length);
}