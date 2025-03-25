package com.grozziie.printer.dot_printer;

import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.util.Log;

import java.util.Set;

import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.util.Log;

import java.util.Set;

public class BluetoothPairedDeviceChecker {
    private static final String TAG = "BluetoothPairedDeviceChecker";

    public static BluetoothDevice getPairedDeviceByMacAddress(String targetMacAddress) {
        BluetoothAdapter bluetoothAdapter = BluetoothAdapter.getDefaultAdapter();
        if (bluetoothAdapter == null) {
            Log.e(TAG, "Bluetooth is not supported on this device.");
            return null;
        }

        Set<BluetoothDevice> pairedDevices = bluetoothAdapter.getBondedDevices();
        if (pairedDevices.isEmpty()) {
            Log.d(TAG, "No paired devices found.");
            return null;
        }

        for (BluetoothDevice device : pairedDevices) {
            if (device.getAddress().equals(targetMacAddress)) {
                Log.d(TAG, "Target MAC address is already paired.");
                return device;
            }
        }

        Log.d(TAG, "Target MAC address is not paired.");
        return null;
    }
}
