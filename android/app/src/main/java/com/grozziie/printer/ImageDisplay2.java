package com.grozziie.printer;

import androidx.appcompat.app.AppCompatActivity;
import androidx.recyclerview.widget.RecyclerView;

import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothSocket;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Matrix;
import android.os.Bundle;
import android.os.Handler;
import android.util.Log;
import android.view.View;
import android.widget.AbsListView;
import android.widget.AdapterView;
import android.widget.ArrayAdapter;
import android.widget.ImageView;
import android.widget.ListView;
import android.widget.TextView;

import com.grozziie.printer.dot_printer.ArifulSocketManager;
import com.grozziie.printer.dot_printer.BluetoothPairedDeviceChecker;
import com.grozziie.printer.dot_printer.LoadingDialogManager;
import com.grozziie.printer.view.ImageAdapter;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.UUID;

public class ImageDisplay2 extends AppCompatActivity {
    List<Bitmap> bitmapList = new ArrayList<>();
    ImageView imageposit ;     List<byte[]> receivedImages;
    private int currentImageIndex = 0;
    private Bitmap rotateBitmap(Bitmap sourceBitmap, float angle) {
        Matrix matrix = new Matrix();
        matrix.postRotate(angle);
        return Bitmap.createBitmap(sourceBitmap, 0, 0, sourceBitmap.getWidth(), sourceBitmap.getHeight(), matrix, true);
    }

    private void updateImageView(ImageView imageView, byte[] bitmapData, float rotationAngle) {
        Bitmap originalBitmap = BitmapFactory.decodeByteArray(bitmapData, 0, bitmapData.length);
        Bitmap rotatedBitmap = rotateBitmap(originalBitmap, rotationAngle);
        imageView.setImageBitmap(rotatedBitmap);
    }
    private Bitmap ReturnaBitmap(byte[] bitmapData, float rotationAngle) {
        Bitmap originalBitmap = BitmapFactory.decodeByteArray(bitmapData, 0, bitmapData.length);
        Bitmap rotatedBitmap = rotateBitmap(originalBitmap, rotationAngle);
        return rotatedBitmap;
    }
    UserSession session;
    private HashMap<String, String> user;
    private String name, email, photo, mobile, username;
    private ListView listView;
    private TextView selectionLabel;
    private ArrayAdapter<String> adapter;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_image_display2);
        listView = findViewById(R.id.list_view);
        selectionLabel = findViewById(R.id.selection_label);

        // Create some dummy data
        List<String> data = Arrays.asList("Item 1", "Item 2", "Item 3", "Item 4", "Item 5");

        adapter = new ArrayAdapter<>(this, R.layout.list_item, R.id.item_text, data);
        listView.setAdapter(adapter);

        listView.setOnScrollListener(new AbsListView.OnScrollListener() {
            @Override
            public void onScrollStateChanged(AbsListView view, int scrollState) {
                // Do nothing
            }

            @Override
            public void onScroll(AbsListView view, int firstVisibleItem, int visibleItemCount, int totalItemCount) {
                if (firstVisibleItem >= 0 && firstVisibleItem < totalItemCount) {
                    String selectedItem = adapter.getItem(firstVisibleItem);
                    selectionLabel.setText(selectedItem);
                }
            }
        });
        imageposit = findViewById(R.id.imageposit);
        session=new UserSession(ImageDisplay2.this);
        getValues();

        receivedImages = DataManager.getInstance().getImageList();
        for (byte[] imageBytes : receivedImages) {
            Bitmap bitmap = BitmapFactory.decodeByteArray(imageBytes, 0, imageBytes.length);
            Log.e("data3gg3", "" + bitmap);
            bitmapList.add(bitmap);
        }
        Log.e("Bitmaps", "" + bitmapList);


        Log.e("images", "" + receivedImages);
        if (receivedImages.size() > 0) {
            updateImageView(imageposit, receivedImages.get(currentImageIndex), Float.parseFloat("0.0")); // No initial rotation

        }

    }

    private int[][] HuiDu_Colour;
    private int[][] White_Colour;
    int[][][] huiDuColourArray ;
    private byte[] BitmapToRGBbyteWIFI(Bitmap bitmapOrg,int constract_value) {
        ArrayList<Byte> Gray_ArrayList;
        Gray_ArrayList = new ArrayList<Byte>();
        int height = 1080;

        height = bitmapOrg.getHeight();
        ///
        int width = bitmapOrg.getWidth();
        Log.e("BitmapWidth",""+width);
        Log.e("BitmapWidth",""+height);
        huiDuColourArray = new int[0][width+2][height+10];

        HuiDu_Colour = new int[width+2][height+10];
        White_Colour = new int[width+2][height+10];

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
                zero_count = 0 ;
                for (int j = 0; j < width; j++) {
                    int grey = pixels[width * i + j];
                    int red = ((grey & 0x00FF0000) >> 16);
                    int green = ((grey & 0x0000FF00) >> 8);
                    int blue = (grey & 0x000000FF);
                    grey = (int) ((float) red * 0.3 + (float) green * 0.59 + (float) blue * 0.11);

//////
                    n++;
//==================================
                    if (grey != 0) {
                        Log.e("HaveData","Yes");
                    }
                    else{
                        Log.e("HaveData","No");
                    }

                    if (grey > constract_value) {

                        mathFlag = 0;
                        HuiDu_Colour[n][m] = 0;
                        White_Colour[n][m] = 0;


                    } else {
                        if(zero_count <1440)
                        {
                            Log.e("NonZero_count","NONNNNN");
                            zero_count = 0 ;                         }
                        else{

                        }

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
    int zero_count = 0;
    private void getValues() {

        try {

            session.isLoggedIn();
            user = session.getUserDetails();
            name = user.get(UserSession.KEY_NAME);

            email = user.get(UserSession.KEY_EMAIL);
            mobile = user.get(UserSession.KEY_MOBiLE);
            photo = user.get(UserSession.KEY_PHOTO);
            username = user.get(UserSession.Username);
        }catch (Exception e)
        {
        }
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
    ArifulSocketManager.ArifulSocketCallback callback;
    LanguageFile languageFile=new LanguageFile();
    public void change_button(View view) {
        LoadingDialogManager loadingDialogManager=new LoadingDialogManager(ImageDisplay2.this,languageFile,"en-US");
        loadingDialogManager.showLoadingDialog();
        loadingDialogManager.setCallBackNo("IIIIIIIIIIIIII");
        loadingDialogManager.setNoPaperColor();
        loadingDialogManager.setCallBackNo("No paper");
        loadingDialogManager.setnopaperPrinting("Not Printing");
        Handler handler=new Handler();
        handler.postDelayed(new Runnable() {
            @Override
            public void run() {
                loadingDialogManager.setYESPaperColor();
                loadingDialogManager.setCallbackYes("Printing please  ....");
                loadingDialogManager.sethavepaperPrinting("Printing");
            }
        },7000);

       /*
        Bitmap  update_bitmap=ReturnaBitmap( receivedImages.get(currentImageIndex), Float.parseFloat("0.0")); // No initial rotation
        update_bitmap = fillBitmapWithWhite(update_bitmap, 1440);

        final byte[] bitmapGetByte = BitmapToRGBbyteWIFI(update_bitmap,128);
        */


       /*
        BluetoothDevice target_device = BluetoothPairedDeviceChecker.getPairedDeviceByMacAddress(mobile);
        if (target_device != null) {
            Log.e("DeviceStatus", "Paired");
            callback = new ArifulSocketManager.ArifulSocketCallback() {
                @Override
                public void onSocketConnected(BluetoothSocket socket) {
                    Log.e("DeviceStatus", "Paired");
                }

                @Override
                public void onSocketConnectionFailed(String errorMessage) {
                    Log.e("DeviceStatus", ""+errorMessage);
                }
            };
            ArifulSocketManager socketManager = ArifulSocketManager.getInstance(target_device, ImageDisplay2.this, "en-US", callback);

            UUID uuid = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB"); // Example UUID for Bluetooth RFCOMM
            BluetoothSocket socket = socketManager.getSocket(uuid);
            Log.e("DeviceStatus", ""+socket);
        */

    }
    private List<Bitmap> splitBitmapIntoParts(Bitmap bitmap) {
        List<Bitmap> parts = new ArrayList<>();
        int width = bitmap.getWidth();
        int height = bitmap.getHeight();

        // Iterate over the bitmap in blocks of fixed size
        int blockSize = 32; // Adjust this value as needed
        for (int y = 0; y < height; y += blockSize) {
            for (int x = 0; x < width; x += blockSize) {
                int blockWidth = Math.min(blockSize, width - x);
                int blockHeight = Math.min(blockSize, height - y);

                // Check if the current block contains non-black pixels
                if (hasNonBlackPixels(bitmap, x, y, blockWidth, blockHeight)) {
                    // Create a new bitmap for the non-black region
                    Bitmap part = Bitmap.createBitmap(bitmap, x, y, blockWidth, blockHeight);
                    parts.add(part);
                }
            }
        }

        return parts;
    }
    private List<Bitmap> splitBitmapVertically(Bitmap bitmap) {
        List<Bitmap> parts = new ArrayList<>();
        int width = bitmap.getWidth();
        int height = bitmap.getHeight();

        int startY = 0;
        boolean inDataRegion = false;

        for (int y = 0; y < height; y++) {
            boolean hasNonBlackPixels = false;
            for (int x = 0; x < width; x++) {
                int pixel = bitmap.getPixel(x, y);
                if (pixel != Color.BLACK) {
                    hasNonBlackPixels = true;
                    break;
                }
            }

            if (hasNonBlackPixels) {
                if (!inDataRegion) {
                    startY = y;
                    inDataRegion = true;
                }
            } else {
                if (inDataRegion) {
                    Bitmap part = Bitmap.createBitmap(bitmap, 0, startY, width, y - startY);
                    parts.add(part);
                    inDataRegion = false;
                }
            }
        }

        if (inDataRegion) {
            Bitmap part = Bitmap.createBitmap(bitmap, 0, startY, width, height - startY);
            parts.add(part);
        }

        return parts;
    }
    private boolean hasNonBlackPixels(Bitmap bitmap, int left, int top, int width, int height) {
        for (int y = top; y < top + height; y++) {
            for (int x = left; x < left + width; x++) {
                if (x >= 0 && x < bitmap.getWidth() && y >= 0 && y < bitmap.getHeight()) {
                    int pixel = bitmap.getPixel(x, y);
                    if (pixel != Color.BLACK) {
                        return true;
                    }
                }
            }
        }
        return false;
    }
}