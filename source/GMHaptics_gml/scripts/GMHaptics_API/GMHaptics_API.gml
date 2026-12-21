// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum HapticsError
{
    Ok = 0,
    NotSupported = -1,
    InvalidArgument = -2,
    InvalidPattern = -3,
    SwitchedOff = -4,
    Unavailable = -5,
    Failed = -6
}

enum HapticsLevel
{
    None = 0,
    Clicks = 1,
    OnOff = 2,
    Strength = 3,
    Full = 4
}

enum HapticsEffect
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
}

enum HapticsFeedback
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
}

enum HapticsUsage
{
    Game = 0,
    Touch = 1
}

enum HapticsEventType
{
    Ended = 0,
    Failed = 1
}

enum HapticsReason
{
    Finished = 0,
    Game = 1,
    AppLeft = 2,
    System = 3,
    Error = 4
}

enum HapticsSamples
{
    S16 = 0,
    F32 = 1,
    U8 = 2
}

enum HapticsTestDevice
{
    None = 0,
    Clicks = 1,
    OnOff = 2,
    Strength = 3,
    Primitives = 4,
    Envelopes = 5,
    Full = 6
}

enum HapticsTestEvent
{
    AppLeft = 0,
    AppBack = 1,
    Stopped = 2,
    Reset = 3,
    Broken = 4
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.HapticsInfo}
 */
function HapticsInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3687267215;

    self.supported = undefined;
    self.level = undefined;
    self.mixes = undefined;
    self.primitives = undefined;
    self.envelopes = undefined;
    self.touch_setting = undefined;
    self.resonance = undefined;
    self.backend = undefined;

}

/**
 * @returns {Struct.HapticsPatternInfo}
 */
function HapticsPatternInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1149512295;

    self.length = undefined;
    self.taps = undefined;
    self.buzzes = undefined;
    self.skipped = undefined;

}

/**
 * @returns {Struct.HapticsEvent}
 */
function HapticsEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 79937081;

    self.type = undefined;
    self.player = undefined;
    self.reason = undefined;
    self.message = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __HapticsInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.HapticsInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __HapticsInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: supported, type: Bool
        if (!is_bool(self.supported)) show_error($"{_where} :: self.supported expected bool", true);
        buffer_write(_buffer, buffer_bool, self.supported);

        // field: level, type: enum HapticsLevel

        if (!is_numeric(self.level)) show_error($"{_where} :: self.level expected number", true);
        buffer_write(_buffer, buffer_s32, self.level);

        // field: mixes, type: Bool
        if (!is_bool(self.mixes)) show_error($"{_where} :: self.mixes expected bool", true);
        buffer_write(_buffer, buffer_bool, self.mixes);

        // field: primitives, type: Bool
        if (!is_bool(self.primitives)) show_error($"{_where} :: self.primitives expected bool", true);
        buffer_write(_buffer, buffer_bool, self.primitives);

        // field: envelopes, type: Bool
        if (!is_bool(self.envelopes)) show_error($"{_where} :: self.envelopes expected bool", true);
        buffer_write(_buffer, buffer_bool, self.envelopes);

        // field: touch_setting, type: Int32
        if (!is_numeric(self.touch_setting)) show_error($"{_where} :: self.touch_setting expected number", true);
        buffer_write(_buffer, buffer_s32, self.touch_setting);

        // field: resonance, type: Float64
        if (!is_numeric(self.resonance)) show_error($"{_where} :: self.resonance expected number", true);
        buffer_write(_buffer, buffer_f64, self.resonance);

        // field: backend, type: String
        if (!is_string(self.backend)) show_error($"{_where} :: self.backend expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.backend));
        buffer_write(_buffer, buffer_string, self.backend);

    }
}

/**
 * @func __HapticsInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.HapticsInfo}
 * @ignore
 */
function __HapticsInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new HapticsInfo();
    with (_inst)
    {
        // field: supported, type: Bool
        self.supported = bool(buffer_read(_buffer, buffer_bool));

        // field: level, type: enum HapticsLevel
        self.level = buffer_read(_buffer, buffer_s32);

        // field: mixes, type: Bool
        self.mixes = bool(buffer_read(_buffer, buffer_bool));

        // field: primitives, type: Bool
        self.primitives = bool(buffer_read(_buffer, buffer_bool));

        // field: envelopes, type: Bool
        self.envelopes = bool(buffer_read(_buffer, buffer_bool));

        // field: touch_setting, type: Int32
        self.touch_setting = buffer_read(_buffer, buffer_s32);

        // field: resonance, type: Float64
        self.resonance = buffer_read(_buffer, buffer_f64);

        // field: backend, type: String
        buffer_read(_buffer, buffer_u32);
        self.backend = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __HapticsPatternInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.HapticsPatternInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __HapticsPatternInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: length, type: Float64
        if (!is_numeric(self.length)) show_error($"{_where} :: self.length expected number", true);
        buffer_write(_buffer, buffer_f64, self.length);

        // field: taps, type: Int32
        if (!is_numeric(self.taps)) show_error($"{_where} :: self.taps expected number", true);
        buffer_write(_buffer, buffer_s32, self.taps);

        // field: buzzes, type: Int32
        if (!is_numeric(self.buzzes)) show_error($"{_where} :: self.buzzes expected number", true);
        buffer_write(_buffer, buffer_s32, self.buzzes);

        // field: skipped, type: Int32
        if (!is_numeric(self.skipped)) show_error($"{_where} :: self.skipped expected number", true);
        buffer_write(_buffer, buffer_s32, self.skipped);

    }
}

/**
 * @func __HapticsPatternInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.HapticsPatternInfo}
 * @ignore
 */
function __HapticsPatternInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new HapticsPatternInfo();
    with (_inst)
    {
        // field: length, type: Float64
        self.length = buffer_read(_buffer, buffer_f64);

        // field: taps, type: Int32
        self.taps = buffer_read(_buffer, buffer_s32);

        // field: buzzes, type: Int32
        self.buzzes = buffer_read(_buffer, buffer_s32);

        // field: skipped, type: Int32
        self.skipped = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __HapticsEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.HapticsEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __HapticsEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: type, type: enum HapticsEventType

        if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
        buffer_write(_buffer, buffer_s32, self.type);

        // field: player, type: Int32
        if (!is_numeric(self.player)) show_error($"{_where} :: self.player expected number", true);
        buffer_write(_buffer, buffer_s32, self.player);

        // field: reason, type: enum HapticsReason

        if (!is_numeric(self.reason)) show_error($"{_where} :: self.reason expected number", true);
        buffer_write(_buffer, buffer_s32, self.reason);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

    }
}

/**
 * @func __HapticsEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.HapticsEvent}
 * @ignore
 */
function __HapticsEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new HapticsEvent();
    with (_inst)
    {
        // field: type, type: enum HapticsEventType
        self.type = buffer_read(_buffer, buffer_s32);

        // field: player, type: Int32
        self.player = buffer_read(_buffer, buffer_s32);

        // field: reason, type: enum HapticsReason
        self.reason = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function haptics_get_version (no wrapper is required)


// Skipping function haptics_is_supported (no wrapper is required)


/**
 * @returns {Struct.HapticsInfo}
 */
function haptics_get_info()
{
    var __available__ = __GMHaptics_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __haptics_get_info(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __HapticsInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function haptics_last_error (no wrapper is required)


/**
 * @param {Function} _callback
 */
function haptics_set_callback(_callback)
{
    var __available__ = __GMHaptics_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMHaptics_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __haptics_set_callback(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function haptics_clear_callback (no wrapper is required)


// Skipping function haptics_prepare (no wrapper is required)


// Skipping function haptics_set_enabled (no wrapper is required)


// Skipping function haptics_get_enabled (no wrapper is required)


// Skipping function haptics_set_strength (no wrapper is required)


// Skipping function haptics_get_strength (no wrapper is required)


// Skipping function haptics_set_usage (no wrapper is required)


// Skipping function haptics_allow_while_recording (no wrapper is required)


// Skipping function haptics_tap (no wrapper is required)


// Skipping function haptics_buzz (no wrapper is required)


// Skipping function haptics_play_effect (no wrapper is required)


// Skipping function haptics_feedback (no wrapper is required)


// Skipping function haptics_play (no wrapper is required)


// Skipping function haptics_stop (no wrapper is required)


// Skipping function haptics_stop_all (no wrapper is required)


// Skipping function haptics_is_playing (no wrapper is required)


// Skipping function haptics_set_player (no wrapper is required)


// Skipping function haptics_get_position (no wrapper is required)


// Skipping function haptics_get_output (no wrapper is required)


// Skipping function haptics_pattern_create (no wrapper is required)


// Skipping function haptics_pattern_destroy (no wrapper is required)


// Skipping function haptics_pattern_add_tap (no wrapper is required)


// Skipping function haptics_pattern_add_buzz (no wrapper is required)


/**
 * @param {Real} _pattern
 * @param {Array[Real]} _points
 * @returns {Real}
 */
function haptics_pattern_set_intensity_curve(_pattern, _points)
{
    var __available__ = __GMHaptics_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _pattern, type: Int32
    if (!is_numeric(_pattern)) show_error($"{_GMFUNCTION_} :: _pattern expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _pattern);

    // param: _points, type: Float64[]
    if (!is_array(_points)) show_error($"{_GMFUNCTION_} :: _points expected array", true);
    var __length__ = array_length(_points);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_points[_i])) show_error($"{_GMFUNCTION_} :: _points[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _points[_i]);
    }

    var __return_value__ = __haptics_pattern_set_intensity_curve(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _pattern
 * @param {Array[Real]} _points
 * @returns {Real}
 */
function haptics_pattern_set_sharpness_curve(_pattern, _points)
{
    var __available__ = __GMHaptics_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _pattern, type: Int32
    if (!is_numeric(_pattern)) show_error($"{_GMFUNCTION_} :: _pattern expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _pattern);

    // param: _points, type: Float64[]
    if (!is_array(_points)) show_error($"{_GMFUNCTION_} :: _points expected array", true);
    var __length__ = array_length(_points);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_points[_i])) show_error($"{_GMFUNCTION_} :: _points[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _points[_i]);
    }

    var __return_value__ = __haptics_pattern_set_sharpness_curve(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function haptics_pattern_set_length (no wrapper is required)


/**
 * @param {Real} _pattern
 * @returns {Struct.HapticsPatternInfo}
 */
function haptics_pattern_get_info(_pattern)
{
    var __available__ = __GMHaptics_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __haptics_pattern_get_info(_pattern, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __HapticsPatternInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function haptics_pattern_get_intensity (no wrapper is required)


// Skipping function haptics_pattern_get_sharpness (no wrapper is required)


// Skipping function haptics_pattern_from_effect (no wrapper is required)


// Skipping function haptics_pattern_from_ahap (no wrapper is required)


// Skipping function haptics_pattern_to_ahap (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Real} _sample_rate
 * @param {Real} _channels
 * @param {Real} _samples
 * @returns {Real}
 */
function haptics_pattern_from_sound(_buffer, _offset, _size, _sample_rate, _channels, _samples)
{
    var __available__ = __GMHaptics_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMHaptics_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _sample_rate, type: Float64
    if (!is_numeric(_sample_rate)) show_error($"{_GMFUNCTION_} :: _sample_rate expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _sample_rate);

    // param: _channels, type: Int32
    if (!is_numeric(_channels)) show_error($"{_GMFUNCTION_} :: _channels expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _channels);

    // param: _samples, type: Int32
    if (!is_numeric(_samples)) show_error($"{_GMFUNCTION_} :: _samples expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _samples);

    var __return_value__ = __haptics_pattern_from_sound(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @returns {Real}
 */
function haptics_pattern_from_wav(_buffer)
{
    var __available__ = __GMHaptics_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMHaptics_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    var __return_value__ = __haptics_pattern_from_wav(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function haptics_shutdown (no wrapper is required)


// Skipping function haptics_test_device (no wrapper is required)


// Skipping function haptics_test_event (no wrapper is required)


/**
 * @returns {Array[String]}
 */
function haptics_test_get_orders()
{
    var __available__ = __GMHaptics_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __haptics_test_get_orders(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    var __length__ = buffer_read(__ret_buffer__, buffer_u32);
    __result__ = array_create(__length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        buffer_read(__ret_buffer__, buffer_u32);
        __result__[_i] = buffer_read(__ret_buffer__, buffer_string);
    }
    return __result__;
}

/// @ignore
function __GMHaptics_get_decoders()
{
    static __decoders__ = [
        __HapticsInfo_decode,
        __HapticsPatternInfo_decode,
        __HapticsEvent_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMHaptics_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMHaptics_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMHaptics_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMHaptics_is_available()
{
    static __available__ = extension_exists("GMHaptics");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export HapticsError, HapticsLevel, HapticsEffect, HapticsFeedback, HapticsUsage, HapticsEventType, HapticsReason, HapticsSamples, HapticsTestDevice, HapticsTestEvent, HapticsInfo, HapticsPatternInfo, HapticsEvent, haptics_get_info, haptics_set_callback, haptics_pattern_set_intensity_curve, haptics_pattern_set_sharpness_curve, haptics_pattern_get_info, haptics_pattern_from_sound, haptics_pattern_from_wav, haptics_test_get_orders
