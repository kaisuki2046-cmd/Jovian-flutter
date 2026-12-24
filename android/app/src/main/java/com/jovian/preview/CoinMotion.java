package com.jovian.preview;

import android.content.Context;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.EventChannel;
import java.util.Arrays;

/** Only sample while the cast screen is listening in the foreground. */
final class CoinMotion implements EventChannel.StreamHandler, SensorEventListener {
    private final EventChannel channel;
    private final SensorManager manager;
    private final Sensor accelerometer;
    private EventChannel.EventSink sink;
    private boolean paused;

    CoinMotion(Context context, BinaryMessenger messenger) {
        manager = (SensorManager) context.getSystemService(Context.SENSOR_SERVICE);
        accelerometer = manager == null ? null : manager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER);
        channel = new EventChannel(messenger, "jovian/coin_motion");
        channel.setStreamHandler(this);
    }

    @Override
    public void onListen(Object arguments, EventChannel.EventSink events) {
        sink = events;
        if (!paused) resume();
    }

    @Override
    public void onCancel(Object arguments) {
        sink = null;
        if (manager != null) manager.unregisterListener(this);
    }

    void pause() {
        paused = true;
        if (manager != null) manager.unregisterListener(this);
    }

    void resume() {
        paused = false;
        if (sink != null && accelerometer != null) {
            manager.registerListener(this, accelerometer, 25000);
        }
    }

    void release() {
        onCancel(null);
        channel.setStreamHandler(null);
    }

    @Override
    public void onSensorChanged(SensorEvent event) {
        if (sink == null || paused) return;
        float x = event.values[0], y = event.values[1], z = event.values[2];
        double g = Math.sqrt(x * x + y * y + z * z) / SensorManager.GRAVITY_EARTH;
        sink.success(Arrays.asList(event.timestamp / 1000000L, g));
    }

    @Override
    public void onAccuracyChanged(Sensor sensor, int accuracy) {}
}
