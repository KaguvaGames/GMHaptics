package ${YYAndroidPackageName};

import com.gamemaker.GMHaptics.GMHapticsPhone;

public final class GMHaptics extends GMHapticsInternal {
    public GMHaptics() {
        __EXT_NATIVE__haptics_get_version(); // loads the library
        GMHapticsPhone.attach(RunnerActivity.CurrentActivity);
    }

    @Override
    public void onPause() { GMHapticsPhone.left(); }

    @Override
    public void onResume() { GMHapticsPhone.back(); }
}
