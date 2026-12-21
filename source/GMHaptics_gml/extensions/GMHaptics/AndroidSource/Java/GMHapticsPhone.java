package com.gamemaker.GMHaptics;

import android.app.Activity;
import android.content.Context;
import android.media.AudioAttributes;
import android.os.Build;
import android.os.VibrationAttributes;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.os.VibratorManager;
import android.provider.Settings;
import android.util.Log;
import android.view.View;

import java.lang.ref.WeakReference;

/** The phone's motor through VibrationEffect, for GMHaptics' C++ (src/platform/ghp_android.cpp). */
public final class GMHapticsPhone {

    static { System.loadLibrary("GMHaptics"); }

    private static final String TAG = "GMHaptics";
    // VibrationEffect.Composition: click, tick, low tick, thud, in the order of the C++ enum Primitive
    private static final int[] PRIMITIVES = { 1, 7, 8, 2 };

    private static Vibrator vibrator;
    private static WeakReference<Activity> activity = new WeakReference<>(null);
    private static volatile int usage = 0; // 0 = game, 1 = touch

    private static native void nativeInit(boolean found, boolean amplitude, int[] primitives, int points, int shortest, int longest, float resonance);
    private static native void nativeTouch(int setting);
    private static native void nativeLeft();
    private static native void nativeBack();

    private GMHapticsPhone() { }

    public static void attach(Activity a) {
        if (a == null) return;
        activity = new WeakReference<>(a);
        if (vibrator != null) return;
        boolean found = false, amplitude = false;
        int[] ready = new int[PRIMITIVES.length];
        int points = 0, shortest = 0, longest = 0;
        float resonance = 0;
        try {
            Context c = a.getApplicationContext();
            if (Build.VERSION.SDK_INT >= 31) vibrator = ((VibratorManager) c.getSystemService(Context.VIBRATOR_MANAGER_SERVICE)).getDefaultVibrator();
            else vibrator = (Vibrator) c.getSystemService(Context.VIBRATOR_SERVICE);
            found = vibrator != null && vibrator.hasVibrator();
            amplitude = found && Build.VERSION.SDK_INT >= 26 && vibrator.hasAmplitudeControl();
            if (found && Build.VERSION.SDK_INT >= 31) {
                boolean[] has = vibrator.arePrimitivesSupported(PRIMITIVES);
                int[] ms = vibrator.getPrimitiveDurations(PRIMITIVES);
                for (int i = 0; i < ready.length; i++) ready[i] = has[i] ? Math.max(1, ms[i]) : 0;
            }
            if (found && Build.VERSION.SDK_INT >= 34) {
                float f = vibrator.getResonantFrequency();
                if (!Float.isNaN(f)) resonance = f;
            }
            // By name, so that games also build with an SDK older than Android 16's
            if (amplitude && Build.VERSION.SDK_INT >= 36 && (Boolean) Vibrator.class.getMethod("areEnvelopeEffectsSupported").invoke(vibrator)) {
                Object info = Vibrator.class.getMethod("getEnvelopeEffectInfo").invoke(vibrator);
                Class<?> k = Class.forName("android.os.vibrator.VibratorEnvelopeEffectInfo");
                points = (Integer) k.getMethod("getMaxSize").invoke(info);
                shortest = Math.max(1, ((Long) k.getMethod("getMinControlPointDurationMillis").invoke(info)).intValue());
                longest = Math.max(shortest, ((Long) k.getMethod("getMaxControlPointDurationMillis").invoke(info)).intValue());
            }
        } catch (Throwable e) { // what some makers' phones throw
            Log.w(TAG, "the motor didn't tell everything: " + e);
        }
        nativeInit(found, amplitude, ready, points, shortest, longest, resonance);
        look();
    }

    /** The phone's setting for touch feedback: it can change while the player is away. */
    private static void look() {
        Activity a = activity.get();
        if (a == null) return;
        try {
            nativeTouch(Settings.System.getInt(a.getContentResolver(), Settings.System.HAPTIC_FEEDBACK_ENABLED, -1));
        } catch (Throwable e) {
            nativeTouch(-1);
        }
    }
    public static void left() { nativeLeft(); }
    public static void back() { look(); nativeBack(); }

    static void usage(int u) { usage = u; }

    private static boolean looping = false; // our last order repeats for ever

    /** While a loop plays, Android ignores a vibration that ends ("ignored_for_ongoing"), also from the same game: stop ours first. */
    private static void room(Vibrator v, boolean repeat) {
        if (looping && !repeat) v.cancel();
        looping = repeat;
    }

    /** Called from C++, like feedback(). null = done, otherwise a HapticsError and the reason: "-6 words". */
    static String run(int kind, int[] ms, float[] a, float[] s, float sharpness, boolean repeat) {
        Vibrator v = vibrator;
        if (v == null) return "-1 no motor";
        try {
            if (kind != 0) room(v, repeat);
            switch (kind) {
                case 0: looping = false; v.cancel(); return null;
                case 1: { // wave
                    long[] times = new long[ms.length];
                    int[] strong = new int[ms.length];
                    for (int i = 0; i < ms.length; i++) { times[i] = ms[i]; strong[i] = (int) a[i]; }
                    play(v, VibrationEffect.createWaveform(times, strong, repeat ? 0 : -1));
                    return null;
                }
                case 2: { // on and off, starting with on. Android starts with off
                    long[] times = new long[ms.length + 1];
                    for (int i = 0; i < ms.length; i++) times[i + 1] = ms[i];
                    int from = repeat ? 0 : -1; // not 1: old Androids take the times in pairs, off and on
                    if (Build.VERSION.SDK_INT >= 26) play(v, VibrationEffect.createWaveform(times, from));
                    else v.vibrate(times, from, audio());
                    return null;
                }
                case 3: { // the motor's ready clicks
                    if (Build.VERSION.SDK_INT < 31) return "-6 needs Android 12";
                    VibrationEffect.Composition c = VibrationEffect.startComposition();
                    for (int i = 0; i < ms.length; i++) c.addPrimitive(PRIMITIVES[(int) s[i]], a[i], ms[i]);
                    play(v, c.compose());
                    return null;
                }
                case 4: { // lines
                    Class<?> k = Class.forName("android.os.VibrationEffect$BasicEnvelopeBuilder");
                    Object b = k.getConstructor().newInstance();
                    k.getMethod("setInitialSharpness", float.class).invoke(b, sharpness);
                    java.lang.reflect.Method add = k.getMethod("addControlPoint", float.class, float.class, long.class);
                    for (int i = 0; i < ms.length; i++) add.invoke(b, a[i], s[i], (long) ms[i]);
                    play(v, (VibrationEffect) k.getMethod("build").invoke(b));
                    return null;
                }
                default: return "-6 unknown order";
            }
        } catch (Throwable e) {
            Throwable why = e.getCause() != null ? e.getCause() : e;
            return "-6 " + why;
        }
    }

    private static AudioAttributes audio() {
        return new AudioAttributes.Builder().setUsage(usage == 1 ? AudioAttributes.USAGE_ASSISTANCE_SONIFICATION : AudioAttributes.USAGE_GAME).build();
    }
    private static void play(Vibrator v, VibrationEffect e) {
        if (Build.VERSION.SDK_INT >= 33) v.vibrate(e, VibrationAttributes.createForUsage(usage == 1 ? VibrationAttributes.USAGE_TOUCH : VibrationAttributes.USAGE_MEDIA));
        else v.vibrate(e, audio());
    }

    /** A HapticsFeedback. These follow the phone's touch feedback setting, whatever usage() says. */
    static String feedback(int kind) {
        final Vibrator v = vibrator;
        final Activity a = activity.get();
        if (v == null || a == null) return "-1 no motor";
        final int sdk = Build.VERSION.SDK_INT;
        int ready = -1;             // VibrationEffect.createPredefined, from Android 10 on
        int view = -1;              // HapticFeedbackConstants
        switch (kind) {
            case 0: ready = 2; break;                                   // ImpactLight: tick
            case 1: ready = 0; break;                                   // ImpactMedium: click
            case 2: ready = 5; break;                                   // ImpactHeavy: heavy click
            case 3: ready = 2; break;                                   // ImpactSoft
            case 4: ready = 0; break;                                   // ImpactRigid
            case 5: view = sdk >= 34 ? 26 : 4; break;                   // Selection: SEGMENT_TICK, CLOCK_TICK
            case 6: if (sdk >= 30) view = 16; else ready = 1; break;    // Success: CONFIRM, double click
            case 7: ready = 1; break;                                   // Warning: Android has none, double click
            case 8: if (sdk >= 30) view = 17; else ready = 5; break;    // Error: REJECT
            case 9: view = sdk >= 34 ? 21 : 1; break;                   // ToggleOn, VIRTUAL_KEY
            case 10: view = sdk >= 34 ? 22 : 1; break;                  // ToggleOff
            case 11: view = 0; break;                                   // LongPress
            case 12: view = 3; break;                                   // KeyPress: KEYBOARD_TAP
            default: if (sdk >= 34) view = 25; else ready = 2; break;   // DragStart: DRAG_START
        }
        if (view < 0 && sdk < 29) return "-1 "; // the engine plays a pattern instead
        room(v, false);
        if (view >= 0) {
            final int constant = view;
            a.runOnUiThread(new Runnable() {
                @Override public void run() {
                    View w = a.getWindow() != null ? a.getWindow().getDecorView() : null;
                    if (w != null) w.performHapticFeedback(constant);
                }
            });
            return null;
        }
        try {
            VibrationEffect e = VibrationEffect.createPredefined(ready);
            if (sdk >= 33) v.vibrate(e, VibrationAttributes.createForUsage(VibrationAttributes.USAGE_TOUCH));
            else v.vibrate(e, new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION).build());
            return null;
        } catch (Throwable e) {
            return "-6 " + e;
        }
    }
}
