// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMHapticsInternal_ios.h"
#import "native/GMHapticsInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMHapticsInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMHapticsInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__haptics_get_version
{
    return __EXT_NATIVE__haptics_get_version();
}
- (double)__EXT_NATIVE__haptics_is_supported
{
    return __EXT_NATIVE__haptics_is_supported();
}
- (double)__EXT_NATIVE__haptics_get_info:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__haptics_get_info(__ret_buffer, __ret_buffer_length);
}
- (char*)__EXT_NATIVE__haptics_last_error
{
    return __EXT_NATIVE__haptics_last_error();
}
- (double)__EXT_NATIVE__haptics_set_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__haptics_set_callback(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__haptics_clear_callback
{
    return __EXT_NATIVE__haptics_clear_callback();
}
- (double)__EXT_NATIVE__haptics_prepare
{
    return __EXT_NATIVE__haptics_prepare();
}
- (double)__EXT_NATIVE__haptics_set_enabled:(double)enabled
{
    return __EXT_NATIVE__haptics_set_enabled(enabled);
}
- (double)__EXT_NATIVE__haptics_get_enabled
{
    return __EXT_NATIVE__haptics_get_enabled();
}
- (double)__EXT_NATIVE__haptics_set_strength:(double)strength
{
    return __EXT_NATIVE__haptics_set_strength(strength);
}
- (double)__EXT_NATIVE__haptics_get_strength
{
    return __EXT_NATIVE__haptics_get_strength();
}
- (double)__EXT_NATIVE__haptics_set_usage:(double)usage
{
    return __EXT_NATIVE__haptics_set_usage(usage);
}
- (double)__EXT_NATIVE__haptics_allow_while_recording:(double)allow
{
    return __EXT_NATIVE__haptics_allow_while_recording(allow);
}
- (double)__EXT_NATIVE__haptics_tap:(double)intensity arg1:(double)sharpness
{
    return __EXT_NATIVE__haptics_tap(intensity, sharpness);
}
- (double)__EXT_NATIVE__haptics_buzz:(double)length arg1:(double)intensity arg2:(double)sharpness
{
    return __EXT_NATIVE__haptics_buzz(length, intensity, sharpness);
}
- (double)__EXT_NATIVE__haptics_play_effect:(double)effect arg1:(double)strength arg2:(double)loop
{
    return __EXT_NATIVE__haptics_play_effect(effect, strength, loop);
}
- (double)__EXT_NATIVE__haptics_feedback:(double)feedback
{
    return __EXT_NATIVE__haptics_feedback(feedback);
}
- (double)__EXT_NATIVE__haptics_play:(double)pattern arg1:(double)strength arg2:(double)loop
{
    return __EXT_NATIVE__haptics_play(pattern, strength, loop);
}
- (double)__EXT_NATIVE__haptics_stop:(double)player
{
    return __EXT_NATIVE__haptics_stop(player);
}
- (double)__EXT_NATIVE__haptics_stop_all
{
    return __EXT_NATIVE__haptics_stop_all();
}
- (double)__EXT_NATIVE__haptics_is_playing:(double)player
{
    return __EXT_NATIVE__haptics_is_playing(player);
}
- (double)__EXT_NATIVE__haptics_set_player:(double)player arg1:(double)intensity arg2:(double)sharpness
{
    return __EXT_NATIVE__haptics_set_player(player, intensity, sharpness);
}
- (double)__EXT_NATIVE__haptics_get_position:(double)player
{
    return __EXT_NATIVE__haptics_get_position(player);
}
- (double)__EXT_NATIVE__haptics_get_output
{
    return __EXT_NATIVE__haptics_get_output();
}
- (double)__EXT_NATIVE__haptics_pattern_create
{
    return __EXT_NATIVE__haptics_pattern_create();
}
- (double)__EXT_NATIVE__haptics_pattern_destroy:(double)pattern
{
    return __EXT_NATIVE__haptics_pattern_destroy(pattern);
}
- (double)__EXT_NATIVE__haptics_pattern_add_tap:(double)pattern arg1:(double)time arg2:(double)intensity arg3:(double)sharpness
{
    return __EXT_NATIVE__haptics_pattern_add_tap(pattern, time, intensity, sharpness);
}
- (double)__EXT_NATIVE__haptics_pattern_add_buzz:(double)pattern arg1:(double)time arg2:(double)length arg3:(double)intensity arg4:(double)sharpness arg5:(double)fade_in arg6:(double)fade_out
{
    return __EXT_NATIVE__haptics_pattern_add_buzz(pattern, time, length, intensity, sharpness, fade_in, fade_out);
}
- (double)__EXT_NATIVE__haptics_pattern_set_intensity_curve:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__haptics_pattern_set_intensity_curve(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__haptics_pattern_set_sharpness_curve:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__haptics_pattern_set_sharpness_curve(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__haptics_pattern_set_length:(double)pattern arg1:(double)length
{
    return __EXT_NATIVE__haptics_pattern_set_length(pattern, length);
}
- (double)__EXT_NATIVE__haptics_pattern_get_info:(double)pattern arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__haptics_pattern_get_info(pattern, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__haptics_pattern_get_intensity:(double)pattern arg1:(double)time
{
    return __EXT_NATIVE__haptics_pattern_get_intensity(pattern, time);
}
- (double)__EXT_NATIVE__haptics_pattern_get_sharpness:(double)pattern arg1:(double)time
{
    return __EXT_NATIVE__haptics_pattern_get_sharpness(pattern, time);
}
- (double)__EXT_NATIVE__haptics_pattern_from_effect:(double)effect
{
    return __EXT_NATIVE__haptics_pattern_from_effect(effect);
}
- (double)__EXT_NATIVE__haptics_pattern_from_ahap:(char*)text
{
    return __EXT_NATIVE__haptics_pattern_from_ahap(text);
}
- (char*)__EXT_NATIVE__haptics_pattern_to_ahap:(double)pattern
{
    return __EXT_NATIVE__haptics_pattern_to_ahap(pattern);
}
- (double)__EXT_NATIVE__haptics_pattern_from_sound:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__haptics_pattern_from_sound(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__haptics_pattern_from_wav:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__haptics_pattern_from_wav(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__haptics_shutdown
{
    return __EXT_NATIVE__haptics_shutdown();
}
- (double)__EXT_NATIVE__haptics_test_device:(double)device
{
    return __EXT_NATIVE__haptics_test_device(device);
}
- (double)__EXT_NATIVE__haptics_test_event:(double)event
{
    return __EXT_NATIVE__haptics_test_event(event);
}
- (double)__EXT_NATIVE__haptics_test_get_orders:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__haptics_test_get_orders(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__GMHaptics_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMHaptics_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMHaptics_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMHaptics_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

