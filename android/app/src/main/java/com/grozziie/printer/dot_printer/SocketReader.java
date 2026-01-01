package com.grozziie.printer.dot_printer;

import android.bluetooth.BluetoothSocket;
import android.util.Log;

import java.io.BufferedInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.Socket;

class SocketReader extends Thread {
    private BluetoothSocket socket;

    public SocketReader(BluetoothSocket socket) {
        this.socket = socket;
    }

    @Override
    public void run() {
        try {
            InputStream inputStream = socket.getInputStream();
            BufferedInputStream bufferedInputStream = new BufferedInputStream(inputStream);
            byte[] buffer = new byte[1024];
            int bytesRead;

            while ((bytesRead = bufferedInputStream.read(buffer)) != -1) {
                String receivedData = new String(buffer, 0, bytesRead);
                System.out.println("Received data: " + receivedData);
            }
        } catch (IOException e) {
            e.printStackTrace();
            Log.e("IOException",""+e.getMessage());
        } finally {
            try {
                socket.close();
            } catch (IOException e) {
                e.printStackTrace();
                Log.e("IOException222",""+e.getMessage());
            }
        }
    }
}
//receiveThread