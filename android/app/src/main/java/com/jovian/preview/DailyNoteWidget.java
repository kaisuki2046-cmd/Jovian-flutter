package com.jovian.preview;

import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.appwidget.AppWidgetProviderInfo;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Typeface;
import android.os.Build;
import android.widget.RemoteViews;
import java.io.IOException;
import java.io.InputStream;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Locale;
import java.util.concurrent.TimeUnit;

/** The launcher can refresh the four sheets without starting a Flutter engine. */
public final class DailyNoteWidget extends AppWidgetProvider {
    private static final String NEXT = "com.jovian.preview.NEXT_DAILY_NOTE";
    private static final String STORE = "daily_note_widget";
    private static final String[] TOPICS = {"出行建议", "幸运色", "财运", "桃花运"};
    private static final int[] INKS = {0xd628624b, 0xd65b4d65, 0xd644556a, 0xd68b405b};

    // Registration, a launcher accepting pin requests, and a bound instance
    // are three different states. Only count IDs belonging to this provider.
    static String status(Context context) {
        try {
            AppWidgetManager manager = AppWidgetManager.getInstance(context);
            ComponentName component = new ComponentName(context, DailyNoteWidget.class);
            if (manager.getAppWidgetIds(component).length > 0) return "added";
            boolean modern = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O;
            for (AppWidgetProviderInfo info : modern
                    ? manager.getInstalledProvidersForPackage(context.getPackageName(), null)
                    : manager.getInstalledProviders()) {
                if (component.equals(info.provider)) {
                    return modern && manager.isRequestPinAppWidgetSupported() ? "ready" : "manual";
                }
            }
            return "missing";
        } catch (RuntimeException unavailable) {
            return "unknown";
        }
    }

    static boolean requestPin(Context context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false;
        AppWidgetManager manager = AppWidgetManager.getInstance(context);
        try {
            if (!manager.isRequestPinAppWidgetSupported()) return false;
            // Let the launcher load the XML preview or its drawable fallback.
            return manager.requestPinAppWidget(
                new ComponentName(context, DailyNoteWidget.class), null, null);
        } catch (RuntimeException unsupportedLauncher) {
            return false;
        }
    }

    @Override
    public void onUpdate(Context context, AppWidgetManager manager, int[] ids) {
        for (int id : ids) refresh(context, manager, id, false);
    }

    @Override
    public void onReceive(Context context, Intent intent) {
        String action = intent.getAction();
        if (NEXT.equals(action)) {
            int id = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID);
            if (id != AppWidgetManager.INVALID_APPWIDGET_ID) {
                refresh(context, AppWidgetManager.getInstance(context), id, true);
            }
        } else if (Intent.ACTION_TIMEZONE_CHANGED.equals(action)
                || Intent.ACTION_TIME_CHANGED.equals(action)
                || Intent.ACTION_DATE_CHANGED.equals(action)) {
            AppWidgetManager manager = AppWidgetManager.getInstance(context);
            onUpdate(context, manager, manager.getAppWidgetIds(new ComponentName(context, getClass())));
        } else {
            super.onReceive(context, intent);
        }
    }

    @Override
    public void onDeleted(Context context, int[] ids) {
        SharedPreferences.Editor editor = context.getSharedPreferences(STORE, Context.MODE_PRIVATE).edit();
        for (int id : ids) editor.remove("slot_" + id);
        editor.apply();
    }

    private static void refresh(Context context, AppWidgetManager manager, int id, boolean advance) {
        Calendar now = Calendar.getInstance();
        SharedPreferences prefs = context.getSharedPreferences(STORE, Context.MODE_PRIVATE);
        String key = "slot_" + id;
        // Keep each widget independent. The first sheet always opens on Outings.
        int hour = now.get(Calendar.HOUR_OF_DAY);
        int slot = prefs.getInt(key, (24 - hour) % TOPICS.length);
        if (advance) slot = (slot + 1) % TOPICS.length;
        if (advance || !prefs.contains(key)) prefs.edit().putInt(key, slot).apply();
        manager.updateAppWidget(id, views(context, now, (hour + slot) % TOPICS.length, id));
    }

    private static RemoteViews views(Context context, Calendar now, int topic, int id) {
        RemoteViews view = new RemoteViews(context.getPackageName(), R.layout.daily_note_widget);
        // Same civil day ordinal as fortuneDayOrdinal in the Flutter app.
        long wallClock = now.getTimeInMillis() + now.get(Calendar.ZONE_OFFSET) + now.get(Calendar.DST_OFFSET);
        int phase = (int) (TimeUnit.MILLISECONDS.toDays(wallClock) % 8);
        String path = "notes/note_" + topic + "_" + phase + ".png";
        String date = new SimpleDateFormat("M月d日  EEEE", Locale.SIMPLIFIED_CHINESE).format(now.getTime());
        try (InputStream stream = context.getAssets().open(path)) {
            BitmapFactory.Options options = new BitmapFactory.Options();
            options.inMutable = true;
            Bitmap image = BitmapFactory.decodeStream(stream, null, options);
            if (image != null) {
                Canvas canvas = new Canvas(image);
                float scale = image.getWidth() / 360f;
                Paint label = new Paint(Paint.ANTI_ALIAS_FLAG);
                label.setColor(INKS[topic]);
                label.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
                label.setTextSize(14 * scale);
                label.setTextAlign(Paint.Align.CENTER);
                float baseline = 80.6f * scale - (label.ascent() + label.descent()) / 2;
                canvas.drawText(date, image.getWidth() / 2f, baseline, label);
                view.setImageViewBitmap(R.id.daily_note_image, image);
            }
        } catch (IOException missingArtwork) {
            view.setImageViewResource(R.id.daily_note_image, R.drawable.daily_note_preview);
        }
        view.setContentDescription(R.id.daily_note_image, TOPICS[topic] + "，" + date + "，轻点换一张");
        if (id != AppWidgetManager.INVALID_APPWIDGET_ID) {
            Intent next = new Intent(context, DailyNoteWidget.class).setAction(NEXT)
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id);
            view.setOnClickPendingIntent(R.id.daily_note_image, PendingIntent.getBroadcast(
                context, id, next, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE));
        }
        return view;
    }
}
