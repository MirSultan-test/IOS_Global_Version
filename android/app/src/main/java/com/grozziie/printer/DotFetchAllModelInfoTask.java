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
import java.util.ArrayList;
import java.util.List;

public class DotFetchAllModelInfoTask extends AsyncTask<Void, Void, List<String>> {

    private FetchAllModelInfoCallback callback;
   private List<String> dot_printerList = new ArrayList<>();
    interface FetchAllModelInfoCallback {
        void onModelInfoListFetched(List<String> modelNoList, List<String> dotPrinterList);
    }

    DotFetchAllModelInfoTask(FetchAllModelInfoCallback callback) {
        this.callback = callback;
    }

    @Override
    protected List<String> doInBackground(Void... voids) {
        List<String> modelNoList = new ArrayList<>();


        String apiUrlString = "https://grozziieget.zjweiting.com:8033/tht/allWifiModelInfo";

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

                for (int i = 0; i < jsonArray.length(); i++) {
                    JSONObject jsonObject = jsonArray.getJSONObject(i);

                    String modelNo = jsonObject.getString("modelNo");
                    String type = jsonObject.getString("type");
                    if(type.equals("Dot Plus")|| type.equals("dot plus") || type == "Dot Plus" || type == "dot plus" )
                    {
                        Log.d("modelNo", modelNo);

                        modelNoList.add(modelNo);
                    }
                    if(type.equals("Dot")|| type.equals("dot") || type == "Dot" || type == "dot" )
                    {
                        String defaultHeight = jsonObject.getString("defaultHeight");

                        dot_printerList.add(defaultHeight);
                    }

                }

            } finally {
                urlConnection.disconnect();
            }
        } catch (IOException | JSONException e) {
            Log.e("Error", "Error fetching all model info: " + e.getMessage());
        }

        return modelNoList;
    }

    @Override
    protected void onPostExecute(List<String> modelNoList) {
        super.onPostExecute(modelNoList);

        // Notify the callback with the fetched list of model numbers
        if (callback != null) {
            callback.onModelInfoListFetched(modelNoList,dot_printerList);
        }
    }
}
