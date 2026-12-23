package com.jovian.preview;

import android.app.Activity;
import android.media.AudioAttributes;
import android.os.Build;
import android.os.VibrationAttributes;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.os.VibratorManager;
import android.provider.Settings;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

final class RitualHaptics implements MethodChannel.MethodCallHandler {
    private final Activity activity;
    private final Vibrator motor;
    private boolean shuffling;

    RitualHaptics(Activity activity) {
        this.activity = activity;
        motor = Build.VERSION.SDK_INT >= 31
            ? activity.getSystemService(VibratorManager.class).getDefaultVibrator()
            : activity.getSystemService(Vibrator.class);
    }

    @Override
    public void onMethodCall(MethodCall call, MethodChannel.Result result) {
        if ("stopShuffle".equals(call.method)) {
            stop();
            result.success(true);
            return;
        }
        boolean shuffle = "startShuffle".equals(call.method);
        if (!shuffle && !"impact".equals(call.method)) {
            result.notImplemented();
            return;
        }
        // Treat an intentional system mute as handled, without a fallback.
        if (!activity.hasWindowFocus() || (Build.VERSION.SDK_INT < 33 &&
            Settings.System.getInt(activity.getContentResolver(),
                Settings.System.HAPTIC_FEEDBACK_ENABLED, 1) == 0)) {
            result.success(true);
            return;
        }
        if (motor == null || !motor.hasVibrator() || Build.VERSION.SDK_INT < 26) {
            result.success(false);
            return;
        }
        try {
            // A fixed-strength motor would run at full power for the entire
            // gesture. Use the short system pulses on those devices.
            if (shuffle && !motor.hasAmplitudeControl()) {
                result.success(false);
                return;
            }
            VibrationEffect effect = shuffle
                ? VibrationEffect.createWaveform(
                    new long[]{36, 42, 30, 44}, new int[]{68, 42, 82, 48}, 0)
                : VibrationEffect.createOneShot(36, 185);
            if (Build.VERSION.SDK_INT >= 33) {
                motor.vibrate(effect, VibrationAttributes.createForUsage(VibrationAttributes.USAGE_TOUCH));
            } else {
                motor.vibrate(effect, new AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION).build());
            }
            shuffling = shuffle;
            result.success(true);
        } catch (SecurityException | UnsupportedOperationException unavailable) {
            result.success(false);
        }
    }

    void stop() {
        if (!shuffling) return;
        shuffling = false;
        motor.cancel();
    }
}
