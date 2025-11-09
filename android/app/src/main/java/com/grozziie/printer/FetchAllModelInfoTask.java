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

class FetchAllModelInfoTask extends AsyncTask<Void, Void, List<String>> {

    private FetchAllModelInfoCallback callback;

    interface FetchAllModelInfoCallback {
        void onModelInfoListFetched(List<String> modelNoList);
    }

    FetchAllModelInfoTask(FetchAllModelInfoCallback callback) {
        this.callback = callback;
    }

    @Override
    protected List<String> doInBackground(Void... voids) {
        List<String> modelNoList = new ArrayList<>();

        //String apiUrlString = "https://grozziie.zjweiting.com:8033/tht/allModelInfo";
        String apiUrlString = "https://grozziieget.zjweiting.com:8033/tht/allModelInfo";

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
                    Log.d("modelNo", modelNo);

                    modelNoList.add(modelNo);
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
            callback.onModelInfoListFetched(modelNoList);
        }
    }
}
/*
 if (ActivityCompat.checkSelfPermission(PdfPrintGetPrintOutActivity.this,
                Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
            isScaning=true;

            Log.e("alldevice","2"+BlueState);
            IntentFilter intentFilter = new IntentFilter(BluetoothDevice.ACTION_FOUND);
            registerReceiver(bluetoothReceiver, intentFilter);

        }
        else{
            isScaning=true;

            Log.e("alldevice","2"+BlueState);
            IntentFilter intentFilter = new IntentFilter(BluetoothDevice.ACTION_FOUND);
            registerReceiver(bluetoothReceiver, intentFilter);

        }
 */
//callFetchAllModelInfoTask
//alldevice
//checkdeviceandadd
/*
   String  device_name = device.getName();
                                        String[] parts = device_name.split("-");

                                        // Check if there are at least two parts
                                        if (parts.length >= 2) {
                                            // Concatenate the first two parts
                                            String modifiedString = parts[0] + "-" + parts[1];
                                            if (modelNoList.contains(modifiedString))
                                            {
                                                deviceAdapter.add(device);
                                                deviceAdapter.notifyDataSetChanged();
                                                System.out.println("Modified : " + modifiedString);
                                            }


                                            System.out.println("Modified String: " + modifiedString);
                                        } else {
                                            // Handle the case when there are not enough parts
                                            System.out.println("Invalid input format");
                                        }

 */
/*
 FetchAllModelInfoTask fetchAllModelInfoTask = new FetchAllModelInfoTask(new FetchAllModelInfoTask.FetchAllModelInfoCallback() {
            @Override
            public void onModelInfoListFetched(List<String> modelNoList) {
                // Use the fetched list of model numbers as needed
                Log.d("Fetched Model Numbers", modelNoList.toString());

                // You can call other functions or update UI elements here
            }
        });
        fetchAllModelInfoTask.execute();
 */

/*
 FetchAllModelInfoTask fetchAllModelInfoTask = new FetchAllModelInfoTask(new FetchAllModelInfoTask.FetchAllModelInfoCallback() {
            @Override
            public void onModelInfoListFetched(List<String> modelNoList) {
                // Use the fetched list of model numbers as needed
                Log.d("Fetched Model Numbers", modelNoList.toString());

                deviceAdapter = new BluetoothDeviceAdapter(PdfPrintGetPrintOutActivity.this, new ArrayList<>());
                listView.setAdapter(deviceAdapter);
                discoveryReceiver = new BroadcastReceiver() {
                    @Override
                    public void onReceive(Context context, Intent intent) {
                        String action = intent.getAction();
                        if (BluetoothDevice.ACTION_FOUND.equals(action)) {
                            BluetoothDevice device = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);

                            if (ActivityCompat.checkSelfPermission(PdfPrintGetPrintOutActivity.this, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
                                if (device.getName() != null && device.getAddress()!=null) {
                                    boolean deviceExists = false;
                                    for (int i = 0; i < deviceAdapter.getCount(); i++) {
                                        BluetoothDevice existingDevice = deviceAdapter.getItem(i);
                                        if (existingDevice != null && existingDevice.getAddress() != null) {
                                            if (existingDevice.getAddress().equals(device.getAddress())) {
                                                deviceExists = true;
                                                break;
                                            }
                                        }
                                    }

                                    if (!deviceExists) {
                                        //  Toast.makeText(RaghHostActivity.this, ""+mobile, Toast.LENGTH_SHORT).show();
                                        String  device_name = device.getName();
                                        String[] parts = device_name.split("-");

                                        // Check if there are at least two parts
                                        if (parts.length >= 2) {
                                            // Concatenate the first two parts
                                            String modifiedString = parts[0] + "-" + parts[1];
                                            if (modelNoList.contains(modifiedString))
                                            {
                                                deviceAdapter.add(device);
                                                deviceAdapter.notifyDataSetChanged();
                                                System.out.println("Modified : " + modifiedString);
                                            }


                                            System.out.println("Modified String: " + modifiedString);
                                        } else {
                                            // Handle the case when there are not enough parts
                                            System.out.println("Invalid input format");
                                        }

//                                Toast.makeText(context, "" + device, Toast.LENGTH_SHORT).show();
                                    }

//                            deviceAdapter.add(device);
//                            deviceAdapter.notifyDataSetChanged();
//                           Toast.makeText(context, ""+device, Toast.LENGTH_SHORT).show();
                                }
                            } else {
                                if (device.getName() != null) {
                                    boolean deviceExists = false;
                                    for (int i = 0; i < deviceAdapter.getCount(); i++) {
                                        BluetoothDevice existingDevice = deviceAdapter.getItem(i);
                                        if (existingDevice != null && existingDevice.getAddress() != null) {
                                            if (existingDevice.getAddress().equals(device.getAddress())) {
                                                deviceExists = true;
                                                break;
                                            }
                                        }
                                    }

                                    if (!deviceExists) {
                                        // Toast.makeText(RaghHostActivity.this, ""+mobile, Toast.LENGTH_SHORT).show();
                                        String  device_name = device.getName();
                                        String[] parts = device_name.split("-");

                                        // Check if there are at least two parts
                                        if (parts.length >= 2) {
                                            // Concatenate the first two parts
                                            String modifiedString = parts[0] + "-" + parts[1];
                                            if (modelNoList.contains(modifiedString))
                                            {
                                                deviceAdapter.add(device);
                                                deviceAdapter.notifyDataSetChanged();
                                                System.out.println("Modified : " + modifiedString);
                                            }


                                            System.out.println("Modified String: " + modifiedString);
                                        } else {
                                            // Handle the case when there are not enough parts
                                            System.out.println("Invalid input format");
                                        }
//                                Toast.makeText(context, "" + device, Toast.LENGTH_SHORT).show();
                                    }

                                }
                                // Toast.makeText(RaghHostActivity.this, "" + device.getName() + "\n" + device.getAddress(), Toast.LENGTH_SHORT).show();
                            }
                        }
                    }
                };
            }
        });
        fetchAllModelInfoTask.execute();
 */
/*
  if (device.getName().toString().contains("BLE"))
                                        {
                                            Log.e("getBLE",""+device.getName());
                                        }
                                        else{

                                            String  device_name = device.getName();
                                            String[] parts = device_name.split("-");


                                            if (parts.length >= 2) {

                                                String modifiedString = parts[0] + "-" + parts[1];
                                                if (modelNoList.contains(modifiedString))
                                                {
                                                    deviceAdapter.add(device);
                                                    deviceAdapter.notifyDataSetChanged();
                                                    System.out.println("Modified : " + modifiedString);
                                                }


                                                System.out.println("Modified String: " + modifiedString);
                                            } else {
                                                // Handle the case when there are not enough parts
                                                System.out.println("Invalid input format");
                                            }
                                        }
 */