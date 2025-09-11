package com.grozziie.printer;

import androidx.annotation.NonNull;
import androidx.annotation.RequiresApi;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;

import android.Manifest;
import android.app.AlertDialog;
import android.app.Dialog;
import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothGatt;
import android.bluetooth.BluetoothManager;
import android.bluetooth.BluetoothServerSocket;
import android.bluetooth.BluetoothSocket;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Matrix;
import android.graphics.Rect;
import android.graphics.drawable.ColorDrawable;
import android.graphics.drawable.Drawable;
import android.location.LocationManager;
import android.os.Build;
import android.os.Bundle;
import android.os.CountDownTimer;
import android.os.Handler;
import android.os.Looper;
import android.provider.Settings;
import android.text.TextUtils;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.view.animation.Animation;
import android.widget.AdapterView;
import android.widget.ArrayAdapter;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.EditText;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ListView;
import android.widget.ProgressBar;
import android.widget.RelativeLayout;
import android.widget.SeekBar;
import android.widget.Spinner;
import android.widget.TextView;
import android.widget.Toast;

import com.app.adprogressbarlib.AdCircleProgress;
import com.google.android.material.bottomsheet.BottomSheetDialog;
import com.google.android.material.snackbar.Snackbar;


import org.greenrobot.eventbus.EventBus;

import java.io.IOException;
import java.io.OutputStream;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Random;
import java.util.Set;
import java.util.Timer;
import java.util.TimerTask;
import java.util.UUID;

import es.dmoral.toasty.Toasty;

public class LabelPrintingESCAndCPCLActivity extends AppCompatActivity implements AdapterView.OnItemSelectedListener, FetchModelInfoTask.FetchModelInfoCallback {
    private  String DiZhi="B0:55:08:55:9F:AC";
    private int i=0;


    public static BluetoothSocket socketall=null;
    public static BluetoothServerSocket meServerSocketall;
    //public static Boolean BlueToothFlagState=false;
    private int ABCDefg=0;
    private static final String TAG ="ble_tag" ;

    ProgressBar pbSearchBle;
    ImageView ivSerBleStatus;
    TextView tvSerBleStatus;
    TextView tvSerBindStatus;
    ListView bleListView;
    public static boolean BlueState=false;
    public static String BlueMac="";
    public static String BlueName="";
    private List<BluetoothDevice> mDatas;
    private List<Integer> mRssis;
    private BleAdapter mAdapter;
    private BluetoothAdapter mBluetoothAdapter;
    private BluetoothManager mBluetoothManager;


    public  static final UUID MY_UUID=UUID.fromString("00001101-0000-1000-8000-00805F9B34FB");
    private   BluetoothSocket socket=null;


    protected Handler handler;
    protected PdfPrintGetPrintOutActivity.UpdateTimer updateTimer;
    private Handler mHandler = new Handler();


    //main code

    TextView quantityProductPage, quantityProductPage_speed;
    SeekBar seekBar;
    TextView progressbarsechk;
    TextView connectedornot;
    String geeet;
    BluetoothSocket m5ocket;

    ImageView imageposit;
    TextView printtimer;
    Spinner papertype;
    String color_detect = "128";
    String selectcategory;
    String wight;
    String height;

    TextView macaddress, bluename111;
    RelativeLayout printcommand;
    public static Bitmap bitmapdataMe;
    public static String myheight;
    public static String mywidth;
    public static String myprintercategory;
    String deviceId;
    UserSession session;
    private HashMap<String, String> user;
    private String name, email, photo, mobile, username;
    UserSession2 scason2;
    private static final int REQUEST_ENABLE_BT = 1;
    private static final int REQUEST_LOCATION_PERMISSION = 2;

    BluetoothAdapter bluetoothAdapter;
    private BluetoothDeviceAdapter deviceAdapter;
    private ListView listView;
    private BroadcastReceiver discoveryReceiver;
    int REQUEST_BLUETOOTH_SCAN_PERMISSION = 4;
    BottomSheetDialog bottomSheetDialog11;
    TextView macdetails;
    EditText edittextquantityProductPage;
    int totalPrintCommands2 = 0;
    private static final int REQUEST_PERMISSIONS = 103;
    String[] permissions = {
            Manifest.permission.ACCESS_FINE_LOCATION,
            Manifest.permission.BLUETOOTH_SCAN, // Use the correct permission string
            Manifest.permission.BLUETOOTH_ADMIN,
            Manifest.permission.BLUETOOTH_CONNECT
    };

    List<String> permissionsToRequest = new ArrayList<>();
    String language_code = "en-US";
    TextView print_setup;
    LanguageFile languageFile=new LanguageFile();
    TextView print_previeww,print_copy_text,print_density_text,print_speed_text,constarct_text;
    TextView constarct_value;
    String myheight__2;
    @RequiresApi(api = Build.VERSION_CODES.O)



    private int currentImageIndex = 0;
    TextView macdetailsgg;

    @RequiresApi(api = Build.VERSION_CODES.O)
    List<Bitmap> bitmapList = new ArrayList<>();
    private void updateImageView(ImageView imageView, byte[] bitmapData, float rotationAngle) {
        // Convert byte array to Bitmap
        Bitmap originalBitmap = BitmapFactory.decodeByteArray(bitmapData, 0, bitmapData.length);

        // Rotate the Bitmap by the specified angle
        Bitmap rotatedBitmap = rotateBitmap(originalBitmap, rotationAngle);

        // Set the rotated Bitmap to the ImageView
        imageView.setImageBitmap(rotatedBitmap);
    }

    private Bitmap rotateBitmap(Bitmap sourceBitmap, float angle) {
        Matrix matrix = new Matrix();
        matrix.postRotate(angle);

        // Create a new rotated Bitmap
        return Bitmap.createBitmap(sourceBitmap, 0, 0, sourceBitmap.getWidth(), sourceBitmap.getHeight(), matrix, true);
    }
    String rotationDegree;
    int continue_print = 0;
    AdCircleProgress adCircleProgress4;
    int i2 = 0;
    Dialog mDialouge2222;
    ProgressBar sign_up_progress_bar;

    //get from datamanager
    List<byte[]> receivedImages;
    private static final int REQUEST_BLUETOOTH_PERMISSION = 3303;
    private void enableBluetooth() {
        Intent intent = new Intent(BluetoothAdapter.ACTION_REQUEST_ENABLE);
        startActivityForResult(intent, REQUEST_BLUETOOTH_PERMISSION);
    }
    CheckBox checking_on;
    public Bitmap convertGreyImgByFloyd(Bitmap img) {

        //img=bitmap2Gray(img);
        int width = img.getWidth();         //获取位图的宽
        int height = img.getHeight();       //获取位图的高


        int[] pixels = new int[width * height]; //通过位图的大小创建像素点数组


        img.getPixels(pixels, 0, width, 0, 0, width, height);
        int[] gray=new int[height*width];
        for (int i = 0; i < height; i++) {
            for (int j = 0; j < width; j++) {
                int grey = pixels[width * i + j];
                int red = ((grey  & 0x00FF0000 ) >> 16);
                gray[width*i+j]=red;
            }
        }


        int e=0;
        for (int i = 0; i < height; i++) {
            for (int j = 0; j < width; j++) {
                int g=gray[width*i+j];
                if (g>=128) {//PrintContrastNow
                    pixels[width*i+j]=0xffffffff;
                    e=g-255;


                }else {
                    pixels[width*i+j]=0xff000000;
                    e=g-0;
                }
                if (j<width-1&&i<height-1) {
                    //右边像素处理
                    gray[width*i+j+1]+=3*e/8;
                    //下
                    gray[width*(i+1)+j]+=3*e/8;
                    //右下
                    gray[width*(i+1)+j+1]+=e/4;
                }else if (j==width-1&&i<height-1) {//靠右或靠下边的像素的情况
                    //下方像素处理
                    gray[width*(i+1)+j]+=3*e/8;
                }else if (j<width-1&&i==height-1) {
                    //右边像素处理
                    gray[width*(i)+j+1]+=e/4;
                }
            }


        }


        Bitmap mBitmap=Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888);
        mBitmap.setPixels(pixels, 0, width, 0, 0, width, height);






        return mBitmap;
    }
    TextView colorGet;
    //get from vluetooth
    List<String> modelNoList;
    RelativeLayout imagesChange;
    private String givedensity;
    private String giveSpeed;
    private String giveConstract;
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_label_printing_escand_cpclactivity);
        imagesChange = findViewById(R.id.imagesChange);


        try {
            String language_code_get = getIntent().getStringExtra("language_code");
            if (language_code_get==null || TextUtils.isEmpty(language_code_get))
            {
                language_code="en-US";
            }
            else {
                language_code= language_code_get;
            }

        }catch (Exception e)
        {
            e.printStackTrace();
        }

        checking_on=findViewById(R.id.checking_on);
        receivedImages = DataManager.getInstance().getImageList();
        modelNoList = DataManager.getInstance().getModelNoList();
        Log.e("modellll",""+modelNoList);

        sign_up_progress_bar=findViewById(R.id.sign_up_progress_bar);
        mDialouge2222 = new Dialog(LabelPrintingESCAndCPCLActivity.this);
        mDialouge2222.requestWindowFeature(Window.FEATURE_NO_TITLE);
        mDialouge2222.setContentView(R.layout.layoutialouge);

        adCircleProgress4 = (AdCircleProgress)mDialouge2222.findViewById(R.id.pgb_progress4);
        TextView web_print_dilouge=(TextView)mDialouge2222.findViewById(R.id.web_print_dilouge);
        web_print_dilouge.setText(languageFile.getprintConvert(language_code));

        TextView web_printDetails=(TextView)mDialouge2222.findViewById(R.id.web_printDetails);
        web_printDetails.setText(languageFile.getprintConvertDetails(language_code));

        //

        pbSearchBle=findViewById(R.id.progress_ser_bluetooth);
        ivSerBleStatus=findViewById(R.id.iv_ser_ble_status);
        tvSerBindStatus=findViewById(R.id.tv_ser_bind_status);
        tvSerBleStatus=findViewById(R.id.tv_ser_ble_status);
        bleListView=findViewById(R.id.ble_list_view);

        getLocation(this);
        //
        progressbarsechk = findViewById(R.id.progressbarsechk);
        constarct_value=findViewById(R.id.constarct_value);
        seekBar = findViewById(R.id.seekBar);
        quantityProductPage_speed=findViewById(R.id.quantityProductPage_speed);
        quantityProductPage_speed = findViewById(R.id.quantityProductPage_speed);

        try {
            givedensity = SharedPreferencesManager.retrieveTextFromSharedPreferences(getApplicationContext(), "density");
            if (givedensity==""|| givedensity==null)
            {
                givedensity="14";
            }
            else{
                givedensity =givedensity;
            }
            //speed
            giveSpeed = SharedPreferencesManager.retrieveTextFromSharedPreferences(getApplicationContext(), "speed");
            if (giveSpeed==""|| giveSpeed==null)
            {
                giveSpeed="3";
            }
            else{
                giveSpeed =giveSpeed;
            }
            //constract
            giveConstract = SharedPreferencesManager.retrieveTextFromSharedPreferences(getApplicationContext(), "constract");
            if (giveConstract==""|| giveConstract==null)
            {
                giveConstract="128";
            }
            else{
                giveConstract =giveConstract;
            }
            color_detect = giveConstract;

            Log.e("MJK",""+giveSpeed);
            Log.e("MJK",""+givedensity);
            Log.e("MJK",""+giveConstract);


            progressbarsechk.setText(""+givedensity);
            seekBar.setProgress(Integer.parseInt(givedensity));

            constarct_value.setText(""+color_detect);
            quantityProductPage_speed.setText(""+giveSpeed);

        }catch (Exception e)
        {

        }
        String retrievedText = SharedPreferencesManager.retrieveTextFromSharedPreferences(getApplicationContext(), "density");
        System.out.println("Retrieved Text: " + retrievedText);



        initData();
        intView();
        ThreadStateBlueTooth();



        mBluetoothManager= (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
        mBluetoothAdapter=mBluetoothManager.getAdapter();//耿大爷获取蓝牙适配器
        if (mBluetoothAdapter==null||!mBluetoothAdapter.isEnabled())//耿大爷判断是否支持或者判断蓝牙是否开启
        {
            /*
             Intent intent = new Intent(BluetoothAdapter.ACTION_REQUEST_ENABLE);//耿大爷打开蓝牙
            startActivityForResult(intent, 0);
             */
        }
        if(BlueName.length()!=0)
        {


            tvSerBindStatus.setText(R.string.bluetoothmain_connect+BlueName);
        }
        Log.e("cpcldolon",""+socketall);
        Log.e("socketstate",""+BlueState);

        //maincode =======================================================================
        //============================================================================
        //==========================================================================

        imageposit = findViewById(R.id.imageposit);
        macdetailsgg=findViewById(R.id.macdetailsgg);
        try
        {
            myheight__2=getIntent().getStringExtra("myheight");
            if (Integer.parseInt( myheight__2)>128)
            {
                //myheight__2 = "128";
            }

        }catch (Exception e)
        {

        }
        //for language code





        ///language
        print_density_text=findViewById(R.id.print_density_text);
        print_density_text.setText(languageFile.get_Density(language_code));
        print_speed_text=findViewById(R.id.print_speed_text);
        print_speed_text.setText(languageFile.get_printSpeed(language_code));
        constarct_text=findViewById(R.id.constarct_text);
        constarct_text.setText(languageFile.get_constract(language_code));


        print_copy_text=findViewById(R.id.print_copy_text);
        print_copy_text.setText(languageFile.get_Print_Copy(language_code));
        print_setup=findViewById(R.id.print_setup);
        print_setup.setText(languageFile.getBluetoothDeviceText(language_code));
        print_previeww=findViewById(R.id.print_previeww);
        print_previeww.setText(languageFile.get_print_preview(language_code));


        macdetails = findViewById(R.id.macdetails);
        macaddress = findViewById(R.id.macaddress);
        //
        int screenWidth = ScreenUtils.getScreenWidth(getApplicationContext());
        if(screenWidth>720)
        {

            Log.e("Come","12222");
        }
        else{
            macaddress.getLayoutParams().width = 230;
        }
        //

        if (macdetails.getText().toString().equals("Printer")|| macdetails.getText().toString()=="Printer")
        {
            //Toast.makeText(this, "Mac"+languageFile.get_Printter(language_code), Toast.LENGTH_SHORT).show();
            macdetails.setText(languageFile.get_Printter(language_code));
        }
        else {

        }
        macaddresssname=findViewById(R.id.macaddresssname);
        checkingallpermission();
        // innit();
        edittextquantityProductPage=findViewById(R.id.edittextquantityProductPage);
        bottomSheetDialog11 = new BottomSheetDialog(LabelPrintingESCAndCPCLActivity.this);
        bottomSheetDialog11.setContentView(R.layout.secondd);

        connectedornot = findViewById(R.id.connectedornot);
        // Toast.makeText(this, ""+connectedornot.getText().toString(), Toast.LENGTH_SHORT).show();
        if (connectedornot.getText().toString().equals("Not Connected")|| connectedornot.getText().toString()=="Not Connected")
        {
            connectedornot.setText(languageFile.get_Not_Connected(language_code));
        }

        session = new UserSession(LabelPrintingESCAndCPCLActivity.this);
        scason2 = new UserSession2(LabelPrintingESCAndCPCLActivity.this);
        //default value
        colorGet=findViewById(R.id.colorGet);
        colorGet.setText(languageFile.get_ColorEffetc(language_code));

        getValues();
        // Toast.makeText(this, ""+mobile, Toast.LENGTH_SHORT).show();
        if (mobile == null || TextUtils.isEmpty(mobile)) {
            String sessionname = "THT";
            String sessionmobile = "01:01:01:01:01";
            String sessionphoto = "1";
            String sessionemail = "14";
            ZoneId z = ZoneId.of("Asia/Dhaka");
            LocalDate today = LocalDate.now(z);
            String sessionusername = "" + today;
            session.createLoginSession(sessionname, sessionemail, sessionmobile, sessionphoto, sessionusername);
        } else {
            //  Toast.makeText(this, ""+mobile, Toast.LENGTH_SHORT).show();
        }


        bluetoothAdapter = BluetoothAdapter.getDefaultAdapter();


        deviceId = "abc@gmail.com";

        bluename111 = findViewById(R.id.bluename111);
        bluename111.setText("" + mobile);
        printcommand = findViewById(R.id.printcommand);

        //  intttt();


        try {
            Intent intent = getIntent();
            myheight = intent.getStringExtra("myheight");
            mywidth = intent.getStringExtra("mywidth");
            myprintercategory = "esc";
            Log.e("MMheight",""+myheight);





           /*
            if (intent != null) {
                //  images_retrive = (byte[][]) intent.getSerializableExtra("images");
                rotationDegree=getIntent().getStringExtra("rotationDegree");
                myheight = intent.getStringExtra("myheight");
                mywidth = intent.getStringExtra("mywidth");
                Log.e("myWidth",""+mywidth);
                Log.e("myHeight",""+myheight);

                //convert all
                for (byte[] imageBytes : receivedImages) {
                    Bitmap bitmap = BitmapFactory.decodeByteArray(imageBytes, 0, imageBytes.length);
                    Log.e("data3gg3",""+bitmap);
                    bitmapList.add(bitmap);
                }
                imageposit.setImageBitmap(bitmapList.get(0));

                Log.e("Bitmaps",""+bitmapList.size());



                Log.e("images",""+receivedImages);
                Log.e("images22",""+bitmapList.size());
                //current_state_index_plus_one+"/"+bitmapList.size()
                Log.e("imagesdd",""+receivedImages.size());
                if (receivedImages.size() > 0) {
                    updateImageView(imageposit, receivedImages.get(currentImageIndex), Float.parseFloat(rotationDegree)); // No initial rotation
                    int current_state_index_plus_one = currentImageIndex + 1;
                    macdetailsgg.setText(""+current_state_index_plus_one+"/"+bitmapList.size());
                    Log.e("Bitmaps331",""+current_state_index_plus_one);
                }
                Log.e("images22",""+bitmapList.size());
                int current_state_index_plus_one = currentImageIndex + 1;

                macdetailsgg.setText(""+current_state_index_plus_one+"/"+bitmapList.size());
                Log.e("Bitmaps1",""+current_state_index_plus_one);
                imageposit.setOnClickListener(new View.OnClickListener() {
                    @Override
                    public void onClick(View v) {
                        // Change to the next image when the ImageView is clicked
                        if (receivedImages.size()==1)
                        {

                        }
                        else{
                            currentImageIndex = (currentImageIndex + 1) % receivedImages.size();
                            updateImageView(imageposit, receivedImages.get(currentImageIndex), Float.parseFloat(rotationDegree)); // Rotate by 90 degrees
                            int current_state_index_plus_one = currentImageIndex + 1;
                            macdetailsgg.setText(""+current_state_index_plus_one+"/"+receivedImages.size());
                        }

                    }
                });



            }
            */
            if (intent != null) {
                //  images_retrive = (byte[][]) intent.getSerializableExtra("images");
                rotationDegree=getIntent().getStringExtra("rotationDegree");
                myheight = intent.getStringExtra("myheight");
                mywidth = intent.getStringExtra("mywidth");
                Log.e("myWidth",""+mywidth);
                Log.e("myHeight",""+myheight);

                //convert all
                for (byte[] imageBytes : receivedImages) {
                    Bitmap bitmap = BitmapFactory.decodeByteArray(imageBytes, 0, imageBytes.length);
                    Log.e("data3gg3",""+bitmap);
                    bitmapList.add(bitmap);
                }
                imageposit.setImageBitmap(bitmapList.get(0));

                Log.e("Bitmaps",""+bitmapList);


                Log.e("images",""+receivedImages);
                Log.e("images_size",""+receivedImages.size());
                int current_state_index_plus_one = currentImageIndex + 1;
                macdetailsgg.setText(""+current_state_index_plus_one+"/"+receivedImages.size());
                if (receivedImages.size() > 0) {
                    updateImageView(imageposit, receivedImages.get(currentImageIndex), Float.parseFloat(rotationDegree)); // No initial rotation

                    macdetailsgg.setText(""+current_state_index_plus_one+"/"+receivedImages.size());
                    Log.e("MYYY",""+receivedImages.size());
                }
                imagesChange.setOnClickListener(new View.OnClickListener() {
                    @Override
                    public void onClick(View v) {
                        Log.e("images_size_2",""+receivedImages.size());
                    }
                });

                imageposit.setOnClickListener(new View.OnClickListener() {
                    @Override
                    public void onClick(View v) {
                        // Change to the next image when the ImageView is clicked
                        Log.e("MYY11Y",""+receivedImages.size());
                        if (receivedImages.size()==1)
                        {

                        }
                        else{
                            currentImageIndex = (currentImageIndex + 1) % receivedImages.size();
                            updateImageView(imageposit, receivedImages.get(currentImageIndex), Float.parseFloat(rotationDegree)); // Rotate by 90 degrees
                            int current_state_index_plus_one = currentImageIndex + 1;
                            macdetailsgg.setText(""+current_state_index_plus_one+"/"+receivedImages.size());

                        }

                    }
                });



            }


            selectcategory = intent.getStringExtra("myCategory");
            wight = intent.getStringExtra("wigth");
            height = intent.getStringExtra("height");
            if (TextUtils.isEmpty(selectcategory)) {
                selectcategory = "esc";
            } else {
                selectcategory = selectcategory;

            }
            //width
            if (TextUtils.isEmpty(wight)) {
                wight = "384";
            } else {
                wight = wight;

            }
            //height
            if (TextUtils.isEmpty(height)) {
                height = "384";
            } else {
                height = height;

            }

        } catch (Exception e) {

        }



        papertype = findViewById(R.id.papertype);
        papertype.setOnItemSelectedListener(this);


        String[] textSizes = getResources().getStringArray(R.array.colorplace);
        CustomArrayAdapter adapter = new CustomArrayAdapter(this,
                R.layout.spinner_row, listofconstract);
        adapter.setDropDownViewResource(android.R.layout.simple_spinner_dropdown_item);
        papertype.setAdapter(adapter);
        papertype.setSelection(127);

        printtimer = findViewById(R.id.printtimer);
        printtimer.setText(languageFile.get_Print(language_code));
        quantityProductPage = findViewById(R.id.quantityProductPage);

        quantityProductPage.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                quantityProductPage.setVisibility(View.GONE);
                edittextquantityProductPage.setVisibility(View.VISIBLE);
                edittextquantityProductPage.setText(""+quantityProductPage.getText().toString());
            }
        });



        RelativeLayout closedialouge = findViewById(R.id.closedialouge);
        closedialouge.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                finish();
                try {

                    if (isConnected==true)
                    {
                        m5ocket.close();
                        isConnected = false;
                    }
                    else{
                        m5ocket.close();
                        isConnected = false;
                    }
                    bitmapList.clear();;
                    receivedImages.clear();

                    try {
                        if (isConnected==true)
                        {
                            m5ocket.close();
                            isConnected = false;
                        }
                        else{
                            m5ocket.close();
                            isConnected = false;
                        }

                    }catch (Exception e)
                    {
                        e.printStackTrace();
                    }
                    mDatas.clear();
                    mRssis.clear();
                    deviceAdapter.clear();
                    if(bluetoothAdapter.isDiscovering())
                    {
                        bluetoothAdapter.cancelDiscovery();
                    }

                    bitmapList.clear();;
                    receivedImages.clear();
                    //setSocket(socket);
                    if (BlueState == true)
                    {
                        BlueState=false;
                        BlueMac="";
                        BlueName="";

                        try {
                            if(socketall.isConnected())
                                socketall.close();
                            socketall=null;
                            socket = null;


                        } catch (IOException e222) {
                            Log.e("Arifu", ""+e222);
                        }

                    }
                    else{
                        BlueState=false;
                        BlueMac="";
                        BlueName="";
                    }

                    if(socket==null)
                    {
                        Log.e(TAG, "null is sockey2");
                    }
                    else
                        Log.e(TAG, "66666");


                    if (ActivityCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this, Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
                        if (bluetoothAdapter != null && bluetoothAdapter.isDiscovering()) {
                            bluetoothAdapter.cancelDiscovery();
                        }
                    }
                    else {
                        if (bluetoothAdapter != null && bluetoothAdapter.isDiscovering()) {
                            bluetoothAdapter.cancelDiscovery();
                        }
                    }
                    //close

                    if (ActivityCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this, Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
                        if (bluetoothAdapter != null && bluetoothAdapter.isDiscovering()) {
                            bluetoothAdapter.cancelDiscovery();
                        }
                    }
                    else {
                        if (bluetoothAdapter != null && bluetoothAdapter.isDiscovering()) {
                            bluetoothAdapter.cancelDiscovery();
                        }
                    }

                }catch (Exception e)
                {
                    e.printStackTrace();
                }


            }
        });

        seekBar.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener() {
            @Override
            public void onProgressChanged(SeekBar seekBar, int progress,
                                          boolean fromUser) {
                progressbarsechk.setText("" + progress);
            }

            @Override
            public void onStartTrackingTouch(SeekBar seekBar) {

            }

            @Override
            public void onStopTrackingTouch(SeekBar seekBar) {
                //   Toast.makeText(getApplicationContext(),"seekbar touch stopped!", Toast.LENGTH_SHORT).show();
            }
        });
        //for all
        getValues();



        //for devices


        RelativeLayout closedialouge1 = (RelativeLayout) bottomSheetDialog11.findViewById(R.id.closedialouge__1);
        deviceAdapter = new BluetoothDeviceAdapter(this, new ArrayList<>());
        listView = (ListView) bottomSheetDialog11.findViewById(R.id.list_view);
        listView.setAdapter(deviceAdapter);

//new code
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION)
                != PackageManager.PERMISSION_GRANTED ||
                ContextCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN)
                        != PackageManager.PERMISSION_GRANTED) {
            ActivityCompat.requestPermissions(this,
                    new String[]{Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.BLUETOOTH_SCAN},
                    REQUEST_CODE_PERMISSIONS);
        } else {
            checkdeviceandadd();
        }

        closedialouge1.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                bottomSheetDialog11.dismiss();
            }
        });


        RelativeLayout searchagain = (RelativeLayout) bottomSheetDialog11.findViewById(R.id.searchagain);
        searchagain.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {

              /*
                if (bluetoothAdapter.isEnabled()) {
                    // Clear the current list of devices
                    deviceAdapter.clear();

                    // Register a BroadcastReceiver to receive the Bluetooth device discovery results
                    BroadcastReceiver receiver = new BroadcastReceiver() {
                        public void onReceive(Context context, Intent intent) {
                            String action = intent.getAction();
                            if (BluetoothDevice.ACTION_FOUND.equals(action)) {
                                BluetoothDevice device = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);
                                if (ActivityCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {

                                    if (device.getName() != null && device.getAddress()!=null) {
                                        boolean isExsist = false;
                                        String deviceAddress = device.getAddress();
                                        for (int i = 0; i < deviceAdapter.getCount(); i++) {
                                            BluetoothDevice existingDevice = deviceAdapter.getItem(i);
                                            if (existingDevice != null && existingDevice.getAddress() != null &&
                                                    existingDevice.getAddress().equals(deviceAddress)) {
                                                isExsist = true;
                                                break;
                                            }
                                        }
                                        if (!isExsist)
                                        {
                                            deviceAdapter.add(device);
                                            deviceAdapter.notifyDataSetChanged();
                                            //Toast.makeText(context, ""+device, Toast.LENGTH_SHORT).show();
                                        }

                                    }
                                }
                                else {
                                    if (device.getName() != null && device.getAddress()!=null) {
                                        boolean isExsist = false;
                                        String deviceAddress = device.getAddress();
                                        for (int i = 0; i < deviceAdapter.getCount(); i++) {
                                            BluetoothDevice existingDevice = deviceAdapter.getItem(i);
                                            if (existingDevice != null && existingDevice.getAddress() != null &&
                                                    existingDevice.getAddress().equals(deviceAddress)) {
                                                isExsist = true;
                                                break;
                                            }
                                        }
                                        if (!isExsist)
                                        {
                                            deviceAdapter.add(device);
                                            deviceAdapter.notifyDataSetChanged();
                                            //Toast.makeText(context, ""+device, Toast.LENGTH_SHORT).show();
                                        }

                                    }
                                }

                            }
                        }
                    };

                    // Register the BroadcastReceiver for the ACTION_FOUND intent

                    IntentFilter filter = new IntentFilter(BluetoothDevice.ACTION_FOUND);
                    registerReceiver(receiver, filter);

                    // Start device discovery
                    bluetoothAdapter.startDiscovery();
                } else {
                    Toast.makeText(LabelPrintingESCAndCPCLActivity.this, languageFile.get_blueMap(language_code), Toast.LENGTH_SHORT).show();
                }

                Dialog mDialouge = new Dialog(LabelPrintingESCAndCPCLActivity.this);
                mDialouge.requestWindowFeature(Window.FEATURE_NO_TITLE);
                mDialouge.setContentView(R.layout.initilizeallinformation);
                TextView web_print=(TextView)mDialouge.findViewById(R.id.web_print);
                web_print.setText(languageFile.get_Sync(language_code));
                TextView web_print2=(TextView)mDialouge.findViewById(R.id.web_print2);
                web_print2.setText(languageFile.get_Sync_Message(language_code));
                mDialouge.getWindow().setBackgroundDrawable(new ColorDrawable(Color.TRANSPARENT));
                Handler handler = new Handler();
                handler.postDelayed(new Runnable() {
                    @Override
                    public void run() {
                        //  if(listView.le)

                        mDialouge.dismiss();
                        int itemCount = deviceAdapter.getCount();
                        Toasty.success(getApplicationContext(), languageFile.getDone_Map(language_code), Toasty.LENGTH_SHORT, true).show();


                    }
                }, 3500);


                mDialouge.create();
                ;
                mDialouge.show();
               */
                mDatas.clear();
                mRssis.clear();
                isScaning = false;
                deviceAdapter.clear();
                Log.d("mbers", modelNoList.toString());
                bluetoothAdapter.startDiscovery();
                searchAgainViaClick22(modelNoList);
            }
        });

        ImageView searchViaImageClick=(ImageView) bottomSheetDialog11.findViewById(R.id.searchViaImageClick);

        searchViaImageClick.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {

                mDatas.clear();
                mRssis.clear();
                isScaning = false;
                deviceAdapter.clear();
                Log.d("Fetc", modelNoList.toString());
                isScaning = false;;
                bluetoothAdapter.startDiscovery();
                searchAgainViaClick22(modelNoList);

            }
        });

        bluetoothAdapter = BluetoothAdapter.getDefaultAdapter();
        if (bluetoothAdapter == null) {
            // Device doesn't support Bluetooth
            return;
        }

        if (!bluetoothAdapter.isEnabled()) {
           /*
            Intent enableBtIntent = new Intent(BluetoothAdapter.ACTION_REQUEST_ENABLE);
            startActivityForResult(enableBtIntent, REQUEST_ENABLE_BT);
            */
            if (ContextCompat.checkSelfPermission(this,
                    Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
                // Permission not granted, request it
                ActivityCompat.requestPermissions(this,
                        new String[]{Manifest.permission.BLUETOOTH_CONNECT},
                        REQUEST_BLUETOOTH_PERMISSION);
            } else {
                // Permission already granted, you can proceed with your Bluetooth operation
                enableBluetooth();
            }
        }




        ///////
        RelativeLayout relagoo = findViewById(R.id.relagoo);
        relagoo.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {

                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    if (checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
                        requestPermissions(new String[]{Manifest.permission.ACCESS_FINE_LOCATION}, REQUEST_LOCATION_PERMISSION);
                    }
                    else if (checkSelfPermission(Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
                        requestPermissions(new String[]{Manifest.permission.BLUETOOTH_SCAN}, REQUEST_BLUETOOTH_SCAN_PERMISSION1);
                    }
                    else {
                        showing();
                    }
                }
                else {
                    // Toast.makeText(RaghHostActivity.this, "hhhh", Toast.LENGTH_SHORT).show();
                    if (checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
                        requestPermissions(new String[]{Manifest.permission.ACCESS_FINE_LOCATION}, REQUEST_LOCATION_PERMISSION);
                    }
                    else if (checkSelfPermission(Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
                        requestPermissions(new String[]{Manifest.permission.BLUETOOTH_SCAN}, REQUEST_BLUETOOTH_SCAN_PERMISSION1);
                    }
                    else {
                        showing();
                    }
                }

            }
        });
//for devices
        //if connected or not
        getValues();



        mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
        mBluetoothAdapter = mBluetoothManager.getAdapter();
        ////print  Section
        printcommand = findViewById(R.id.printcommand);
        //print Section
        printcommand.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                mDialouge2222.getWindow().setBackgroundDrawable(new ColorDrawable(Color.TRANSPARENT));
                final Timer t = new Timer();
                i2=0;
                t.scheduleAtFixedRate(new TimerTask() {
                    public void run() {
                        runOnUiThread(new Runnable() {
                            public void run() {

                                adCircleProgress4.setAdProgress(i2);
                                if(i2==100 || i2==100.0 || i2==100.00)
                                {
                                    mDialouge2222.dismiss();
                                    adCircleProgress4.setAdProgress(100);
                                }

                                i2++;
                            }
                        });
                    }
                }, 0, 100);
                mDialouge2222.show();
                Log.e("DDDDDDDD","AAAAA");
                runOnUiThread(() -> {

                });

                if  (continue_print==0)
                {
                    getValues();
                    if ((TextUtils.isEmpty(name) || name.toString() == null) && (TextUtils.isEmpty(mobile) || mobile.toString() == null)) {
                        mDialouge2222.dismiss();

                        Toast.makeText(LabelPrintingESCAndCPCLActivity.this, languageFile.get_no_printer(language_code), Toast.LENGTH_SHORT).show();
                    } else {
                        if ((name.toString().equals("THT")|| name.toString().contains("THT")) && ( mobile.toString().equals("01:01:01:01:01"))) {
                            mDialouge2222.dismiss();
                            Toast.makeText(LabelPrintingESCAndCPCLActivity.this, languageFile.get_no_printer(language_code), Toast.LENGTH_SHORT).show();
                        }
                        else{
                            String BlueMac = mobile;


                            mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
                            mBluetoothAdapter = mBluetoothManager.getAdapter();
                            final BluetoothDevice device = mBluetoothAdapter.getRemoteDevice(BlueMac);
                            ///Toasty.info(getApplicationContext(),"Please active bluetooth"+mBluetoothAdapter.isEnabled(),Toasty.LENGTH_SHORT,true).show();
                            if (!mBluetoothAdapter.isEnabled()) {
                                // Toasty.info(getApplicationContext(), "Please active bluetooth", Toasty.LENGTH_SHORT, true).show();
                                AlertDialog.Builder mybuilder = new AlertDialog.Builder(LabelPrintingESCAndCPCLActivity.this);
                                mybuilder.setTitle(languageFile.getConfirmation(language_code))
                                        .setMessage(languageFile.getConfirmation_Message(language_code));
                                mybuilder.setPositiveButton(languageFile.get_Not_now(language_code), new DialogInterface.OnClickListener() {
                                    @Override
                                    public void onClick(DialogInterface dialog, int which) {
                                        dialog.dismiss();
                                    }
                                }).setNegativeButton(languageFile.get_Right_now(language_code), new DialogInterface.OnClickListener() {
                                    @Override
                                    public void onClick(DialogInterface dialog, int which) {
                                        dialog.dismiss();
                                        if (ActivityCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
                                            mBluetoothAdapter.enable();
                                            Toasty.info(getApplicationContext(), languageFile.get_bluetooth_is_open(language_code), Toasty.LENGTH_SHORT, true).show();
                                        } else {
                                            mBluetoothAdapter.enable();
                                            Toasty.info(getApplicationContext(), languageFile.get_bluetooth_is_open(language_code), Toasty.LENGTH_SHORT, true).show();
                                        }

                                    }
                                }).create().show();

                                return;
                            } else {
                                getValues();

                                //from api
                                String blueName_fromText = name;
                                // callFetchModelInfoTask(blueName_fromText);
                                Log.e("TAG", "AAAAAAA");
                                String[] parts = blueName_fromText.split("-");

                                // Check if there are at least two parts
                                if (parts.length > 2)  {
                                    // Concatenate the first two parts
                                    String modifiedString = parts[0] + "-" + parts[1];

                                    callFetchModelInfoTask(modifiedString);
                                    Log.e("TAG", ""+modifiedString);
                                }
                                else   if (parts.length == 2)  {
                                    // Concatenate the first two parts
                                    String modifiedString = parts[0] ;

                                    callFetchModelInfoTask(modifiedString);
                                    Log.e("TAG", ""+modifiedString);
                                }else {
                                    // Handle the case when there are not enough parts
                                    System.out.println("Invalid input format");
                                    Log.e("TAG", "Invalid input format");
                                }

                                /*
                                if (name.toString().toLowerCase().toString().startsWith("pl")) {

                                    String sessionname = quantityProductPage_speed.getText().toString();
                                    String sessionmobile = progressbarsechk.getText().toString();
                                    String sessionphoto = "photo";
                                    String sessionemail = "email";
                                    ZoneId z = ZoneId.of("Asia/Dhaka");
                                    LocalDate today = LocalDate.now(z);
                                    String sessionusername = "" + today;
                                    scason2.createLoginSession(sessionname, sessionemail, sessionmobile, sessionphoto, sessionusername);
                                    double  width = Double.parseDouble(mywidth);
                                    double  height =  Double.parseDouble(myheight);

                                    Log.e("cpcldolon",""+BlueMac);
                                    continue_print = 1;
                                    os =null;

                                    connectFirst(BlueMac, width, height);
                                } else  {

                                    if(selectcategory=="esc")
                                    {
                                        double  width = Double.parseDouble(mywidth);
                                        double  height =  Double.parseDouble(myheight);
                                        getValues();

                                        String sessionname = name;
                                        String sessionmobile = mobile;
                                        String sessionphoto = "" + quantityProductPage_speed.getText().toString();
                                        String sessionemail = "" + progressbarsechk.getText().toString();
                                        ZoneId z = ZoneId.of("Asia/Dhaka");
                                        LocalDate today = LocalDate.now(z);
                                        String sessionusername = "" + today;
                                        session.createLoginSession(sessionname, sessionemail, sessionmobile, sessionphoto, sessionusername);


                                        int n = Integer.parseInt(edittextquantityProductPage.getText().toString())+1;
                                        String check_mac = macaddresssname.getText().toString();
                                        Log.e("Mac and Blue",""+check_mac+""+BlueMac);
                                        continue_print = 1;
                                        //printImage2(BlueMac, width, height);
                                        os =null;

                                        connectFirst(BlueMac, width, height);
                                    }else
                                    {
                                        String sessionname = quantityProductPage_speed.getText().toString();
                                        String sessionmobile = progressbarsechk.getText().toString();
                                        String sessionphoto = "photo";
                                        String sessionemail = "email";
                                        ZoneId z = ZoneId.of("Asia/Dhaka");
                                        LocalDate today = LocalDate.now(z);
                                        String sessionusername = "" + today;
                                        scason2.createLoginSession(sessionname, sessionemail, sessionmobile, sessionphoto, sessionusername);
                                        double  width = Double.parseDouble(mywidth);
                                        double  height =  Double.parseDouble(myheight);

                                        Log.e("cpcldolon",""+BlueMac);
                                        continue_print = 1;
                                        os =null;

                                        connectFirst(BlueMac, width, height);
                                    }


                                }
                                 */

                            }
                        }

                    }
                }
                else{
                    mDialouge2222.dismiss();
                    Toasty.warning(LabelPrintingESCAndCPCLActivity.this,languageFile.get_cannotPrintNow(language_code),Toasty.LENGTH_SHORT,true).show();
                }



            }
        });
    }

    private void callFetchModelInfoTask(String modifiedString) {
        FetchModelInfoTask fetchModelInfoTask = new FetchModelInfoTask(this);
        fetchModelInfoTask.execute(modifiedString);
        /*
         if (name.toString().toLowerCase().toString().startsWith("pl")) {

                                    String sessionname = quantityProductPage_speed.getText().toString();
                                    String sessionmobile = progressbarsechk.getText().toString();
                                    String sessionphoto = "photo";
                                    String sessionemail = "email";
                                    ZoneId z = ZoneId.of("Asia/Dhaka");
                                    LocalDate today = LocalDate.now(z);
                                    String sessionusername = "" + today;
                                    scason2.createLoginSession(sessionname, sessionemail, sessionmobile, sessionphoto, sessionusername);
                                    double  width = Double.parseDouble(mywidth);
                                    double  height =  Double.parseDouble(myheight);

                                    Log.e("cpcldolon",""+BlueMac);
                                    continue_print = 1;
                                    os =null;

                                    connectFirst(BlueMac, width, height);
                                } else  {

                                    if(selectcategory=="esc")
                                    {
                                        double  width = Double.parseDouble(mywidth);
                                        double  height =  Double.parseDouble(myheight);
                                        getValues();

                                        String sessionname = name;
                                        String sessionmobile = mobile;
                                        String sessionphoto = "" + quantityProductPage_speed.getText().toString();
                                        String sessionemail = "" + progressbarsechk.getText().toString();
                                        ZoneId z = ZoneId.of("Asia/Dhaka");
                                        LocalDate today = LocalDate.now(z);
                                        String sessionusername = "" + today;
                                        session.createLoginSession(sessionname, sessionemail, sessionmobile, sessionphoto, sessionusername);


                                        int n = Integer.parseInt(edittextquantityProductPage.getText().toString())+1;
                                        String check_mac = macaddresssname.getText().toString();
                                        Log.e("Mac and Blue",""+check_mac+""+BlueMac);
                                        continue_print = 1;
                                        //printImage2(BlueMac, width, height);
                                        os =null;

                                        connectFirst(BlueMac, width, height);
                                    }else
                                    {
                                        String sessionname = quantityProductPage_speed.getText().toString();
                                        String sessionmobile = progressbarsechk.getText().toString();
                                        String sessionphoto = "photo";
                                        String sessionemail = "email";
                                        ZoneId z = ZoneId.of("Asia/Dhaka");
                                        LocalDate today = LocalDate.now(z);
                                        String sessionusername = "" + today;
                                        scason2.createLoginSession(sessionname, sessionemail, sessionmobile, sessionphoto, sessionusername);
                                        double  width = Double.parseDouble(mywidth);
                                        double  height =  Double.parseDouble(myheight);

                                        Log.e("cpcldolon",""+BlueMac);
                                        continue_print = 1;
                                        os =null;

                                        connectFirst(BlueMac, width, height);
                                    }


                                }
         */
    }

    private void searchAgainViaClick22(List<String> modelNoList) {
        if (bluetoothAdapter.isEnabled()) {
            deviceAdapter.clear();



            // Register a BroadcastReceiver to receive the Bluetooth device discovery results
           /*
            BroadcastReceiver receiver = new BroadcastReceiver() {
                public void onReceive(Context context, Intent intent) {
                    String action = intent.getAction();
                    if (BluetoothDevice.ACTION_FOUND.equals(action)) {
                        BluetoothDevice device = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);
                        if (ActivityCompat.checkSelfPermission(PdfPrintGetPrintOutActivity.this,
                                Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {

                            if (device.getName() != null && device.getAddress()!=null) {
                                boolean isExsist = false;
                                String deviceAddress = device.getAddress();
                                for (int i = 0; i < deviceAdapter.getCount(); i++) {
                                    BluetoothDevice existingDevice = null;
                                    existingDevice  = deviceAdapter.getItem(i);
                                    if (existingDevice != null && existingDevice.getAddress() != null &&
                                            existingDevice.getAddress().equals(deviceAddress)) {
                                        isExsist = true;
                                        break;
                                    }
                                }
                                if (!isExsist)
                                {
                                    if (device.getName().toString().contains("BLE")){
                                        Log.e("getBLE",""+device.getName());
                                    }
                                    else{
                                        Log.d("Fetched Model Numbers", modelNoList.toString());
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
                                    }


                                    //Toast.makeText(context, ""+device, Toast.LENGTH_SHORT).show();
                                }

                            }
                        }
                        else {
                            if (device.getName() != null && device.getAddress()!=null) {
                                boolean isExsist = false;
                                String deviceAddress = device.getAddress();
                                for (int i = 0; i < deviceAdapter.getCount(); i++) {
                                    BluetoothDevice existingDevice = null;
                                    existingDevice  = deviceAdapter.getItem(i);
                                    if (existingDevice != null && existingDevice.getAddress() != null &&
                                            existingDevice.getAddress().equals(deviceAddress)) {
                                        isExsist = true;
                                        break;
                                    }
                                }
                                if (!isExsist)
                                {
                                    if (device.getName().toString().contains("BLE")){
                                        Log.e("getBLE",""+device.getName());
                                    }
                                    else {
                                        Log.d("Fetched Model Numbers", modelNoList.toString());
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
                                    }

                                    //Toast.makeText(context, ""+device, Toast.LENGTH_SHORT).show();
                                }

                            }
                        }

                    }
                }
            };

            // Register the BroadcastReceiver for the ACTION_FOUND intent

            IntentFilter filter = new IntentFilter(BluetoothDevice.ACTION_FOUND);
            registerReceiver(receiver, filter);

            // Start device discovery
            bluetoothAdapter.startDiscovery();
            */
            bluetoothAdapter.startDiscovery();
            if (ActivityCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this,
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

        } else {
            Toast.makeText(LabelPrintingESCAndCPCLActivity.this, languageFile.get_blueMap(language_code), Toast.LENGTH_SHORT).show();
        }



        Dialog mDialouge = new Dialog(LabelPrintingESCAndCPCLActivity.this);
        mDialouge.requestWindowFeature(Window.FEATURE_NO_TITLE);
        mDialouge.setContentView(R.layout.initilizeallinformation);
        TextView web_print=(TextView)mDialouge.findViewById(R.id.web_print);
        web_print.setText(languageFile.get_Sync(language_code));
        TextView web_print2=(TextView)mDialouge.findViewById(R.id.web_print2);
        web_print2.setText(languageFile.get_Sync_Message(language_code));
        mDialouge.getWindow().setBackgroundDrawable(new ColorDrawable(Color.TRANSPARENT));
        Handler handler = new Handler();
        handler.postDelayed(new Runnable() {
            @Override
            public void run() {
                //  if(listView.le)

                mDialouge.dismiss();
                int itemCount = deviceAdapter.getCount();
                Toasty.success(getApplicationContext(), languageFile.getDone_Map(language_code), Toasty.LENGTH_SHORT, true).show();


            }
        }, 3500);


        mDialouge.create();
        ;
        mDialouge.show();

    }


    private void connectFirst(String blueMac, double width, double height) {

        if(!BlueState) {
            tvSerBindStatus.setText(R.string.bluetoothmain_connecting);

            BluetoothDevice device = mBluetoothAdapter.getRemoteDevice(blueMac.toString());

            try {

                socket = device.createRfcommSocketToServiceRecord(MY_UUID);
                meServerSocketall = mBluetoothAdapter.listenUsingRfcommWithServiceRecord(
                        "angenlblue", MY_UUID);
                Log.e(TAG, blueMac.toString());
                socket.connect();
                // Toast.makeText(LabelPrintingActivity.this, "ffffff", Toast.LENGTH_SHORT).show();
                // printImage2(blueMac, width, height);




            } catch (IOException e) {
                Log.e(TAG, "e");
            }
            Log.e(TAG,"6"+BlueState);

            tvSerBindStatus.setText(R.string.bluetoothmain_devicenotconnect);
            // Toast.makeText(LabelPrintingActivity.this, "Ariful"+socket, Toast.LENGTH_SHORT).show();


        }

        else if(BlueState&& !BlueMac.equals(blueMac))
        {
            BlueState=false;
            BlueMac="";
            BlueName="";


            tvSerBindStatus.setText(R.string.bluetoothmain_connecting);
            BluetoothDevice device = mBluetoothAdapter.getRemoteDevice(blueMac.toString());
            try {
                socket = device.createRfcommSocketToServiceRecord(MY_UUID);
                meServerSocketall = mBluetoothAdapter.listenUsingRfcommWithServiceRecord(
                        "angenlblue", MY_UUID);
                socket.connect();


                Log.e(TAG,"6.5");

            } catch (IOException e) {
                Log.e(TAG, "e");
            }
            tvSerBindStatus.setText("R.string.bluetoothmain_devicenotconnect");
            Log.e(TAG,"7"+blueMac);
        }
        else
        {

            // Toast.makeText(LabelPrintingActivity.this, getString(R.string.bluetoothmain_connect)+"BlueName", Toast.LENGTH_SHORT).show();

            tvSerBindStatus.setText(R.string.bluetoothmain_connect+BlueName);

            Log.e(TAG,"8"+blueMac);

            new Handler().postDelayed(new Runnable() {
                @Override
                public void run() {

                    if(socket==null)
                    {
                        if (BlueState == true)
                        {
                            try {
                                if(socketall.isConnected())
                                    socketall.close();
                                socketall=null;
                                socket = null;


                            } catch (IOException e222) {
                                Log.e("Arifu", ""+e222);
                            }

                        }

                        //finish();
                        // Toast.makeText(LabelPrintingActivity.this, "Not Connected"+socketall, Toast.LENGTH_SHORT).show();
                        BluetoothDevice device = mBluetoothAdapter.getRemoteDevice(blueMac.toString());

                        try {

                            socket = device.createRfcommSocketToServiceRecord(MY_UUID);
                            meServerSocketall = mBluetoothAdapter.listenUsingRfcommWithServiceRecord(
                                    "angenlblue", MY_UUID);
                            Log.e(TAG, blueMac.toString());
                            socket.connect();
                            // Toast.makeText(LabelPrintingActivity.this, "ffffff", Toast.LENGTH_SHORT).show();
                            // printImage2(blueMac, width, height);




                        } catch (IOException e) {
                            Log.e(TAG, "e");
                        }
                        // Toast.makeText(LabelPrintingActivity.this, "SS"+socketall, Toast.LENGTH_SHORT).show();

                    }
                    else{
                        socketall=socket;
                        //Toast.makeText(LabelPrintingActivity.this, "MyConenction"+socketall, Toast.LENGTH_SHORT).show();
                        if (print_commandFromApi.toString().toString().toLowerCase().toString().contains("cpcl")) {
                            sign_up_progress_bar.setVisibility(View.GONE);

                            mDialouge2222.dismiss();
                            printImage1(blueMac, width, height);
                        }
                        else if (print_commandFromApi.toString().toString().toLowerCase().toString().contains("esc"))
                        {
                            if(print_commandFromApi.toString().toString().toLowerCase().toString().contains("esc"))
                            {
                                sign_up_progress_bar.setVisibility(View.GONE);
                                mDialouge2222.dismiss();

                                printImage2(blueMac, width, height);
                            }
                            else
                            {
                                sign_up_progress_bar.setVisibility(View.GONE);

                                mDialouge2222.dismiss();
                                printImage1(blueMac, width, height);
                            }
                        }


                    }
                }
            },1000);
        }

    }

    private void initData() {
        mDatas=new ArrayList<>();
        mRssis=new ArrayList<>();
        mAdapter=new BleAdapter(LabelPrintingESCAndCPCLActivity.this,mDatas,mRssis);
        bleListView.setAdapter(mAdapter);
        mAdapter.notifyDataSetChanged();
    }

    private void intView(){
        ivSerBleStatus.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {



                PackageManager pm = LabelPrintingESCAndCPCLActivity.this.getPackageManager();
                if (pm.hasSystemFeature(PackageManager.FEATURE_PC))
                {


                }
                else{

                    if (ContextCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this, Manifest.permission.ACCESS_FINE_LOCATION)
                            != PackageManager.PERMISSION_GRANTED) {//未开启定位权限

                        ActivityCompat.requestPermissions(LabelPrintingESCAndCPCLActivity.this, new String[]{Manifest.permission.ACCESS_FINE_LOCATION}, 200);
                    } else {

                    }
                    LocationManager locationManager = (LocationManager) LabelPrintingESCAndCPCLActivity.this.getSystemService(Context.LOCATION_SERVICE);
                    boolean network = locationManager.isProviderEnabled(LocationManager.NETWORK_PROVIDER);
                    if (!isGpsAble(locationManager)||!network) {

                        Toast.makeText(LabelPrintingESCAndCPCLActivity.this, getString(R.string.bluetoothmain_opengps)+"", Toast.LENGTH_SHORT).show();
                        openGPS2();
                    }
                    else{

                    }
                }



            }
        });





    }

    private boolean isScaning=false;
    private  void serchBlueTooth()
    {
        if (mBluetoothAdapter.getScanMode() != BluetoothAdapter.SCAN_MODE_CONNECTABLE_DISCOVERABLE) //不在可被搜索的范围
        {
            Intent discoverableIntent = new Intent(BluetoothAdapter.ACTION_REQUEST_DISCOVERABLE);
            discoverableIntent.putExtra(BluetoothAdapter.EXTRA_DISCOVERABLE_DURATION, 0);//设置本机蓝牙在300秒内可见
            startActivity(discoverableIntent);
        }
        if (mBluetoothAdapter.isDiscovering()) {
            //判断蓝牙是否正在扫描，如果是调用取消扫描方法；如果不是，则开始扫描
            mBluetoothAdapter.cancelDiscovery();
            isScaning=false;
            pbSearchBle.setVisibility(View.GONE);
            //tvSerBindStatus.setText("Search completed");//搜索已停止
            tvSerBindStatus.setText(R.string.bluetoothmain_complete);//搜索已停止
            Log.e(TAG,"3"+BlueState);
            //stateBlueTooth();
            if(BlueState==true)
                //tvSerBindStatus.setText("Connected "+BlueName);//已连接
                tvSerBindStatus.setText(R.string.bluetoothmain_connect+BlueName);//已连接

            else
                //tvSerBindStatus.setText("Devices not connected");//没连接设备
                tvSerBindStatus.setText(R.string.bluetoothmain_devicenotconnect);//没连接设备
            //onDestroy();
        } else {
            mBluetoothAdapter.startDiscovery();
            isScaning=true;
            pbSearchBle.setVisibility(View.VISIBLE);
            //tvSerBindStatus.setText("Searching devices");//正在搜索
            tvSerBindStatus.setText(R.string.bluetoothmain_search);//正在搜索
            Log.e(TAG,"1正在搜索");
            Log.e(TAG,"2"+BlueState);
            IntentFilter intentFilter = new IntentFilter(BluetoothDevice.ACTION_FOUND);//注册广播接收信号
            registerReceiver(bluetoothReceiver, intentFilter);//用BroadcastReceiver 来取得结果
        }
        //onDestroy();


    }

/*

    private final BroadcastReceiver bluetoothReceiver = new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
            String action = intent.getAction();

            Log.e(TAG,"BBBBBBBBBBBBBBB");
            if (BluetoothDevice.ACTION_FOUND.equals(action)) {
                BluetoothDevice device = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);
                Log.e(TAG,"设备名："+device.getName()+"\n" +"设备地址："+device.getAddress() + "\n");//将搜索到的蓝牙名称和地址添加到列表。
                if (!mDatas.contains(device)){
                    mDatas.add(device);
                    mRssis.add(i++);
                    mAdapter.notifyDataSetChanged();
                }
            }

        }
    };
 */

    private final BroadcastReceiver bluetoothReceiver = new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
            String action = intent.getAction();

            Log.e(TAG,"BBBBBBBBBBBBBBB");
            if (BluetoothDevice.ACTION_FOUND.equals(action)) {
                BluetoothDevice device = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);
                Log.e(TAG,"DDDDDDDArifulll："+device.getName()+"\n" +"设备地址："+device.getAddress() + "\n");//将搜索到的蓝牙名称和地址添加到列表。
                if (!mDatas.contains(device)){
                    Log.d("Numbers111111", modelNoList.toString());
                    if (device.getName() != null && device.getAddress()!=null)
                    {
                        if (device.getName().toString().contains("BLE"))
                        {
                            Log.e("getBLE",""+device.getName());
                        }
                        else{

                            String  device_name = device.getName();
                            String[] parts = device_name.split("-");


                            if (parts.length > 2) {

                                String modifiedString = parts[0] + "-" + parts[1];
                                if (modelNoList.contains(modifiedString))
                                {
                                    mDatas.add(device);
                                    mRssis.add(i++);
                                    mAdapter.notifyDataSetChanged();

                                    deviceAdapter.add(device);
                                    deviceAdapter.notifyDataSetChanged();
                                    System.out.println("Modified : " + modifiedString);
                                    System.out.println("mDatas : " + mDatas);
                                    System.out.println("deviceAdapter : " + deviceAdapter);
                                }


                                System.out.println("Modified String: " + modifiedString);
                            }
                            else if(parts.length == 2)
                            {
                                String modifiedString = parts[0] ;
                                System.out.println("Second : " + parts.length+" Device "+device_name);
                                if (modelNoList.contains(modifiedString))
                                {
                                    mDatas.add(device);
                                    mRssis.add(i++);
                                    mAdapter.notifyDataSetChanged();

                                    deviceAdapter.add(device);
                                    deviceAdapter.notifyDataSetChanged();
                                    System.out.println("Modified1 : " + modifiedString);
                                    System.out.println("mDatas 1: " + mDatas);
                                    System.out.println("deviceAdapter1 : " + deviceAdapter);
                                }


                                System.out.println("Modified String1: " + modifiedString);
                                System.out.println("geett11");
                            }else {
                                // Handle the case when there are not enough parts
                                System.out.println("Invalid input format");
                            }

                        }

                    }



                }
            }

        }
    };
    private void ThreadStateBlueTooth()
    {
        mHandler.postDelayed(new Runnable() {
            @Override
            public void run() {
                stateBlueTooth();
            }
        }, 500);

    }
    private void  stateBlueTooth() {
        //IntentFilter intentFilter1= new IntentFilter(BluetoothDevice.ACTION_ACL_CONNECTED);//注册广播连接状态
        IntentFilter intentFilter1 = new IntentFilter();
        intentFilter1.addAction(BluetoothAdapter.ACTION_STATE_CHANGED);
        intentFilter1.addAction(BluetoothDevice.ACTION_ACL_CONNECTED);
        intentFilter1.addAction(BluetoothDevice.ACTION_ACL_DISCONNECTED);
        intentFilter1.addAction(BluetoothDevice.ACTION_ACL_DISCONNECT_REQUESTED);

        registerReceiver(bluetoothState, intentFilter1);//用BroadcastReceiver 来取得结果
    }

    private final BroadcastReceiver bluetoothState = new BroadcastReceiver() {
        @Override

        public void onReceive(Context context, Intent intent) {

            String action = intent.getAction();
            BluetoothDevice device =intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);


            Log.e(TAG,"16"+action);

            if(action!=null)
                switch (action)
                {
                    case BluetoothAdapter.ACTION_STATE_CHANGED:
                        int blueState=intent.getIntExtra(BluetoothAdapter.EXTRA_STATE,0);
                        switch (blueState)
                        {
                            case BluetoothAdapter.STATE_ON:
                                BlueState=false;
                                BlueMac="";
                                BlueName="";
                                Log.e(TAG,"10蓝牙已经打开了");
                                //tvSerBindStatus.setText("ON");//已打开
                                tvSerBindStatus.setText(R.string.bluetoothmain_on);//已打开
                                break;
                            case BluetoothAdapter.STATE_OFF:
                                Log.e(TAG,"11蓝牙已经关闭了");
                                BlueState=false;
                                BlueMac="";
                                BlueName="";
                                //tvSerBindStatus.setText("OFF");//已关闭
                                tvSerBindStatus.setText(R.string.bluetoothmain_off);//已关闭
                                break;
                            case BluetoothAdapter.STATE_DISCONNECTED:
                                Log.e(TAG,"17"+action);
                                BlueState=false;
                                BlueMac="";
                                BlueName="";


                                //tvSerBindStatus.setText("Disconnected");//已断开
                                tvSerBindStatus.setText(R.string.bluetoothmain_disconnect);//已断开
                                break;
                            case BluetoothAdapter.STATE_DISCONNECTING:
                                Log.e(TAG,"18"+action);
                                BlueState=false;
                                BlueMac="";
                                BlueName="";
                                mDialouge2222.dismiss();
                                sign_up_progress_bar.setVisibility(View.GONE);

                                //tvSerBindStatus.setText("Disconnected");//已断开
                                tvSerBindStatus.setText(R.string.bluetoothmain_disconnect);//已断开
                                break;
                        }
                        Log.e(TAG,"12-----------");
                        break;
                    case BluetoothDevice.ACTION_ACL_CONNECTED:

                        Log.e(TAG,"13已连接");
                        BlueMac=device.getAddress().toString();
                        BlueName=device.getName().toString();

                        //tvSerBindStatus.setText("Connected "+ device.getName().toString());//已连接
                        tvSerBindStatus.setText(R.string.bluetoothmain_connect+ device.getName().toString());//已连接
                        BlueState=true;
                        new Handler().postDelayed(new Runnable() {
                            @Override
                            public void run() {
                                //Display1.setText("停止搜索");
                                if(socket==null)
                                {
                                    //Intent intent=new Intent(BlueToothMainActivity.this, AngenlActivity.class);
                                    //startActivity(intent);
                                    // finish();


                                    //Toast.makeText(LabelPrintingActivity.this, "Printer Not Connected "+socketall, Toast.LENGTH_SHORT).show();
                                }
                                else{
                                    socketall=socket;

                                    //Intent intent=new Intent(BlueToothMainActivity.this, AngenlActivity.class);
                                    //startActivity(intent);
                                    // finish();
                                    //Toast.makeText(LabelPrintingActivity.this, "Printer Connected"+socketall, Toast.LENGTH_SHORT).show();
                                    getValues();
                                    String bluuu = mobile;
                                    double height = Double.parseDouble(myheight) ;
                                    double width = Double.parseDouble(mywidth) ;
                                    //printImage2(bluuu, width, height);
                                    if (print_commandFromApi.toString().toString().toLowerCase().toString().contains("cpcl")) {
                                        sign_up_progress_bar.setVisibility(View.GONE);
                                        mDialouge2222.dismiss();

                                        printImage1(bluuu, width, height);
                                    }
                                    else  if (print_commandFromApi.toString().toString().toLowerCase().toString().contains("esc"))
                                    {  mDialouge2222.dismiss();

                                        if(print_commandFromApi.toString().toString().toLowerCase().toString().contains("esc"))
                                        {
                                            sign_up_progress_bar.setVisibility(View.GONE);
                                            printImage2(bluuu, width, height);
                                        }
                                        else
                                        {
                                            sign_up_progress_bar.setVisibility(View.GONE);
                                            mDialouge2222.dismiss();

                                            printImage1(bluuu, width, height);
                                        }

                                    }
                                }
                            }
                        },1000);
                        break;
                    case BluetoothDevice.ACTION_ACL_DISCONNECTED:
                        Log.e(TAG,"14已经断开");
                        BlueState=false;
                        BlueMac="";
                        BlueName="";
                        mDialouge2222.dismiss();
                        sign_up_progress_bar.setVisibility(View.GONE);

                        if (BlueState == true)
                        {
                            BlueState=false;
                            BlueMac="";
                            BlueName="";

                            try {
                                if(socketall.isConnected())
                                    socketall.close();
                                socketall=null;
                                socket = null;


                            } catch (IOException e222) {
                                Log.e("Arifu", ""+e222);
                            }

                        }
                        else{
                            BlueState=false;
                            BlueMac="";
                            BlueName="";
                        }

                        if(socket==null)
                        {
                            Log.e(TAG, "null is sockey2");
                        }
                        if(socket==null)
                        {
                            Log.e(TAG, "null is sockey2");
                        }
                        getValues();
                        String BlueMac = mobile;
                        double  width = Double.parseDouble(mywidth);
                        double  height =  Double.parseDouble(myheight);
                        connectFirst(BlueMac, width, height);

                        //tvSerBindStatus.setText("Begin to connect");//请连接
                        tvSerBindStatus.setText(R.string.bluetoothmain_beginconnect);//请连接
                        break;
                    case BluetoothDevice.ACTION_ACL_DISCONNECT_REQUESTED:
                        Log.e(TAG,"19已经断开");
                        BlueState=false;
                        BlueMac="";
                        BlueName="";
                        //tvSerBindStatus.setText("Begin to connect");//请连接
                        tvSerBindStatus.setText(R.string.bluetoothmain_beginconnect);//请连接
                        break;

                }
            else
            {
                Log.e(TAG,"15null");
            }

        }
    };


    BluetoothAdapter.LeScanCallback scanCallback=new BluetoothAdapter.LeScanCallback() {
        @Override
        public void onLeScan(BluetoothDevice device, int rssi, byte[] scanRecord) {
            Log.e(TAG, device.getAddress());
            // Display3.setText(device.toString());



            BluetoothAdapter mBluetoothAdapter=BluetoothAdapter.getDefaultAdapter();
            String getName=mBluetoothAdapter.getName();
            Log.e(TAG, "qqq"+getName);
            tvSerBindStatus.setText(device.getAddress());

            tvSerBindStatus.setText(device.getName());
            //Log.e(TAG, Display4.toString());
            //if (!mDatas.contains(device)){
            String  LanYa ="2A:7B:8D:1F:7B:F3";
            String  LanYa1="2A:7B:8D:1F:7B:F3";
            //Display1.setText(LanYa);
            // String  DiZhi="DC:0D:30:43:DD:4B";
            String  DiZhi1="DC:0D:30:42:A6:3D";
            String  DiZhi2="47:E6:B6:8A:06:31";
            String  DiZhi3="11:17:B8:B9:78:D0";
            if (DiZhi.equals(device.getAddress().toString())){
                //mDatas.add(device);
                tvSerBindStatus.setText("1123");

                // Display2.setText(device.getAddress());
                //Display2.setText(device.getBondState());
                // mRssis.add(rssi);
                //mAdapter.notifyDataSetChanged();
            }
            if(LanYa1.equals(device.getAddress().toString())) {
                tvSerBindStatus.setText("5566");
                //Display2.setText(device.getName().toString());
            }
            if(LanYa1==device.getAddress()) {
                tvSerBindStatus.setText(device.getName());
            }
            if(LanYa1==device.getAddress()) {
                tvSerBindStatus.setText(device.getName());
            }

        }
    };

    public void printstart(View view) {



    }

    public void gesto(View view) {
        Log.e("AAAA","AAAAA");
        Log.e("MYY11Y",""+receivedImages.size());
        Log.e("MYY11Y",""+receivedImages.size());
        if (receivedImages.size()==1)
        {

        }
        else{
            currentImageIndex = (currentImageIndex + 1) % receivedImages.size();
            updateImageView(imageposit, receivedImages.get(currentImageIndex), Float.parseFloat("0")); // Rotate by 90 degrees
            int current_state_index_plus_one = currentImageIndex + 1;
            macdetailsgg.setText(""+current_state_index_plus_one+"/"+receivedImages.size());

        }
    }
    public  static  String print_commandFromApi = "esc";
    @Override
    public void onModelInfoFetched(int maxHight, int maxWidth, String command) {
        getValues();
        String BlueMac = mobile;
        double   width = Double.parseDouble(mywidth) / 8;
        double   height =  Double.parseDouble(myheight) / 8 ;
        print_commandFromApi = command;
        double  printermaxHight = Double.parseDouble(""+maxHight);
        double  printermaxWidth = Double.parseDouble(""+maxWidth);

        if (maxHight ==0 && command == "0" && maxWidth == 0)
        {  mDialouge2222.dismiss();

            Toast.makeText(LabelPrintingESCAndCPCLActivity.this, languageFile.getNoPrinterFound(language_code),
                    Toast.LENGTH_LONG).show();
        }
        else{
            if ((height > printermaxHight) || (width > printermaxWidth))
            {
                mDialouge2222.dismiss();
                AlertDialog.Builder alertPrinterSettings = new AlertDialog.Builder(LabelPrintingESCAndCPCLActivity.this);
                alertPrinterSettings.setTitle(languageFile.get_warninig(language_code))
                        .setMessage(languageFile.getCannotPrint(language_code))
                        .setPositiveButton(languageFile.getOkPrint(language_code), new DialogInterface.OnClickListener() {
                            @Override
                            public void onClick(DialogInterface dialog, int which) {
                                dialog.dismiss();
                                finish();
                            }
                        }).create().show();
            }
            else{
                getValues();

                SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), ""+quantityProductPage_speed.getText().toString(), "speed");
                SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), ""+progressbarsechk.getText().toString(), "density");
                SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), ""+color_detect.toString(), "constract");
                if (print_commandFromApi.toLowerCase().toString().contains("cpcl")) {

                    String sessionname = quantityProductPage_speed.getText().toString();
                    String sessionmobile = progressbarsechk.getText().toString();
                    String sessionphoto = "photo";
                    String sessionemail = "email";
                    ZoneId z = ZoneId.of("Asia/Dhaka");
                    LocalDate today = LocalDate.now(z);
                    String sessionusername = "" + today;
                    scason2.createLoginSession(sessionname, sessionemail, sessionmobile, sessionphoto, sessionusername);
                    double  width1 = Double.parseDouble(mywidth);
                    double  height1 =  Double.parseDouble(myheight);

                    Log.e("cpcldolon",""+BlueMac);
                    continue_print = 1;
                    os =null;

                    connectFirst(BlueMac, width1, height1);
                } else  {

                    if(print_commandFromApi.toLowerCase().toString().contains("esc"))
                    {
                        double  width1 = Double.parseDouble(mywidth);
                        double  height1 =  Double.parseDouble(myheight);
                        getValues();

                        String sessionname = name;
                        String sessionmobile = mobile;
                        String sessionphoto = "" + quantityProductPage_speed.getText().toString();
                        String sessionemail = "" + progressbarsechk.getText().toString();
                        ZoneId z = ZoneId.of("Asia/Dhaka");
                        LocalDate today = LocalDate.now(z);
                        String sessionusername = "" + today;
                        session.createLoginSession(sessionname, sessionemail, sessionmobile, sessionphoto, sessionusername);


                        int n = Integer.parseInt(edittextquantityProductPage.getText().toString())+1;
                        String check_mac = macaddresssname.getText().toString();
                        Log.e("Mac and Blue",""+check_mac+""+BlueMac);
                        continue_print = 1;
                        //printImage2(BlueMac, width, height);
                        os =null;

                        connectFirst(BlueMac, width1, height1);
                    }else
                    {
                        String sessionname = quantityProductPage_speed.getText().toString();
                        String sessionmobile = progressbarsechk.getText().toString();
                        String sessionphoto = "photo";
                        String sessionemail = "email";
                        ZoneId z = ZoneId.of("Asia/Dhaka");
                        LocalDate today = LocalDate.now(z);
                        String sessionusername = "" + today;
                        scason2.createLoginSession(sessionname, sessionemail, sessionmobile, sessionphoto, sessionusername);
                        double  width1 = Double.parseDouble(mywidth);
                        double  height1 =  Double.parseDouble(myheight);

                        Log.e("cpcldolon",""+BlueMac);
                        continue_print = 1;
                        os =null;

                        connectFirst(BlueMac, width1, height1);
                    }


                }
            }

        }


    }

    class UpdateTimer implements Runnable{
        public void run()
        {
            EventBus.getDefault().post(new FirstEvent(socket));
            handler=null;
//            if(handler!=null)
//                handler.postDelayed(this,UPDATE_EVERY);
        }
    }

    @Override
    protected void onStart() {
        super.onStart();


    }

    @Override
    protected void onDestroy()
    {
        //setSocket(socket);
        super.onDestroy();
        //setSocket(socket);
        if (BlueState == true)
        {
            BlueState=false;
            BlueMac="";
            BlueName="";

            try {
                if(socketall.isConnected())
                    socketall.close();
                socketall=null;
                socket = null;


            } catch (IOException e222) {
                Log.e("Arifu", ""+e222);
            }

        }
        else{
            BlueState=false;
            BlueMac="";
            BlueName="";
        }
        deviceAdapter.clear();
        mDatas.clear();
        mRssis.clear();

        if(bluetoothAdapter.isDiscovering())
        {
            bluetoothAdapter.cancelDiscovery();
        }
        if(socket==null)
        {
            Log.e(TAG, "null is sockey2");
        }
        else
            Log.e(TAG, "66666");
        unregisterReceiver(bluetoothState);

        if (ActivityCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
            if (bluetoothAdapter != null && bluetoothAdapter.isDiscovering()) {
                bluetoothAdapter.cancelDiscovery();
            }
        }
        else {
            if (bluetoothAdapter != null && bluetoothAdapter.isDiscovering()) {
                bluetoothAdapter.cancelDiscovery();
            }
        }
        //close

        if (ActivityCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
            if (bluetoothAdapter != null && bluetoothAdapter.isDiscovering()) {
                bluetoothAdapter.cancelDiscovery();
            }
        }
        else {
            if (bluetoothAdapter != null && bluetoothAdapter.isDiscovering()) {
                bluetoothAdapter.cancelDiscovery();
            }
        }

    }
    private void getLocation(Context context)
    {
        LocationManager locationManager = (LocationManager) context.getSystemService(Context.LOCATION_SERVICE);
        if (!isGpsAble(locationManager)) {
            //Toast.makeText(BlueToothMainActivity.this, "Bluetooth can be used after GPS is turned on", Toast.LENGTH_SHORT).show();
            Toast.makeText(LabelPrintingESCAndCPCLActivity.this, getString(R.string.bluetoothmain_opengps)+"", Toast.LENGTH_SHORT).show();
            openGPS2();
        }
        if (ActivityCompat.checkSelfPermission(this,
                Manifest.permission.ACCESS_FINE_LOCATION) != PackageManager.PERMISSION_GRANTED
                || ActivityCompat.checkSelfPermission(this,
                Manifest.permission.ACCESS_COARSE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
            String[] strings = {Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION};
            ActivityCompat.requestPermissions(this, strings, 18);
        }else {

        }
    }
    private boolean isGpsAble(LocationManager lm) {
        return lm.isProviderEnabled(LocationManager.GPS_PROVIDER) ? true : false;
    }
    private void openGPS2() {
        Intent intent = new Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS);
        startActivityForResult(intent, 100);
    }

    //================================================================
    //==============================================================
    //=====================Main Code ==============================




    private void checkingallpermission() {
        for (String permission : permissions) {
            if (checkSelfPermission(permission) != PackageManager.PERMISSION_GRANTED) {
                permissionsToRequest.add(permission);
            }
        }

        if (!permissionsToRequest.isEmpty()) {
            String[] permissionsArray = permissionsToRequest.toArray(new String[0]);
            requestPermissions(permissionsArray, REQUEST_PERMISSIONS);
        } else {
            //Toast.makeText(this, "Granted", Toast.LENGTH_SHORT).show();

            innit();
        }
    }

   /*
    private void checkdeviceandadd() {
        discoveryReceiver = new BroadcastReceiver() {
            @Override
            public void onReceive(Context context, Intent intent) {
                String action = intent.getAction();
                if (BluetoothDevice.ACTION_FOUND.equals(action)) {
                    BluetoothDevice device = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);
                    if (ActivityCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
                        if (device.getName() != null && device.getAddress()!=null) {
                            boolean isExsist = false;
                            String deviceAddress = device.getAddress();
                            for (int i = 0; i < deviceAdapter.getCount(); i++) {
                                BluetoothDevice existingDevice = deviceAdapter.getItem(i);
                                if (existingDevice != null && existingDevice.getAddress() != null &&
                                        existingDevice.getAddress().equals(deviceAddress)) {
                                    isExsist = true;
                                    break;
                                }
                            }
                            if (!isExsist)
                            {
                                deviceAdapter.add(device);
                                deviceAdapter.notifyDataSetChanged();
                            }

                        }
                    } else {
                        if (device.getName() != null && device.getAddress()!=null) {
                            boolean isExsist = false;
                            String deviceAddress = device.getAddress();
                            for (int i = 0; i < deviceAdapter.getCount(); i++) {
                                BluetoothDevice existingDevice = deviceAdapter.getItem(i);
                                if (existingDevice != null && existingDevice.getAddress() != null &&
                                        existingDevice.getAddress().equals(deviceAddress)) {
                                    isExsist = true;
                                    break;
                                }
                            }
                            if (!isExsist)
                            {
                                deviceAdapter.add(device);
                                deviceAdapter.notifyDataSetChanged();
                            }

                        }
                    }
                }
            }
        };
    }
    */

    private void checkdeviceandadd() {

        deviceAdapter = new BluetoothDeviceAdapter(LabelPrintingESCAndCPCLActivity.this,
                new ArrayList<>());
        listView.setAdapter(deviceAdapter);

        if (ActivityCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this,
                Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
            isScaning=true;
            mBluetoothAdapter.startDiscovery();
            deviceAdapter.clear();
            mDatas.clear();
            mRssis.clear();


            Log.e("alldevice","2"+BlueState);
            IntentFilter intentFilter = new IntentFilter(BluetoothDevice.ACTION_FOUND);
            registerReceiver(bluetoothReceiver, intentFilter);

        }
        else{
            isScaning=true;
            isScaning=true;
            mBluetoothAdapter.startDiscovery();
            deviceAdapter.clear();
            mDatas.clear();
            mRssis.clear();

            Log.e("alldevice","2"+BlueState);
            IntentFilter intentFilter = new IntentFilter(BluetoothDevice.ACTION_FOUND);
            registerReceiver(bluetoothReceiver, intentFilter);

        }

    }

    private void showing() {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION) !=
                PackageManager.PERMISSION_GRANTED ||
                ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION) !=
                        PackageManager.PERMISSION_GRANTED) {
            // Permissions are not granted, so request them
            ActivityCompat.requestPermissions(this,
                    new String[]{Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION},
                    REQUEST_CODE_PERMISSIONS);
        } else {
            deviceAdapter = new BluetoothDeviceAdapter(LabelPrintingESCAndCPCLActivity.this, new ArrayList<>());
            deviceAdapter = new BluetoothDeviceAdapter(LabelPrintingESCAndCPCLActivity.this, new ArrayList<>());
            listView = (ListView) bottomSheetDialog11.findViewById(R.id.list_view);
            listView.setAdapter(deviceAdapter);
            startDiscovery();
            bottomSheetDialog11.show();
        }

    }


    TextView macaddresssname;
    private void innit()
    {
        session = new UserSession(LabelPrintingESCAndCPCLActivity.this);
        scason2 = new UserSession2(LabelPrintingESCAndCPCLActivity.this);
        connectedornot = findViewById(R.id.connectedornot);
        getValues();

        BluetoothAdapter bluetoothAdapterq=BluetoothAdapter.getDefaultAdapter();
        if (bluetoothAdapterq == null) {
            // Device doesn't support Bluetooth
            return;
        }

        if (!bluetoothAdapterq.isEnabled()) {



            if (ContextCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_CONNECT)
                    != PackageManager.PERMISSION_GRANTED) {

                // BLUETOOTH_CONNECT permission has not been granted.
                if (ActivityCompat.shouldShowRequestPermissionRationale(this,
                        Manifest.permission.BLUETOOTH_CONNECT)) {

                    ActivityCompat.requestPermissions(this,
                            new String[]{Manifest.permission.BLUETOOTH_CONNECT},
                            REQUEST_BLUETOOTH_CONNECT);

                }
                else if (checkSelfPermission(Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
                    requestPermissions(new String[]{Manifest.permission.BLUETOOTH_SCAN}, REQUEST_BLUETOOTH_SCAN_PERMISSION);
                }
                else {

                    // BLUETOOTH_CONNECT permission has not been granted yet. Request it directly.
                    ActivityCompat.requestPermissions(this, new String[]{Manifest.permission.BLUETOOTH_CONNECT},
                            REQUEST_BLUETOOTH_CONNECT);
                }
            } else {

                // BLUETOOTH_CONNECT permissions are already granted.
                // You can now initiate a Bluetooth connection here.
                Intent enableBtIntent = new Intent(BluetoothAdapter.ACTION_REQUEST_ENABLE);
                startActivityForResult(enableBtIntent, REQUEST_ENABLE_BT);
            }

        }

        if (bluetoothAdapterq.isEnabled()) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                if (checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
                    requestPermissions(new String[]{Manifest.permission.ACCESS_FINE_LOCATION}, REQUEST_LOCATION_PERMISSION);
                }
                else if (checkSelfPermission(Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
                    requestPermissions(new String[]{Manifest.permission.BLUETOOTH_SCAN}, REQUEST_BLUETOOTH_SCAN_PERMISSION);
                }

                else {
                    session = new UserSession(LabelPrintingESCAndCPCLActivity.this);
                    scason2 = new UserSession2(LabelPrintingESCAndCPCLActivity.this);
                    getValues();
                    connectedornot = findViewById(R.id.connectedornot);
                    //Toast.makeText(this, "Tiki"+mobile, Toast.LENGTH_SHORT).show();
                    connectedornot = findViewById(R.id.connectedornot);
                    //   Toast.makeText(this, ""+mobile, Toast.LENGTH_SHORT).show();
                    intttt("mobile.toString()");
                    // Toast.makeText(this, ""+mobile, Toast.LENGTH_SHORT).show();
                }
            }
            else {
                //Toast.makeText(this, ""+mobile, Toast.LENGTH_SHORT).show();
            }
        }

        if (bluetoothAdapterq.isEnabled()) {
            if (ContextCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this, Manifest.permission.BLUETOOTH_CONNECT)
                    != PackageManager.PERMISSION_GRANTED) {
                // Permission is not granted, request it
                ActivityCompat.requestPermissions(LabelPrintingESCAndCPCLActivity.this,
                        new String[]{Manifest.permission.BLUETOOTH_CONNECT},
                        REQUEST_BLUETOOTH_CONNECT_PERMISSION);
            }
            else if (checkSelfPermission(Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
                requestPermissions(new String[]{Manifest.permission.BLUETOOTH_SCAN}, REQUEST_BLUETOOTH_SCAN_PERMISSION);
            }
            else {
                // Permission already granted, proceed with the operation
                // Start your Bluetooth operation or intent here
                if (!bluetoothAdapterq.isEnabled()) {
                    Intent enableBtIntent = new Intent(BluetoothAdapter.ACTION_REQUEST_ENABLE);
                    startActivityForResult(enableBtIntent, REQUEST_ENABLE_BT);
                    // Toast.makeText(this, "ddddd", Toast.LENGTH_SHORT).show();
                }

                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
                        ActivityCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION)
                                != PackageManager.PERMISSION_GRANTED) {
                    ActivityCompat.requestPermissions(this, new String[]{Manifest.permission.ACCESS_FINE_LOCATION}, REQUEST_LOCATION_PERMISSION);
                } else {
                    if (ContextCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_CONNECT)
                            != PackageManager.PERMISSION_GRANTED ||
                            ContextCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN)
                                    != PackageManager.PERMISSION_GRANTED) {

                        // Permissions are not granted, request them
                        ActivityCompat.requestPermissions(this,
                                new String[]{
                                        Manifest.permission.BLUETOOTH_CONNECT,
                                        Manifest.permission.BLUETOOTH_SCAN
                                },
                                REQUEST_BLUETOOTH_PERMISSIONS);
                    }
                    else if (checkSelfPermission(Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
                        requestPermissions(new String[]{Manifest.permission.BLUETOOTH_SCAN}, REQUEST_BLUETOOTH_SCAN_PERMISSION);
                    }
                    else {
                        if (ContextCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN)
                                != PackageManager.PERMISSION_GRANTED) {

                            // Permission is not granted, request it
                            ActivityCompat.requestPermissions(this,
                                    new String[]{Manifest.permission.BLUETOOTH_SCAN},
                                    REQUEST_BLUETOOTH_SCAN_PERMISSION);
                        }
                        else if (checkSelfPermission(Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
                            requestPermissions(new String[]{Manifest.permission.BLUETOOTH_SCAN}, REQUEST_BLUETOOTH_SCAN_PERMISSION);
                        }
                        else {
                            session = new UserSession(LabelPrintingESCAndCPCLActivity.this);
                            scason2 = new UserSession2(LabelPrintingESCAndCPCLActivity.this);
                            getValues();
                            connectedornot = findViewById(R.id.connectedornot);
                            //Toast.makeText(this, "Tiki"+mobile, Toast.LENGTH_SHORT).show();
                            connectedornot = findViewById(R.id.connectedornot);
                            // Toast.makeText(this, ""+mobile, Toast.LENGTH_SHORT).show();
                            intttt(mobile.toString());

                            // connectedornot.setText("Not Connected");
                            // connectedornot.setTextColor(Color.parseColor("#FF0000"));
                            //  Drawable icon = getResources().getDrawable(R.drawable.ic_not_connected);
                            //connectedornot.setCompoundDrawablesWithIntrinsicBounds(icon, null, null, null);
                            if (count==0)
                            {
                                //allpaireddevice();
                                //  getValues();
                                //Toast.makeText(this, ""+mobile, Toast.LENGTH_SHORT).show();
                                count++;
                            }
                            else {}

                            // startDiscovery();
                            //allpaireddevice();
                            // Permission already granted, proceed with the Bluetooth scanning operation
                        }

                        // Permissions already granted, proceed with the Bluetooth scanning operation
                    }
                    //
                }
            }
        } else {

        }

    }

    private static final int REQUEST_BLUETOOTH_CONNECT = 2;
    int count =0;
    /*
    private void alldevice() {
        //Toast.makeText(this, "TTT"+mobile, Toast.LENGTH_SHORT).show();

        deviceAdapter = new BluetoothDeviceAdapter(this, new ArrayList<>());
        listView.setAdapter(deviceAdapter);
        discoveryReceiver = new BroadcastReceiver() {
            @Override
            public void onReceive(Context context, Intent intent) {
                String action = intent.getAction();
                if (BluetoothDevice.ACTION_FOUND.equals(action)) {
                    BluetoothDevice device = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);

                    if (ActivityCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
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
                                deviceAdapter.add(device);
                                deviceAdapter.notifyDataSetChanged();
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
                                deviceAdapter.add(device);
                                deviceAdapter.notifyDataSetChanged();
//                                Toast.makeText(context, "" + device, Toast.LENGTH_SHORT).show();
                            }

                        }
                        // Toast.makeText(RaghHostActivity.this, "" + device.getName() + "\n" + device.getAddress(), Toast.LENGTH_SHORT).show();
                    }
                }
            }
        };
    }
     */

    private void alldevice() {

        if (ActivityCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this,
                Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
            mRssis.clear();
            mDatas.clear();
            bluetoothAdapter.startDiscovery();
            isScaning = false;
            isScaning=true;
            deviceAdapter.clear();

            Log.e("alldevice","2"+BlueState);
            IntentFilter intentFilter = new IntentFilter(BluetoothDevice.ACTION_FOUND);
            registerReceiver(bluetoothReceiver, intentFilter);

        }
        else{
            mRssis.clear();
            mDatas.clear();
            bluetoothAdapter.startDiscovery();
            isScaning = false;
            isScaning=true;
            deviceAdapter.clear();

            Log.e("alldevice","2"+BlueState);
            IntentFilter intentFilter = new IntentFilter(BluetoothDevice.ACTION_FOUND);
            registerReceiver(bluetoothReceiver, intentFilter);

        }


    }

    private void startDiscovery() {
       /*
        if (ActivityCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
            if (bluetoothAdapter.isDiscovering()) {
                bluetoothAdapter.cancelDiscovery();
            }
            bluetoothAdapter.startDiscovery();

            IntentFilter filter = new IntentFilter(BluetoothDevice.ACTION_FOUND);
            registerReceiver(discoveryReceiver, filter);
            alldevice();
            //  allpaireddevice();
        } else {
            if (bluetoothAdapter.isDiscovering()) {
                bluetoothAdapter.cancelDiscovery();
            }
            bluetoothAdapter.startDiscovery();

            IntentFilter filter = new IntentFilter(BluetoothDevice.ACTION_FOUND);
            registerReceiver(discoveryReceiver, filter);
            alldevice();

            //allpaireddevice();
        }
        */

        mDatas.clear();
        mRssis.clear();
        isScaning = false;
        if (ActivityCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
            if (bluetoothAdapter.isDiscovering()) {
                bluetoothAdapter.cancelDiscovery();
            }
            bluetoothAdapter.startDiscovery();

            //IntentFilter filter = new IntentFilter(BluetoothDevice.ACTION_FOUND);
            // registerReceiver(discoveryReceiver, filter);
            // start
            isScaning=true;

            IntentFilter intentFilter = new IntentFilter(BluetoothDevice.ACTION_FOUND);
            registerReceiver(bluetoothReceiver, intentFilter);
            alldevice();
            //  allpaireddevice();
        } else {
            if (bluetoothAdapter.isDiscovering()) {
                bluetoothAdapter.cancelDiscovery();
            }
            bluetoothAdapter.startDiscovery();

            //IntentFilter filter = new IntentFilter(BluetoothDevice.ACTION_FOUND);
            //registerReceiver(discoveryReceiver, filter);


// start
            isScaning=true;

            IntentFilter intentFilter = new IntentFilter(BluetoothDevice.ACTION_FOUND);
            registerReceiver(bluetoothReceiver, intentFilter);
            alldevice();
            //allpaireddevice();
        }

    }


    int REQUEST_BLUETOOTH_CONNECT_PERMISSION = 2;
    int REQUEST_BLUETOOTH_PERMISSIONS = 3;
    int REQUEST_CODE_PERMISSIONS = 36;
    @Override
    public void onRequestPermissionsResult(int requestCode, @NonNull String[] permissions, @NonNull int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode == REQUEST_BLUETOOTH_PERMISSION) {
            if (grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                // Permission granted, you can proceed with your Bluetooth operation
                enableBluetooth();
            } else {
                // Permission denied, handle the situation accordingly
            }
        }
       else  if (requestCode == REQUEST_PERMISSIONS) {
            boolean allPermissionsGranted = true;
            for (int result : grantResults) {
                if (result != PackageManager.PERMISSION_GRANTED) {
                    allPermissionsGranted = false;
                    break;
                }
            }

            if (allPermissionsGranted) {
                // All requested permissions are granted, proceed to the innit() function
                innit();
            } else {
                if (Build.VERSION.SDK_INT > Build.VERSION_CODES.Q) {
                    innit();
                    Toast.makeText(this, languageFile.get_denied(language_code), Toast.LENGTH_SHORT).show();
                } else {
                    innit();
                }
            }
        }
        else  if (requestCode==REQUEST_CODE_PERMISSIONS)
        {
            if (grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED
                    && grantResults[1] == PackageManager.PERMISSION_GRANTED) {
                checkdeviceandadd();
            } else {
                if (Build.VERSION.SDK_INT > Build.VERSION_CODES.Q) {
                    checkdeviceandadd();
                    Toast.makeText(this, languageFile.get_denied(language_code), Toast.LENGTH_SHORT).show();
                } else {
                    checkdeviceandadd();
                }
            }
        }
        else  if(requestCode==REQUEST_BLUETOOTH_CONNECT)
        {
            if (grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                // permission was granted, yay! Do the
                // Bluetooth-related task you need to do.

                // Since Bluetooth permission is granted, you can request to turn on Bluetooth
                Intent enableBtIntent = new Intent(BluetoothAdapter.ACTION_REQUEST_ENABLE);
                startActivityForResult(enableBtIntent, REQUEST_ENABLE_BT);

            } else {
                // permission denied, boo! Disable the
                // functionality that depends on this permission.
                // TODO: Disable the Bluetooth feature or inform the user about the lack of permission.
            }
        }
        else if (requestCode == REQUEST_LOCATION_PERMISSION) {
            if (grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                // Toast.makeText(this, "Location", Toast.LENGTH_SHORT).show();
                // startDiscovery();

                if (ContextCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this, Manifest.permission.BLUETOOTH_CONNECT)
                        != PackageManager.PERMISSION_GRANTED) {
                    // Permission is not granted, request it
                    ActivityCompat.requestPermissions(LabelPrintingESCAndCPCLActivity.this,
                            new String[]{Manifest.permission.BLUETOOTH_CONNECT},
                            REQUEST_BLUETOOTH_CONNECT_PERMISSION);
                    // Toast.makeText(this, "Locatiodddn", Toast.LENGTH_SHORT).show();


                } else {
                    // Permission already granted, proceed with the operation
                    // Start your Bluetooth operation or intent here
                    if (!bluetoothAdapter.isEnabled()) {
                        Intent enableBtIntent = new Intent(BluetoothAdapter.ACTION_REQUEST_ENABLE);
                        startActivityForResult(enableBtIntent, REQUEST_ENABLE_BT);
                    }

                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
                            ActivityCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION)
                                    != PackageManager.PERMISSION_GRANTED) {
                        ActivityCompat.requestPermissions(this, new String[]{Manifest.permission.ACCESS_FINE_LOCATION}, REQUEST_LOCATION_PERMISSION);
                    } else {
                        if (ContextCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_CONNECT)
                                != PackageManager.PERMISSION_GRANTED ||
                                ContextCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN)
                                        != PackageManager.PERMISSION_GRANTED) {

                            // Permissions are not granted, request them
                            ActivityCompat.requestPermissions(this,
                                    new String[]{
                                            Manifest.permission.BLUETOOTH_CONNECT,
                                            Manifest.permission.BLUETOOTH_SCAN
                                    },
                                    REQUEST_BLUETOOTH_PERMISSIONS);
                        } else {
                            startDiscovery();
                            //Toast.makeText(this, ""+mobile, Toast.LENGTH_SHORT).show();
                            // Toast.makeText(this, "Start", Toast.LENGTH_SHORT).show();
                            if (ContextCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN)
                                    != PackageManager.PERMISSION_GRANTED) {

                                // Permission is not granted, request it
                                ActivityCompat.requestPermissions(this,
                                        new String[]{Manifest.permission.BLUETOOTH_SCAN},
                                        REQUEST_BLUETOOTH_SCAN_PERMISSION);
                            } else {
                                startDiscovery();
                                //  Toast.makeText(this, ""+mobile, Toast.LENGTH_SHORT).show();
                                //  /(this, "hhhh", Toast.LENGTH_SHORT).show();
                                //alldevice();

                                // Permission already granted, proceed with the Bluetooth scanning operation
                            }

                            // Permissions already granted, proceed with the Bluetooth scanning operation
                        }
                        //
                    }
                }
            }
        } else if (requestCode == REQUEST_BLUETOOTH_CONNECT_PERMISSION) {
            if (grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                // Permission granted, proceed with the Bluetooth operation or intent
                alldevice();
            } else {
                if (Build.VERSION.SDK_INT > Build.VERSION_CODES.Q) {
                    alldevice();
                    Toast.makeText(this, languageFile.get_denied(language_code), Toast.LENGTH_SHORT).show();
                } else {
                    alldevice();

                }
            }
        } else if (requestCode == REQUEST_BLUETOOTH_PERMISSIONS) {
            if (grantResults.length > 0 &&
                    grantResults[0] == PackageManager.PERMISSION_GRANTED &&
                    grantResults[1] == PackageManager.PERMISSION_GRANTED) {
                alldevice();

                // Permissions granted, proceed with the Bluetooth scanning operation
            } else {
                if (Build.VERSION.SDK_INT > Build.VERSION_CODES.Q) {
                    alldevice();
                    Toast.makeText(this, languageFile.get_denied(language_code), Toast.LENGTH_SHORT).show();
                } else {
                    alldevice();

                }
            }
        } else if (requestCode == REQUEST_BLUETOOTH_SCAN_PERMISSION) {
            if (grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                alldevice();
                // Permission granted, proceed with the Bluetooth scanning operation
            } else {
                if (Build.VERSION.SDK_INT > Build.VERSION_CODES.Q) {
                    alldevice();
                    Toast.makeText(this, languageFile.get_denied(language_code), Toast.LENGTH_SHORT).show();
                } else {
                    alldevice();

                }
            }
        }
        else if (requestCode == REQUEST_BLUETOOTH_SCAN_PERMISSION1) {
            if (grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                alldevice();
                showing();
                // Permission granted, proceed with the Bluetooth scanning operation
            } else {
                // Permission denied, handle accordingly (e.g., show an explanation or disable functionality)
                if (Build.VERSION.SDK_INT > Build.VERSION_CODES.Q) {
                    alldevice();
                    showing();
                    Toast.makeText(this, languageFile.get_denied(language_code), Toast.LENGTH_SHORT).show();
                } else {
                    alldevice();
                    showing();
                }
            }
        }
    }
    int  REQUEST_BLUETOOTH_SCAN_PERMISSION1 = 56;
    public void decrement(View view) {
        int value = Integer.parseInt(edittextquantityProductPage.getText().toString());
        if (value==1) {
            Toasty.info(getApplicationContext(),languageFile.get_Print_Copy_min(language_code), Toast.LENGTH_SHORT,true).show();
            //  Toast.makeText(this, "", Toast.LENGTH_SHORT).show();
        }
        else{
            value=value-1;
            quantityProductPage.setText(""+value);
            edittextquantityProductPage.setText(""+value);
        }
    }
    public void increment(View view) {
        int value = Integer.parseInt(edittextquantityProductPage.getText().toString());
        if (value==299) {
            //Toasty.warning(getApplicationContext(),"It is the highest value. Print Copy value is not increment now.", Toast.LENGTH_SHORT,true).show();
            //Toast.makeText(this, "", Toast.LENGTH_SHORT).show();
        }
        else{
            value=value+1;
            quantityProductPage.setText(""+value);
            edittextquantityProductPage.setText(""+value);
        }
    }
    CountDownTimer countDownTimer,countDownTimer1;
    String hexString = "0x0";
    @Override
    public void onItemSelected(AdapterView<?> parent, View view, int position, long id) {
        if(parent.getId()==R.id.papertype)
        {
           // color_detect = parent.getItemAtPosition(position).toString();


            //Toast.makeText(this, ""+hexString, Toast.LENGTH_SHORT).show();

        }
    }
    @Override
    public void onNothingSelected(AdapterView<?> parent) {

    }
    public void decrement_speed(View view) {
        int value = Integer.parseInt(quantityProductPage_speed.getText().toString());
        if (value==1) {
            Toasty.info(getApplicationContext(),languageFile.get_print_speed_min(language_code), Toast.LENGTH_SHORT,true).show();
            //Toast.makeText(this, "It is the lowest value.Print speed value is not decrement now.", Toast.LENGTH_SHORT).show();
        }
        else{
            value=value-1;
            quantityProductPage_speed.setText(""+value);
        }
    }

    public void increment_speed(View view) {
        int value = Integer.parseInt(quantityProductPage_speed.getText().toString());
        if (value==6) {
            Toasty.warning(getApplicationContext(),languageFile.get_print_speed_max(language_code), Toast.LENGTH_SHORT,true).show();
            //   Toast.makeText(this, "", Toast.LENGTH_SHORT).show();
        }
        else{
            value=value+1;
            quantityProductPage_speed.setText(""+value);
        }
    }
    public void dialougeccc(View view) {
        finish();
        bitmapList.clear();;
        receivedImages.clear();
        mDatas.clear();
        mRssis.clear();
        deviceAdapter.clear();
        if(bluetoothAdapter.isDiscovering())
        {
            bluetoothAdapter.cancelDiscovery();
        }

        try {
            if (isConnected==true)
            {
                m5ocket.close();
                isConnected = false;
            }
            else{
                m5ocket.close();
                isConnected = false;
            }

        }catch (Exception e)
        {
            e.printStackTrace();
        }
        bitmapList.clear();;
        receivedImages.clear();
        //setSocket(socket);
        if (BlueState == true)
        {
            BlueState=false;
            BlueMac="";
            BlueName="";

            try {
                if(socketall.isConnected())
                    socketall.close();
                socketall=null;
                socket = null;


            } catch (IOException e222) {
                Log.e("Arifu", ""+e222);
            }

        }
        else{
            BlueState=false;
            BlueMac="";
            BlueName="";
        }

        if(socket==null)
        {
            Log.e(TAG, "null is sockey2");
        }
        else
            Log.e(TAG, "66666");


        if (ActivityCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
            if (bluetoothAdapter != null && bluetoothAdapter.isDiscovering()) {
                bluetoothAdapter.cancelDiscovery();
            }
        }
        else {
            if (bluetoothAdapter != null && bluetoothAdapter.isDiscovering()) {
                bluetoothAdapter.cancelDiscovery();
            }
        }
        //close

        if (ActivityCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
            if (bluetoothAdapter != null && bluetoothAdapter.isDiscovering()) {
                bluetoothAdapter.cancelDiscovery();
            }
        }
        else {
            if (bluetoothAdapter != null && bluetoothAdapter.isDiscovering()) {
                bluetoothAdapter.cancelDiscovery();
            }
        }
    }

    int bitmapHeight = 1080;
    OutputStream os = null;

    @Override
    public void onBackPressed() {
        finish();
        deviceAdapter.clear();
        mDatas.clear();
        mRssis.clear();
        bitmapList.clear();;
        receivedImages.clear();
        if(bluetoothAdapter.isDiscovering())
        {
            bluetoothAdapter.cancelDiscovery();
        }


        try {
            if (isConnected==true)
            {
                m5ocket.close();
                isConnected = false;
            }
            else{
                m5ocket.close();
                isConnected = false;
            }

        }catch (Exception e)
        {
            e.printStackTrace();
        }
        bitmapList.clear();;
        receivedImages.clear();
        //setSocket(socket);
        if (BlueState == true)
        {
            BlueState=false;
            BlueMac="";
            BlueName="";

            try {
                if(socketall.isConnected())
                    socketall.close();
                socketall=null;
                socket = null;


            } catch (IOException e222) {
                Log.e("Arifu", ""+e222);
            }

        }
        else{
            BlueState=false;
            BlueMac="";
            BlueName="";
        }

        if(socket==null)
        {
            Log.e(TAG, "null is sockey2");
        }
        else
            Log.e(TAG, "66666");


        if (ActivityCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
            if (bluetoothAdapter != null && bluetoothAdapter.isDiscovering()) {
                bluetoothAdapter.cancelDiscovery();
            }
        }
        else {
            if (bluetoothAdapter != null && bluetoothAdapter.isDiscovering()) {
                bluetoothAdapter.cancelDiscovery();
            }
        }
        //close

        if (ActivityCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
            if (bluetoothAdapter != null && bluetoothAdapter.isDiscovering()) {
                bluetoothAdapter.cancelDiscovery();
            }
        }
        else {
            if (bluetoothAdapter != null && bluetoothAdapter.isDiscovering()) {
                bluetoothAdapter.cancelDiscovery();
            }
        }

    }

    private byte[] getAngenlSendDateCpcl(Bitmap img,int PrintSpeed,int PrintDensity)
    {
        int width = img.getWidth();
        Log.e("Ariful77",""+width);
        //获取位图的宽
        if(width>832)
            width=832;
        //int  kkk = img.getHeight() / 8 ;
        //        int lll = kkk * 8 ;
        //Log.e("Ariful111",""+lll);
        //int height = Integer.parseInt(myheight__2) ;
        int height = img.getHeight() ;
        Log.e("Ariful88",""+height);
        Log.e("Ariful99",""+myheight);
        if(height>1080)//获取位图的高
            height=1080;
        int PrintSpeedNow=PrintSpeed;
        int PrintDensityNow=PrintDensity;
        int []pixels = new int[width * height];	//通过位图的大小创建像素点数组

        Byte[]Gray_Send;
        ArrayList<Byte> Gray_Arraylist;
        Gray_Arraylist=new ArrayList<Byte>();
        img.getPixels(pixels, 0, width, 0, 0, width, height);
        Log.e("Arif",""+img.getHeight());
        int alpha = 0xFF << 24;
        int []i_G=new int[13];
        int lineFlag=1;
        int []lineTimes=new int[7];//01234
        int lineMax=120;
        int lineFor=3;
        int []lineStart=new int[7];
        int []lineEnd=new int[7];


        int Send_Gray=0x00;
        int StartInt=0;
        char  StartWords=' ';
        StartInt=0x21;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x20;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x30;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x20;
        Gray_Arraylist.add((byte)StartInt);

        StartInt=0x32;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x30;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x30;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x20;
        Gray_Arraylist.add((byte)StartInt);

        StartInt=0x32;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x30;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x30;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x20;
        Gray_Arraylist.add((byte)StartInt);


        int qw=height/1000%10;
        //求百位
        int bw=height/100%10;
        //求十位
        int sw=height/10%10;
        //求个位
        int gw=height%10;
        if(qw!=0)
        {
            StartInt=qw+48;
            Gray_Arraylist.add((byte)StartInt);
            StartInt=bw+48;
            Gray_Arraylist.add((byte)StartInt);
            StartInt=sw+48;
            Gray_Arraylist.add((byte)StartInt);
            StartInt=gw+48;
            Gray_Arraylist.add((byte)StartInt);
        }
        else
        {
            if(bw!=0)
            {
                StartInt=bw+48;
                Gray_Arraylist.add((byte)StartInt);
                StartInt=sw+48;
                Gray_Arraylist.add((byte)StartInt);
                StartInt=gw+48;
                Gray_Arraylist.add((byte)StartInt);
            }
            else
            {
                StartInt=sw+48;
                Gray_Arraylist.add((byte)StartInt);
                StartInt=gw+48;
                Gray_Arraylist.add((byte)StartInt);
            }

        }

        StartInt=0x20;
        Gray_Arraylist.add((byte)StartInt);

        StartInt=0x31;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x20;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x0A;
        Gray_Arraylist.add((byte)StartInt);

        StartInt=0x50;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x57;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x20;
        Gray_Arraylist.add((byte)StartInt);

        int WqwX=width/1000%10;
        //求百位
        int WbwX=width/100%10;
        //求十位
        int WswX=width/10%10;
        //求个位
        int WgwX=width%10;

        if(WbwX!=0)
        {
            StartInt=WbwX+48;
            Gray_Arraylist.add((byte)StartInt);
            StartInt=WswX+48;
            Gray_Arraylist.add((byte)StartInt);
            StartInt=WgwX+48;
            Gray_Arraylist.add((byte)StartInt);
        }
        else
        {
            StartInt=WswX+48;
            Gray_Arraylist.add((byte)StartInt);
            StartInt=WgwX+48;
            Gray_Arraylist.add((byte)StartInt);
        }

        StartInt=0x0A;
        Gray_Arraylist.add((byte)StartInt);

        //=========DENSITY================
        //DENSITY

        StartWords='D';
        Gray_Arraylist.add((byte)StartWords);
        StartWords='E';
        Gray_Arraylist.add((byte)StartWords);
        StartWords='N';
        Gray_Arraylist.add((byte)StartWords);
        StartWords='S';
        Gray_Arraylist.add((byte)StartWords);
        StartWords='I';
        Gray_Arraylist.add((byte)StartWords);
        StartWords='T';
        Gray_Arraylist.add((byte)StartWords);
        StartWords='Y';
        Gray_Arraylist.add((byte)StartWords);
        StartInt=0x20;
        Gray_Arraylist.add((byte)StartInt);

        //求十位
        int DensitySw=PrintDensityNow/10%10;
        //求个位
        int DensityGw=PrintDensityNow%10;
        if(DensitySw!=0)
        {

            StartInt=DensitySw+48;
            Gray_Arraylist.add((byte)StartInt);
            StartInt=DensityGw+48;
            Gray_Arraylist.add((byte)StartInt);
        }
        else
        {

            StartInt=DensityGw+48;
            Gray_Arraylist.add((byte)StartInt);
        }

        StartInt=0x0A;
        Gray_Arraylist.add((byte)StartInt);

        //==========SPEED==============================================
        //SPEED
        StartWords='S';
        Gray_Arraylist.add((byte)StartWords);
        StartWords='P';
        Gray_Arraylist.add((byte)StartWords);
        StartWords='E';
        Gray_Arraylist.add((byte)StartWords);
        StartWords='E';
        Gray_Arraylist.add((byte)StartWords);
        StartWords='D';
        Gray_Arraylist.add((byte)StartWords);
        StartInt=0x20;
        Gray_Arraylist.add((byte)StartInt);

        //求十位
        int SpeedSw=PrintSpeedNow/10%10;
        //求个位
        int SpeedGw=PrintSpeedNow%10;
        if(SpeedSw!=0)
        {

            StartInt=SpeedSw+48;
            Gray_Arraylist.add((byte)StartInt);
            StartInt=SpeedGw+48;
            Gray_Arraylist.add((byte)StartInt);
        }
        else
        {

            StartInt=SpeedGw+48;
            Gray_Arraylist.add((byte)StartInt);
        }
        StartInt=0x0A;
        Gray_Arraylist.add((byte)StartInt);

        StartInt=0x43;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x47;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x20;
        Gray_Arraylist.add((byte)StartInt);



        //====================
        int Wqw=width/8/1000%10;
        //求百位
        int Wbw=width/8/100%10;
        //求十位
        int Wsw=width/8/10%10;
        //求个位
        int Wgw=width/8%10;

        if(Wbw!=0)
        {
            StartInt=Wbw+48;
            Gray_Arraylist.add((byte)StartInt);
            StartInt=Wsw+48;
            Gray_Arraylist.add((byte)StartInt);
            StartInt=Wgw+48;
            Gray_Arraylist.add((byte)StartInt);
        }
        else
        {
            StartInt=Wsw+48;
            Gray_Arraylist.add((byte)StartInt);
            StartInt=Wgw+48;
            Gray_Arraylist.add((byte)StartInt);
        }


        //=========================


        StartInt=0x20;
        Gray_Arraylist.add((byte)StartInt);


        if(qw!=0)
        {
            StartInt=qw+48;
            Gray_Arraylist.add((byte)StartInt);
            StartInt=bw+48;
            Gray_Arraylist.add((byte)StartInt);
            StartInt=sw+48;
            Gray_Arraylist.add((byte)StartInt);
            StartInt=gw+48;
            Gray_Arraylist.add((byte)StartInt);
        }
        else
        {
            if(bw!=0)
            {
                StartInt=bw+48;
                Gray_Arraylist.add((byte)StartInt);
                StartInt=sw+48;
                Gray_Arraylist.add((byte)StartInt);
                StartInt=gw+48;
                Gray_Arraylist.add((byte)StartInt);
            }
            else
            {
                StartInt=sw+48;
                Gray_Arraylist.add((byte)StartInt);
                StartInt=gw+48;
                Gray_Arraylist.add((byte)StartInt);
            }

        }

        StartInt=0x20;
        Gray_Arraylist.add((byte)StartInt);

        StartInt=0x30;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x20;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x30;//CG
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x20;
        Gray_Arraylist.add((byte)StartInt);

        int k=0;
        int Send_i=0;
        int mathFlag=0;
        int l_k=0;
        int l_n=0;
        int l_m=0;
        int lineFlagOK=0;
        int lineFlagOK_A=0;
        int lineFor_A=0;
        int j_x=0;
        int lineAdd=0;
        int lineAddMax=0;
        int line_i=0;
        int []lineNowAdd=new int[width];
        int []lineHang=new int[width];
        for(int i = 0; i < height; i++)
        {
            k=0;
            Send_i=0;
            for (int j = 0; j <width; j++)
            {
                int grey = pixels[width * i + j];
                int red = ((grey & 0x00FF0000) >> 16);
                int green = ((grey & 0x0000FF00) >> 8);
                int blue = (grey & 0x000000FF);

                grey = (int) ((float) red * 0.3 + (float) green * 0.59 + (float) blue * 0.11);

                if(grey>Integer.parseInt(color_detect))
                {
                    mathFlag=0;

                }
                else
                {
                    //bufImage[j]=0x01;
                    mathFlag=1;
                }

                k++;
                if(k==1)
                {
                    Send_i=0;
                    Send_i=Send_i+128*mathFlag;//mathFlag|0x80
                }
                else if(k==2)
                {
                    Send_i=Send_i+64*mathFlag;//mathFlag|0x40
                }
                else if(k==3)
                {
                    Send_i=Send_i+32*mathFlag;//mathFlag|0x20
                }
                else if(k==4)
                {
                    Send_i=Send_i+16*mathFlag;//mathFlag|0x10
                }
                else if(k==5)
                {
                    Send_i=Send_i+8*mathFlag;//mathFlag|0x08
                }
                else if(k==6)
                {
                    Send_i=Send_i+4*mathFlag;//mathFlag|0x04
                }
                else if(k==7)
                {
                    Send_i=Send_i+2*mathFlag;//mathFlag|0x02
                }
                else if(k==8)
                {
                    Send_i=Send_i+1*mathFlag;//mathFlag|0x01
                    Gray_Arraylist.add((byte)Send_i);

                    Send_i=0;
                    k=0;
                }
// =================================





                grey = alpha | (grey << 16) | (grey << 8) | grey;
                pixels[width * i + j] = grey;
            }
            int aBc=0;

        }

//        PR 0
//        FORM
//        PRINT
        //50 52 20 30 0A 46 4F 52 4D 0A 50 52 49 4E 54 0A
        StartInt=0x0A;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x50;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x52;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x20;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x30;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x0A;
        Gray_Arraylist.add((byte)StartInt);

        StartInt=0x46;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x4F;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x52;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x4D;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x0A;
        Gray_Arraylist.add((byte)StartInt);

        StartInt=0x50;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x52;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x49;//CG
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x4E;
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x54;//CG
        Gray_Arraylist.add((byte)StartInt);
        StartInt=0x0A;
        Gray_Arraylist.add((byte)StartInt);

        final byte[] sss=new byte[Gray_Arraylist.size()];
        Gray_Send=new Byte[Gray_Arraylist.size()];
        Gray_Arraylist.toArray(Gray_Send);
        for(int xx=0;xx<Gray_Send.length;xx++){
            sss[xx]=Gray_Send[xx];
        }



        return sss;

    }
    //copy
    private void printImage1(String bl, double mainimagewidth, double  mainimageheight) {
        mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
        mBluetoothAdapter = mBluetoothManager.getAdapter();
        String BlueMac = bl;
        final BluetoothDevice device = mBluetoothAdapter.getRemoteDevice(BlueMac);
        double  desiredWidth = mainimagewidth;
        double desiredHeight =mainimageheight;
        final Bitmap bitmap_gettt = bitmapList.get(0);
        desiredWidth = bitmap_gettt.getWidth();
        desiredHeight= bitmap_gettt.getHeight();



        Log.e("jjjj",""+desiredHeight);
        Log.e("jhhjjj",""+mainimagewidth);


        for(int kk = 0 ;kk < bitmapList.size();kk++)
        {
            final Bitmap bitmap = bitmapList.get(kk);
            final Bitmap resizedBitmap = Bitmap.createBitmap((int) desiredWidth, (int) desiredHeight, Bitmap.Config.ARGB_8888);
            Canvas canvas = new Canvas(resizedBitmap);
            Rect srcRect = new Rect(0, 0, bitmap.getWidth(), bitmap.getHeight());
            Rect destRect = new Rect(0, 0,(int) desiredWidth, (int) desiredHeight);
            canvas.drawBitmap(bitmap, srcRect, destRect, null);
            // imageposit.setImageBitmap(resizedBitmap);
            if(checking_on.isChecked())
            {
                int speed =Integer.parseInt(quantityProductPage_speed.getText().toString());
                int  density = Integer.parseInt(progressbarsechk.getText().toString());
              Bitmap  resizedBitmap1=convertGreyImgByFloyd(resizedBitmap);
                final byte[] bitmapGetByte=getAngenlSendDateCpcl(resizedBitmap1,speed,density);
                Thread thread = new Thread(new Runnable() {
                    @Override
                    public void run() {
                        try {
                            /// Toast.makeText(AssenTaskDounwActivity.this, "Done", Toast.LENGTH_SHORT).show();
                            if (ActivityCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this, Manifest.permission.BLUETOOTH_CONNECT)
                                    != PackageManager.PERMISSION_GRANTED) {
                                if(isConnected== false)
                                {

                                    // m5ocket.connect();




                                    for (int i=1;i<=Integer.parseInt(quantityProductPage.getText().toString());i++){
                                        m5ocket = socketall;
                                        os = m5ocket.getOutputStream();

//
                                        Log.e("Ariful2",""+bitmapGetByte);

                                        os.write(bitmapGetByte);
                                        os.flush();

                                        Log.e("Ariful3","Comne in this section"+os);
                                        Random random=new Random();
                                        int sendingnumber=random.nextInt(2);
                                        int mimisecond=sendingnumber*1000;
                                        if (os==null)
                                        {
                                            Toast.makeText(LabelPrintingESCAndCPCLActivity.this, "Output stream is null", Toast.LENGTH_SHORT).show();
                                        }
                                        else{
                                            new Handler(Looper.getMainLooper()).post(new Runnable() {
                                                @Override
                                                public void run() {
                                                    // write your code here
                                                    countDownTimer =new CountDownTimer(mimisecond,1000) {
                                                        @Override
                                                        public void onTick(long millisUntilFinished) {

                                                            double seconddd=millisUntilFinished/1000;
                                                            printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");


                                                        }

                                                        @Override
                                                        public void onFinish() {
                                                            try {

                                                            }catch (Exception e) {
                                                                e.printStackTrace();
                                                                Log.e("Ariful6",""+e.getMessage());
                                                            }
                                                            countDownTimer1=new CountDownTimer(1000,1000) {
                                                                @Override
                                                                public void onTick(long millisUntilFinished) {
                                                                    long second=  (millisUntilFinished/1000);
                                                                    int mysecond=Integer.parseInt(String.valueOf(second));
                                                                    double seconddd=millisUntilFinished/1000;
                                                                    printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");
                                                                }

                                                                @Override
                                                                public void onFinish() {
                                                                    Log.e("TestData",""+os);
                                                                    printtimer.setText(languageFile.get_Print(language_code));
                                                                    try {

                                                                        if (print_flag==0)
                                                                        {

                                                                            print_flag++;
                                                                        }
                                                                        else{

                                                                        }
                                                                        Log.e("Ariful7","Go to print");

                                                                    }catch (Exception e) {
                                                                        e.printStackTrace();
                                                                        Log.e("Ariful8",""+e.getMessage());
                                                                    }

                                                                    // Toasty.success(getApplicationContext(),languageFile.get_dataSendingMessage(language_code),Toasty.LENGTH_SHORT,true).show();
                                                                    return;
                                                                }
                                                            }.start();
                                                            countDownTimer1.start();


                                                        }
                                                    };
                                                    countDownTimer.start();
                                                }
                                            });
                                        }

                                    }
                                    isConnected=false;
                                    continue_print = 0;
                                }
                                else{

                                    for (int i=1;i<=Integer.parseInt(quantityProductPage.getText().toString());i++){


                                        Log.e("Ariful2",""+bitmapGetByte);

                                        os.write(bitmapGetByte);

                                        Log.e("Ariful3","Comne in this section"+os);
                                        Random random=new Random();
                                        int sendingnumber=random.nextInt(2);
                                        int mimisecond=sendingnumber*1000;
                                        new Handler(Looper.getMainLooper()).post(new Runnable() {
                                            @Override
                                            public void run() {
                                                // write your code here
                                                countDownTimer =new CountDownTimer(mimisecond,1000) {
                                                    @Override
                                                    public void onTick(long millisUntilFinished) {

                                                        double seconddd=millisUntilFinished/1000;
                                                        printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");


                                                    }

                                                    @Override
                                                    public void onFinish() {
                                                        try {

                                                        }catch (Exception e) {
                                                            e.printStackTrace();
                                                            Log.e("Ariful6",""+e.getMessage());
                                                        }
                                                        countDownTimer1=new CountDownTimer(1000,1000) {
                                                            @Override
                                                            public void onTick(long millisUntilFinished) {
                                                                long second=  (millisUntilFinished/1000);
                                                                int mysecond=Integer.parseInt(String.valueOf(second));
                                                                double seconddd=millisUntilFinished/1000;
                                                                printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");
                                                            }

                                                            @Override
                                                            public void onFinish() {
                                                                Log.e("TestData",""+os);
                                                                printtimer.setText(languageFile.get_Print(language_code));
                                                                try {


                                                                    os.flush();

                                                                    m5ocket.close();
                                                                    os=null;

                                                                    Log.e("Ariful7","Go to print");

                                                                }catch (Exception e) {
                                                                    e.printStackTrace();
                                                                    Log.e("Ariful8",""+e.getMessage());
                                                                }

                                                                //Toasty.success(getApplicationContext(),languageFile.get_dataSendingMessage(language_code),Toasty.LENGTH_SHORT,true).show();
                                                                return;
                                                            }
                                                        }.start();
                                                        countDownTimer1.start();


                                                    }
                                                };
                                                countDownTimer.start();
                                            }
                                        });
                                    }
                                    isConnected=false;
                                    continue_print = 0;
                                }






                            }
                            else {
                                if(isConnected== false)
                                {

                                    // m5ocket.connect();




                                    for (int i=1;i<=Integer.parseInt(quantityProductPage.getText().toString());i++){
                                        m5ocket = socketall;
                                        os = m5ocket.getOutputStream();

//
                                        Log.e("Ariful2",""+bitmapGetByte);

                                        os.write(bitmapGetByte);
                                        os.flush();

                                        Log.e("Ariful3","Comne in this section"+os);
                                        Random random=new Random();
                                        int sendingnumber=random.nextInt(2);
                                        int mimisecond=sendingnumber*1000;
                                        if (os==null)
                                        {
                                            Toast.makeText(LabelPrintingESCAndCPCLActivity.this, "Output stream is null", Toast.LENGTH_SHORT).show();
                                        }
                                        else{
                                            new Handler(Looper.getMainLooper()).post(new Runnable() {
                                                @Override
                                                public void run() {
                                                    // write your code here
                                                    countDownTimer =new CountDownTimer(mimisecond,1000) {
                                                        @Override
                                                        public void onTick(long millisUntilFinished) {

                                                            double seconddd=millisUntilFinished/1000;
                                                            printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");


                                                        }

                                                        @Override
                                                        public void onFinish() {
                                                            try {

                                                            }catch (Exception e) {
                                                                e.printStackTrace();
                                                                Log.e("Ariful6",""+e.getMessage());
                                                            }
                                                            countDownTimer1=new CountDownTimer(1000,1000) {
                                                                @Override
                                                                public void onTick(long millisUntilFinished) {
                                                                    long second=  (millisUntilFinished/1000);
                                                                    int mysecond=Integer.parseInt(String.valueOf(second));
                                                                    double seconddd=millisUntilFinished/1000;
                                                                    printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");
                                                                }

                                                                @Override
                                                                public void onFinish() {
                                                                    Log.e("TestData",""+os);
                                                                    printtimer.setText(languageFile.get_Print(language_code));
                                                                    try {

                                                                        if (print_flag==0)
                                                                        {

                                                                            print_flag++;
                                                                        }
                                                                        else{

                                                                        }
                                                                        Log.e("Ariful7","Go to print");

                                                                    }catch (Exception e) {
                                                                        e.printStackTrace();
                                                                        Log.e("Ariful8",""+e.getMessage());
                                                                    }

                                                                    // Toasty.success(getApplicationContext(),languageFile.get_dataSendingMessage(language_code),Toasty.LENGTH_SHORT,true).show();
                                                                    return;
                                                                }
                                                            }.start();
                                                            countDownTimer1.start();


                                                        }
                                                    };
                                                    countDownTimer.start();
                                                }
                                            });
                                        }

                                    }
                                    isConnected=false;
                                    continue_print = 0;
                                }
                                else{

                                    for (int i=1;i<=Integer.parseInt(quantityProductPage.getText().toString());i++){


                                        Log.e("Ariful2",""+bitmapGetByte);

                                        os.write(bitmapGetByte);

                                        Log.e("Ariful3","Comne in this section"+os);
                                        Random random=new Random();
                                        int sendingnumber=random.nextInt(2);
                                        int mimisecond=sendingnumber*1000;
                                        new Handler(Looper.getMainLooper()).post(new Runnable() {
                                            @Override
                                            public void run() {
                                                // write your code here
                                                countDownTimer =new CountDownTimer(mimisecond,1000) {
                                                    @Override
                                                    public void onTick(long millisUntilFinished) {

                                                        double seconddd=millisUntilFinished/1000;
                                                        printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");


                                                    }

                                                    @Override
                                                    public void onFinish() {
                                                        try {

                                                        }catch (Exception e) {
                                                            e.printStackTrace();
                                                            Log.e("Ariful6",""+e.getMessage());
                                                        }
                                                        countDownTimer1=new CountDownTimer(1000,1000) {
                                                            @Override
                                                            public void onTick(long millisUntilFinished) {
                                                                long second=  (millisUntilFinished/1000);
                                                                int mysecond=Integer.parseInt(String.valueOf(second));
                                                                double seconddd=millisUntilFinished/1000;
                                                                printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");
                                                            }

                                                            @Override
                                                            public void onFinish() {
                                                                Log.e("TestData",""+os);
                                                                printtimer.setText(languageFile.get_Print(language_code));
                                                                try {


                                                                    os.flush();

                                                                    m5ocket.close();
                                                                    os=null;

                                                                    Log.e("Ariful7","Go to print");

                                                                }catch (Exception e) {
                                                                    e.printStackTrace();
                                                                    Log.e("Ariful8",""+e.getMessage());
                                                                }

                                                                //Toasty.success(getApplicationContext(),languageFile.get_dataSendingMessage(language_code),Toasty.LENGTH_SHORT,true).show();
                                                                return;
                                                            }
                                                        }.start();
                                                        countDownTimer1.start();


                                                    }
                                                };
                                                countDownTimer.start();
                                            }
                                        });
                                    }
                                    isConnected=false;
                                    continue_print = 0;
                                }
                            }




                        } catch (IOException e) {

                            Log.e("Error : ",""+e.getMessage());
                            isConnected=false;
                            continue_print = 0;
                            View parentLayout = findViewById(android.R.id.content);
                            Snackbar.make(parentLayout, e.getMessage(), Snackbar.LENGTH_SHORT).show();

                        }


                    }
                });
                thread.start();//1
            }
            else{
                int speed =Integer.parseInt(quantityProductPage_speed.getText().toString());
                int  density = Integer.parseInt(progressbarsechk.getText().toString());

                final byte[] bitmapGetByte=getAngenlSendDateCpcl(resizedBitmap,speed,density);
                Thread thread = new Thread(new Runnable() {
                    @Override
                    public void run() {
                        try {
                            /// Toast.makeText(AssenTaskDounwActivity.this, "Done", Toast.LENGTH_SHORT).show();
                            if (ActivityCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this, Manifest.permission.BLUETOOTH_CONNECT)
                                    != PackageManager.PERMISSION_GRANTED) {
                                if(isConnected== false)
                                {

                                    // m5ocket.connect();




                                    for (int i=1;i<=Integer.parseInt(quantityProductPage.getText().toString());i++){
                                        m5ocket = socketall;
                                        os = m5ocket.getOutputStream();

//
                                        Log.e("Ariful2",""+bitmapGetByte);

                                        os.write(bitmapGetByte);
                                        os.flush();

                                        Log.e("Ariful3","Comne in this section"+os);
                                        Random random=new Random();
                                        int sendingnumber=random.nextInt(2);
                                        int mimisecond=sendingnumber*1000;
                                        if (os==null)
                                        {
                                            Toast.makeText(LabelPrintingESCAndCPCLActivity.this, "Output stream is null", Toast.LENGTH_SHORT).show();
                                        }
                                        else{
                                            new Handler(Looper.getMainLooper()).post(new Runnable() {
                                                @Override
                                                public void run() {
                                                    // write your code here
                                                    countDownTimer =new CountDownTimer(mimisecond,1000) {
                                                        @Override
                                                        public void onTick(long millisUntilFinished) {

                                                            double seconddd=millisUntilFinished/1000;
                                                            printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");


                                                        }

                                                        @Override
                                                        public void onFinish() {
                                                            try {

                                                            }catch (Exception e) {
                                                                e.printStackTrace();
                                                                Log.e("Ariful6",""+e.getMessage());
                                                            }
                                                            countDownTimer1=new CountDownTimer(1000,1000) {
                                                                @Override
                                                                public void onTick(long millisUntilFinished) {
                                                                    long second=  (millisUntilFinished/1000);
                                                                    int mysecond=Integer.parseInt(String.valueOf(second));
                                                                    double seconddd=millisUntilFinished/1000;
                                                                    printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");
                                                                }

                                                                @Override
                                                                public void onFinish() {
                                                                    Log.e("TestData",""+os);
                                                                    printtimer.setText(languageFile.get_Print(language_code));
                                                                    try {

                                                                        if (print_flag==0)
                                                                        {

                                                                            print_flag++;
                                                                        }
                                                                        else{

                                                                        }
                                                                        Log.e("Ariful7","Go to print");

                                                                    }catch (Exception e) {
                                                                        e.printStackTrace();
                                                                        Log.e("Ariful8",""+e.getMessage());
                                                                    }

                                                                    // Toasty.success(getApplicationContext(),languageFile.get_dataSendingMessage(language_code),Toasty.LENGTH_SHORT,true).show();
                                                                    return;
                                                                }
                                                            }.start();
                                                            countDownTimer1.start();


                                                        }
                                                    };
                                                    countDownTimer.start();
                                                }
                                            });
                                        }

                                    }
                                    isConnected=false;
                                    continue_print = 0;
                                }
                                else{

                                    for (int i=1;i<=Integer.parseInt(quantityProductPage.getText().toString());i++){


                                        Log.e("Ariful2",""+bitmapGetByte);

                                        os.write(bitmapGetByte);

                                        Log.e("Ariful3","Comne in this section"+os);
                                        Random random=new Random();
                                        int sendingnumber=random.nextInt(2);
                                        int mimisecond=sendingnumber*1000;
                                        new Handler(Looper.getMainLooper()).post(new Runnable() {
                                            @Override
                                            public void run() {
                                                // write your code here
                                                countDownTimer =new CountDownTimer(mimisecond,1000) {
                                                    @Override
                                                    public void onTick(long millisUntilFinished) {

                                                        double seconddd=millisUntilFinished/1000;
                                                        printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");


                                                    }

                                                    @Override
                                                    public void onFinish() {
                                                        try {

                                                        }catch (Exception e) {
                                                            e.printStackTrace();
                                                            Log.e("Ariful6",""+e.getMessage());
                                                        }
                                                        countDownTimer1=new CountDownTimer(1000,1000) {
                                                            @Override
                                                            public void onTick(long millisUntilFinished) {
                                                                long second=  (millisUntilFinished/1000);
                                                                int mysecond=Integer.parseInt(String.valueOf(second));
                                                                double seconddd=millisUntilFinished/1000;
                                                                printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");
                                                            }

                                                            @Override
                                                            public void onFinish() {
                                                                Log.e("TestData",""+os);
                                                                printtimer.setText(languageFile.get_Print(language_code));
                                                                try {


                                                                    os.flush();

                                                                    m5ocket.close();
                                                                    os=null;

                                                                    Log.e("Ariful7","Go to print");

                                                                }catch (Exception e) {
                                                                    e.printStackTrace();
                                                                    Log.e("Ariful8",""+e.getMessage());
                                                                }

                                                                //Toasty.success(getApplicationContext(),languageFile.get_dataSendingMessage(language_code),Toasty.LENGTH_SHORT,true).show();
                                                                return;
                                                            }
                                                        }.start();
                                                        countDownTimer1.start();


                                                    }
                                                };
                                                countDownTimer.start();
                                            }
                                        });
                                    }
                                    isConnected=false;
                                    continue_print = 0;
                                }






                            }
                            else {
                                if(isConnected== false)
                                {

                                    // m5ocket.connect();




                                    for (int i=1;i<=Integer.parseInt(quantityProductPage.getText().toString());i++){
                                        m5ocket = socketall;
                                        os = m5ocket.getOutputStream();

//
                                        Log.e("Ariful2",""+bitmapGetByte);

                                        os.write(bitmapGetByte);
                                        os.flush();

                                        Log.e("Ariful3","Comne in this section"+os);
                                        Random random=new Random();
                                        int sendingnumber=random.nextInt(2);
                                        int mimisecond=sendingnumber*1000;
                                        if (os==null)
                                        {
                                            Toast.makeText(LabelPrintingESCAndCPCLActivity.this, "Output stream is null", Toast.LENGTH_SHORT).show();
                                        }
                                        else{
                                            new Handler(Looper.getMainLooper()).post(new Runnable() {
                                                @Override
                                                public void run() {
                                                    // write your code here
                                                    countDownTimer =new CountDownTimer(mimisecond,1000) {
                                                        @Override
                                                        public void onTick(long millisUntilFinished) {

                                                            double seconddd=millisUntilFinished/1000;
                                                            printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");


                                                        }

                                                        @Override
                                                        public void onFinish() {
                                                            try {

                                                            }catch (Exception e) {
                                                                e.printStackTrace();
                                                                Log.e("Ariful6",""+e.getMessage());
                                                            }
                                                            countDownTimer1=new CountDownTimer(1000,1000) {
                                                                @Override
                                                                public void onTick(long millisUntilFinished) {
                                                                    long second=  (millisUntilFinished/1000);
                                                                    int mysecond=Integer.parseInt(String.valueOf(second));
                                                                    double seconddd=millisUntilFinished/1000;
                                                                    printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");
                                                                }

                                                                @Override
                                                                public void onFinish() {
                                                                    Log.e("TestData",""+os);
                                                                    printtimer.setText(languageFile.get_Print(language_code));
                                                                    try {

                                                                        if (print_flag==0)
                                                                        {

                                                                            print_flag++;
                                                                        }
                                                                        else{

                                                                        }
                                                                        Log.e("Ariful7","Go to print");

                                                                    }catch (Exception e) {
                                                                        e.printStackTrace();
                                                                        Log.e("Ariful8",""+e.getMessage());
                                                                    }

                                                                    // Toasty.success(getApplicationContext(),languageFile.get_dataSendingMessage(language_code),Toasty.LENGTH_SHORT,true).show();
                                                                    return;
                                                                }
                                                            }.start();
                                                            countDownTimer1.start();


                                                        }
                                                    };
                                                    countDownTimer.start();
                                                }
                                            });
                                        }

                                    }
                                    isConnected=false;
                                    continue_print = 0;
                                }
                                else{

                                    for (int i=1;i<=Integer.parseInt(quantityProductPage.getText().toString());i++){


                                        Log.e("Ariful2",""+bitmapGetByte);

                                        os.write(bitmapGetByte);

                                        Log.e("Ariful3","Comne in this section"+os);
                                        Random random=new Random();
                                        int sendingnumber=random.nextInt(2);
                                        int mimisecond=sendingnumber*1000;
                                        new Handler(Looper.getMainLooper()).post(new Runnable() {
                                            @Override
                                            public void run() {
                                                // write your code here
                                                countDownTimer =new CountDownTimer(mimisecond,1000) {
                                                    @Override
                                                    public void onTick(long millisUntilFinished) {

                                                        double seconddd=millisUntilFinished/1000;
                                                        printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");


                                                    }

                                                    @Override
                                                    public void onFinish() {
                                                        try {

                                                        }catch (Exception e) {
                                                            e.printStackTrace();
                                                            Log.e("Ariful6",""+e.getMessage());
                                                        }
                                                        countDownTimer1=new CountDownTimer(1000,1000) {
                                                            @Override
                                                            public void onTick(long millisUntilFinished) {
                                                                long second=  (millisUntilFinished/1000);
                                                                int mysecond=Integer.parseInt(String.valueOf(second));
                                                                double seconddd=millisUntilFinished/1000;
                                                                printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");
                                                            }

                                                            @Override
                                                            public void onFinish() {
                                                                Log.e("TestData",""+os);
                                                                printtimer.setText(languageFile.get_Print(language_code));
                                                                try {


                                                                    os.flush();

                                                                    m5ocket.close();
                                                                    os=null;

                                                                    Log.e("Ariful7","Go to print");

                                                                }catch (Exception e) {
                                                                    e.printStackTrace();
                                                                    Log.e("Ariful8",""+e.getMessage());
                                                                }

                                                                //Toasty.success(getApplicationContext(),languageFile.get_dataSendingMessage(language_code),Toasty.LENGTH_SHORT,true).show();
                                                                return;
                                                            }
                                                        }.start();
                                                        countDownTimer1.start();


                                                    }
                                                };
                                                countDownTimer.start();
                                            }
                                        });
                                    }
                                    isConnected=false;
                                    continue_print = 0;
                                }
                            }




                        } catch (IOException e) {

                            Log.e("Error : ",""+e.getMessage());
                            isConnected=false;
                            continue_print = 0;
                            View parentLayout = findViewById(android.R.id.content);
                            Snackbar.make(parentLayout, e.getMessage(), Snackbar.LENGTH_SHORT).show();

                        }


                    }
                });
                thread.start();//1
            }





            ///

            ////


        }






    }

//main

    @RequiresApi(api = Build.VERSION_CODES.O)


    boolean isConnected = false;
    private void printImage2(String bl,double mainimagewidth, double  mainimageheight) {
        //Toast.makeText(this, "get", Toast.LENGTH_SHORT).show();
        double  desiredWidth = mainimagewidth; // Replace with your desired width
        double desiredHeight = mainimageheight;
        final Bitmap bitmap_gettt = bitmapList.get(0);
        desiredWidth = bitmap_gettt.getWidth();
        desiredHeight= bitmap_gettt.getHeight();
        String BlueMac = bl;
        mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
        mBluetoothAdapter = mBluetoothManager.getAdapter();
        final BluetoothDevice device = mBluetoothAdapter.getRemoteDevice(BlueMac);
        int n = Integer.parseInt(edittextquantityProductPage.getText().toString())+0;
        int totalPrintCommands = n;
        mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
        mBluetoothAdapter = mBluetoothManager.getAdapter();

        for(int kk = 0 ;kk < bitmapList.size();kk++) {
            final Bitmap bitmap = bitmapList.get(kk);
             Bitmap resizedBitmap = Bitmap.createBitmap((int) desiredWidth, (int) desiredHeight, Bitmap.Config.ARGB_8888);
            Canvas canvas = new Canvas(resizedBitmap);
            Rect srcRect = new Rect(0, 0, bitmap.getWidth(), bitmap.getHeight());
            Rect destRect = new Rect(0, 0,(int) desiredWidth, (int) desiredHeight);
            canvas.drawBitmap(bitmap, srcRect, destRect, null);

            //bitmap

            float bitw = (float) mainimagewidth;
            float bith = (float)mainimageheight;

            float scax=bitw /bitmap.getWidth();
            float scaly=bith / bitmap.getHeight();

            Matrix matrix=new Matrix();
            matrix.postScale(scax,scaly);
            Bitmap resize=resizedBitmap; //Bitmap.createBitmap(bitmap,0,0,bitmap.getWidth(),bitmap.getHeight(),matrix,true);

            Bitmap copyBitmap = Bitmap.createBitmap(resize);
            if(checking_on.isChecked()){
                resizedBitmap = convertGreyImgByFloyd(resizedBitmap);

            }
            else{
                resizedBitmap = resizedBitmap;
            }

            final byte[] bitmapGetByte = BitmapToRGBbyteAA(resizedBitmap);//convertBitmapToRGBBytes (resize);


            if (isConnected==true)
            {
                Log.e("Connected","Connected");
                Thread thread = new Thread(new Runnable() {
                    @Override
                    public void run() {
                        try {
                            /// Toast.makeText(AssenTaskDounwActivity.this, "Done", Toast.LENGTH_SHORT).show();
                            if (ActivityCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {

                                int copiesPrinted = 0;

                                for(int i = 0; i<totalPrintCommands;i++)//angenl111
                                {
                                    Log.e("dolon22",""+i);
                                    os = socketall.getOutputStream();

                                    if(resize.getHeight()>bitmapHeight)
                                    {
                                        bitmapHeight=1080;
                                    }
                                    else
                                    {
                                        bitmapHeight=resize.getHeight();
                                    }
                                    bitmapWidth=resize.getWidth();
                                    Log.e("Ariful1",""+resize.getWidth());
                                    Log.e("Ariful2",""+resize.getHeight());
                                    Log.e("Ariful3",""+bitmap);
                                    Random random=new Random();
                                    int sendingnumber=random.nextInt(10);
                                    int mimisecond=sendingnumber*1000;


                                    new Handler(Looper.getMainLooper()).post(new Runnable() {
                                        @Override
                                        public void run() {
                                            // write your code here
                                            countDownTimer =new CountDownTimer(2000,1000) {
                                                @Override
                                                public void onTick(long millisUntilFinished) {

                                                    double seconddd=millisUntilFinished/1000;
                                                    printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");



                                                }

                                                @Override
                                                public void onFinish() {
                                                    try {



                                                        int StartInt=0;
                                                        int PrintSpeedNow=Integer.parseInt(quantityProductPage_speed.getText().toString());
                                                        int PrintDensityNow=Integer.parseInt(progressbarsechk.getText().toString());
                                                        int PrintPaperTypeNow=0;
                                                        StartInt=0x1d;
                                                        //Gray_Arraylist.add((byte)StartInt);
                                                        os.write((byte)StartInt);
                                                        StartInt=0x0e;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x1c;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x60;
                                                        os.write((byte)StartInt);
                                                        //check

                                                        //check

                                                        StartInt=0x4D;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x53;
                                                        os.write((byte)StartInt);
                                                        if(PrintSpeedNow==6)
                                                        {
                                                            // StartInt=0x01;//PrintSpeedNow
                                                            // StartInt=0x0b;
                                                            StartInt=0x06 ;
                                                            Log.e("Speed6","6");
                                                        }
                                                        if(PrintSpeedNow==5)
                                                        {
                                                            // StartInt=0x0b;
                                                            StartInt=0x05;

                                                        }
                                                        if(PrintSpeedNow==4)
                                                        {
                                                            //StartInt=0x15;
                                                            StartInt=0x04;
                                                        }
                                                        if(PrintSpeedNow==3)
                                                        {
                                                            //StartInt=0x1f;
                                                            StartInt=0x03;
                                                        }
                                                        if(PrintSpeedNow==2)
                                                        {
                                                            // StartInt=0x29;
                                                            StartInt=0x02;
                                                        }
                                                        if(PrintSpeedNow==1)
                                                        {
                                                            //StartInt=0x33;
                                                            StartInt=0x01;
                                                            // StartInt=0x29;

                                                            Log.e("Speed1","1");
                                                        }
                                                        os.write((byte)StartInt);
                                                        StartInt=0x1c;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x60;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x7E;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x7E;
                                                        os.write((byte)StartInt);
                                                        StartInt=PrintDensityNow+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        StartInt=0x1c;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x60;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x50;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x50;
                                                        os.write((byte)StartInt);
                                                        StartInt=PrintPaperTypeNow+0;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x1d;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x76;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x30;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x00;
                                                        os.write((byte)StartInt);
                                                        int widthH=bitmapWidth/8/256;
                                                        int widthL=bitmapWidth/8%256;
                                                        int heightH=bitmapHeight/256;
                                                        int heightL=bitmapHeight%256;
                                                        StartInt=widthL+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        StartInt=widthH+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        StartInt=heightL+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        StartInt=heightH+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        os.write(bitmapGetByte);
                                                        StartInt=0x1c;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x5e;
                                                        os.write((byte)StartInt);
                                                        Log.e("Ariful5","PrintCommand");
                                                   /*
                                                    StartInt=  Integer.parseInt(hexString.substring(2), 16);
                                                    os.write((byte)StartInt);
                                                    */



                                                    }catch (Exception e) {
                                                        e.printStackTrace();
                                                        Log.e("Ariful6",""+e.getMessage());
                                                    }
                                                    countDownTimer1=new CountDownTimer(1000,1000) {
                                                        @Override
                                                        public void onTick(long millisUntilFinished) {
                                                            long second=  (millisUntilFinished/1000);
                                                            int mysecond=Integer.parseInt(String.valueOf(second));



                                                        }

                                                        @Override
                                                        public void onFinish() {


                                                            printtimer.setText(languageFile.get_Print(language_code));
                                                            try {

                                                                os.flush();
                                                                //os.flush();
                                                                //m5ocket.close();

                                                                if (print_flag==0)
                                                                {
                                                                    // Store_Speed();
                                                                    print_flag++;
                                                                }
                                                                else{
                                                                    print_flag++;
                                                                }
                                                                Log.e("Ariful7","Go to print");

                                                            }catch (Exception e) {
                                                                e.printStackTrace();
                                                                Log.e("Ariful8",""+e.getMessage());
                                                            }




                                                            // Toasty.success(getApplicationContext(),"Data Sending Complete",Toasty.LENGTH_SHORT,true).show();
                                                            int kk =0;


                                                            return;
                                                        }
                                                    }.start();
                                                    countDownTimer1.start();


                                                }
                                            };
                                            countDownTimer.start();
                                        }
                                    });


                                    isConnected=false;
                                    continue_print = 0;

                                }
                                // m5ocket.close();
                                // Toasty.success(getApplicationContext(),"Data Sending Complete",Toasty.LENGTH_SHORT,true).show();



                            }
                            else {
                                Bitmap copyBitmap = Bitmap.createBitmap(resize);
                                final byte[] bitmapGetByte = BitmapToRGBbyteAA(copyBitmap);//convertBitmapToRGBBytes (resize);
                                Log.e("Ariful4",""+bitmapGetByte);


                                for(int i = 0; i<totalPrintCommands;i++)//angenl111
                                {


                                    os = socketall.getOutputStream();

                                    if(resize.getHeight()>bitmapHeight)
                                    {
                                        bitmapHeight=1080;
                                    }
                                    else
                                    {
                                        bitmapHeight=resize.getHeight();
                                    }
                                    bitmapWidth=resize.getWidth();
                                    Log.e("Ariful1",""+resize.getWidth());
                                    Log.e("Ariful2",""+resize.getHeight());
                                    Log.e("Ariful3",""+bitmap);
                                    Random random=new Random();
                                    int sendingnumber=random.nextInt(10);
                                    int mimisecond=sendingnumber*1000;



                                    new Handler(Looper.getMainLooper()).post(new Runnable() {
                                        @Override
                                        public void run() {
                                            // write your code here
                                            countDownTimer =new CountDownTimer(2000,1000) {
                                                @Override
                                                public void onTick(long millisUntilFinished) {

                                                    double seconddd=millisUntilFinished/1000;
                                                    printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");



                                                }

                                                @Override
                                                public void onFinish() {
                                                    try {



                                                        int StartInt=0;
                                                        int PrintSpeedNow=Integer.parseInt(quantityProductPage_speed.getText().toString());
                                                        int PrintDensityNow=Integer.parseInt(progressbarsechk.getText().toString());
                                                        int PrintPaperTypeNow=0;
                                                        StartInt=0x1d;
                                                        //Gray_Arraylist.add((byte)StartInt);
                                                        os.write((byte)StartInt);
                                                        StartInt=0x0e;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x1c;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x60;
                                                        os.write((byte)StartInt);

                                                        //check

                                                        //check

                                                        StartInt=0x4D;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x53;
                                                        os.write((byte)StartInt);
                                                        if(PrintSpeedNow==6)
                                                        {
                                                            // StartInt=0x01;//PrintSpeedNow
                                                            // StartInt=0x0b;
                                                            StartInt=0x06 ;
                                                            Log.e("Speed6","6");
                                                        }
                                                        if(PrintSpeedNow==5)
                                                        {
                                                            // StartInt=0x0b;
                                                            StartInt=0x05;

                                                        }
                                                        if(PrintSpeedNow==4)
                                                        {
                                                            //StartInt=0x15;
                                                            StartInt=0x04;
                                                        }
                                                        if(PrintSpeedNow==3)
                                                        {
                                                            //StartInt=0x1f;
                                                            StartInt=0x03;
                                                        }
                                                        if(PrintSpeedNow==2)
                                                        {
                                                            // StartInt=0x29;
                                                            StartInt=0x02;
                                                        }
                                                        if(PrintSpeedNow==1)
                                                        {
                                                            //StartInt=0x33;
                                                            StartInt=0x01;
                                                            // StartInt=0x29;

                                                            Log.e("Speed1","1");
                                                        }
                                                        os.write((byte)StartInt);
                                                        StartInt=0x1c;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x60;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x7E;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x7E;
                                                        os.write((byte)StartInt);
                                                        StartInt=PrintDensityNow+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        StartInt=0x1c;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x60;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x50;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x50;
                                                        os.write((byte)StartInt);
                                                        StartInt=PrintPaperTypeNow+0;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x1d;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x76;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x30;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x00;
                                                        os.write((byte)StartInt);
                                                        int widthH=bitmapWidth/8/256;
                                                        int widthL=bitmapWidth/8%256;
                                                        int heightH=bitmapHeight/256;
                                                        int heightL=bitmapHeight%256;
                                                        StartInt=widthL+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        StartInt=widthH+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        StartInt=heightL+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        StartInt=heightH+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        os.write(bitmapGetByte);
                                                        StartInt=0x1c;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x5e;
                                                        os.write((byte)StartInt);

                                                        Log.e("Ariful5","PrintCommand");
                                                    }catch (Exception e) {
                                                        e.printStackTrace();
                                                        Log.e("Ariful6",""+e.getMessage());
                                                    }
                                                    countDownTimer1=new CountDownTimer(1000,1000) {
                                                        @Override
                                                        public void onTick(long millisUntilFinished) {
                                                            long second=  (millisUntilFinished/1000);
                                                            int mysecond=Integer.parseInt(String.valueOf(second));



                                                        }

                                                        @Override
                                                        public void onFinish() {

                                                            printtimer.setText(languageFile.get_Print(language_code));
                                                            try {

                                                                os.flush();
                                                                //os.flush();
                                                                // m5ocket.close();


                                                                Log.e("Ariful7","Go to print");

                                                            }catch (Exception e) {
                                                                e.printStackTrace();
                                                                Log.e("Ariful8",""+e.getMessage());
                                                            }


                                                            return;
                                                        }
                                                    }.start();
                                                    countDownTimer1.start();


                                                }
                                            };
                                            countDownTimer.start();
                                        }
                                    });
                                    // thread


                                }
                                // m5ocket.close();
                                //Toasty.success(getApplicationContext(),"Data Sending Complete",Toasty.LENGTH_SHORT,true).show();
                                continue_print = 0;
                                isConnected=false;

                            }

                            //


                        } catch (IOException e) {
                            // Toast.makeText(CPCLFresh.this, "Try Again. Bluetooth Connection Problem.", Toast.LENGTH_SHORT).show();
                            // printtimer.setText("Try Again. Bluetooth Connection Problem.");
                            Log.e("Error : ",""+e.getMessage());
                            isConnected=false;
                            continue_print = 0;
                            // View parentLayout = findViewById(android.R.id.content);
                            //   Snackbar.make(parentLayout, e.getMessage(), Snackbar.LENGTH_SHORT).show();

                        }
                    }
                });
                thread.start();
            }
            else {


                Log.e("Ariful22",""+isConnected);
                Thread thread = new Thread(new Runnable() {
                    @Override
                    public void run() {
                        try {
                            /// Toast.makeText(AssenTaskDounwActivity.this, "Done", Toast.LENGTH_SHORT).show();
                            if (ActivityCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this,
                                    Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
                          /*
                             if (isConnected==false)
                            {
                                m5ocket = device.createRfcommSocketToServiceRecord(UUID.fromString("00001101-0000-1000-8000-00805F9B34FB"));

                                if(m5ocket.isConnected())
                                {
                                    isConnected= true;
                                }
                                else{

                                    m5ocket.connect();
                                    isConnected= true;
                                }

                            }
                            else{
                                m5ocket = device.createRfcommSocketToServiceRecord(UUID.fromString("00001101-0000-1000-8000-00805F9B34FB"));
                                if(m5ocket.isConnected())
                                {
                                    isConnected= true;
                                }
                                else{

                                    m5ocket.connect();
                                    isConnected= true;
                                }
                            }int copiesPrinted = 0;
                           */

                                for(int i = 0; i<totalPrintCommands;i++)//angenl111
                                {
                                    Log.e("dolon22",""+i);





                                    os = socketall.getOutputStream();

                                    if(resize.getHeight()>bitmapHeight)
                                    {
                                        bitmapHeight=1080;
                                    }
                                    else
                                    {
                                        bitmapHeight=resize.getHeight();
                                    }
                                    bitmapWidth=resize.getWidth();
                                    Log.e("Ariful1",""+resize.getWidth());
                                    Log.e("Ariful2",""+resize.getHeight());
                                    Log.e("Ariful3",""+bitmap);
                                    Random random=new Random();
                                    int sendingnumber=random.nextInt(10);
                                    int mimisecond=sendingnumber*1000;


                                    new Handler(Looper.getMainLooper()).post(new Runnable() {
                                        @Override
                                        public void run() {
                                            // write your code here
                                            countDownTimer =new CountDownTimer(1000,1000) {
                                                @Override
                                                public void onTick(long millisUntilFinished) {

                                                    double seconddd=millisUntilFinished/1000;
                                                    printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");



                                                }

                                                @Override
                                                public void onFinish() {
                                                    try {



                                                        int StartInt=0;
                                                        int PrintSpeedNow=Integer.parseInt(quantityProductPage_speed.getText().toString());
                                                        int PrintDensityNow=Integer.parseInt(progressbarsechk.getText().toString());
                                                        int PrintPaperTypeNow=0;
                                                        StartInt=0x1d;
                                                        //Gray_Arraylist.add((byte)StartInt);
                                                        if (color_detect.toString().equals("Default Color"))
                                                        {
                                                            StartInt=0x80;
                                                            os.write((byte)StartInt);
                                                        }
                                                        else  if (color_detect.toString().equals("Max Color")){
                                                            StartInt=0xFF;
                                                            os.write((byte)StartInt);
                                                        }
                                                        os.write((byte)StartInt);
                                                        StartInt=0x0e;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x1c;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x60;
                                                        os.write((byte)StartInt);

                                                        StartInt=0x4D;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x53;
                                                        os.write((byte)StartInt);
                                                        if(PrintSpeedNow==6)
                                                        {
                                                            // StartInt=0x01;//PrintSpeedNow
                                                            // StartInt=0x0b;
                                                            StartInt=0x06 ;
                                                            Log.e("Speed6","6");
                                                        }
                                                        if(PrintSpeedNow==5)
                                                        {
                                                            // StartInt=0x0b;
                                                            StartInt=0x05;

                                                        }
                                                        if(PrintSpeedNow==4)
                                                        {
                                                            //StartInt=0x15;
                                                            StartInt=0x04;
                                                        }
                                                        if(PrintSpeedNow==3)
                                                        {
                                                            //StartInt=0x1f;
                                                            StartInt=0x03;
                                                        }
                                                        if(PrintSpeedNow==2)
                                                        {
                                                            // StartInt=0x29;
                                                            StartInt=0x02;
                                                        }
                                                        if(PrintSpeedNow==1)
                                                        {
                                                            //StartInt=0x33;
                                                            StartInt=0x01;
                                                            // StartInt=0x29;

                                                            Log.e("Speed1","1");
                                                        }
                                                        os.write((byte)StartInt);
                                                        StartInt=0x1c;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x60;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x7E;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x7E;
                                                        os.write((byte)StartInt);
                                                        StartInt=PrintDensityNow+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        StartInt=0x1c;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x60;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x50;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x50;
                                                        os.write((byte)StartInt);
                                                        StartInt=PrintPaperTypeNow+0;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x1d;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x76;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x30;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x00;
                                                        os.write((byte)StartInt);
                                                        int widthH=bitmapWidth/8/256;
                                                        int widthL=bitmapWidth/8%256;
                                                        int heightH=bitmapHeight/256;
                                                        int heightL=bitmapHeight%256;
                                                        StartInt=widthL+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        StartInt=widthH+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        StartInt=heightL+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        StartInt=heightH+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        os.write(bitmapGetByte);
                                                        StartInt=0x1c;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x5e;
                                                        os.write((byte)StartInt);
                                                        Log.e("Ariful5","PrintCommand");




                                                    }catch (Exception e) {
                                                        e.printStackTrace();
                                                        Log.e("Ariful6",""+e.getMessage());
                                                    }
                                                    countDownTimer1=new CountDownTimer(1000,1000) {
                                                        @Override
                                                        public void onTick(long millisUntilFinished) {
                                                            long second=  (millisUntilFinished/1000);
                                                            int mysecond=Integer.parseInt(String.valueOf(second));



                                                        }

                                                        @Override
                                                        public void onFinish() {


                                                            printtimer.setText(languageFile.get_Print(language_code));
                                                            try {
                                                                os.write(0x1B);
                                                                os.write('@');

                                                                os.write(0x1B);
                                                                os.write('E');

                                                                os.flush();


                                                                if (print_flag==0)
                                                                {
                                                                    // Store_Speed();
                                                                    print_flag++;
                                                                }
                                                                else{
                                                                    print_flag++;
                                                                }
                                                                Log.e("Ariful7","Go to print");

                                                            }catch (Exception e) {
                                                                e.printStackTrace();
                                                                Log.e("Ariful8",""+e.getMessage());
                                                            }




                                                            // Toasty.success(getApplicationContext(),"Data Sending Complete",Toasty.LENGTH_SHORT,true).show();
                                                            int kk =0;


                                                            return;
                                                        }
                                                    }.start();
                                                    countDownTimer1.start();


                                                }
                                            };
                                            countDownTimer.start();
                                        }
                                    });




                                }
                                try {
                                    Thread.sleep(1000); // Add your desired delay time in milliseconds.

                                } catch (InterruptedException e) {
                                    e.printStackTrace();
                                }
                                // m5ocket.close();
                                // Toasty.success(getApplicationContext(),"Data Sending Complete",Toasty.LENGTH_SHORT,true).show();
                                isConnected=false;
                                continue_print = 0;


                            }
                            else {
                                Bitmap copyBitmap = Bitmap.createBitmap(resize);
                                final byte[] bitmapGetByte = BitmapToRGBbyteAA(copyBitmap);//convertBitmapToRGBBytes (resize);
                                Log.e("Ariful4",""+bitmapGetByte);

                                m5ocket = socketall;

                                for(int i = 0; i<totalPrintCommands;i++)//angenl111
                                {


                                    os = socketall.getOutputStream();

                                    if(resize.getHeight()>bitmapHeight)
                                    {
                                        bitmapHeight=1080;
                                    }
                                    else
                                    {
                                        bitmapHeight=resize.getHeight();
                                    }
                                    bitmapWidth=resize.getWidth();
                                    Log.e("Ariful1",""+resize.getWidth());
                                    Log.e("Ariful2",""+resize.getHeight());
                                    Log.e("Ariful3",""+bitmap);
                                    Random random=new Random();
                                    int sendingnumber=random.nextInt(10);
                                    int mimisecond=sendingnumber*1000;



                                    new Handler(Looper.getMainLooper()).post(new Runnable() {
                                        @Override
                                        public void run() {
                                            // write your code here
                                            countDownTimer =new CountDownTimer(2000,1000) {
                                                @Override
                                                public void onTick(long millisUntilFinished) {

                                                    double seconddd=millisUntilFinished/1000;
                                                    printtimer.setText(languageFile.get_sending_data(language_code)+" : "+seconddd+" S");



                                                }

                                                @Override
                                                public void onFinish() {
                                                    try {



                                                        int StartInt=0;
                                                        int PrintSpeedNow=Integer.parseInt(quantityProductPage_speed.getText().toString());
                                                        int PrintDensityNow=Integer.parseInt(progressbarsechk.getText().toString());
                                                        int PrintPaperTypeNow=0;
                                                        StartInt=0x1d;
                                                        //Gray_Arraylist.add((byte)StartInt);
                                                        os.write((byte)StartInt);
                                                        StartInt=0x0e;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x1c;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x60;
                                                        os.write((byte)StartInt);

                                                        StartInt=0x4D;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x53;
                                                        os.write((byte)StartInt);
                                                        if(PrintSpeedNow==6)
                                                        {
                                                            // StartInt=0x01;//PrintSpeedNow
                                                            // StartInt=0x0b;
                                                            StartInt=0x06 ;
                                                            Log.e("Speed6","6");
                                                        }
                                                        if(PrintSpeedNow==5)
                                                        {
                                                            // StartInt=0x0b;
                                                            StartInt=0x05;

                                                        }
                                                        if(PrintSpeedNow==4)
                                                        {
                                                            //StartInt=0x15;
                                                            StartInt=0x04;
                                                        }
                                                        if(PrintSpeedNow==3)
                                                        {
                                                            //StartInt=0x1f;
                                                            StartInt=0x03;
                                                        }
                                                        if(PrintSpeedNow==2)
                                                        {
                                                            // StartInt=0x29;
                                                            StartInt=0x02;
                                                        }
                                                        if(PrintSpeedNow==1)
                                                        {
                                                            //StartInt=0x33;
                                                            StartInt=0x01;
                                                            // StartInt=0x29;

                                                            Log.e("Speed1","1");
                                                        }
                                                        os.write((byte)StartInt);
                                                        StartInt=0x1c;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x60;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x7E;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x7E;
                                                        os.write((byte)StartInt);
                                                        StartInt=PrintDensityNow+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        StartInt=0x1c;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x60;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x50;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x50;
                                                        os.write((byte)StartInt);
                                                        StartInt=PrintPaperTypeNow+0;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x1d;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x76;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x30;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x00;
                                                        os.write((byte)StartInt);
                                                        int widthH=bitmapWidth/8/256;
                                                        int widthL=bitmapWidth/8%256;
                                                        int heightH=bitmapHeight/256;
                                                        int heightL=bitmapHeight%256;
                                                        StartInt=widthL+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        StartInt=widthH+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        StartInt=heightL+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        StartInt=heightH+0;//PrintDensityNow
                                                        os.write((byte)StartInt);
                                                        os.write(bitmapGetByte);
                                                        StartInt=0x1c;
                                                        os.write((byte)StartInt);
                                                        StartInt=0x5e;
                                                        os.write((byte)StartInt);

                                                        Log.e("Ariful5","PrintCommand");
                                                    }catch (Exception e) {
                                                        e.printStackTrace();
                                                        Log.e("Ariful6",""+e.getMessage());
                                                    }
                                                    countDownTimer1=new CountDownTimer(1000,1000) {
                                                        @Override
                                                        public void onTick(long millisUntilFinished) {
                                                            long second=  (millisUntilFinished/1000);
                                                            int mysecond=Integer.parseInt(String.valueOf(second));



                                                        }

                                                        @Override
                                                        public void onFinish() {

                                                            printtimer.setText(languageFile.get_Print(language_code));
                                                            try {

                                                                os.flush();
                                                                //os.flush();
                                                                // m5ocket.close();


                                                                Log.e("Ariful7","Go to print");

                                                            }catch (Exception e) {
                                                                e.printStackTrace();
                                                                Log.e("Ariful8",""+e.getMessage());
                                                            }


                                                            return;
                                                        }
                                                    }.start();
                                                    countDownTimer1.start();


                                                }
                                            };
                                            countDownTimer.start();
                                        }
                                    });
                                    // thread


                                }
                                // m5ocket.close();
                                //Toasty.success(getApplicationContext(),"Data Sending Complete",Toasty.LENGTH_SHORT,true).show();

                                isConnected=false;
                                continue_print = 0;
                                //View parentLayout = findViewById(android.R.id.content);
                                //Snackbar.make(parentLayout," e.getMessage()", Snackbar.LENGTH_SHORT).show();
                            }

                            //


                        } catch (IOException e) {
                            // Toast.makeText(CPCLFresh.this, "Try Again. Bluetooth Connection Problem.", Toast.LENGTH_SHORT).show();
                            // printtimer.setText("Try Again. Bluetooth Connection Problem.");
                            Log.e("Error1 : ",""+e.getMessage());
                            isConnected=false;
                            continue_print = 0;
                            View parentLayout = findViewById(android.R.id.content);
                            Snackbar.make(parentLayout, "Error : "+e.getMessage(), Snackbar.LENGTH_SHORT).show();


                        }
                    }
                });
                thread.start();
            }



            //bitmap

        }





    }


    //  BitmapToRGBbyteAA
    private  byte[]  BitmapToRGBbyteAA(Bitmap bitmapOrg) {
        ArrayList<Byte> Gray_ArrayList;
        Gray_ArrayList =new ArrayList<Byte>();
        int height =1080;
        if(bitmapOrg.getHeight()>height)
        {
            height=1080;
        }
        else
        {
            height=bitmapOrg.getHeight();
        }
        int width =bitmapOrg.getWidth();
        int R = 0, B = 0, G = 0;
        //int pixles;
        int []pixels = new int[width * height];
        int x = 0, y = 0;
        Byte[] Gray_Send;
        //bitSet = new BitSet();
        try {

            bitmapOrg.getPixels(pixels, 0, width, 0, 0, width, height);
            int alpha = 0xFF << 24;
            //int []i_G=new int[7];
            int []i_G=new int[13];
            int Send_Gray=0x00;
            int StartInt=0;
            char  StartWords=' ';

            int k=0;
            int Send_i=0;
            int mathFlag=0;
            for(int i = 0; i < height; i++)
            {

                k=0;
                Send_i=0;
                for (int j = 0; j <width; j++)
                {
                    int grey = pixels[width * i + j];
                    int red = ((grey & 0x00FF0000) >> 16);
                    int green = ((grey & 0x0000FF00) >> 8);
                    int blue = (grey & 0x000000FF);
                    grey = (int) ((float) red * 0.3 + (float) green * 0.59 + (float) blue * 0.11);


//==================================
                    if(grey>Integer.parseInt(color_detect))
                    {
                        //bufImage[j]=0x00;
                        mathFlag=0;

                    }
                    else
                    {
                        //bufImage[j]=0x01;
                        mathFlag=1;
                    }
                    k++;
                    if(k==1)
                    {
                        Send_i=0;
                        Send_i=Send_i+128*mathFlag;//mathFlag|0x80
                    }
                    else if(k==2)
                    {
                        Send_i=Send_i+64*mathFlag;//mathFlag|0x40
                    }
                    else if(k==3)
                    {
                        Send_i=Send_i+32*mathFlag;//mathFlag|0x20
                    }
                    else if(k==4)
                    {
                        Send_i=Send_i+16*mathFlag;//mathFlag|0x10
                    }
                    else if(k==5)
                    {
                        Send_i=Send_i+8*mathFlag;//mathFlag|0x08
                    }
                    else if(k==6)
                    {
                        Send_i=Send_i+4*mathFlag;//mathFlag|0x04
                    }
                    else if(k==7)
                    {
                        Send_i=Send_i+2*mathFlag;//mathFlag|0x02
                    }
                    else if(k==8)
                    {
                        Send_i=Send_i+1*mathFlag;//mathFlag|0x01
                        Gray_ArrayList.add((byte)Send_i);

                        Send_i=0;
                        k=0;
                    }

                }
                int aBc=0;

            }


            byte[] sss=new byte[Gray_ArrayList.size()];
            Gray_Send=new Byte[Gray_ArrayList.size()];
            Gray_ArrayList.toArray(Gray_Send);
            for(int xx=0;xx<Gray_Send.length;xx++){
                sss[xx]=Gray_Send[xx];
            }
            return  sss;
        } catch (Exception e) {

        }
        return null;
    }
    int print_flag = 0;

    int bitmapWidth=384;


    private void getValues() {
        //validating session


        try {
            //get User details if logged in
            session.isLoggedIn();
            user = session.getUserDetails();

            name = user.get(UserSession.KEY_NAME);
            email = user.get(UserSession.KEY_EMAIL);
            mobile = user.get(UserSession.KEY_MOBiLE);
            photo = user.get(UserSession.KEY_PHOTO);
            username=user.get(UserSession.Username);
            if ((TextUtils.isEmpty(name) || name.toString() == null) && (TextUtils.isEmpty(mobile) || mobile.toString() == null)) {
                Toast.makeText(LabelPrintingESCAndCPCLActivity.this, languageFile.get_no_printer(language_code), Toast.LENGTH_SHORT).show();
            }
            else{
                if(name.equals("THT"))
                {

                }
                else{
                    connectedornot.setText(languageFile.get_Connected(language_code));
                   // macdetails.setText(name+" "+mobile);
                    int screenWidth = ScreenUtils.getScreenWidth(getApplicationContext());
                    if(screenWidth>720)
                    {

                        Log.e("Come","12222");
                        String text_2 = name+" "+mobile;

                        macdetails.setText(text_2);
                    }
                    else{
                        String text_2 = name+" "+mobile;
                        if (text_2.length() > 20) {
                            text_2 = text_2.substring(0, 16) + "..";
                        }

                        System.out.println(text_2);

                        macdetails.setText(text_2);
                    }
                    macaddresssname.setText(""+mobile);
                    connectedornot.setTextColor(Color.parseColor("#006400"));
                    Drawable icon = getResources().getDrawable(R.drawable.ic_connected);
                    connectedornot.setCompoundDrawablesWithIntrinsicBounds(icon, null, null, null);
                }

            }




        }catch (Exception e) {
            // Toast.makeText(this, ""+e.getMessage(), Toast.LENGTH_SHORT).show();
        }
        //Toast.makeText(this, ""+username, Toast.LENGTH_SHORT).show();
    }

    public void show_2(View view) {
        MyOptionsPickerView singlePicker = new MyOptionsPickerView(LabelPrintingESCAndCPCLActivity.this);
        final ArrayList<String> items = new ArrayList<String>();
        for (int i = 1; i <= 254; i++) {
            items.add(""+i);
        }
        singlePicker.setPicker(items);
        singlePicker.setCyclic(false);

        singlePicker.setSelectOptions(defaultSelection);



        singlePicker.setOnoptionsSelectListener(new MyOptionsPickerView.OnOptionsSelectListener() {
            @Override
            public void onOptionsSelect(int options1, int option2, int options3) {
                //  singleTVOptions.setText("Single Picker " + items.get(options1));

                color_detect = "" + items.get(options1);
                defaultSelection = Integer.parseInt(color_detect)-1;
                constarct_value.setText(""+color_detect);
            }
        });
        singlePicker.show();
    }
    int defaultSelection = 128 - 1;

    public void shoow_1(View view) {
        MyOptionsPickerView singlePicker = new MyOptionsPickerView(LabelPrintingESCAndCPCLActivity.this);
        final ArrayList<String> items = new ArrayList<String>();
        for (int i = 1; i <= 254; i++) {
            items.add(""+i);
        }
        singlePicker.setPicker(items);
        singlePicker.setCyclic(false);

        singlePicker.setSelectOptions(defaultSelection);



        singlePicker.setOnoptionsSelectListener(new MyOptionsPickerView.OnOptionsSelectListener() {
            @Override
            public void onOptionsSelect(int options1, int option2, int options3) {
                //  singleTVOptions.setText("Single Picker " + items.get(options1));
                color_detect = "" + items.get(options1);
                defaultSelection = Integer.parseInt(color_detect)-1;
                constarct_value.setText(""+color_detect);
                // Toast.makeText(RaghHostActivity.this, "" + items.get(options1), Toast.LENGTH_SHORT).show();

            }
        });
        singlePicker.show();
    }

    //get device
    private class BluetoothDeviceAdapter extends ArrayAdapter<BluetoothDevice> {
        private LayoutInflater inflater;
        private Animation topAnimation, bottomAnimation, startAnimation, endAnimation;
        private SharedPreferences onBoardingPreference;

        private List<String> addedMacAddresses;
        String bluetoothName;
        UserSession userSession;
        private HashMap<String, String> user;
        private String name, email, photo, mobile,username;
        Context context;
        public BluetoothDeviceAdapter(Context context, List<BluetoothDevice> devices) {
            super(context, 0, devices);
            inflater = LayoutInflater.from(context);
            this.context=context;
            addedMacAddresses = new ArrayList<>();
            userSession = new UserSession(context);
            getValues();;
        }

        @Override
        public View getView(int position, View convertView, ViewGroup parent) {
            View view = convertView;
            if (view == null) {
                view = inflater.inflate(R.layout.show2, parent, false);


            }
            BluetoothDevice device = getItem(position);
            String deviceAddress = device.getAddress();

            // Check if the device's MAC address is already added to the list
            BluetoothAdapter bluetoothAdapter = BluetoothAdapter.getDefaultAdapter();
            if (bluetoothAdapter != null) {
                if (ActivityCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
                    bluetoothName = bluetoothAdapter.getName();
                } else {
                    bluetoothName = bluetoothAdapter.getName();
                }


                // Use the Bluetooth name as needed
            } else {
                // Bluetooth is not supported on this device
                bluetoothName = "unknown";
            }


            TextView deviceNameTextView = view.findViewById(R.id.listedd);


            deviceNameTextView.setText(device.getName() + "\n" + device.getAddress());

            RelativeLayout carditem = view.findViewById(R.id.carditem);




            carditem.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    userSession = new UserSession(context);
                    getValues();;
                    // Toast.makeText(context, ""+photo, Toast.LENGTH_SHORT).show();

                    if (ActivityCompat.checkSelfPermission(LabelPrintingESCAndCPCLActivity.this, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
                        Toast.makeText(v.getContext(), device.getName() + "\n" + device.getAddress(), Toast.LENGTH_SHORT).show();
                        String BlueMac = "FB:7F:9B:F2:20:B7";
                        userSession = new UserSession(context);
                        getValues();;
                        String bluename = device.getName();
                        String bluemac= device.getAddress();
                        Connected_Model connected_model=new Connected_Model(bluename,bluemac,""+bluetoothName);

                        String sessionname = device.getName();
                        String sessionmobile =device.getAddress();
                        String sessionphoto =""+photo;
                        String sessionemail = ""+email;
                        ZoneId z = ZoneId.of( "Asia/Dhaka" );
                        LocalDate today = LocalDate.now( z );
                        String sessionusername = ""+today;
                        totalPrintCommands2=0;
                        macaddresssname.setText(""+device.getAddress());
                        //allpaireddevice();
                        connectedornot.setText(languageFile.get_Connected(language_code));
                        //macdetails.setText(device.getName()+" "+device.getAddress());
                        int screenWidth = ScreenUtils.getScreenWidth(getApplicationContext());
                        if(screenWidth>720)
                        {

                            Log.e("Come","12222");
                            String text_2 = device.getName()+" "+device.getAddress();

                            macdetails.setText(text_2);
                        }
                        else{
                            String text_2 = device.getName()+" "+device.getAddress();
                            if (text_2.length() > 20) {
                                text_2 = text_2.substring(0, 16) + "..";
                            }

                            System.out.println(text_2);

                            macdetails.setText(text_2);
                        }
                        connectedornot.setTextColor(Color.parseColor("#006400"));
                        Drawable icon = getResources().getDrawable(R.drawable.ic_connected);
                        connectedornot.setCompoundDrawablesWithIntrinsicBounds(icon, null, null, null);
                        bottomSheetDialog11.dismiss();

                        userSession.createLoginSession(sessionname,sessionemail,sessionmobile,sessionphoto,sessionusername);

                    }
                    else {
                        Toast.makeText(v.getContext(), device.getName() + "\n" + device.getAddress(), Toast.LENGTH_SHORT).show();
                        String BlueMac = "FB:7F:9B:F2:20:B7";
                        userSession = new UserSession(context);
                        getValues();;
                        String bluename = device.getName();
                        String bluemac= device.getAddress();
                        Connected_Model connected_model=new Connected_Model(bluename,bluemac,""+bluetoothName);

                        String sessionname = device.getName();
                        String sessionmobile =device.getAddress();
                        String sessionphoto =""+photo;
                        String sessionemail = ""+email;
                        ZoneId z = ZoneId.of( "Asia/Dhaka" );
                        LocalDate today = LocalDate.now( z );
                        String sessionusername = ""+today;
                        totalPrintCommands2=0;
                        macaddresssname.setText(""+device.getAddress());
                        // allpaireddevice();
                        connectedornot.setText(languageFile.get_Connected(language_code));
                       // macdetails.setText(device.getName()+" "+device.getAddress());
                        int screenWidth = ScreenUtils.getScreenWidth(getApplicationContext());
                        if(screenWidth>720)
                        {

                            Log.e("Come","12222");
                            String text_2 = device.getName()+" "+device.getAddress();

                            macdetails.setText(text_2);
                        }
                        else{
                            String text_2 = device.getName()+" "+device.getAddress();
                            if (text_2.length() > 20) {
                                text_2 = text_2.substring(0, 16) + "..";
                            }

                            System.out.println(text_2);

                            macdetails.setText(text_2);
                        }
                        connectedornot.setTextColor(Color.parseColor("#006400"));
                        Drawable icon = getResources().getDrawable(R.drawable.ic_connected);
                        connectedornot.setCompoundDrawablesWithIntrinsicBounds(icon, null, null, null);
                        bottomSheetDialog11.dismiss();

                        userSession.createLoginSession(sessionname,sessionemail,sessionmobile,sessionphoto,sessionusername);

                    }


                }
            });
            return view;
        }
        private void getValues() {
            //validating session


            try {
                //get User details if logged in
                userSession.isLoggedIn();
                user = userSession.getUserDetails();

                name = user.get(UserSession.KEY_NAME);
                if (TextUtils.isEmpty(name)|| name.toString()==null)
                {
                    name = "Unknown";
                }
                else {
                    name=name;
                }
                email = user.get(UserSession.KEY_EMAIL);
                mobile = user.get(UserSession.KEY_MOBiLE);
                photo = user.get(UserSession.KEY_PHOTO);
                username=user.get(UserSession.Username);
                if (TextUtils.isEmpty(mobile)|| mobile.toString()==null)
                {
                    mobile = "FB:7F:9B:F2:20:B7";
                }
                else {
                    mobile=mobile;
                }
                //Toast.makeText(this, ""+photo+""+email, Toast.LENGTH_SHORT).show();




            }catch (Exception e) {
                // Toast.makeText(getContext(), ""+e.getMessage(), Toast.LENGTH_SHORT).show();
            }
            //Toast.makeText(this, ""+username, Toast.LENGTH_SHORT).show();
        }
    }



    UserSession userSession;
    void intttt(String macadressss)
    {

        //Toast.makeText(this, ""+macadressss, Toast.LENGTH_SHORT).show();
        userSession = new UserSession(LabelPrintingESCAndCPCLActivity.this);
        getValues();;
        BluetoothAdapter bluetoothAdapter=BluetoothAdapter.getDefaultAdapter();
        connectedornot = findViewById(R.id.connectedornot);

        if (bluetoothAdapter.isEnabled())
        {
            if (bluetoothAdapter == null) {

                return;
            }
            if (!bluetoothAdapter.isEnabled()) {

                return;
            }
            if (ActivityCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
                connectedornot = findViewById(R.id.connectedornot);

                Set<BluetoothDevice> pairedDevices = bluetoothAdapter.getBondedDevices();
                for (BluetoothDevice device : pairedDevices) {
                    String deviceName = device.getName();
                    String deviceAddress = device.getAddress();

                    if(TextUtils.isEmpty(macadressss)|| macadressss.toString()==null)
                    {
                        //Toast.makeText(this, "Not"+macadressss, Toast.LENGTH_SHORT).show();

                        connectedornot.setText(languageFile.get_Not_Connected(language_code));
                        connectedornot.setTextColor(Color.parseColor("#FF0000"));
                        Drawable icon = getResources().getDrawable(R.drawable.ic_not_connected);
                        connectedornot.setCompoundDrawablesWithIntrinsicBounds(icon, null, null, null);

                        //Toast.makeText(this, "not", Toast.LENGTH_SHORT).show();
                    }else
                    {
                        if (deviceAddress.equals(macadressss)|| deviceAddress.contains(macadressss))
                        {
                            try {



                                connectedornot.setText(languageFile.get_Connected(language_code));
                                //macdetails.setText(deviceName+" "+deviceAddress);
                                int screenWidth = ScreenUtils.getScreenWidth(getApplicationContext());
                                if(screenWidth>720)
                                {

                                    Log.e("Come","12222");
                                    String text_2 = deviceName+" "+deviceAddress;

                                    macdetails.setText(text_2);
                                }
                                else{
                                    String text_2 = deviceName+" "+deviceAddress;
                                    if (text_2.length() > 20) {
                                        text_2 = text_2.substring(0, 16) + "..";
                                    }

                                    System.out.println(text_2);

                                    macdetails.setText(text_2);
                                }
                                connectedornot.setTextColor(Color.parseColor("#006400"));
                                Drawable icon = getResources().getDrawable(R.drawable.ic_connected);
                                connectedornot.setCompoundDrawablesWithIntrinsicBounds(icon, null, null, null);

                                // Toast.makeText(this, "got"+macadressss, Toast.LENGTH_SHORT).show();

                                break;
                            }catch (Exception e)
                            {
                                e.printStackTrace();
                            }
                        }
                        else {
                            //Toast.makeText(this, "Not"+macadressss, Toast.LENGTH_SHORT).show();



                            connectedornot.setText(languageFile.get_Not_Connected(language_code));

                            connectedornot.setTextColor(Color.parseColor("#FF0000"));
                            Drawable icon = getResources().getDrawable(R.drawable.ic_not_connected);
                            connectedornot.setCompoundDrawablesWithIntrinsicBounds(icon, null, null, null);



                        }
                    }

                }
            }
            else
            {

                connectedornot = findViewById(R.id.connectedornot);

                Set<BluetoothDevice> pairedDevices = bluetoothAdapter.getBondedDevices();
                for (BluetoothDevice device : pairedDevices) {
                    String deviceName = device.getName();
                    String deviceAddress = device.getAddress();

                    if(TextUtils.isEmpty(macadressss)|| macadressss.toString()==null)
                    {
                        //Toast.makeText(this, "Not"+macadressss, Toast.LENGTH_SHORT).show();

                        connectedornot.setText(languageFile.get_Not_Connected(language_code));
                        connectedornot.setTextColor(Color.parseColor("#FF0000"));
                        Drawable icon = getResources().getDrawable(R.drawable.ic_not_connected);
                        connectedornot.setCompoundDrawablesWithIntrinsicBounds(icon, null, null, null);

                        //Toast.makeText(this, "not", Toast.LENGTH_SHORT).show();
                    }else
                    {
                        if (deviceAddress.equals(macadressss)|| deviceAddress.contains(macadressss))
                        {
                            try {



                                connectedornot.setText(languageFile.get_Connected(language_code));
                                //macdetails.setText(deviceName+" "+deviceAddress);
                                int screenWidth = ScreenUtils.getScreenWidth(getApplicationContext());
                                if(screenWidth>720)
                                {

                                    Log.e("Come","12222");
                                    String text_2 = deviceName+" "+deviceAddress;

                                    macdetails.setText(text_2);
                                }
                                else{
                                    String text_2 = deviceName+" "+deviceAddress;
                                    if (text_2.length() > 20) {
                                        text_2 = text_2.substring(0, 16) + "..";
                                    }

                                    System.out.println(text_2);

                                    macdetails.setText(text_2);
                                }
                                connectedornot.setTextColor(Color.parseColor("#006400"));
                                Drawable icon = getResources().getDrawable(R.drawable.ic_connected);
                                connectedornot.setCompoundDrawablesWithIntrinsicBounds(icon, null, null, null);

                                // Toast.makeText(this, "got"+macadressss, Toast.LENGTH_SHORT).show();

                                break;
                            }catch (Exception e)
                            {
                                e.printStackTrace();
                            }
                        }
                        else {
                            //Toast.makeText(this, "Not"+macadressss, Toast.LENGTH_SHORT).show();



                            connectedornot.setText(languageFile.get_Not_Connected(language_code));

                            connectedornot.setTextColor(Color.parseColor("#FF0000"));
                            Drawable icon = getResources().getDrawable(R.drawable.ic_not_connected);
                            connectedornot.setCompoundDrawablesWithIntrinsicBounds(icon, null, null, null);



                        }
                    }

                }


            }
        }

        //Toast.makeText(this, "mac"+macadressss, Toast.LENGTH_SHORT).show();
    }
    String[] listofconstract={"1","2","3","4","5","6","7","8","9","10","11","12","13","14","15","16","17","18","19","20",
            "21","22","23","24","25","26","27","28","29","30","31","32","33","34","35","36","37","38","39","40",
            "41","42","43","44","45","46","47","48","49","50","51","52","53","54","55","56","57","58","59","60",
            "61","62","63","64","65","66","67","68","69","70","71","72","73","74","75","76","77","78","79","80",
            "81","82","83","84","85","86","87","88","89","90","91","92","93","94","95","96","97","98","99","100",
            "101","102","103","104","105","106","107","108","109","110","111","112","113","114","115","116","117","118","119","120",
            "121","122","123","124","125","126","127","128","129","130","131","132","133","134","135","136","137","138","139","140",
            "141","142","143","144","145","146","147","148","149","150","151","152","153","154","155","156","157","158","159","160",
            "161","162","163","164","165","166","167","168","169","170","171","172","173","174","175","176","177","178","179","180",
            "181","182","183","184","185","186","187","188","189","190","191","192","193","194","195","196","197","198","199","200",
            "201","202","203","204","205","206","207","208","209","210","211","212","213","214","215","216","217","218","219","220",
            "221","222","223","224","225","226","227","228","229","230","231","232","233","234","235","236","237","238","239","240",
            "241","242","243","244","245","246","247","248","249","250","251","252","253","254"};
    private String convertDecimalToHex(int decimalNumber) {
        // Using Integer.toHexString() to convert decimal to hex
        return Integer.toHexString(decimalNumber);
    }
    //checking
    private  byte[]  BitmapToRGBbyteA(Bitmap bitmapOrg) {
        ArrayList<Byte> Gray_ArrayList;
        Gray_ArrayList =new ArrayList<Byte>();
        int height = Integer.parseInt(myheight);
        if(bitmapOrg.getHeight()>height)
        {
            height=1080;
        }
        else
        {
            height=bitmapOrg.getHeight();
        }
        int width =Integer.parseInt(mywidth);
        int R = 0, B = 0, G = 0;
        //int pixles;
        int []pixels = new int[width * height];
        int x = 0, y = 0;
        Byte[] Gray_Send;
        //bitSet = new BitSet();
        try {

            bitmapOrg.getPixels(pixels, 0, width, 0, 0, width, height);
            int alpha = 0xFF << 24;
            //int []i_G=new int[7];
            int []i_G=new int[13];
            int Send_Gray=0x00;
            int StartInt=0;
            char  StartWords=' ';

            int k=0;
            int Send_i=0;
            int mathFlag=0;
            for(int i = 0; i < height; i++)
            {

                k=0;
                Send_i=0;
                for (int j = 0; j <width; j++)
                {
                    int grey = pixels[width * i + j];
                    int red = ((grey & 0x00FF0000) >> 16);
                    int green = ((grey & 0x0000FF00) >> 8);
                    int blue = (grey & 0x000000FF);
                    grey = (int) ((float) red * 0.3 + (float) green * 0.59 + (float) blue * 0.11);


//==================================
                    if(grey>Integer.parseInt(color_detect))
                    {
                        //bufImage[j]=0x00;
                        mathFlag=0;

                    }
                    else
                    {
                        //bufImage[j]=0x01;
                        mathFlag=1;
                    }
                    k++;
                    if(k==1)
                    {
                        Send_i=0;
                        Send_i=Send_i+128*mathFlag;//mathFlag|0x80
                    }
                    else if(k==2)
                    {
                        Send_i=Send_i+64*mathFlag;//mathFlag|0x40
                    }
                    else if(k==3)
                    {
                        Send_i=Send_i+32*mathFlag;//mathFlag|0x20
                    }
                    else if(k==4)
                    {
                        Send_i=Send_i+16*mathFlag;//mathFlag|0x10
                    }
                    else if(k==5)
                    {
                        Send_i=Send_i+8*mathFlag;//mathFlag|0x08
                    }
                    else if(k==6)
                    {
                        Send_i=Send_i+4*mathFlag;//mathFlag|0x04
                    }
                    else if(k==7)
                    {
                        Send_i=Send_i+2*mathFlag;//mathFlag|0x02
                    }
                    else if(k==8)
                    {
                        Send_i=Send_i+1*mathFlag;//mathFlag|0x01
                        Gray_ArrayList.add((byte)Send_i);

                        Send_i=0;
                        k=0;
                    }

                }
                int aBc=0;

            }

            byte[] sss=new byte[Gray_ArrayList.size()];
            Gray_Send=new Byte[Gray_ArrayList.size()];
            Gray_ArrayList.toArray(Gray_Send);
            for(int xx=0;xx<Gray_Send.length;xx++){
                sss[xx]=Gray_Send[xx];
            }
            return  sss;
        } catch (Exception e) {

        }
        return null;
    }
}