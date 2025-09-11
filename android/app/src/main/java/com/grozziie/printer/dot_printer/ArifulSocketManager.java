/*
package com.grozziie.printer.dot_printer;



import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothSocket;
import android.content.Context;
import android.util.Log;
import com.grozziie.printer.LanguageFile;
import java.io.IOException;
import java.util.UUID;

public class ArifulSocketManager {
    private static final String _TAG_ = "ArifulSocketManager";
    private static ArifulSocketManager _instance_;
    private BluetoothDevice device;
    private BluetoothSocket socket;
    Context context;
    LanguageFile languageFile = new LanguageFile();
    String language_code;
    private ArifulSocketCallback callback;

    private ArifulSocketManager(BluetoothDevice device, Context context, String language_code, ArifulSocketCallback callback) {
        this.device = device;
        this.context = context;
        this.language_code = language_code;
        this.callback = callback;
    }

    public static ArifulSocketManager getInstance(BluetoothDevice device, Context context, String language_code, ArifulSocketCallback callback) {
        if (_instance_ == null) {
            _instance_ = new ArifulSocketManager(device, context, language_code, callback);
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
            Log.e(_TAG_, "Failed to create or connect socket: " + e.getMessage());
            closeSocket();
            if (callback != null) {
                callback.onSocketConnectionFailed(e.getMessage());
                // After failing to connect, try again
                getSocket(uuid);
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

    public interface ArifulSocketCallback {
        void onSocketConnected(BluetoothSocket socket);
        void onSocketConnectionFailed(String errorMessage);
    }
}
 */
//second

/*
package com.grozziie.printer.dot_printer;

import android.app.AlertDialog;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothSocket;
import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;

import com.grozziie.printer.DotPrinterBluetoothSectionActivity;
import com.grozziie.printer.LanguageFile;

import java.io.IOException;
import java.util.UUID;

public class ArifulSocketManager {
    private static final String _TAG_ = "ArifulSocketManager";
    private static ArifulSocketManager _instance_;
    private BluetoothDevice device;
    private BluetoothSocket socket;
    private BluetoothDevice connectedDevice; // Track the currently connected device
    private Context context;
    private LanguageFile languageFile = new LanguageFile();
    private String language_code;
    private ArifulSocketCallback callback;
    WaittingDialougeManager waittingDialougeManager;

    private ArifulSocketManager(BluetoothDevice device, Context context, String language_code, ArifulSocketCallback callback) {
        this.device = device;
        this.context = context;
        this.language_code = language_code;
        this.callback = callback;
        waittingDialougeManager=new WaittingDialougeManager(context,languageFile,language_code);
    }

    public static ArifulSocketManager getInstance(BluetoothDevice device, Context context, String language_code, ArifulSocketCallback callback) {
        if (_instance_ == null) {
            _instance_ = new ArifulSocketManager(device, context, language_code, callback);
        }
        return _instance_;
    }

    public BluetoothSocket getSocket(UUID uuid) {
        try {
            if (socket == null || !socket.isConnected() || !device.equals(connectedDevice)) {
                // Device is different from the currently connected device, or no device is connected
                if (connectedDevice != null) {
                    // Show an AlertDialog to confirm disconnecting from the currently connected device
                    //showDisconnectDialog();
                    // Wait for the user's response before proceeding
                    // You can implement a callback or use a synchronization mechanism here
                }
                closeSocket();
                socket = device.createRfcommSocketToServiceRecord(uuid);
                connectSocket();
                if (callback != null && socket.isConnected()) {
                    waittingDialougeManager.dismissLoadingDialog();
                    callback.onSocketConnected(socket);
                }
            }
        } catch (IOException e) {
            Log.e("connectedDevice",""+connectedDevice);
            Log.e("connectedDevice",""+device);

            Log.e(_TAG_, "Failed to create or connect socket: " + e.getMessage());
            closeSocket();
            if (callback != null) {
                if (firstTimeCome == 0)
                {
                    //waittingDialougeManager.showLoadingDialog();
                    Handler mainHandler = new Handler(Looper.getMainLooper());
                    // Post a runnable to show the loading dialog on the UI thread
                    mainHandler.post(new Runnable() {
                        @Override
                        public void run() {
                            waittingDialougeManager.showLoadingDialog();
                        }
                    });
                    firstTimeCome++;

                    callback.onSocketConnectionFailed(e.getMessage());
                    // After failing to connect, try again
                    getSocket(uuid);
                }
                else {
                    getSocket(uuid);
                }

            }
        }
        return socket;
    }
    int firstTimeCome = 0;

    private void connectSocket() throws IOException {
        if (socket != null && !socket.isConnected()) {
            socket.connect();
            Log.v(_TAG_, "Connected to " + device.getAddress());
            connectedDevice = device; // Update the currently connected device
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
            connectedDevice = null; // Reset the currently connected device
        }
    }

    private void showDisconnectDialog() {
        // Create an AlertDialog.Builder instance
        AlertDialog.Builder builder = new AlertDialog.Builder(context);

        // Set the dialog title and message
        builder.setTitle("ghghghg");
        builder.setMessage("mkjkjgkjh");

        // Set the positive button action
        builder.setPositiveButton("OK", (dialog, which) -> {
            // User confirmed, proceed with disconnecting and connecting to the new device
            // Implement your logic here
        });

        // Set the negative button action
        builder.setNegativeButton("NOI", (dialog, which) -> {
            // User canceled, do nothing
            dialog.dismiss();
        });

        // Create and show the AlertDialog
        AlertDialog dialog = builder.create();
        dialog.show();
    }

    public interface ArifulSocketCallback {
        void onSocketConnected(BluetoothSocket socket);
        void onSocketConnectionFailed(String errorMessage);
    }
}
 */
//complete wityhout
/*
package com.grozziie.printer.dot_printer;
import android.app.AlertDialog;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothSocket;
import android.content.Context;
import android.os.AsyncTask;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;

import com.grozziie.printer.LanguageFile;

import java.io.IOException;
import java.util.UUID;

public class ArifulSocketManager {
    private static final String _TAG_ = "ArifulSocketManager";
    private static ArifulSocketManager _instance_;
    private BluetoothDevice device;
    private BluetoothSocket socket;
    private BluetoothDevice connectedDevice; // Track the currently connected device
    private Context context;
    private ArifulSocketCallback callback;
    private WaittingDialougeManager waittingDialougeManager;
    private int firstTimeCome = 0;

    private ArifulSocketManager(BluetoothDevice device, Context context, ArifulSocketCallback callback) {
        this.device = device;
        this.context = context;
        this.callback = callback;
        waittingDialougeManager = new WaittingDialougeManager(context,new LanguageFile(),"en-US");
    }

    public static ArifulSocketManager getInstance(BluetoothDevice device, Context context, ArifulSocketCallback callback) {
        if (_instance_ == null) {
            _instance_ = new ArifulSocketManager(device, context, callback);
        }
        return _instance_;
    }

    public void initiateSocketConnection(UUID uuid) {
        new SocketConnectionTask().execute(uuid);
    }

    private class SocketConnectionTask extends AsyncTask<UUID, Void, BluetoothSocket> {
        @Override
        protected void onPreExecute() {
            // Show loading dialog before starting the task
             waittingDialougeManager.showLoadingDialog();
        }

        @Override
        protected BluetoothSocket doInBackground(UUID... uuids) {
            UUID uuid = uuids[0];
            try {
                if (socket == null || !socket.isConnected() || !device.equals(connectedDevice)) {
                    // Device is different from the currently connected device, or no device is connected
                    if (connectedDevice != null) {
                        // Show an AlertDialog to confirm disconnecting from the currently connected device
                        //showDisconnectDialog();
                        // Wait for the user's response before proceeding
                        // You can implement a callback or use a synchronization mechanism here
                    }
                    closeSocket();
                    socket = device.createRfcommSocketToServiceRecord(uuid);
                    connectSocket();
                    if (callback != null && socket.isConnected()) {
                        // Dismiss loading dialog on UI thread
                        new Handler(Looper.getMainLooper()).post(() -> waittingDialougeManager.dismissLoadingDialog());
                        return socket;
                    }
                }
            } catch (IOException e) {
                Log.e(_TAG_, "Failed to create or connect socket: " + e.getMessage());
                closeSocket();
            }
            return null;
        }

        @Override
        protected void onPostExecute(BluetoothSocket socket) {
            if (socket != null) {
                // Connection successful, notify callback
                callback.onSocketConnected(socket);
            } else {
                // Connection failed, notify callback
                callback.onSocketConnectionFailed("Failed to connect to device.");
            }
        }
    }

    private void connectSocket() throws IOException {
        if (socket != null && !socket.isConnected()) {
            socket.connect();
            Log.v(_TAG_, "Connected to " + device.getAddress());
            connectedDevice = device; // Update the currently connected device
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
            connectedDevice = null; // Reset the currently connected device
        }
    }

    private void showDisconnectDialog() {
        // Create an AlertDialog.Builder instance
        AlertDialog.Builder builder = new AlertDialog.Builder(context);

        // Set the dialog title and message
        builder.setTitle("Disconnect Device");
        builder.setMessage("Do you want to disconnect from the currently connected device?");

        // Set the positive button action
        builder.setPositiveButton("OK", (dialog, which) -> {
            // User confirmed, proceed with disconnecting and connecting to the new device
            // Implement your logic here
        });

        // Set the negative button action
        builder.setNegativeButton("Cancel", (dialog, which) -> {
            // User canceled, do nothing
            dialog.dismiss();
        });

        // Create and show the AlertDialog
        AlertDialog dialog = builder.create();
        dialog.show();
    }

    public interface ArifulSocketCallback {
        void onSocketConnected(BluetoothSocket socket);
        void onSocketConnectionFailed(String errorMessage);
    }
}
 */

package com.grozziie.printer.dot_printer;

import android.app.AlertDialog;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothSocket;
import android.content.Context;
import android.os.AsyncTask;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;

import com.grozziie.printer.LanguageFile;

import java.io.IOException;
import java.util.UUID;

public class ArifulSocketManager {
    private static final String _TAG_ = "ArifulSocketManager";
    private static ArifulSocketManager _instance_;
    private BluetoothDevice device;
    private BluetoothSocket socket;
    private BluetoothDevice connectedDevice; // Track the currently connected device
    private Context context;
    private ArifulSocketCallback callback;
    private WaittingDialougeManager waittingDialougeManager;
    private int firstTimeCome = 0;
    private SocketConnectionTask socketConnectionTask; // Added reference to the AsyncTask

    private ArifulSocketManager(BluetoothDevice device, Context context, ArifulSocketCallback callback) {
        this.device = device;
        this.context = context;
        this.callback = callback;
        waittingDialougeManager = new WaittingDialougeManager(context,new LanguageFile(),"en-US");
    }

    public static ArifulSocketManager getInstance(BluetoothDevice device, Context context, ArifulSocketCallback callback) {
        if (_instance_ == null) {
            _instance_ = new ArifulSocketManager(device, context, callback);
        }
        return _instance_;
    }
    public void cleanUp() {
        cancelSocketConnection();
        closeSocket();
        _instance_ = null; // Reset the singleton instance
    }
    public void initiateSocketConnection(UUID uuid) {
        cancelSocketConnection(); // Cancel any ongoing connection attempt before starting a new one
        socketConnectionTask = new SocketConnectionTask(); // Initialize the AsyncTask
        socketConnectionTask.execute(uuid);
    }

    public void cancelSocketConnection() {
        if (socketConnectionTask != null) {
            socketConnectionTask.cancel(true); // Cancel the AsyncTask if it's running
            socketConnectionTask = null;
        }
        waittingDialougeManager.dismissLoadingDialog();
    }

    private class SocketConnectionTask extends AsyncTask<UUID, Void, BluetoothSocket> {
        @Override
        protected void onPreExecute() {
            // Show loading dialog before starting the task

            waittingDialougeManager.dismissLoadingDialog();
            waittingDialougeManager.showLoadingDialog();
        }

        @Override
        protected BluetoothSocket doInBackground(UUID... uuids) {
            UUID uuid = uuids[0];
            try {
                if (socket == null || !socket.isConnected() || !device.equals(connectedDevice)) {
                    // Device is different from the currently connected device, or no device is connected
                    if (connectedDevice != null) {
                        // Show an AlertDialog to confirm disconnecting from the currently connected device
                        //showDisconnectDialog();
                        // Wait for the user's response before proceeding
                        // You can implement a callback or use a synchronization mechanism here
                    }
                    closeSocket();
                    socket = device.createRfcommSocketToServiceRecord(uuid);
                    connectSocket();
                    if (callback != null && socket.isConnected()) {
                        // Dismiss loading dialog on UI thread
                        new Handler(Looper.getMainLooper()).post(() -> waittingDialougeManager.dismissLoadingDialog());
                        return socket;
                    }
                }
            } catch (IOException e) {
                Log.e(_TAG_, "Failed to create or connect socket: " + e.getMessage());
                closeSocket();
            }
            return null;
        }

        @Override
        protected void onPostExecute(BluetoothSocket socket) {
            if (socket != null) {
                // Connection successful, notify callback
                callback.onSocketConnected(socket);
            } else {
                // Connection failed, notify callback
                callback.onSocketConnectionFailed("Failed to connect to device.");
            }
        }

        @Override
        protected void onCancelled() {
            super.onCancelled();
            // Dismiss loading dialog if it's still showing
            new Handler(Looper.getMainLooper()).post(() -> waittingDialougeManager.dismissLoadingDialog());
        }
    }

    private void connectSocket() throws IOException {
        if (socket != null && !socket.isConnected()) {
            socket.connect();
            Log.v(_TAG_, "Connected to " + device.getAddress());
            connectedDevice = device; // Update the currently connected device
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
            connectedDevice = null; // Reset the currently connected device
        }
    }

    private void showDisconnectDialog() {
        // Create an AlertDialog.Builder instance
        AlertDialog.Builder builder = new AlertDialog.Builder(context);

        // Set the dialog title and message
        builder.setTitle("Disconnect Device");
        builder.setMessage("Do you want to disconnect from the currently connected device?");

        // Set the positive button action
        builder.setPositiveButton("OK", (dialog, which) -> {
            // User confirmed, proceed with disconnecting and connecting to the new device
            // Implement your logic here
        });

        // Set the negative button action
        builder.setNegativeButton("Cancel", (dialog, which) -> {
            // User canceled, do nothing
            dialog.dismiss();
        });

        // Create and show the AlertDialog
        AlertDialog dialog = builder.create();
        dialog.show();
    }

    public interface ArifulSocketCallback {
        void onSocketConnected(BluetoothSocket socket);
        void onSocketConnectionFailed(String errorMessage);
    }
}
