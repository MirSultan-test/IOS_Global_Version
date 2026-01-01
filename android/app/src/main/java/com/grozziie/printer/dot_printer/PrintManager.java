package com.grozziie.printer.dot_printer;

import static android.content.Context.BLUETOOTH_SERVICE;
import static androidx.core.content.ContextCompat.getSystemService;

import android.Manifest;
import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothManager;
import android.bluetooth.BluetoothSocket;
import android.content.Context;
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.Rect;
import android.os.AsyncTask;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;

import androidx.core.app.ActivityCompat;

import com.grozziie.printer.DataManager;
import com.grozziie.printer.DotPrinterBluetoothSectionActivity;
import com.grozziie.printer.UserSession;
import com.grozziie.printer.WifiSDKPartActivity;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.Socket;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Random;
import java.util.UUID;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.ScheduledFuture;
import java.util.concurrent.TimeUnit;

public class PrintManager {
    private static final String TAG = "PrintManager";
    private PrintCallback callback;

    public interface PrintCallback {
        void onPrintComplete(int length,int flag);
        void onPrintError(String errorMessage, int flag);
    }

    public void setPrintCallback(PrintCallback callback) {
        this.callback = callback;
    }

    public void print(String bl, double mainimagewidth,
                      double mainimageheight, BluetoothSocket socket,
                      int marginLeftAndRight, int marginTopAndBottom,
                      double paperHeight, int direction, int numberofcopy, List<Bitmap> bitmapList, Context context,int constract_value) {
        new PrintTask().execute(bl,
                mainimagewidth, mainimageheight,
                socket, marginLeftAndRight,
                marginTopAndBottom,
                paperHeight,
                direction,numberofcopy,bitmapList,context,constract_value);
    }

    private class PrintTask extends AsyncTask<Object, Void, Boolean> {
        private String errorMessage;

        @Override
        protected Boolean doInBackground(Object... params) {
            Log.e("ariff","ioioioi");
            String bl = (String) params[0];
            double mainimagewidth = (double) params[1];
            double mainimageheight = (double) params[2];
            BluetoothSocket socket = (BluetoothSocket) params[3];
            int marginLeftAndRight = (int) params[4];
            int marginTopAndBottom = (int) params[5];
            double paperHeight = (double) params[6];
            int direction = (int) params[7];
            int numberofcopy = (int) params[8];
            List<Bitmap> bitmapList = (List<Bitmap>) params[9];
            Context  context = (Context) params[10];
            int constract_value =(int) params[11];

            //List<Bitmap> bitmapList

            try {
                wifiprinterConnectAndPrint(bl, mainimagewidth, mainimageheight, socket, marginLeftAndRight, marginTopAndBottom,
                        paperHeight, direction,numberofcopy,bitmapList,context,constract_value);
                return true;
            } catch (Exception e) {
                errorMessage = e.getMessage();
                Log.e("ariff",""+e.getMessage());
                return false;
            }
        }

        @Override
        protected void onPostExecute(Boolean success) {
            if (success) {
                if (callback != null) {
                    //callback.onPrintComplete(GetBuffersize);
                    Log.e("EEEEEE",totalpagePrint+""+totalgetEnd);
                }
            } else {
                if (callback != null) {
                    callback.onPrintError(errorMessage,0);
                }
            }
        }
    }
    public  static int   totalgetEnd = 0;
    public  static  int  totalpagePrint = 1;
    Bitmap mergedBitmap;
    double widthDotsPerMM = 7.0936;
    double HeightDotsPerMM = 5.6693;
    private int[][] HuiDu_Colour;
    private int GetBuffersize=1;
    private int[][] White_Colour;
    private byte[] BitmapToRGBbyteWIFI(Bitmap bitmapOrg,int constract_value) {
        ArrayList<Byte> Gray_ArrayList;
        Gray_ArrayList = new ArrayList<Byte>();
        int height = 1080;

        height = bitmapOrg.getHeight();
        ///
        int width = bitmapOrg.getWidth();
        Log.e("BitmapWidth",""+width);
        Log.e("BitmapWidth",""+height);

        HuiDu_Colour = new int[width+2][height+19];
        White_Colour = new int[width+2][height+19];
        GetBuffersize= height;
        int R = 0, B = 0, G = 0;
        //int pixles;
        int[] pixels = new int[width * height];
        int x = 0, y = 0;
        Byte[] Gray_Send;
        //bitSet = new BitSet();
        try {

            bitmapOrg.getPixels(pixels, 0, width, 0, 0, width, height);
            int alpha = 0xFF << 24;
            //int []i_G=new int[7];
            int[] i_G = new int[13];


            int k = 0;
            int Send_i = 0;
            int mathFlag = 0;
            int m=0;
            int n=0;
            for (int i = 0; i < height; i++) {

                k = 0;
                Send_i = 0;
                m++;
                n=0;
                for (int j = 0; j < width; j++) {
                    int grey = pixels[width * i + j];
                    int red = ((grey & 0x00FF0000) >> 16);
                    int green = ((grey & 0x0000FF00) >> 8);
                    int blue = (grey & 0x000000FF);
                    grey = (int) ((float) red * 0.3 + (float) green * 0.59 + (float) blue * 0.11);

//////
                    n++;
//==================================

                    if (grey > constract_value) {

                        mathFlag = 0;
                        HuiDu_Colour[n][m] = 0;
                        White_Colour[n][m] = 0;

                    } else {

                        mathFlag = 1;
                        HuiDu_Colour[n][m] = 1;
                        White_Colour[n][m] = 0;

                    }

                    k++;

                }


            }

            return null;
        } catch (Exception e) {

        }
        return null;
    }
    private static int[][] combineArrays(int[][] huiDu_Colour, int[][] white_Colour, int mergeIndex) {
        int rows = Math.min(huiDu_Colour.length, white_Colour.length);
        int cols = Math.min(huiDu_Colour[0].length, white_Colour[0].length);

        int[][] combinedArray = new int[rows][cols];


        mergeIndex = Math.abs(mergeIndex);
        for (int i = mergeIndex; i < rows; i++) {
            int  target_index = i - mergeIndex;
            System.arraycopy(huiDu_Colour[i], 0, combinedArray[target_index], 0, cols);
        }
        for (int i = 1; i <mergeIndex; i++) {
            int target_index = i + (rows - mergeIndex);
            System.arraycopy(white_Colour[i], 0, combinedArray[target_index], 0, cols);
        }


        return combinedArray;
    }
    public static Bitmap fillBitmapWithWhite(Bitmap bitmap, int targetWidth) {
        int width = bitmap.getWidth();
        int height = bitmap.getHeight() ;
        Log.e("BBBUUUU",""+height);
        Bitmap newBitmap = Bitmap.createBitmap(targetWidth, height, Bitmap.Config.ARGB_8888);
        Canvas canvas = new Canvas(newBitmap);
        canvas.drawColor(Color.WHITE);
        canvas.drawBitmap(bitmap, 0, 0, null);
        return newBitmap;
    }
    private Bitmap fillupMarginTopandBottom(Bitmap mergedBitmap, int merge_value) {
        int newHeight = 0;
        int newWidth =   mergedBitmap.getWidth(); ;
        if(merge_value >=0)
        {
            newHeight = mergedBitmap.getHeight() + merge_value;
        }
        else if (merge_value <0)
        {
            newHeight = mergedBitmap.getHeight() + merge_value;

        }
        Bitmap newBitmap = Bitmap.createBitmap(newWidth, newHeight, Bitmap.Config.ARGB_8888);
        Canvas canva = new Canvas(newBitmap);
        Paint paint = new Paint();
        paint.setColor(Color.WHITE);
        canva.drawRect(0, 0, newWidth, merge_value, paint);
        canva.drawBitmap(mergedBitmap, 0, merge_value, null);
        return  newBitmap;
    }
    private Bitmap fillupMarginLeftAndRight(Bitmap mergedBitmap, int marginLeftAndRight) {
        Bitmap newBitmap = null;
        if(marginLeftAndRight>=0)
        {
            int newWidth = mergedBitmap.getWidth() ;
            int newHeight = mergedBitmap.getHeight();
            newBitmap = Bitmap.createBitmap(newWidth, newHeight, Bitmap.Config.ARGB_8888);
            Canvas canvas = new Canvas(newBitmap);
            Paint paint = new Paint();
            paint.setColor(Color.WHITE);
            canvas.drawRect(marginLeftAndRight, 0, 0, newHeight, paint);
            canvas.drawBitmap(mergedBitmap, marginLeftAndRight, 0, null);
        }
        else{
            int newWidth = mergedBitmap.getWidth() - marginLeftAndRight ;
            int newHeight = mergedBitmap.getHeight();
            newBitmap = Bitmap.createBitmap(newWidth, newHeight, Bitmap.Config.ARGB_8888);
            Canvas canvas = new Canvas(newBitmap);
            Paint paint = new Paint();
            paint.setColor(Color.WHITE);
            canvas.drawRect(marginLeftAndRight, 0, 0, newHeight, paint);
            canvas.drawBitmap(mergedBitmap, marginLeftAndRight, 0, null);
            if (mergedBitmap.getWidth() > newBitmap.getWidth()) {
                int rightMargin = 1440 - newBitmap.getWidth(); // Assuming the target width is 1440 pixels
                canvas.drawRect(newBitmap.getWidth(), 0, newBitmap.getWidth() + rightMargin, newHeight, paint);
            }

        }

        return  newBitmap;
    }
    OutputStream os = null;
    ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
    List<byte[]> receivedImages;  private Bitmap rotateBitmap(Bitmap sourceBitmap, float angle) {
        Matrix matrix = new Matrix();
        matrix.postRotate(angle);
        return Bitmap.createBitmap(sourceBitmap, 0, 0, sourceBitmap.getWidth(), sourceBitmap.getHeight(), matrix, true);
    }

    private Bitmap ReturnaBitmap(byte[] bitmapData, float rotationAngle) {
        Bitmap originalBitmap = BitmapFactory.decodeByteArray(bitmapData, 0, bitmapData.length);
        Bitmap rotatedBitmap = rotateBitmap(originalBitmap, rotationAngle);
        return rotatedBitmap;
    }
    int close_socket = 0 ;
    public static  BluetoothSocket socketCall;
    private void wifiprinterConnectAndPrint(String bl, double mainimagewidth, double mainimageheight,
                                            BluetoothSocket socket, int marginLeftAndRight,
                                            int marginTopAndBottom, double paperHeight, int direction
            , int numberofcopy, List<Bitmap> bitmapList,Context context,int constract_value) {

        int totalPrintCommands = numberofcopy;
        socketCall = socket;
        if(numberofcopy==1 && bitmapList.size()<=1)
        {
            totalpagePrint = 1;
        }
        else if(numberofcopy >1 && bitmapList.size()==1)
        {
            totalpagePrint = numberofcopy;
        }
        else if(numberofcopy ==1 && bitmapList.size()>1)
        {
            totalpagePrint = bitmapList.size();
        }
        else{
            totalpagePrint = numberofcopy + bitmapList.size();
        }
        ReceiveThread receiveThread = new ReceiveThread();
        receiveThread.setOnEndCallback(new ReceiveThread.OnEndCallback() {
            @Override
            public void onEndDetected(int count) {
                Handler handler = new Handler(Looper.getMainLooper());
                handler.post(new Runnable() {
                    @Override
                    public void run() {
                        callback.onPrintComplete(GetBuffersize,1);
                        Log.e("EndDetected", "End?? detected. Count: " + count);
                    }
                });


            }
        });
        receiveThread.setPaperCallback(new ReceiveThread.PaperCallback() {
            @Override
            public void onPaperDetected(int count) {
                // Handle the onPaperDetected event here
                Handler handler = new Handler(Looper.getMainLooper());
                handler.post(new Runnable() {
                    @Override
                    public void run() {
                        callback.onPrintComplete(count,1);
                        System.out.println("Paper detected, count: " + count);
                    }
                });

            }
        });


        receiveThread.start();


        receivedImages = DataManager.getInstance().getImageList();
        for (int kk = 0; kk < bitmapList.size(); kk++) {
            mergedBitmap = null;
            final Bitmap bitmap =  ReturnaBitmap( receivedImages.get(kk), Float.parseFloat("0.0"));
            Bitmap bitmap_get = bitmapList.get(kk);
            //bitmap_get = Bitmap.createBitmap((int)mainimagewidth, (int)mainimageheight, Bitmap.Config.ARGB_8888);
            mergedBitmap = fillBitmapWithWhite(bitmap, 1440);
            mergedBitmap= fillupMarginTopandBottom(mergedBitmap,marginTopAndBottom);
            if(marginLeftAndRight>0)
            {
                mergedBitmap= fillupMarginLeftAndRight(mergedBitmap,marginLeftAndRight);
            }

            final byte[] bitmapGetByte = BitmapToRGBbyteWIFI(mergedBitmap,constract_value);//convertBitmapToRGBBytes (resize);
            if(marginLeftAndRight<0)
            {
                HuiDu_Colour=combineArrays(HuiDu_Colour,White_Colour,marginLeftAndRight);
            }
            try {
                if (ActivityCompat.checkSelfPermission(
                        context,
                        Manifest.permission.BLUETOOTH_CONNECT) !=
                        PackageManager.PERMISSION_GRANTED) {

                    int copiesPrinted = 0;

                    for (int i = 0; i < totalPrintCommands; i++)//angenl111   for (int i = 0; i < totalPrintCommands; i++)//angenl111
                    {
                        copiesPrinted ++;
                        os = socket.getOutputStream();
                        Random random = new Random();
                        int sendingnumber = random.nextInt(10);
                        int mimisecond = sendingnumber * 1000;
                        try {
                            byteArrayOutputStream.reset();;
                            int  single = 0x00;
                            if(direction==1)
                            {
                                single = 0x01;
                            }
                            else{
                                single = 0x00;
                            }

// Define commands and their corresponding StartInt values
                            int[] commands = {
                                    0x1B, 0x01, 0x40, 0x53, 0x4D, 0x38, 0x38, 0x30,
                                    0x0A,
                                    0xFF, 0xFF, 0x0A, 0x0A, 0x1B, 0x55, single, 0x1B, 0x89
                            };
                            for (int command : commands) {
                                byteArrayOutputStream.write(command);
                            }
                            double mainpaperHeight =  Double.parseDouble(""+paperHeight);
                            int main_paperint = (int)mainpaperHeight;
                            int high_value = main_paperint / 256;
                            String high_binaryString = Integer.toBinaryString(high_value);
                            high_binaryString = String.format("%8s", high_binaryString).replace(' ', '0');
                            int intValue__high = Integer.parseInt(high_binaryString, 2);
                            byteArrayOutputStream.write(intValue__high);
                            ///low
                            int lowValue = main_paperint % 256;
                            String low_binaryString = Integer.toBinaryString(lowValue);
                            low_binaryString = String.format("%8s", low_binaryString).replace(' ', '0');
                            int intValue__low = Integer.parseInt(low_binaryString, 2);
                            byteArrayOutputStream.write(intValue__low);

                            byteArrayOutputStream.write(0x1B);
                            byteArrayOutputStream.write(0xA0);
                            byteArrayOutputStream.write(0x00);





                            int mainImageHeight =mergedBitmap.getHeight()+17;
                            for (int image_height = 1; image_height < mainImageHeight; image_height++) {
                                byteArrayOutputStream.write(0x1B);
                                byteArrayOutputStream.write(0x2A);
                                byteArrayOutputStream.write(0x01);
                                byteArrayOutputStream.write(0x40);
                                byteArrayOutputStream.write(0x0B);

                                String PictureXY = "";

                                for (int w = 1; w < 1441; w++) {
                                    PictureXY = "";

                                    for (int j = image_height + 1; j < 17 + image_height; j++) {
                                        if(j>mainImageHeight)
                                        {
                                            PictureXY = PictureXY + "0";
                                        }
                                        else
                                        {
                                            PictureXY = PictureXY + Integer.toString(HuiDu_Colour[w][j++]);
                                        }
                                    }

                                    if (PictureXY.length() == 8) {
                                        int intValue = Integer.parseInt(PictureXY, 2);
                                        byteArrayOutputStream.write(intValue);
                                    } else {
                                        byteArrayOutputStream.write(0x00);
                                    }
                                }

                                for (int w = 1; w < 1441; w++) {
                                    PictureXY = "";
                                    for (int j = image_height; j < 16 + image_height; j++) {
                                        if(j>mainImageHeight)
                                        {
                                            PictureXY = PictureXY + "0";
                                        }
                                        else
                                        {
                                            PictureXY = PictureXY + Integer.toString(HuiDu_Colour[w][j++]);
                                        }

                                    }

                                    if (PictureXY.length() == 8) {
                                        int intValue = Integer.parseInt(PictureXY, 2);
                                        byteArrayOutputStream.write(intValue);
                                    } else {
                                        byteArrayOutputStream.write(0x00);
                                    }
                                }

                                image_height = image_height + 15;
                                int xyz=mainImageHeight-17;
                                if(image_height>xyz+0)
                                {
                                    image_height=image_height;
                                }
                                if(image_height>xyz+1)
                                {
                                    image_height=mainImageHeight+1000;
                                }
                                byteArrayOutputStream.write(0x1B);
                                byteArrayOutputStream.write(0x4A);
                                byteArrayOutputStream.write(0x10);
                            }
                            copiesPrinted ++ ;
                            int[] downcommand = {
                                    0x0A, 0x1D, 0x56, 0x54
                            };
                            for (int command : downcommand) {
                                byteArrayOutputStream.write(command);
                            }

// Convert the ByteArrayOutputStream to a byte array
                            byte[] data = byteArrayOutputStream.toByteArray();
                            Log.e("datatttttt",""+data.length);
                            GetBuffersize = data.length;
                            os.write(data);

                            os.flush();
                            Thread.sleep(5000);
                            InputStream inputStream=socket.getInputStream();
                            int byteavailable = inputStream.available();
                            Log.e("byteavailable",""+byteavailable);


                        } catch (Exception e) {
                            e.printStackTrace();
                            if (callback != null) {
                                callback.onPrintError("Broken",0);
                            }


                            Log.e("Ariful7", "" + e.getMessage());
                        }
                        finally {

                        }

                    }

                } else {
                    // from
                    int copiesPrinted = 0;

                    for (int i = 0; i < totalPrintCommands; i++)//angenl111   for (int i = 0; i < totalPrintCommands; i++)//angenl111
                    {
                        copiesPrinted ++ ;
                        Log.e("dolon22", "" + i);
                        os = socket.getOutputStream();

                        Log.e("dolon22", "" + os);

                        Random random = new Random();
                        int sendingnumber = random.nextInt(10);
                        int mimisecond = sendingnumber * 1000;


                        try {
                            byteArrayOutputStream.reset();;
                            int  single = 0x00;
                            if(direction==1)
                            {
                                single = 0x01;
                            }
                            else{
                                single = 0x00;
                            }
                            int[] commands = {
                                    0x1B, 0x01, 0x40, 0x53, 0x4D, 0x38, 0x38, 0x30,
                                    0x0A,
                                    0xFF, 0xFF, 0x0A, 0x0A, 0x1B, 0x55, single, 0x1B, 0x89
                            };
                            for (int command : commands) {
                                byteArrayOutputStream.write(command);
                            }
                            double mainpaperHeight =  Double.parseDouble(""+paperHeight);
                            int main_paperint = (int)mainpaperHeight;
                            int high_value = main_paperint / 256;
                            String high_binaryString = Integer.toBinaryString(high_value);
                            high_binaryString = String.format("%8s", high_binaryString).replace(' ', '0');
                            int intValue__high = Integer.parseInt(high_binaryString, 2);
                            byteArrayOutputStream.write(intValue__high);
                            ///low
                            int lowValue = main_paperint % 256;
                            String low_binaryString = Integer.toBinaryString(lowValue);
                            low_binaryString = String.format("%8s", low_binaryString).replace(' ', '0');
                            int intValue__low = Integer.parseInt(low_binaryString, 2);
                            byteArrayOutputStream.write(intValue__low);
                            byteArrayOutputStream.write(0x1B);
                            byteArrayOutputStream.write(0xA0);
                            byteArrayOutputStream.write(0x00);
                            int mainImageHeight =mergedBitmap.getHeight() +17;
                            for (int image_height = 1; image_height < mainImageHeight; image_height++) {
                                byteArrayOutputStream.write(0x1B);
                                byteArrayOutputStream.write(0x2A);
                                byteArrayOutputStream.write(0x01);
                                byteArrayOutputStream.write(0x40);
                                byteArrayOutputStream.write(0x0B);

                                String PictureXY = "";

                                for (int w = 1; w < 1441; w++) {
                                    PictureXY = "";

                                    for (int j = image_height + 1; j < 17 + image_height; j++) {
                                        if(j>mainImageHeight)
                                        {
                                            PictureXY = PictureXY + "0";
                                        }
                                        else
                                        {
                                            PictureXY = PictureXY + Integer.toString(HuiDu_Colour[w][j++]);
                                        }
                                    }

                                    if (PictureXY.length() == 8) {
                                        int intValue = Integer.parseInt(PictureXY, 2);
                                        byteArrayOutputStream.write(intValue);
                                    } else {
                                        byteArrayOutputStream.write(0x00);
                                    }
                                }

                                for (int w = 1; w < 1441; w++) {
                                    PictureXY = "";
                                    for (int j = image_height; j < 16 + image_height; j++) {
                                        if(j>mainImageHeight)
                                        {
                                            PictureXY = PictureXY + "0";
                                        }
                                        else
                                        {
                                            PictureXY = PictureXY + Integer.toString(HuiDu_Colour[w][j++]);
                                        }

                                    }

                                    if (PictureXY.length() == 8) {
                                        int intValue = Integer.parseInt(PictureXY, 2);
                                        byteArrayOutputStream.write(intValue);
                                    } else {
                                        byteArrayOutputStream.write(0x00);
                                    }
                                }

                                image_height = image_height + 15;
                                int xyz=mainImageHeight-17;
                                if(image_height>xyz+0)
                                {
                                    image_height=image_height;
                                }
                                if(image_height>xyz+1)
                                {
                                    image_height=mainImageHeight+1000;
                                }
                                byteArrayOutputStream.write(0x1B);
                                byteArrayOutputStream.write(0x4A);
                                byteArrayOutputStream.write(0x10);
                            }
                            int[] downcommand = {
                                    0x0A, 0x1D, 0x56, 0x54
                            };
                            for (int command : downcommand) {
                                byteArrayOutputStream.write(command);
                            }

// Convert the ByteArrayOutputStream to a byte array
                            byte[] data = byteArrayOutputStream.toByteArray();
                            os.write(data);
                            os.flush();



                        } catch (Exception e) {
                            e.printStackTrace();
                            if (callback != null) {
                                callback.onPrintError("Broken",0);
                            }


                            Log.e("Ariful7", "" + e.getMessage());
                        }
                        finally {

                        }




                    }

///
                }
            }catch (Exception e)
            {
                Log.e("Errrr",""+e.getMessage());

            }
            finally {

            }







        }



    }


    UserSession session;
    private HashMap<String, String> user;
    private String mobile;
    private void getValues() {

        try {

            session.isLoggedIn();

            mobile = user.get(UserSession.KEY_MOBiLE);

        } catch (Exception e) {
        }
    }
    private BluetoothSocket reconnectToPrinter(Context context, BluetoothSocket GETSOCKET) {
        try {
            session = new UserSession(context);
            getValues();
            BluetoothManager mBluetoothManager = (BluetoothManager) context.getApplicationContext().getSystemService(BLUETOOTH_SERVICE);
            BluetoothAdapter mBluetoothAdapter = mBluetoothManager.getAdapter();
            if (mBluetoothAdapter != null && mBluetoothManager != null) {
                // Get the paired device
                String macAddress = mobile; // Assuming 'mobile' is the MAC address of the paired printer
                BluetoothDevice device = BluetoothPairedDeviceChecker.getPairedDeviceByMacAddress(macAddress);

                if (device != null) {
                    // Close the existing socket if it's open
                    if (GETSOCKET != null) {
                        try {
                            GETSOCKET.close();
                        } catch (IOException e) {
                            Log.e("SocketError", "Error closing socket: " + e.getMessage());
                        }
                    }

                    // Create a new socket connection
                    UUID uuid = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB"); // Example UUID for Bluetooth RFCOMM
                    BluetoothSocket newSocket = device.createRfcommSocketToServiceRecord(uuid);

                    // Attempt to connect to the printer
                    newSocket.connect();
                    Log.e("ddddddd", "Error closing socket:");
                    // Return the new socket if the connection is successful
                    return newSocket;
                }
            }
        } catch (IOException e) {
            Log.e("SocketError", "Error reconnecting to printer: " + e.getMessage());
        }

        // If reconnection fails, return null
        return null;
    }

    private List<BluetoothSocket> openSockets = new ArrayList<>();
    private void closeOtherSockets() {
        for (BluetoothSocket socket : openSockets) {
            try {
                if (socket.isConnected()) {
                    socket.close();
                    openSockets.remove(socket);
                }
            } catch (IOException e) {
                e.printStackTrace();
            }
        }
        openSockets.clear(); // Clear the list after closing all sockets
    }
    /*
    public static class ReceiveThread extends Thread {
        private ScheduledExecutorService scheduler;
        private OnEndCallback onEndCallback;
        private int endCounter = 0;
        private ScheduledFuture<?> scheduledFuture;

        // Interface for the callback
        public interface OnEndCallback {
            void onEndDetected(int count);
        }

        // Method to set the callback
        public void setOnEndCallback(OnEndCallback callback) {
            this.onEndCallback = callback;
        }

        @Override
        public void run() {
            super.run();
            Log.e("ComeonThread", "Thread");
            scheduler = Executors.newSingleThreadScheduledExecutor();
            scheduledFuture = scheduler.scheduleAtFixedRate(new Runnable() {
                @Override
                public void run() {
                    try {
                        byte[] buffer = new byte[1024];
                        int is;

                        is = socketCall.getInputStream().read(buffer);
                        Log.e("socket", "" + socketCall);
                        Log.e("is", "" + is);
                        if (is != -1) {
                            String data = new String(buffer, 0, is);

                            if (data.contains("End") || data.contains("end") || data.equals("End") || data.contains("end") || data.contains("End??")
                                    || data.contains("end??") || data.equals("End??") || data.equals("End??")) {
                                endCounter++;
                                Log.e("DataGet", data);
                                if (totalpagePrint == endCounter) {
                                    Log.e("SamePrint", "" + totalpagePrint);
                                    totalpagePrint = 0;
                                    if (onEndCallback != null) {
                                        onEndCallback.onEndDetected(endCounter);
                                        // Cancel the scheduled task since the condition is met
                                        scheduledFuture.cancel(false);
                                    }
                                }

                            } else {
                                Log.e("NoendCounter", "" + endCounter);
                            }
                        }
                    } catch (Exception e) {
                        Log.e("Exception", "" + e.getMessage());
                    }
                }
            }, 0, 1, TimeUnit.SECONDS);
        }

        @Override
        public void interrupt() {
            super.interrupt();
            scheduler.shutdown();
        }
    }
     */
    public static class ReceiveThread extends Thread {
        private ScheduledExecutorService scheduler;
        private ScheduledExecutorService timeoutScheduler;
        private OnEndCallback onEndCallback;
        private int endCounter = 0;
        private ScheduledFuture<?> scheduledFuture;
        private ScheduledFuture<?> timeoutFuture;
        boolean endDetected = false;
        String data;
        // Interface for the callback
        public interface OnEndCallback {
            void onEndDetected(int count);
        }
        //paper call back
        private PaperCallback paperCallback;
        public interface PaperCallback {
            void onPaperDetected(int count);
        }
        public void setPaperCallback(PaperCallback callback) {
            this.paperCallback = callback;
        }


        // Method to set the callback
        public void setOnEndCallback(OnEndCallback callback) {
            this.onEndCallback = callback;
        }

        public void run() {
            scheduler = Executors.newSingleThreadScheduledExecutor();
            timeoutScheduler = Executors.newSingleThreadScheduledExecutor();

            scheduledFuture = scheduler.scheduleAtFixedRate(new Runnable() {
                @Override
                public void run() {
                    try {
                        byte[] buffer = new byte[1024];
                        int is;
                        is = socketCall.getInputStream().read(buffer);
                         data = new String(buffer, 0, is).toLowerCase();
                        Log.e("getDataaaa",""+data);
                        if (is != -1) {

                            if (data.contains("End") || data.contains("end") || data.equals("End") || data.contains("end") || data.contains("End??") || data.contains("end??") || data.equals("End??") || data.equals("End??")) {
                                endCounter++;
                                paperCallback.onPaperDetected(1);
                                timeoutFuture.cancel(false);
                                if (totalpagePrint == endCounter) {
                                    totalpagePrint = 0;
                                    if (onEndCallback != null) {
                                        onEndCallback.onEndDetected(endCounter);
                                        // Cancel the scheduled tasks
                                        scheduledFuture.cancel(false);
                                        timeoutFuture.cancel(false);
                                    }
                                }
                            }

                        }

                    } catch (Exception e) {
                        // Handle exception
                    }
                }
            }, 0, 1, TimeUnit.SECONDS);

            // Schedule a task to run after 3 minutes
            timeoutFuture = timeoutScheduler.schedule(new Runnable() {
                @Override
                public void run() {
                    if (data.contains("Pap") || data.contains("pap") || data.equals("Pap") || data.contains("pap") || data.contains("Pap??") || data.contains("pap??") || data.equals("pap??") || data.equals("Pap??")) {
                        Log.e("getpap",""+data);
                        paperCallback.onPaperDetected(0);
                    }
                    else{
                        onEndCallback.onEndDetected(endCounter);
                        timeoutFuture.cancel(false);
                        scheduledFuture.cancel(false);
                    }






                }
            }, 10, TimeUnit.MINUTES);
        }
    }
}