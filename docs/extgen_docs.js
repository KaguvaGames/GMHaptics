/**
 * @function_partial haptics_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial haptics_is_supported
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial haptics_get_info
 * @returns {Struct.HapticsInfo}
 * @function_end
 */

/**
 * @function_partial haptics_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial haptics_set_callback
 * @param {Function} callback
 * @function_end
 */

/**
 * @function_partial haptics_clear_callback
 * @function_end
 */

/**
 * @function_partial haptics_prepare
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_set_enabled
 * @param {Bool} enabled
 * @function_end
 */

/**
 * @function_partial haptics_get_enabled
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial haptics_set_strength
 * @param {Real} strength
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_get_strength
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_set_usage
 * @param {Real} usage
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_allow_while_recording
 * @param {Bool} allow
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_tap
 * @param {Real} intensity
 * @param {Real} sharpness
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_buzz
 * @param {Real} length
 * @param {Real} intensity
 * @param {Real} sharpness
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_play_effect
 * @param {Real} effect
 * @param {Real} strength
 * @param {Bool} loop
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_feedback
 * @param {Real} feedback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_play
 * @param {Real} pattern
 * @param {Real} strength
 * @param {Bool} loop
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_stop
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_stop_all
 * @function_end
 */

/**
 * @function_partial haptics_is_playing
 * @param {Real} player
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial haptics_set_player
 * @param {Real} player
 * @param {Real} intensity
 * @param {Real} sharpness
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_get_position
 * @param {Real} player
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_get_output
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_pattern_create
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_pattern_destroy
 * @param {Real} pattern
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_pattern_add_tap
 * @param {Real} pattern
 * @param {Real} time
 * @param {Real} intensity
 * @param {Real} sharpness
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_pattern_add_buzz
 * @param {Real} pattern
 * @param {Real} time
 * @param {Real} length
 * @param {Real} intensity
 * @param {Real} sharpness
 * @param {Real} fade_in
 * @param {Real} fade_out
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_pattern_set_intensity_curve
 * @param {Real} pattern
 * @param {Array[Real]} points
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_pattern_set_sharpness_curve
 * @param {Real} pattern
 * @param {Array[Real]} points
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_pattern_set_length
 * @param {Real} pattern
 * @param {Real} length
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_pattern_get_info
 * @param {Real} pattern
 * @returns {Struct.HapticsPatternInfo}
 * @function_end
 */

/**
 * @function_partial haptics_pattern_get_intensity
 * @param {Real} pattern
 * @param {Real} time
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_pattern_get_sharpness
 * @param {Real} pattern
 * @param {Real} time
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_pattern_from_effect
 * @param {Real} effect
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_pattern_from_ahap
 * @param {String} text
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_pattern_to_ahap
 * @param {Real} pattern
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial haptics_pattern_from_sound
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Real} sample_rate
 * @param {Real} channels
 * @param {Real} samples
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_pattern_from_wav
 * @param {Buffer} buffer
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_shutdown
 * @function_end
 */

/**
 * @function_partial haptics_test_device
 * @param {Real} device
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_test_event
 * @param {Real} event
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial haptics_test_get_orders
 * @returns {Array[String]}
 * @function_end
 */

/**
 * @struct_partial HapticsInfo
 * @member {Bool} supported
 * @member {Enum.HapticsLevel} level
 * @member {Bool} mixes
 * @member {Bool} primitives
 * @member {Bool} envelopes
 * @member {Real} touch_setting
 * @member {Real} resonance
 * @member {String} backend
 * @struct_end
 */

/**
 * @struct_partial HapticsPatternInfo
 * @member {Real} length
 * @member {Real} taps
 * @member {Real} buzzes
 * @member {Real} skipped
 * @struct_end
 */

/**
 * @struct_partial HapticsEvent
 * @member {Enum.HapticsEventType} type
 * @member {Real} player
 * @member {Enum.HapticsReason} reason
 * @member {String} message
 * @struct_end
 */

/**
 * @enum_partial HapticsError
 * @member Ok
 * @member NotSupported
 * @member InvalidArgument
 * @member InvalidPattern
 * @member SwitchedOff
 * @member Unavailable
 * @member Failed
 * @enum_end
 */

/**
 * @enum_partial HapticsLevel
 * @member None
 * @member Clicks
 * @member OnOff
 * @member Strength
 * @member Full
 * @enum_end
 */

/**
 * @enum_partial HapticsEffect
 * @member Tap
 * @member LightTap
 * @member HeavyTap
 * @member DoubleTap
 * @member Success
 * @member Warning
 * @member Error
 * @member HeavyHit
 * @member Explosion
 * @member Gunshot
 * @member Laser
 * @member Footstep
 * @member Landing
 * @member Coin
 * @member PowerUp
 * @member PowerDown
 * @member GlassBreak
 * @member Countdown
 * @member Engine
 * @member Heartbeat
 * @member Rain
 * @member Purr
 * @member Alarm
 * @enum_end
 */

/**
 * @enum_partial HapticsFeedback
 * @member ImpactLight
 * @member ImpactMedium
 * @member ImpactHeavy
 * @member ImpactSoft
 * @member ImpactRigid
 * @member Selection
 * @member Success
 * @member Warning
 * @member Error
 * @member ToggleOn
 * @member ToggleOff
 * @member LongPress
 * @member KeyPress
 * @member DragStart
 * @enum_end
 */

/**
 * @enum_partial HapticsUsage
 * @member Game
 * @member Touch
 * @enum_end
 */

/**
 * @enum_partial HapticsEventType
 * @member Ended
 * @member Failed
 * @enum_end
 */

/**
 * @enum_partial HapticsReason
 * @member Finished
 * @member Game
 * @member AppLeft
 * @member System
 * @member Error
 * @enum_end
 */

/**
 * @enum_partial HapticsSamples
 * @member S16
 * @member F32
 * @member U8
 * @enum_end
 */

/**
 * @enum_partial HapticsTestDevice
 * @member None
 * @member Clicks
 * @member OnOff
 * @member Strength
 * @member Primitives
 * @member Envelopes
 * @member Full
 * @enum_end
 */

/**
 * @enum_partial HapticsTestEvent
 * @member AppLeft
 * @member AppBack
 * @member Stopped
 * @member Reset
 * @member Broken
 * @enum_end
 */

