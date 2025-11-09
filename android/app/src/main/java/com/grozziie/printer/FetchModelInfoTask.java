package com.grozziie.printer;


import android.os.AsyncTask;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
/*
import android.os.AsyncTask;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;

public class FetchModelInfoTask extends AsyncTask<String, Void, Void> {

    private int maxHight;
    private int maxWidth;
    private String command;

    @Override
    protected Void doInBackground(String... params) {
        String blueName = params[0];
        String apiUrlString = "https://grozziie.zjweiting.com:8033/tht/modelInfo/" + blueName;

        try {
            URL apiUrl = new URL(apiUrlString);
            HttpURLConnection urlConnection = (HttpURLConnection) apiUrl.openConnection();

            try {
                InputStream in = urlConnection.getInputStream();
                BufferedReader reader = new BufferedReader(new InputStreamReader(in));
                StringBuilder stringBuilder = new StringBuilder();
                String line;

                while ((line = reader.readLine()) != null) {
                    stringBuilder.append(line).append("\n");
                }

                String responseString = stringBuilder.toString();

                JSONArray jsonArray = new JSONArray(responseString);

                Log.d("Total number of items", String.valueOf(jsonArray.length()));

                if (jsonArray.length() == 0) {
                    // Handle no data found
                    // SPIndicator.present(title: languageFile.getWarningTitle(forLanguage: languageCode!), message: languageFile.getNodataFound(forLanguage: languageCode!), preset: .error, from: .bottom)
                } else {
                    for (int i = 0; i < jsonArray.length(); i++) {
                        JSONObject dictionary = jsonArray.getJSONObject(i);

                        maxHight = dictionary.getInt("maxHight");
                        Log.d("maxHight", String.valueOf(maxHight));

                        maxWidth = dictionary.getInt("maxWidth");
                        Log.d("maxWidth", String.valueOf(maxWidth));

                        command = dictionary.getString("command");
                        Log.d("command", command);

                        // Perform other operations with the data
                        // ...
                    }
                }
            } finally {
                urlConnection.disconnect();
            }
        } catch (IOException | JSONException e) {
            Log.e("Error", "Error fetching model info: " + e.getMessage());
        }

        return null;
    }
}
 */

class FetchModelInfoTask extends AsyncTask<String, Void, Void> {

    private int maxHight;
    private int maxWidth;
    private String command;
    private FetchModelInfoCallback callback;
    //onModelInfoFetched
    interface FetchModelInfoCallback {
        void onModelInfoFetched(int maxHight, int maxWidth, String command);
    }

    FetchModelInfoTask(FetchModelInfoCallback callback) {
        this.callback = callback;
    }

    @Override
    protected Void doInBackground(String... params) {
        String blueName = params[0];
        //String apiUrlString = "https://grozziie.zjweiting.com:8033/tht/modelInfo/" + blueName;
        String apiUrlString = "https://grozziieget.zjweiting.com:8033/tht/modelInfo/" + blueName;

        try {
            URL apiUrl = new URL(apiUrlString);
            HttpURLConnection urlConnection = (HttpURLConnection) apiUrl.openConnection();

            try {
                InputStream in = urlConnection.getInputStream();
                BufferedReader reader = new BufferedReader(new InputStreamReader(in));
                StringBuilder stringBuilder = new StringBuilder();
                String line;

                while ((line = reader.readLine()) != null) {
                    stringBuilder.append(line).append("\n");
                }

                String responseString = stringBuilder.toString();

                JSONArray jsonArray = new JSONArray(responseString);

                Log.d("Total number of items", String.valueOf(jsonArray.length()));

                if (jsonArray.length() == 0) {
                    // Handle no data found
                    Log.d("maxHight", "0");
                    maxHight = 0;
                    maxWidth = 0;
                    command = "0";
                    // SPIndicator.present(title: languageFile.getWarningTitle(forLanguage: languageCode!), message: languageFile.getNodataFound(forLanguage: languageCode!), preset: .error, from: .bottom)
                } else  {
                    for (int i = 0; i < jsonArray.length(); i++) {
                        JSONObject dictionary = jsonArray.getJSONObject(i);

                        maxHight = dictionary.getInt("maxHight");
                        Log.d("maxHight", String.valueOf(maxHight));

                        maxWidth = dictionary.getInt("maxWidth");
                        Log.d("maxWidth", String.valueOf(maxWidth));

                        command = dictionary.getString("command");
                        Log.d("command", command);
                    }
                }
            } finally {
                urlConnection.disconnect();
            }
        } catch (IOException | JSONException e) {
            Log.e("Error", "Error fetching model info: " + e.getMessage());
        }

        return null;
    }

    @Override
    protected void onPostExecute(Void aVoid) {
        super.onPostExecute(aVoid);

        // Notify the callback with the fetched values
        if (callback != null) {
            callback.onModelInfoFetched(maxHight, maxWidth, command);
        }
    }
}
/*
 getValues();
                        if (name.toString()=="AC695X_1")
                        {
                            double second_w = width / 8;
                            if ( second_w > 40) {
                                sign_up_progress_bar.setVisibility(View.GONE);

                                mDialouge2222.dismiss();
                                printImage1(blueMac, width, height);

                            }
                            else{
                                sign_up_progress_bar.setVisibility(View.GONE);
                                mDialouge2222.dismiss();

                                printImage2(blueMac, width, height);
                            }
                        }
                        else{
                            if (print_commandFromApi.toLowerCase().toString()=="cpcl") {
                                sign_up_progress_bar.setVisibility(View.GONE);

                                mDialouge2222.dismiss();
                                printImage1(blueMac, width, height);
                            }
                            else
                            {
                                sign_up_progress_bar.setVisibility(View.GONE);
                                mDialouge2222.dismiss();

                                printImage2(blueMac, width, height);
                            }
                        }
 */