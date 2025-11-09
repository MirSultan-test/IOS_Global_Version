package com.grozziie.printer.dot_printer;

import android.bluetooth.BluetoothDevice;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.util.Log;
import android.widget.TextView;

import com.google.android.material.bottomsheet.BottomSheetDialog;
import com.grozziie.printer.LanguageFile;

import java.util.ArrayList;
import java.util.List;

public class BluetoothDeviceDiscoverer {
    private static final String ACTION_FOUND = BluetoothDevice.ACTION_FOUND;

    private Context context;
    private List<BluetoothDevice> devices;
    private BluetoothDeviceList adapter;
    private BottomSheetDialog bottomSheetDialog11;
    private TextView connectedornot, connedddd,macaddresssname;

    String language_code;
    BroadcastReceiver bluetoothReceiver;
    List<String> modelNoList;
    public BluetoothDeviceDiscoverer(Context context,BottomSheetDialog bottomSheetDialog11,TextView connectedornot, TextView connedddd, TextView macaddresssname, String language_code
    ,List<String> modelNoList) {
        this.context = context;
        this.bottomSheetDialog11=bottomSheetDialog11;
        this.connectedornot =connectedornot;
        this.connedddd=connedddd;
        this.macaddresssname=macaddresssname;
        this.language_code=language_code;
        devices = new ArrayList<>();
        adapter = new BluetoothDeviceList(context, devices,bottomSheetDialog11,connectedornot
        ,connedddd,macaddresssname,language_code);
        this.modelNoList = modelNoList;
    }

    public BluetoothDeviceList getAdapter() {
        return adapter;
    }

    public void registerReceiver() {
        Log.e("Cone", "nooooo");


         bluetoothReceiver = new BroadcastReceiver() {
            @Override
            public void onReceive(Context context, Intent intent) {
                String action = intent.getAction();
                if (ACTION_FOUND.equals(action)) {
                    BluetoothDevice device = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);
                    String deviceName = device.getName();
                    if (deviceName!= null && deviceName!=null)
                    {
                        if(deviceName.contains("BLE"))
                        {
                            Log.e("getBLE",""+device.getName());
                        }
                        else{
                            for (String modelNo : modelNoList) {
                                if (deviceName.contains(modelNo)) {
                                    if (!devices.contains(device))
                                    {
                                        devices.add(device);
                                        adapter.notifyDataSetChanged();
                                        break;
                                    }

                                }
                            }
                        }

                    }

                   /*
                    if (!devices.contains(device)) {
                        devices.add(device);
                        adapter.notifyDataSetChanged();



                    }
                    */
                }
            }
        };
        context.registerReceiver(bluetoothReceiver, new IntentFilter(ACTION_FOUND));
    }

    public void unregisterReceiver(BroadcastReceiver receiver) {
        context.unregisterReceiver(receiver);
    }
    public void unregisterReceiver() {
        if (bluetoothReceiver != null) {
            try {
                context.unregisterReceiver(bluetoothReceiver);
            } catch (IllegalArgumentException e) {
                // Receiver not registered, do nothing
            }
        }
    }
}
/*
 Log.e("HJ", "" + device.getAddress());
                        if (device.getName() != null && device.getAddress()!=null)
                        {
                            if (device.getName().toString().contains("BLE"))
                            {
                                Log.e("getBLE",""+device.getName());
                            }
                            else{
                                if (modelNoList.contains(device.getName().toString()))
                                {
                                    devices.add(device);
                                    adapter.notifyDataSetChanged();
                                    Log.e("HJ", "" + device.getAddress());
                                }
                            }
                        }
 */