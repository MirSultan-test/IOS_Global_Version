/*
package com.grozziie.printer.dot_printer;

import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothSocket;
import android.util.Log;

import java.io.IOException;
import java.util.UUID;

public class BluetoothSocketManager {
    private static final String TAG = "BluetoothSocketManager";
    private static BluetoothSocketManager instance;
    private BluetoothDevice device;
    private BluetoothSocket socket;

    private BluetoothSocketManager(BluetoothDevice device) {
        this.device = device;
    }

    public static BluetoothSocketManager getInstance(BluetoothDevice device) {
        if (instance == null) {
            instance = new BluetoothSocketManager(device);
        }
        return instance;
    }

    public BluetoothSocket getSocket(UUID uuid) {
        if (socket == null) {
            try {
                socket = device.createRfcommSocketToServiceRecord(uuid);
                connectSocket();
            } catch (IOException e) {
                Log.e(TAG, "Failed to create socket: " + e.getMessage());
            }
        } else if (!socket.isConnected()) {
            try {
                connectSocket();
            } catch (IOException e) {
                Log.e(TAG, "Failed to connect socket: " + e.getMessage());
            }
        }
        return socket;
    }

    private void connectSocket() throws IOException {
        if (!socket.isConnected()) {
            socket.connect();
            Log.v(TAG, "Connected to " + device.getAddress());
        }
    }
}
 */
/*
package com.grozziie.printer.dot_printer;

import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothSocket;
import android.content.Context;
import android.util.Log;
import android.widget.Toast;

import com.grozziie.printer.LanguageFile;

import java.io.IOException;
import java.util.UUID;

public class BluetoothSocketManager {
    private static final String _TAG_ = "BluetoothSocketManager";
    private static BluetoothSocketManager _instance_;
    private BluetoothDevice device;
    private BluetoothSocket socket;
    Context context ;
    LanguageFile languageFile =new LanguageFile();
    String language_code;

    private BluetoothSocketManager(BluetoothDevice device,Context context, String language_code) {
        this.device = device;
        this.context=context;
        this.language_code=language_code;
    }

    public static BluetoothSocketManager getInstance(BluetoothDevice device,Context context, String language_code) {
        if (_instance_ == null) {
            _instance_ = new BluetoothSocketManager(device,context,language_code);
        }
        return _instance_;
    }

    public BluetoothSocket getSocket(UUID uuid) {
        try {
            if (socket == null || !socket.isConnected()) {
                closeSocket();
                socket = device.createRfcommSocketToServiceRecord(uuid);
                connectSocket();
            }
        } catch (IOException e) {
            //Toast.makeText(context, ""+languageFile.getSocketFailed(language_code), Toast.LENGTH_SHORT).show();
            Log.e(_TAG_, "Failed to create or connect socket: " + e.getMessage());
            closeSocket();
        }
        return socket;
    }

    private void connectSocket() throws IOException {
        if (socket != null && !socket.isConnected()) {
            socket.connect();
            Log.v(_TAG_, "Connected to " + device.getAddress());
        }
    }

    private void closeSocket() {
        if (socket != null) {
            try {
                socket.close();
            } catch (IOException e) {
                Log.e(_TAG_, "Failed to close socket: " + e.getMessage());
            }
            socket = null;
        }
    }
}
 */

//spcket solved
/*
package com.grozziie.printer.dot_printer;

import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothSocket;
import android.content.Context;
import android.util.Log;
import android.widget.Toast;

import com.grozziie.printer.LanguageFile;

import java.io.IOException;
import java.util.UUID;

public class BluetoothSocketManager {
    private static final String _TAG_ = "BluetoothSocketManager";
    private static BluetoothSocketManager _instance_;
    private BluetoothDevice device;
    private BluetoothSocket socket;
    Context context;
    LanguageFile languageFile = new LanguageFile();
    String language_code;

    private BluetoothSocketManager(BluetoothDevice device, Context context, String language_code) {
        this.device = device;
        this.context = context;
        this.language_code = language_code;
    }

    public static BluetoothSocketManager getInstance(BluetoothDevice device, Context context, String language_code) {
        if (_instance_ == null) {
            _instance_ = new BluetoothSocketManager(device, context, language_code);
        }
        return _instance_;
    }

    public BluetoothSocket getSocket(UUID uuid) {
        try {
            if (socket == null || !socket.isConnected()) {
                closeSocket();
                socket = device.createRfcommSocketToServiceRecord(uuid);
                connectSocket();
            }
        } catch (IOException e) {
            //Toast.makeText(context, ""+languageFile.getSocketFailed(language_code), Toast.LENGTH_SHORT).show();
            Log.e(_TAG_, "Failed to create or connect socket: " + e.getMessage());
            closeSocket();
        }
        return socket;
    }

    private void connectSocket() throws IOException {
        if (socket != null && !socket.isConnected()) {
            socket.connect();
            Log.v(_TAG_, "Connected to " + device.getAddress());
        }
    }

    private void closeSocket() {
        if (socket != null) {
            try {
                socket.close();
            } catch (IOException e) {
                Log.e(_TAG_, "Failed to close socket: " + e.getMessage());
            }
            socket = null;
        }
    }
}
 */
//call back soket
package com.grozziie.printer.dot_printer;

import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothSocket;
import android.content.Context;
import android.util.Log;
import com.grozziie.printer.LanguageFile;

import java.io.IOException;
import java.util.UUID;

public class BluetoothSocketManager {
    private static final String _TAG_ = "BluetoothSocketManager";
    private static BluetoothSocketManager _instance_;
    private BluetoothDevice device;
    private BluetoothSocket socket;
    Context context;
    LanguageFile languageFile = new LanguageFile();
    String language_code;
    private BluetoothSocketCallback callback;

    private BluetoothSocketManager(BluetoothDevice device, Context context, String language_code, BluetoothSocketCallback callback) {
        this.device = device;
        this.context = context;
        this.language_code = language_code;
        this.callback = callback;
    }

    public static BluetoothSocketManager getInstance(BluetoothDevice device, Context context, String language_code, BluetoothSocketCallback callback) {
        if (_instance_ == null) {
            _instance_ = new BluetoothSocketManager(device, context, language_code, callback);
        }
        return _instance_;
    }

    public BluetoothSocket getSocket(UUID uuid) {
        try {
            if (socket == null || !socket.isConnected()) {
                closeSocket();
                socket = device.createRfcommSocketToServiceRecord(uuid);
                connectSocket();
                if (callback != null && socket.isConnected()) {
                    callback.onSocketConnected(socket);
                }
            }
        } catch (IOException e) {
            //Toast.makeText(context, ""+languageFile.getSocketFailed(language_code), Toast.LENGTH_SHORT).show();
            Log.e(_TAG_, "Failed to create or connect socket: " + e.getMessage());
            closeSocket();
            if (callback != null) {
                callback.onSocketConnectionFailed(e.getMessage());
            }
        }
        return socket;
    }

    private void connectSocket() throws IOException {
        if (socket != null && !socket.isConnected()) {
            socket.connect();
            Log.v(_TAG_, "Connected to " + device.getAddress());
        }
    }

    private void closeSocket() {
        if (socket != null) {
            try {
                socket.close();
            } catch (IOException e) {
                Log.e(_TAG_, "Failed to close socket: " + e.getMessage());
            }
            socket = null;
        }
    }

    public interface BluetoothSocketCallback {
        void onSocketConnected(BluetoothSocket socket);
        void onSocketConnectionFailed(String errorMessage);
    }
}