{
  "$GMExtension": "",
  "%Name": "GMHaptics",
  "androidactivityinject": null,
  "androidclassname": "GMHaptics",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [
    "android.permission.VIBRATE"
  ],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMHaptics",
  "copyToTargets": -1,
  "description": "Rich vibration: patterns, ready effects, AHAP files, on phones, browsers and trackpads",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMHaptics.ext",
      "final": "",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__haptics_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_is_supported",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_is_supported",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_is_supported",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__haptics_get_info",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__haptics_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__haptics_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__haptics_set_callback",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_set_callback",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__haptics_set_callback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_clear_callback",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_clear_callback",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_clear_callback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_prepare",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_prepare",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_prepare",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_set_enabled",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} enabled\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_set_enabled",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_set_enabled",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_get_enabled",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_get_enabled",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_get_enabled",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_set_strength",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} strength\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_set_strength",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_set_strength",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_get_strength",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_get_strength",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_get_strength",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_set_usage",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} usage\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_set_usage",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_set_usage",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_allow_while_recording",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} allow\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_allow_while_recording",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_allow_while_recording",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_tap",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} intensity\n@param {Real} sharpness\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_tap",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_tap",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_buzz",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} length\n@param {Real} intensity\n@param {Real} sharpness\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_buzz",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_buzz",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_play_effect",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} effect\n@param {Real} strength\n@param {Real} loop\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_play_effect",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_play_effect",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_feedback",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} feedback\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_feedback",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_feedback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_play",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} pattern\n@param {Real} strength\n@param {Real} loop\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_play",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_play",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_stop",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_stop",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_stop",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_stop_all",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_stop_all",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_stop_all",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_is_playing",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_is_playing",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_is_playing",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_set_player",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} player\n@param {Real} intensity\n@param {Real} sharpness\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_set_player",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_set_player",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_get_position",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} player\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_get_position",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_get_position",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_get_output",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_get_output",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_get_output",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_pattern_create",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_pattern_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_pattern_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_pattern_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} pattern\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_pattern_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_pattern_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_pattern_add_tap",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} pattern\n@param {Real} time\n@param {Real} intensity\n@param {Real} sharpness\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_pattern_add_tap",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_pattern_add_tap",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_pattern_add_buzz",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} pattern\n@param {Real} time\n@param {Real} length\n@param {Real} intensity\n@param {Real} sharpness\n@param {Real} fade_in\n@param {Real} fade_out\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_pattern_add_buzz",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_pattern_add_buzz",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__haptics_pattern_set_intensity_curve",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_pattern_set_intensity_curve",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__haptics_pattern_set_intensity_curve",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__haptics_pattern_set_sharpness_curve",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_pattern_set_sharpness_curve",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__haptics_pattern_set_sharpness_curve",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_pattern_set_length",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} pattern\n@param {Real} length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_pattern_set_length",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_pattern_set_length",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__haptics_pattern_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} pattern\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_pattern_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__haptics_pattern_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_pattern_get_intensity",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} pattern\n@param {Real} time\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_pattern_get_intensity",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_pattern_get_intensity",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_pattern_get_sharpness",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} pattern\n@param {Real} time\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_pattern_get_sharpness",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_pattern_get_sharpness",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_pattern_from_effect",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} effect\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_pattern_from_effect",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_pattern_from_effect",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_pattern_from_ahap",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_pattern_from_ahap",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_pattern_from_ahap",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_pattern_to_ahap",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} pattern\n@returns {String}",
          "externalName": "__EXT_NATIVE__haptics_pattern_to_ahap",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_pattern_to_ahap",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__haptics_pattern_from_sound",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_pattern_from_sound",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__haptics_pattern_from_sound",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__haptics_pattern_from_wav",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_pattern_from_wav",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__haptics_pattern_from_wav",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_test_device",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} device\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_test_device",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_test_device",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "haptics_test_event",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} event\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_test_event",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "haptics_test_event",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__haptics_test_get_orders",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__haptics_test_get_orders",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__haptics_test_get_orders",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMHaptics_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMHaptics_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMHaptics_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMHaptics_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMHaptics_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMHaptics_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMHaptics.js",
          "name": "GMHaptics.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMHaptics.dll",
          "name": "GMHaptics.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMHaptics.dylib",
          "name": "libGMHaptics.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMHaptics.so",
          "name": "libGMHaptics.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "AVFoundation.framework",
      "embed": 0,
      "name": "AVFoundation.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "CoreHaptics.framework",
      "embed": 0,
      "name": "CoreHaptics.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "Foundation.framework",
      "embed": 0,
      "name": "Foundation.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "UIKit.framework",
      "embed": 0,
      "name": "UIKit.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMHaptics.xcframework",
      "embed": 0,
      "name": "GMHaptics.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMHaptics",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMHaptics",
    "path": "folders/GMHaptics.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}
