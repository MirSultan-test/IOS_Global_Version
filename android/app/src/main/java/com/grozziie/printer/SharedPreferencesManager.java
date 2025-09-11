package com.grozziie.printer;

import android.content.Context;
import android.content.SharedPreferences;

public class SharedPreferencesManager {

    private static final String PREFERENCES_NAME = "MyAppPreferences";

    // Save text to SharedPreferences
    public static void saveTextToSharedPreferences(Context context, String text, String key) {
        SharedPreferences sharedPreferences = context.getSharedPreferences(PREFERENCES_NAME, Context.MODE_PRIVATE);
        SharedPreferences.Editor editor = sharedPreferences.edit();
        editor.putString(key, text);
        editor.apply(); // Asynchronously save the preferences without blocking the UI
    }

    // Retrieve text from SharedPreferences
    public static String retrieveTextFromSharedPreferences(Context context, String key) {
        SharedPreferences sharedPreferences = context.getSharedPreferences(PREFERENCES_NAME, Context.MODE_PRIVATE);
        return sharedPreferences.getString(key, null);
    }
}
