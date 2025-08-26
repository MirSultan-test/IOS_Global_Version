package com.grozziie.printer;

import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;
import androidx.cardview.widget.CardView;
import androidx.constraintlayout.widget.ConstraintLayout;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;

import android.Manifest;
import android.app.Dialog;
import android.app.ProgressDialog;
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
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.Rect;
import android.graphics.drawable.ColorDrawable;
import android.graphics.drawable.Drawable;
import android.os.Build;
import android.os.Bundle;
import android.os.CountDownTimer;
import android.os.Handler;
import android.os.Looper;
import android.text.Editable;
import android.text.TextUtils;
import android.text.TextWatcher;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.widget.AdapterView;
import android.widget.ArrayAdapter;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.EditText;
import android.widget.ImageView;
import android.widget.ListView;
import android.widget.RadioButton;
import android.widget.RadioGroup;
import android.widget.RelativeLayout;
import android.widget.Spinner;
import android.widget.TextView;
import android.widget.Toast;

import com.app.adprogressbarlib.AdCircleProgress;
import com.google.android.material.bottomsheet.BottomSheetDialog;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.Set;
import java.util.SortedMap;
import java.util.Timer;
import java.util.TimerTask;
import java.util.UUID;

import es.dmoral.toasty.Toasty;

public class WifiSDKPartActivity extends AppCompatActivity {
    EditText density_edit, clearity_edit, copies_edit, positionright_edit, positiondowne_edit;
    TextView density_textview, clearity_textview, copies_textview, positionright_textview, position_downn_textview, macdetailsgg;
    RelativeLayout closedialouge, printcommand, searchdevices;
    ImageView imageposit;
    TextView colorGet, connedddd, macdetails, macaddresssname, print_setup, connectedornot, print_density_text, print_copy_text, print_speed_text, constarct_text, positiondown_text;
    CheckBox checking_on;

    public static Bitmap bitmapdataMe;
    public static String myheight;
    public static String mywidth;
    public static String myprintercategory;


    public static BluetoothSocket socketall = null;
    public static BluetoothServerSocket meServerSocketall;
    private static final String TAG = "ble_tag";
    public static boolean BlueState = false;
    public static String BlueMac = "";
    public static String BlueName = "";
    private List<BluetoothDevice> mDatas;
    private List<Integer> mRssis;
    private BleAdapter mAdapter;
    private BluetoothAdapter mBluetoothAdapter;
    private BluetoothManager mBluetoothManager;
    private boolean isScaning = false;
    private boolean isConnecting = false;
    private BluetoothGatt mBluetoothGatt;
    private Button BlueSend;
    public static final UUID MY_UUID = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB");
    private BluetoothSocket socket = null;
    UserSession session;
    private HashMap<String, String> user;
    private String name, email, photo, mobile, username;
    UserSession2 scason2;
    private static final int REQUEST_ENABLE_BT = 1;
    private static final int REQUEST_LOCATION_PERMISSION = 2;
    private byte[][] images_retrive;
    private int currentImageIndex = 0;
    List<Bitmap> bitmapList = new ArrayList<>();

    private void showToast(String message) {
        Toast.makeText(this, message, Toast.LENGTH_SHORT).show();
    }

    private static final int PERMISSION_REQUEST_CODE_ALL = 12344;

    private void checkAndRequestPermissions() {
        String[] permissions = {
                android.Manifest.permission.ACCESS_FINE_LOCATION,
                android.Manifest.permission.BLUETOOTH_SCAN, // Use the correct permission string
                android.Manifest.permission.BLUETOOTH_ADMIN,
                Manifest.permission.BLUETOOTH_CONNECT
        };

        List<String> pendingPermissions = new ArrayList<>();

        for (String permission : permissions) {
            if (ContextCompat.checkSelfPermission(this, permission)
                    != PackageManager.PERMISSION_GRANTED) {
                pendingPermissions.add(permission);
            }
        }

        if (!pendingPermissions.isEmpty()) {
            String[] permissionsToRequest = pendingPermissions.toArray(new String[0]);
            ActivityCompat.requestPermissions(this, permissionsToRequest, PERMISSION_REQUEST_CODE_ALL);
        } else {
            showToast("All permissions already granted.");
            chceckingAllpermission = 1;
        }
    }

    int chceckingAllpermission = 0;
    BottomSheetDialog bottomSheetDialog11;

    private WifiSDKPartActivity.BluetoothDeviceAdapter deviceAdapter;
    private ListView listView;
    private int i = 0;
    List<byte[]> receivedImages;
    Dialog loadingDialouge;
    int i2 = 0;
    AdCircleProgress adCircleProgress4;
    LanguageFile languageFile = new LanguageFile();
    String selectcategory;
    String wight;
    String height;
    String language_code = "en-US", myheight__2;
    int continue_print = 0;
    //int HuiDu_Colour[][] = new int[1441][1129];
    private int[][] HuiDu_Colour;
    private int[][] White_Colour;
    private int[][] Mixed_Colour;
    TextView printtimer;
    private Handler mHandler = new Handler();
    private Handler mHandler2 = new Handler();
    RelativeLayout searchagain;
    RelativeLayout closedialouge1;
    Dialog mDialouge;
    boolean is_SocketConnected = false;
    boolean onclickbluetoothActivity = false;
    double widthDotsPerMM = 7.0936;
    double HeightDotsPerMM = 5.6693;
    boolean check_right = false;
    String value_right_margin;
    boolean check_Down = false;
    String value_down_margin;
    boolean check_copies = false;
    String value_copies;
    boolean is_constract = false;
    String constract_value = "128";
    String main_paper_size;

    @Override
    protected void onStart() {
        super.onStart();
        //startProcess();

    }
    TextView direction_textview;
    Spinner spinner_textview;




    RadioButton radio_1_single,radio_button_double;
    RadioGroup radioGroup;
    RadioButton genderradioButton;
    ProgressDialog progressDialog;
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_wifi_sdkpart);



        initUI();
        getIntentValueFromInten();
        languageChangeWithLanguageCode();
        //




        // assignArrayDaata();

        initData();
        deviceAdapter = new WifiSDKPartActivity.BluetoothDeviceAdapter(this, new ArrayList<>());
        bottomSheetDialog11 = new BottomSheetDialog(WifiSDKPartActivity.this);
        bottomSheetDialog11.setContentView(R.layout.secondd);

        listView = (ListView) bottomSheetDialog11.findViewById(R.id.list_view);
        closedialouge1 = (RelativeLayout) bottomSheetDialog11.findViewById(R.id.closedialouge__1);

        searchagain = (RelativeLayout) bottomSheetDialog11.findViewById(R.id.searchagain);

        mHandler.postDelayed(new Runnable() {
            @Override
            public void run() {
                listView.setAdapter(deviceAdapter);
            }
        }, 100);

        session = new UserSession(WifiSDKPartActivity.this);
        getValues();
        mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
        mBluetoothAdapter = mBluetoothManager.getAdapter();
        if (!mBluetoothAdapter.isEnabled() || mBluetoothAdapter == null) {

        }
        onclicklister();
        savepreviousData();
        imageSection();
        setupLoading();
        setupmainloadingpart();
        printcommandForDotPrint();


        setUpRefreshinfDialouge();
        addAllTextWatcherListerner();

        searchagain.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View view) {
                setUpRefreshinfDialouge();


                mDialouge = new Dialog(WifiSDKPartActivity.this);
                mDialouge.requestWindowFeature(Window.FEATURE_NO_TITLE);
                mDialouge.setContentView(R.layout.initilizeallinformation);
                TextView web_print = (TextView) mDialouge.findViewById(R.id.web_print);
                web_print.setText(languageFile.get_Sync(language_code));
                TextView web_print2 = (TextView) mDialouge.findViewById(R.id.web_print2);
                web_print2.setText(languageFile.get_Sync_Message(language_code));
                mDialouge.getWindow().setBackgroundDrawable(new ColorDrawable(Color.TRANSPARENT));
                mBluetoothAdapter.cancelDiscovery();

                mDatas.clear();
                mRssis.clear();
                isScaning = false;
                deviceAdapter.clear();
                mBluetoothAdapter.startDiscovery();
                IntentFilter intentFilter = new IntentFilter(BluetoothDevice.ACTION_FOUND);
                registerReceiver(bluetoothReceiver, intentFilter);
                mDialouge.create();
                mDialouge.show();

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


            }
        });
        ThreadStateBlueTooth();

    }
    private  void dismissMainLoading(){
        progressDialog.dismiss();
    }
    private  void showingloadingMain(){
        progressDialog.show();
    }
    private void setupmainloadingpart() {
        progressDialog = new ProgressDialog(WifiSDKPartActivity.this, R.style.CustomProgressDialogTheme);
        progressDialog.setProgressStyle(ProgressDialog.STYLE_SPINNER);
        progressDialog.setMessage("Loading...");

    }


    private void addAllTextWatcherListerner() {
        positionright_edit.addTextChangedListener(rightWatcher);
        positiondowne_edit.addTextChangedListener(downWatcher);
        copies_edit.addTextChangedListener(copiesWatcher);
        clearity_edit.addTextChangedListener(constractWatcher);
    }
    TextWatcher constractWatcher=new TextWatcher() {
        @Override
        public void beforeTextChanged(CharSequence s, int start, int count, int after) {

        }

        @Override
        public void onTextChanged(CharSequence s, int start, int before, int count) {

        }

        @Override
        public void afterTextChanged(Editable s) {
            constract_value = s.toString();
            if(TextUtils.isEmpty(constract_value))
            {

            }
            else{
                is_constract = true;
                constract_value = s.toString();
            }
        }
    };
    TextWatcher copiesWatcher=new TextWatcher() {
        @Override
        public void beforeTextChanged(CharSequence s, int start, int count, int after) {

        }

        @Override
        public void onTextChanged(CharSequence s, int start, int before, int count) {

        }

        @Override
        public void afterTextChanged(Editable s) {
            value_copies = s.toString();
            if(TextUtils.isEmpty(value_copies))
            {

            }
            else{
                check_copies = true;
                value_copies = s.toString();
            }
        }
    };
    TextWatcher downWatcher=new TextWatcher() {
        @Override
        public void beforeTextChanged(CharSequence s, int start, int count, int after) {

        }

        @Override
        public void onTextChanged(CharSequence s, int start, int before, int count) {

        }

        @Override
        public void afterTextChanged(Editable s) {
            value_down_margin = s.toString();
            if(TextUtils.isEmpty(value_down_margin))
            {}
            else{
                check_Down = true;
                value_down_margin = s.toString();
            }

        }
    };
    TextWatcher rightWatcher=new TextWatcher() {
        @Override
        public void beforeTextChanged(CharSequence s, int start, int count, int after) {

        }

        @Override
        public void onTextChanged(CharSequence s, int start, int before, int count) {

        }

        @Override
        public void afterTextChanged(Editable s) {
            value_right_margin = s.toString();
            if(TextUtils.isEmpty(s))
            {

            }
            else{
                value_right_margin = s.toString();
                check_right =  true;
            }

        }
    };



    private void setUpRefreshinfDialouge() {
        mDialouge = new Dialog(WifiSDKPartActivity.this);
        mDialouge.requestWindowFeature(Window.FEATURE_NO_TITLE);
        mDialouge.setContentView(R.layout.initilizeallinformation);
        TextView web_print = (TextView) mDialouge.findViewById(R.id.web_print);
        web_print.setText(languageFile.get_Sync(language_code));
        TextView web_print2 = (TextView) mDialouge.findViewById(R.id.web_print2);
        web_print2.setText(languageFile.get_Sync_Message(language_code));
        mDialouge.getWindow().setBackgroundDrawable(new ColorDrawable(Color.TRANSPARENT));

    }

    private void handleBluetoothDevices() {
        mHandler.postDelayed(new Runnable() {
            @Override
            public void run() {
                bluuetoothTask();
            }
        }, 200);
    }

    private void languageChangeWithLanguageCode() {
        radio_1_single.setText(languageFile.getsingledirectionMap(language_code));
        radio_button_double.setText(languageFile.getdoubledirectionMap(language_code));
        direction_textview.setText(languageFile.getsingledirectionMap(language_code));
        colorGet.setText("  " + languageFile.getDotPrinterASpectration(language_code));

        macdetails.setText("  " + languageFile.getconnectDotpreinter(language_code));

        print_density_text.setText("  " + languageFile.getDotPrinterDensity(language_code));
        print_copy_text.setText("  " + languageFile.get_constract(language_code));

        print_speed_text.setText("  " + languageFile.getCoppies(language_code));
        constarct_text.setText("  " + languageFile.getdotpositionRight(language_code));

        positiondown_text.setText("  " + languageFile.getdotpositionDown(language_code));
        print_setup.setText("  " + languageFile.getPrint_setup(language_code));
        printtimer.setText("  " + languageFile.getPrint_out(language_code));
        if (connectedornot.getText().toString() == "Not Connected") {
            printtimer.setText("  " + languageFile.get_Not_Connected(language_code));
        }
        if (connedddd.getText().toString() == "Not Connected") {
            connedddd.setText("  " + languageFile.get_Not_Connected(language_code));
            connedddd.setTextColor(Color.parseColor("#004368"));
            Drawable icon = getResources().getDrawable(R.drawable.connectedsign);
            connedddd.setCompoundDrawablesWithIntrinsicBounds(icon, null, null, null);

        }


    }

    private void getIntentValueFromInten() {
        try {
            main_paper_size=getIntent().getStringExtra("main_paper_size");
            String language_code_transfer = getIntent().getStringExtra("language_code");
            myheight__2 = getIntent().getStringExtra("myheight");
            if (language_code_transfer != null || language_code_transfer != "") {
                language_code = language_code_transfer;
            } else {
                language_code = language_code;
            }
            String language_code_get = getIntent().getStringExtra("language_code");
            if (language_code_get == null || TextUtils.isEmpty(language_code_get)) {
                language_code = "en-US";
            } else {
                language_code = language_code_get;
            }
            myprintercategory = "esc";
            selectcategory = getIntent().getStringExtra("myCategory");
            //wight = getIntent().getStringExtra("wigth");
            //height = getIntent().getStringExtra("height");

            /*if (TextUtils.isEmpty(selectcategory)) {
                selectcategory = "esc";
            } else {
                selectcategory = selectcategory;
            }
            if (TextUtils.isEmpty(wight)) {
                wight = "384";
            } else {
                wight = wight;
            }
            if (TextUtils.isEmpty(height)) {
                height = "384";
            } else {
                height = height;
            }
             */
            myheight = getIntent().getStringExtra("myheight");
            mywidth = getIntent().getStringExtra("mywidth");


        } catch (Exception e) {
            language_code = language_code;
        }
    }

    private void dismisLoadingDialouge() {

        Log.e("DDDDDDDD", "AAAAA");
        runOnUiThread(new Runnable() {
            @Override
            public void run() {
                loadingDialouge.dismiss();
            }
        });

    }


    private void showLoadingDialouge() {
        final Timer t = new Timer();

        t.scheduleAtFixedRate(new TimerTask() {
            public void run() {
                runOnUiThread(new Runnable() {
                    public void run() {
                        runOnUiThread(new Runnable() {
                            @Override
                            public void run() {
                                adCircleProgress4.setAdProgress(i2);
                            }
                        });



                        if (i2 == 100 || i2 == 100.0 || i2 == 100.00) {
                            runOnUiThread(new Runnable() {
                                @Override
                                public void run() {
                                    loadingDialouge.dismiss();
                                }
                            });

                            adCircleProgress4.setAdProgress(100);
                            i = 0;
                        }


                        i2++;
                    }
                });
            }
        }, 0, 100);
        loadingDialouge.show();
        Log.e("DDDDDDDD", "AAAAA");
        runOnUiThread(() -> {

        });
    }
    private void showLoadingDialog() {
        if (loadingDialouge != null && !loadingDialouge.isShowing()) {
            adCircleProgress4.setAdProgress(0);

            new Thread(new Runnable() {
                @Override
                public void run() {
                    for(int lop =0;lop<10;lop++) {
                        adCircleProgress4.setAdProgress(0);
                        //
                        for(int i = 0; i <= 100; i++) {
                            try {
                                Thread.sleep(100); // Adjust the sleep time as needed
                            } catch (InterruptedException e) {
                                e.printStackTrace();
                            }

                            final int progress = i; // Final variable for using inside the UI thread

                            runOnUiThread(new Runnable() {
                                @Override
                                public void run() {
                                    adCircleProgress4.setAdProgress(progress); // Update progress in UI thread
                                }
                            });

                            // Check if progress reached 100%, then reset
                            if (progress == 100) {
                                try {
                                    Thread.sleep(500); // Optional delay before resetting
                                } catch (InterruptedException e) {
                                    e.printStackTrace();
                                }

                                runOnUiThread(new Runnable() {
                                    @Override
                                    public void run() {
                                        adCircleProgress4.setAdProgress(0); // Reset progress to 0
                                    }
                                });
                            }
                        }
                        //
                    }

                }
            }).start();
        }

        loadingDialouge.show();

    }
    private void setupLoading() {
        loadingDialouge = new Dialog(WifiSDKPartActivity.this);
        loadingDialouge.requestWindowFeature(Window.FEATURE_NO_TITLE);
        loadingDialouge.setContentView(R.layout.layoutialouge);
        adCircleProgress4 = (AdCircleProgress) loadingDialouge.findViewById(R.id.pgb_progress4);
        TextView web_print_dilouge = (TextView) loadingDialouge.findViewById(R.id.web_print_dilouge);
        web_print_dilouge.setText(languageFile.getprintConvert(language_code));

        TextView web_printDetails = (TextView) loadingDialouge.findViewById(R.id.web_printDetails);
        web_printDetails.setText(languageFile.getprintConvertDetails(language_code));
    }

    private void printcommandForDotPrint() {
        printcommand.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {


                int selectedId = radioGroup.getCheckedRadioButtonId();
                genderradioButton = (RadioButton) findViewById(selectedId);
                if(selectedId==2131362496)
                {
                    selectedItem = "1";
                }
                else if(selectedId==2131362499)
                {
                    selectedItem = "0";
                }
                else{
                    selectedItem = "1";
                }

                mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
                mBluetoothAdapter = mBluetoothManager.getAdapter();
                if(mBluetoothAdapter.isEnabled())
                {
                    onclickbluetoothActivity = true;
                    if (connedddd.getText().toString() == "Not Connected")
                    {
                        Toast.makeText(WifiSDKPartActivity.this, languageFile.get_no_printer(language_code), Toast.LENGTH_SHORT).show();
                    }
                    else{

                        showingloadingMain();
                        onclickTask();

                        // showLoadingDialog();


                    }



                }
                else  {
                    android.app.AlertDialog.Builder mybuilder = new android.app.AlertDialog.Builder(WifiSDKPartActivity.this);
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
                            if (ActivityCompat.checkSelfPermission(WifiSDKPartActivity.this, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
                                mBluetoothAdapter.enable();
                                Toasty.info(getApplicationContext(), languageFile.get_bluetooth_is_open(language_code), Toasty.LENGTH_SHORT, true).show();
                            } else {
                                mBluetoothAdapter.enable();
                                Toasty.info(getApplicationContext(), languageFile.get_bluetooth_is_open(language_code), Toasty.LENGTH_SHORT, true).show();
                            }

                        }
                    }).create().show();
                }






            }
        });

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

    private Bitmap fillupMarginTopandBottom(Bitmap mergedBitmap, int merge_value) {
        int newHeight = mergedBitmap.getHeight() + merge_value;
        int newWidth = mergedBitmap.getWidth();
        Bitmap newBitmap = Bitmap.createBitmap(newWidth, newHeight, Bitmap.Config.ARGB_8888);
        Canvas canva = new Canvas(newBitmap);
        Paint paint = new Paint();
        paint.setColor(Color.WHITE);
        canva.drawRect(0, 0, newWidth, merge_value, paint);
        canva.drawBitmap(mergedBitmap, 0, merge_value, null);
        return  newBitmap;
    }

    private void onclickTask() {
        mBluetoothAdapter.cancelDiscovery();
        if (continue_print == 0) {
            getValues();
            if ((TextUtils.isEmpty(name) || name.toString() == null) && (TextUtils.isEmpty(mobile) || mobile.toString() == null)) {
                runOnUiThread(new Runnable() {
                    @Override
                    public void run() {
                        loadingDialouge.dismiss();
                    }
                });


                Toast.makeText(WifiSDKPartActivity.this, languageFile.get_no_printer(language_code), Toast.LENGTH_SHORT).show();
            } else {
                if ((name.toString().equals("THT") || name.toString().contains("THT")) && (mobile.toString().equals("01:01:01:01:01"))) {
                    runOnUiThread(new Runnable() {
                        @Override
                        public void run() {
                            loadingDialouge.dismiss();
                        }
                    });

                    Toast.makeText(WifiSDKPartActivity.this, languageFile.get_no_printer(language_code), Toast.LENGTH_SHORT).show();
                } else {
                    getValues();
                    String BlueMac = mobile;


                    mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
                    mBluetoothAdapter = mBluetoothManager.getAdapter();
                    final BluetoothDevice device = mBluetoothAdapter.getRemoteDevice(BlueMac);
                    ///Toasty.info(getApplicationContext(),"Please active bluetooth"+mBluetoothAdapter.isEnabled(),Toasty.LENGTH_SHORT,true).show();
                    if (!mBluetoothAdapter.isEnabled()) {
                        // Toasty.info(getApplicationContext(), "Please active bluetooth", Toasty.LENGTH_SHORT, true).show();
                        android.app.AlertDialog.Builder mybuilder = new android.app.AlertDialog.Builder(WifiSDKPartActivity.this);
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
                                if (ActivityCompat.checkSelfPermission(WifiSDKPartActivity.this, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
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
                        if (name.toString().contains("WifiPrinter")) {
                            runOnUiThread(new Runnable() {
                                @Override
                                public void run() {
                                    loadingDialouge.dismiss();
                                }
                            });

                            double width = Double.parseDouble(mywidth) ;
                            double height = Double.parseDouble(myheight);
                            // Toasty.info(getApplicationContext(), "Please active bluetooth", Toasty.LENGTH_SHORT, true).show();
                            // ThreadStateBlueTooth();
                            onclickForTranscation = 1;

                            connectFirst(BlueMac, width, height);

                            BluetoothDevice device22 = mBluetoothAdapter.getRemoteDevice(BlueMac.toString());


                        }


                    }
                }

            }
        } else {
            runOnUiThread(new Runnable() {
                @Override
                public void run() {
                    loadingDialouge.dismiss();
                }
            });

            Toasty.warning(WifiSDKPartActivity.this, languageFile.get_cannotPrintNow(language_code), Toasty.LENGTH_SHORT, true).show();
        }
    }

    private void ThreadStateBlueTooth() {
        mHandler.postDelayed(new Runnable() {
            @Override
            public void run() {
                stateBlueTooth();
            }
        }, 500);

    }

    private void stateBlueTooth() {
        //IntentFilter intentFilter1= new IntentFilter(BluetoothDevice.ACTION_ACL_CONNECTED);//注册广播连接状态
        IntentFilter intentFilter1 = new IntentFilter();
        intentFilter1.addAction(BluetoothAdapter.ACTION_STATE_CHANGED);
        intentFilter1.addAction(BluetoothDevice.ACTION_ACL_CONNECTED);
        intentFilter1.addAction(BluetoothDevice.ACTION_ACL_DISCONNECTED);
        intentFilter1.addAction(BluetoothDevice.ACTION_ACL_DISCONNECT_REQUESTED);

        registerReceiver(bluetoothState, intentFilter1);//用BroadcastReceiver 来取得结果
    }
    int onclickForTranscation= 0;
    private final BroadcastReceiver bluetoothState = new BroadcastReceiver() {
        @Override

        public void onReceive(Context context, Intent intent) {

            String action = intent.getAction();
            BluetoothDevice device = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);


            Log.e(TAG, "16" + action);

            if (action != null)
                switch (action) {
                    case BluetoothAdapter.ACTION_STATE_CHANGED:
                        int blueState = intent.getIntExtra(BluetoothAdapter.EXTRA_STATE, 0);
                        switch (blueState) {
                            case BluetoothAdapter.STATE_ON:
                                BlueState = false;
                                BlueMac = "";
                                dismisLoadingDialouge();
                                BlueName = "";
                                Log.e(TAG, "10蓝牙已经打开了");
                                break;
                            case BluetoothAdapter.STATE_OFF:
                                Log.e(TAG, "11蓝牙已经关闭了");
                                BlueState = false;
                                dismisLoadingDialouge();
                                BlueMac = "";
                                BlueName = "";
                                break;
                            case BluetoothAdapter.STATE_DISCONNECTED:
                                Log.e(TAG, "17" + action);
                                BlueState = false;
                                BlueMac = "";
                                dismisLoadingDialouge();
                                BlueName = "";
                                break;
                            case BluetoothAdapter.STATE_DISCONNECTING:
                                Log.e(TAG, "18" + action);
                                BlueState = false;
                                BlueMac = "";
                                BlueName = "";
                                dismisLoadingDialouge();
                                runOnUiThread(new Runnable() {
                                    @Override
                                    public void run() {
                                        loadingDialouge.dismiss();
                                    }
                                });


                                break;
                        }
                        Log.e(TAG, "12-----------");
                        break;
                    case BluetoothDevice.ACTION_ACL_CONNECTED:


                        Log.e(TAG, "13已连接");
                        BlueMac = device.getAddress().toString();

                        BlueName = device.getName().toString();
                        BlueState = true;
                        new Handler().postDelayed(new Runnable() {
                            @Override
                            public void run() {
                                //Display1.setText("停止搜索");
                                if (socket == null) {
                                    runOnUiThread(new Runnable() {
                                        @Override
                                        public void run() {
                                            loadingDialouge.dismiss();
                                        }
                                    });
                                    Log.e("SocketNull", "" + socket);
                                } else {
                                    socketall = socket;
                                    getValues();
                                    String bluuu = mobile;
                                    double height = Double.parseDouble(myheight);
                                    double width = Double.parseDouble(mywidth);
                                    if(onclickForTranscation>0)
                                    {
                                        wifiprinterConnectAndPrint(bluuu, width, height);
                                    }

                                    //



                                }
                            }
                        }, 1000);
                        break;
                    case BluetoothDevice.ACTION_ACL_DISCONNECTED:
                        Log.e(TAG, "14已经断开");
                        disconnected_controller = 1;
                        BlueState = false;
                        BlueMac = "";
                        dismisLoadingDialouge();
                        printtimer.setText("  " + languageFile.getPrint_out(language_code));
                        BlueName = "";
                        runOnUiThread(new Runnable() {
                            @Override
                            public void run() {
                                loadingDialouge.dismiss();
                            }
                        });

                        if (BlueState == true) {
                            BlueState = false;
                            BlueMac = "";
                            BlueName = "";

                            try {
                                if (socketall.isConnected())
                                    socketall.close();
                                socketall = null;
                                socket = null;


                            } catch (IOException e222) {
                                Log.e("Arifu", "" + e222);
                            }

                        } else {
                            BlueState = false;
                            BlueMac = "";
                            BlueName = "";
                        }

                        if (socket == null) {
                            Log.e(TAG, "null is sockey2");
                        }
                        //


                        socketall = null;
                        socket = null;
                        BlueState = false;
                        BlueMac = "";
                        BlueName = "";
                        socket = null;
                        socketall = null;

                        getValues();
                        String BlueMac = mobile;
                        double width = Double.parseDouble(mywidth);
                        double height = Double.parseDouble(myheight);

                        connectFirst(BlueMac, width, height);




                        //




                        break;
                    case BluetoothDevice.ACTION_ACL_DISCONNECT_REQUESTED:
                        Log.e(TAG, "19已经断开");
                        BlueState = false;
                        BlueMac = "";
                        BlueName = "";

                        break;

                }
            else {
                Log.e(TAG, "15null");
            }

        }
    };
    private BluetoothAdapter bluetoothAdapter;
    private BluetoothDevice targetDevice;
    int checkCount = 0;
    private void connectFirst(String blueMac, double width, double height) {
        getValues();


        //ThreadStateBlueTooth();

        Log.e("Conneee","Comee");

        if (!BlueState) {


            BluetoothDevice device = mBluetoothAdapter.getRemoteDevice(blueMac.toString());
            try {

                socket = device.createRfcommSocketToServiceRecord(MY_UUID);
                meServerSocketall = mBluetoothAdapter.listenUsingRfcommWithServiceRecord(
                        "angenlblue", MY_UUID);
                Log.e(TAG, blueMac.toString());
                socket.connect();

            } catch (IOException e) {
                Log.e(TAG, "e");
            }
            Log.e(TAG, "6" + BlueState);


            // closeConnection();;
            // onclickForTranscation = 1;
            int stack =0;
            // ThreadStateBlueTooth();
            runOnUiThread(new Runnable() {
                @Override
                public void run() {
                    loadingDialouge.dismiss();
                }
            });


        } else if (BlueState && !BlueMac.equals(blueMac)) {
            BlueState = false;
            BlueMac = "";
            BlueName = "";

            BluetoothDevice device = mBluetoothAdapter.getRemoteDevice(blueMac.toString());
            try {
                socket = device.createRfcommSocketToServiceRecord(MY_UUID);
                meServerSocketall = mBluetoothAdapter.listenUsingRfcommWithServiceRecord(
                        "angenlblue", MY_UUID);
                socket.connect();


                Log.e(TAG, "6.5");

            } catch (IOException e) {
                Log.e(TAG, "e");
            }

            Log.e(TAG, "7" + blueMac);
        } else {
            Log.e(TAG, "8" + blueMac);

            new Handler().postDelayed(new Runnable() {
                @Override
                public void run() {

                    if (socket == null) {
                        if (BlueState == true) {
                            try {

                                socketall = null;
                                socket = null;


                            } catch (Exception e222) {
                                Log.e("Arifu", "" + e222);
                            }

                        }


                        BluetoothDevice device = mBluetoothAdapter.getRemoteDevice(blueMac.toString());

                        try {


                            socket = device.createRfcommSocketToServiceRecord(MY_UUID);
                            meServerSocketall = mBluetoothAdapter.listenUsingRfcommWithServiceRecord(
                                    "angenlblue", MY_UUID);
                            Log.e(TAG, blueMac.toString());
                            socket.connect();
                        } catch (IOException e) {
                            Log.e(TAG, "e");
                        }


                    } else {
                        socketall = socket;


                        wifiprinterConnectAndPrint(BlueMac, width, height);

                    }
                }
            }, 1000);
        }


    }


    public Bitmap convertGreyImgByFloyd(Bitmap img) {

        //img=bitmap2Gray(img);
        int width = img.getWidth();         //获取位图的宽
        int height = img.getHeight();       //获取位图的高


        int[] pixels = new int[width * height]; //通过位图的大小创建像素点数组


        img.getPixels(pixels, 0, width, 0, 0, width, height);
        int[] gray = new int[height * width];
        for (int i = 0; i < height; i++) {
            for (int j = 0; j < width; j++) {
                int grey = pixels[width * i + j];
                int green = ((grey & 0x0000FF00) >> 8);
                int blue = (grey & 0x000000FF);
                int red = ((grey & 0x00FF0000) >> 16);
                int brightness = (int) ((float) red * 0.3 + (float) green * 0.59 + (float) blue * 0.11);
                gray[width * i + j] = brightness;
            }
        }


        int e = 0;
        for (int i = 0; i < height; i++) {
            for (int j = 0; j < width; j++) {
                int g = gray[width * i + j];
                if (g >= 128) {//PrintContrastNow
                    pixels[width * i + j] = 0xffffffff;
                    e = g - 255;


                } else {
                    pixels[width * i + j] = 0xff000000;
                    e = g - 0;
                }
                if (j < width - 1 && i < height - 1) {
                    //右边像素处理
                    gray[width * i + j + 1] += 3 * e / 8;
                    //下
                    gray[width * (i + 1) + j] += 3 * e / 8;
                    //右下
                    gray[width * (i + 1) + j + 1] += e / 4;
                } else if (j == width - 1 && i < height - 1) {//靠右或靠下边的像素的情况
                    //下方像素处理
                    gray[width * (i + 1) + j] += 3 * e / 8;
                } else if (j < width - 1 && i == height - 1) {
                    //右边像素处理
                    gray[width * (i) + j + 1] += e / 4;
                }
            }


        }


        Bitmap mBitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888);
        mBitmap.setPixels(pixels, 0, width, 0, 0, width, height);


        return mBitmap;
    }

    private byte[] BitmapToRGBbyteWIFI(Bitmap bitmapOrg) {
        ArrayList<Byte> Gray_ArrayList;
        Gray_ArrayList = new ArrayList<Byte>();
        int height = 1080;

        height = bitmapOrg.getHeight();
        ///
        int width = bitmapOrg.getWidth();
        Log.e("BitmapWidth",""+width);
        Log.e("BitmapWidth",""+height);

        HuiDu_Colour = new int[width+2][height+2];
        White_Colour = new int[width+2][height+2];
        Mixed_Colour = new int[width+2][height+2];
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

                    if (grey > Integer.parseInt(clearity_textview.getText().toString())) {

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
                int aBc = 0;

            }

/*
            byte[] sss = new byte[Gray_ArrayList.size()];
            Gray_Send = new Byte[Gray_ArrayList.size()];
            Gray_ArrayList.toArray(Gray_Send);
            for (int xx = 0; xx < Gray_Send.length; xx++) {
                sss[xx] = Gray_Send[xx];
            }*/
            return null;
        } catch (Exception e) {

        }
        return null;
    }

    boolean isConnected = false;
    int bitmapHeight = 1080;
    int bitmapWidth = 384;
    OutputStream os = null;
    CountDownTimer countDownTimer, countDownTimer1;
    private static int[][] combineWidth(int[][] mixed_Colour, int[][] white_Colour, int mergeIndex) {
        int rows = Math.min(mixed_Colour.length, white_Colour.length);
        int cols = Math.min(mixed_Colour[0].length, white_Colour[0].length);
        rows = 1440;
        //1000

        int[][] combinedArray = new int[rows][cols];


        for (int i = 0; i < mergeIndex ; i++) {
            for (int j = 0; j < cols ; j++) {
                combinedArray[i][j] = mixed_Colour[i][j];
            }
            //System.arraycopy(mixed_Colour[i], 0, combinedArray[i], 0, cols);
        }
        int taking_row = rows - mergeIndex;
        for (int i = 0; i < taking_row; i++) {
            int  target_index = i + mergeIndex;
            for (int j = 0; j < cols ; j++) {
                combinedArray[target_index][j] = white_Colour[i][j];
            }
            //System.arraycopy(white_Colour[i], 0, combinedArray[target_index], 0, cols);
        }

        return combinedArray;
    }
    /*private static int[][] combineArrays(int[][] huiDu_Colour, int[][] white_Colour, int mergeIndex) {
        int rows = Math.min(huiDu_Colour.length, white_Colour.length);
        int cols = Math.min(huiDu_Colour[0].length, white_Colour[0].length);

        int[][] combinedArray = new int[rows][cols];

        if(mergeIndex>=0)
        {
            for (int i = 0; i < mergeIndex && i < rows; i++) {
                System.arraycopy(white_Colour[i], 0, combinedArray[i], 0, cols);
            }
            int taking_row = rows - mergeIndex;
            for (int i = 0; i < taking_row; i++) {
                int  target_index = i + mergeIndex;
                System.arraycopy(huiDu_Colour[i], 0, combinedArray[target_index], 0, cols);
            }
        }
        else{
            mergeIndex = Math.abs(mergeIndex);
            for (int i = mergeIndex; i < rows; i++) {
                int  target_index = i - mergeIndex;
                System.arraycopy(huiDu_Colour[i], 0, combinedArray[target_index], 0, cols);
            }
            for (int i = 0; i < mergeIndex; i++) {
                int target_index = i + (rows - mergeIndex);
                System.arraycopy(white_Colour[i], 0, combinedArray[target_index], 0, cols);
            }
        }

        return combinedArray;
    }
*/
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
//marge



    public static Bitmap fillBitmapWithWhite(Bitmap bitmap, int targetWidth) {
        int width = bitmap.getWidth();
        int height = bitmap.getHeight();
        Bitmap newBitmap = Bitmap.createBitmap(targetWidth, height, Bitmap.Config.ARGB_8888);
        Canvas canvas = new Canvas(newBitmap);
        canvas.drawColor(Color.WHITE);
        canvas.drawBitmap(bitmap, 0, 0, null);
        return newBitmap;
    }
    ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
    int n = 1;
    int disconnected_controller =  0;
    Bitmap mergedBitmap;
    private void wifiprinterConnectAndPrint(String bl, double mainimagewidth, double mainimageheight) {
        double desiredWidth = mainimagewidth; // Replace with your desired width
        double desiredHeight = mainimageheight;
        String BlueMac = bl;
        mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
        mBluetoothAdapter = mBluetoothManager.getAdapter();

        if(check_copies ==  true)
        {
            n = Integer.parseInt(value_copies);
        }
        else{
            n=1;
        }

        int totalPrintCommands = n;
        mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
        mBluetoothAdapter = mBluetoothManager.getAdapter();

        Log.e("ConnectedWifi", "Wifiiiiiiiiiii");
        for (int kk = 0; kk < bitmapList.size(); kk++) {
            mergedBitmap = null;
            final Bitmap bitmap = bitmapList.get(kk);
            Log.e("Bitmap_PrintMap", "PrintImage : "+kk);
            Bitmap resizedBitmap = Bitmap.createBitmap((int) desiredWidth, (int) desiredHeight, Bitmap.Config.ARGB_8888);
            Canvas canvas = new Canvas(resizedBitmap);
            Rect srcRect = new Rect(0, 0, bitmap.getWidth(), bitmap.getHeight());
            Rect destRect = new Rect(0, 0, (int) desiredWidth, (int) desiredHeight);
            canvas.drawBitmap(bitmap, srcRect, destRect, null);
            if (checking_on.isChecked()) {
                resizedBitmap = convertGreyImgByFloyd(resizedBitmap);
            } else {
                resizedBitmap = resizedBitmap;
            }

            onclickForTranscation = 0;
            //bitmap

            mergedBitmap = fillBitmapWithWhite(resizedBitmap, 1440);
            double vallueTopBottom = Double.parseDouble(positiondowne_edit.getText().toString()) * HeightDotsPerMM;
            int marginBottomAndTop = (int) vallueTopBottom;
            mergedBitmap= fillupMarginTopandBottom(mergedBitmap,marginBottomAndTop);

            //left and right
            if(Integer.parseInt(positionright_edit.getText().toString())>0)
            {
                double vallueLeftRight = Double.parseDouble(positionright_edit.getText().toString()) * widthDotsPerMM;
                int marginLeftAndRight = (int) vallueLeftRight;
                mergedBitmap= fillupMarginLeftAndRight(mergedBitmap,marginLeftAndRight);
            }


            final byte[] bitmapGetByte = BitmapToRGBbyteWIFI(mergedBitmap);//convertBitmapToRGBBytes (resize);
            Mixed_Colour = HuiDu_Colour;
            if(Integer.parseInt(positionright_edit.getText().toString())<0)
            {
                double vallueLeftRight = Double.parseDouble(positionright_edit.getText().toString()) * widthDotsPerMM;
                int marginLeftAndRight = (int) vallueLeftRight;
                HuiDu_Colour=combineArrays(HuiDu_Colour,White_Colour,marginLeftAndRight);
            }


            Log.e("ConnectedWifi", "Wifiiiiiiiiiii");

            Log.e("Connected", "Connected");
            try {
                if (ActivityCompat.checkSelfPermission(
                        WifiSDKPartActivity.this,
                        Manifest.permission.BLUETOOTH_CONNECT) !=
                        PackageManager.PERMISSION_GRANTED) {

                    int copiesPrinted = 0;

                    for (int i = 0; i < totalPrintCommands; i++)//angenl111   for (int i = 0; i < totalPrintCommands; i++)//angenl111
                    {
                        Log.e("dolon22", "" + i);
                        os = socketall.getOutputStream();

                        Log.e("dolon22", "" + os);

                        Random random = new Random();
                        int sendingnumber = random.nextInt(10);
                        int mimisecond = sendingnumber * 1000;



                        try {



                            // Create a ByteArrayOutputStream to store the data
                            byteArrayOutputStream.reset();;
                            int  single = 0x00;
                            if(selectedItem=="1")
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
/*
,
                                                        0x06, 0x30,
                                                        0x1B, 0xA0,0x00
 */
// Write commands to the ByteArrayOutputStream
                            for (int command : commands) {
                                byteArrayOutputStream.write(command);
                            }
                            //high and low


                            double mainpaperHeight =  Double.parseDouble(main_paper_size);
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
                            //byteArrayOutputStream.write(0x30);

                            byteArrayOutputStream.write(0x1B);
                            byteArrayOutputStream.write(0xA0);
                            byteArrayOutputStream.write(0x00);





                            int mainImageHeight =mergedBitmap.getHeight();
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
                                        if(j>mainImageHeight-1)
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
                                        byteArrayOutputStream.write(0x00); // Assuming you want to write 0 if PictureXY is not 8 bits long
                                    }
                                }

                                for (int w = 1; w < 1441; w++) {
                                    PictureXY = "";
                                    for (int j = image_height; j < 16 + image_height; j++) {
                                        if(j>mainImageHeight-1)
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
                                        byteArrayOutputStream.write(0x00); // Assuming you want to write 0 if PictureXY is not 8 bits long
                                    }
                                }

                                image_height = image_height + 15;
                                byteArrayOutputStream.write(0x1B);
                                byteArrayOutputStream.write(0x4A);
                                byteArrayOutputStream.write(0x10);
                            }
                            copiesPrinted ++ ;
                            int[] downcommand = {
                                    0x0A, 0x1D, 0x56, 0x53
                            };
                            for (int command : downcommand) {
                                byteArrayOutputStream.write(command);
                            }

// Convert the ByteArrayOutputStream to a byte array
                            byte[] data = byteArrayOutputStream.toByteArray();
                            Log.e("datatttttt",""+data);
                            os.write(data);
                            os.flush();
                            printtimer.setText("  " + languageFile.getPrint_out(language_code));

// Now 'data' contains all the bytes that you wrote using os.write() calls
                            dismissMainLoading();



                            runOnUiThread(new Runnable() {
                                @Override
                                public void run() {
                                    loadingDialouge.dismiss();

                                }
                            });


                        } catch (Exception e) {
                            e.printStackTrace();

                            printtimer.setText("  " + languageFile.getPrint_out(language_code));
                            getValues();

                            Log.e("ArifulBroken", "Broken pipe exception occurred: " + e.getMessage());

                            dismissMainLoading();
                            runOnUiThread(new Runnable() {
                                @Override
                                public void run() {
                                    loadingDialouge.dismiss();

                                }
                            });
                            Log.e("Ariful7", "" + e.getMessage());
                        }
                        finally {
                            dismissMainLoading();
                            runOnUiThread(new Runnable() {
                                @Override
                                public void run() {
                                    loadingDialouge.dismiss();
                                }
                            });
                        }



                        isConnected = false;
                        continue_print = 0;

                    }


                } else {
                    // from
                    int copiesPrinted = 0;

                    for (int i = 0; i < totalPrintCommands; i++)//angenl111   for (int i = 0; i < totalPrintCommands; i++)//angenl111
                    {
                        copiesPrinted ++ ;
                        Log.e("dolon22", "" + i);
                        os = socketall.getOutputStream();

                        Log.e("dolon22", "" + os);

                        Random random = new Random();
                        int sendingnumber = random.nextInt(10);
                        int mimisecond = sendingnumber * 1000;


                        try {



                            // Create a ByteArrayOutputStream to store the data
                            byteArrayOutputStream.reset();;
                            int  single = 0x00;
                            if(selectedItem=="1")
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
/*
,
                                                        0x06, 0x30,
                                                        0x1B, 0xA0,0x00
 */
// Write commands to the ByteArrayOutputStream
                            for (int command : commands) {
                                byteArrayOutputStream.write(command);
                            }
                            //high and low


                            double mainpaperHeight =  Double.parseDouble(main_paper_size);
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
                            //byteArrayOutputStream.write(0x30);

                            byteArrayOutputStream.write(0x1B);
                            byteArrayOutputStream.write(0xA0);
                            byteArrayOutputStream.write(0x00);





                            int mainImageHeight =mergedBitmap.getHeight();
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
                                        if(j>mainImageHeight-1)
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
                                        byteArrayOutputStream.write(0x00); // Assuming you want to write 0 if PictureXY is not 8 bits long
                                    }
                                }

                                for (int w = 1; w < 1441; w++) {
                                    PictureXY = "";
                                    for (int j = image_height; j < 16 + image_height; j++) {
                                        if(j>mainImageHeight-1)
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
                                        byteArrayOutputStream.write(0x00); // Assuming you want to write 0 if PictureXY is not 8 bits long
                                    }
                                }

                                image_height = image_height + 15;
                                byteArrayOutputStream.write(0x1B);
                                byteArrayOutputStream.write(0x4A);
                                byteArrayOutputStream.write(0x10);
                            }
                            int[] downcommand = {
                                    0x0A, 0x1D, 0x56, 0x53
                            };
                            for (int command : downcommand) {
                                byteArrayOutputStream.write(command);
                            }

// Convert the ByteArrayOutputStream to a byte array
                            byte[] data = byteArrayOutputStream.toByteArray();
                            Log.e("datatttttt",""+data);
                            os.write(data);
                            os.flush();
                            printtimer.setText("  " + languageFile.getPrint_out(language_code));

// Now 'data' contains all the bytes that you wrote using os.write() calls


                            if(copiesPrinted==totalPrintCommands)
                            {

                            }

                            runOnUiThread(new Runnable() {
                                @Override
                                public void run() {
                                    dismissMainLoading();
                                    loadingDialouge.dismiss();

                                }
                            });


                        } catch (Exception e) {
                            e.printStackTrace();

                            printtimer.setText("  " + languageFile.getPrint_out(language_code));
                            getValues();

                            Log.e("ArifulBroken", "Broken pipe exception occurred: " + e.getMessage());
                            dismissMainLoading();

                            runOnUiThread(new Runnable() {
                                @Override
                                public void run() {
                                    loadingDialouge.dismiss();
                                }
                            });
                            Log.e("Ariful7", "" + e.getMessage());
                        }
                        finally {
                            dismissMainLoading();
                        }


                        isConnected = false;
                        continue_print = 0;

                    }

///

                }
            }catch (Exception e)
            {
                Log.e("Errrr",""+e.getMessage());
                dismissMainLoading();
            }
            finally {
                dismissMainLoading();
            }







        }




    }
    public void closeConnection() {
        if (socket != null && !socket.isConnected()) {
            try {
                socket.close();
                socketall.close();
            } catch (IOException e) {
                // Handle IOException when closing the socket
                e.printStackTrace();
            }
        }
    }
    private Bitmap rotateBitmap(Bitmap sourceBitmap, float angle) {
        Matrix matrix = new Matrix();
        matrix.postRotate(angle);

        // Create a new rotated Bitmap
        return Bitmap.createBitmap(sourceBitmap, 0, 0, sourceBitmap.getWidth(), sourceBitmap.getHeight(), matrix, true);
    }

    private void updateImageView(ImageView imageView, byte[] bitmapData, float rotationAngle) {
        // Convert byte array to Bitmap
        Bitmap originalBitmap = BitmapFactory.decodeByteArray(bitmapData, 0, bitmapData.length);

        // Rotate the Bitmap by the specified angle
        Bitmap rotatedBitmap = rotateBitmap(originalBitmap, rotationAngle);

        // Set the rotated Bitmap to the ImageView
        imageView.setImageBitmap(rotatedBitmap);
    }

    private void imageSection() {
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
            int current_state_index_plus_one = currentImageIndex + 1;
            macdetailsgg.setText(" " + current_state_index_plus_one + "/" + receivedImages.size());
        }
        int current_state_index_plus_one = currentImageIndex + 1;

        macdetailsgg.setText(" " + current_state_index_plus_one + "/" + receivedImages.size());

        imageposit.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                // Change to the next image when the ImageView is clicked
                if (receivedImages.size() == 1) {

                } else {
                    currentImageIndex = (currentImageIndex + 1) % receivedImages.size();
                    updateImageView(imageposit, receivedImages.get(currentImageIndex), Float.parseFloat("0.0")); // Rotate by 90 degrees
                    int current_state_index_plus_one = currentImageIndex + 1;
                    macdetailsgg.setText(" " + current_state_index_plus_one + "/" + receivedImages.size());
                }

            }
        });


    }


    private void getValues() {

        try {

            session.isLoggedIn();
            user = session.getUserDetails();
            name = user.get(UserSession.KEY_NAME);

            email = user.get(UserSession.KEY_EMAIL);
            mobile = user.get(UserSession.KEY_MOBiLE);
            photo = user.get(UserSession.KEY_PHOTO);
            username = user.get(UserSession.Username);
            if (TextUtils.isEmpty(mobile) || mobile.toString() == null) {
                mobile = "FB:7F:9B:F2:20:B7";
            } else {
                mobile = mobile;
            }
            if (TextUtils.isEmpty(name) || name.toString() == null) {
                name = "Unknown";
            } else {
                name = name;
                // macdetails.setText("  " + name + " " + mobile);
                connedddd.setText(" " + languageFile.get_Connected(language_code));
                connectedornot.setText(" " + name);
                connectedornot.setTextColor(Color.parseColor("#006400"));
                int screenWidth = ScreenUtils.getScreenWidth(getApplicationContext());
                if (screenWidth > 720) {

                    Log.e("Come", "12222");
                    String text_2 = name + " " + mobile;

                    //macdetails.setText(" "+text_2);
                } else {
                    String text_2 = name + " " + mobile;

                    //macdetails.setText(" "+text_2);
                }
            }

        } catch (Exception e) {
        }

    }

    private void savepreviousData() {
        /*
                          SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), "" + device.getName().toString(), "connectedDevice_Name");
                            SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), "" + device.getAddress().toString(), "connectedDevice_Address");
         */


    }

    private void bluuetoothTask() {
        if (chceckingAllpermission == 0) {
            checkAndRequestPermissions();
        }
        mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
        mBluetoothAdapter = mBluetoothManager.getAdapter();
        if (!mBluetoothAdapter.isEnabled() || mBluetoothAdapter == null) {

        } else {
            if (Build.VERSION.SDK_INT > 30) {
                if (chceckingAllpermission == 1) {
                    searchDEvices();
                }
            } else {
                searchDEvices();
            }

        }
        ThreadStateBlueTooth();


    }

    private final BroadcastReceiver bluetoothReceiver = new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
            String action = intent.getAction();
            if (BluetoothDevice.ACTION_FOUND.equals(action)) {
                BluetoothDevice device = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);
                if (!mDatas.contains(device)) {
                    mHandler.postDelayed(new Runnable() {
                        @Override
                        public void run() {
                            Log.e("HJ", "" + device.getAddress());

                            mDatas.add(device);
                            mRssis.add(i++);
                            mAdapter.notifyDataSetChanged();
                            deviceAdapter.add(device);
                            deviceAdapter.notifyDataSetChanged();
                        }
                    }, 100);


                }
            }

        }
    };

    private void searchDEvices() {
        Log.e("Cone", "nooooo");
        isScaning = true;
        if (ActivityCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN)
                != PackageManager.PERMISSION_GRANTED) {
        }
        mBluetoothAdapter.startDiscovery();
        deviceAdapter.clear();
        mDatas.clear();
        mRssis.clear();
        IntentFilter intentFilter = new IntentFilter(BluetoothDevice.ACTION_FOUND);
        registerReceiver(bluetoothReceiver, intentFilter);
    }

    private void initData() {
        mDatas = new ArrayList<>();
        mRssis = new ArrayList<>();
        mAdapter = new BleAdapter(WifiSDKPartActivity.this, mDatas, mRssis);
        mAdapter.notifyDataSetChanged();
    }

    public void onRequestPermissionsResult(int requestCode, @NonNull String[] permissions, @NonNull int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode == PERMISSION_REQUEST_CODE_ALL) {

            boolean allPermissionsGranted = true;
            for (int result : grantResults) {
                if (result != PackageManager.PERMISSION_GRANTED) {
                    allPermissionsGranted = false;
                    break;
                }
            }
            if (Build.VERSION.SDK_INT > 30) {
                if (allPermissionsGranted) {
                    showToast("All permissions granted.");
                    chceckingAllpermission = 1;
                } else {
                    showToast("Some permissions were denied.");
                    checkAndRequestPermissions();
                }
            } else {
            }


        }
    }

    private void initUI() {
        radioGroup=findViewById(R.id.radioGroup);
        radio_button_double=findViewById(R.id.radio_button_double);
        radio_1_single=findViewById(R.id.radio_1_single);
        spinner_textview=findViewById(R.id.spinner_textview);
        print_setup = findViewById(R.id.print_setup);
        direction_textview=findViewById(R.id.direction_textview);

        printtimer = findViewById(R.id.printtimer);
        searchdevices = findViewById(R.id.searchdevices);
        printcommand = findViewById(R.id.printcommand);
        positiondown_text = findViewById(R.id.positiondown_text);
        constarct_text = findViewById(R.id.constarct_text);
        print_speed_text = findViewById(R.id.print_speed_text);
        print_density_text = findViewById(R.id.print_density_text);
        print_copy_text = findViewById(R.id.print_copy_text);
        connectedornot = findViewById(R.id.connectedornot);
        macaddresssname = findViewById(R.id.macaddresssname);
        macdetails = findViewById(R.id.macdetails);
        connedddd = findViewById(R.id.connedddd);

        checking_on = findViewById(R.id.checking_on);

        colorGet = findViewById(R.id.colorGet);
        macdetailsgg = findViewById(R.id.macdetailsgg);

        imageposit = findViewById(R.id.imageposit);
        density_edit = findViewById(R.id.density_edit);
        density_textview = findViewById(R.id.density_textview);

        clearity_textview = findViewById(R.id.clearity_textview);
        clearity_edit = findViewById(R.id.clearity_edit);

        copies_textview = findViewById(R.id.copies_textview);
        copies_edit = findViewById(R.id.copies_edit);

        positionright_textview = findViewById(R.id.positionright_textview);
        positionright_edit = findViewById(R.id.positionright_edit);

        position_downn_textview = findViewById(R.id.position_downn_textview);
        positiondowne_edit = findViewById(R.id.positiondowne_edit);

        closedialouge = findViewById(R.id.closedialouge);


    }

    @Override
    public void onBackPressed() {
        finishActivity();
        super.onBackPressed();
    }
    int defaultSelection = 128 - 1;
    private void onclicklister() {
        closedialouge1.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                bottomSheetDialog11.dismiss();
            }
        });

        searchdevices.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
                mBluetoothAdapter = mBluetoothManager.getAdapter();
                if(mBluetoothAdapter.isEnabled())
                {
                    handleBluetoothDevices();
                    onclickbluetoothActivity = true;
                    bottomSheetDialog11.show();

                }
                else  {
                    android.app.AlertDialog.Builder mybuilder = new android.app.AlertDialog.Builder(WifiSDKPartActivity.this);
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
                            if (ActivityCompat.checkSelfPermission(WifiSDKPartActivity.this, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
                                mBluetoothAdapter.enable();
                                Toasty.info(getApplicationContext(), languageFile.get_bluetooth_is_open(language_code), Toasty.LENGTH_SHORT, true).show();
                            } else {
                                mBluetoothAdapter.enable();
                                Toasty.info(getApplicationContext(), languageFile.get_bluetooth_is_open(language_code), Toasty.LENGTH_SHORT, true).show();
                            }

                        }
                    }).create().show();
                }


            }
        });
        closedialouge.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                finishActivity();
            }
        });
        density_textview.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                density_textview.setVisibility(View.GONE);
                density_edit.setText(density_textview.getText().toString());
                density_edit.setVisibility(View.VISIBLE);
                visibilityAndDisable();
            }
        });
        clearity_textview.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                MyOptionsPickerView singlePicker = new MyOptionsPickerView(WifiSDKPartActivity.this);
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

                        constract_value = "" + items.get(options1);
                        defaultSelection = Integer.parseInt(constract_value);
                        clearity_textview.setText(""+constract_value);
                    }
                });
                singlePicker.show();
            }
        });
        copies_textview.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                copies_textview.setVisibility(View.GONE);
                copies_edit.setText(copies_textview.getText().toString());
                copies_edit.setVisibility(View.VISIBLE);
                visibilityAndDisable();
            }
        });
        positionright_textview.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                positionright_textview.setVisibility(View.GONE);
                positionright_edit.setText(positionright_textview.getText().toString());
                positionright_edit.setVisibility(View.VISIBLE);
                visibilityAndDisable();
            }
        });
        position_downn_textview.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                position_downn_textview.setVisibility(View.GONE);
                positiondowne_edit.setText(position_downn_textview.getText().toString());
                positiondowne_edit.setVisibility(View.VISIBLE);
                visibilityAndDisable();
            }
        });


    }


    public  void visibilityAndDisable(){
        density_textview.setVisibility(View.GONE);
        density_edit.setText(density_textview.getText().toString());
        density_edit.setVisibility(View.VISIBLE);

        //clearity_textview.setVisibility(View.GONE);
        // clearity_edit.setText(clearity_textview.getText().toString());
        // clearity_edit.setVisibility(View.VISIBLE);

        copies_textview.setVisibility(View.GONE);
        copies_edit.setText(copies_textview.getText().toString());
        copies_edit.setVisibility(View.VISIBLE);

        positionright_textview.setVisibility(View.GONE);
        positionright_edit.setText(positionright_textview.getText().toString());
        positionright_edit.setVisibility(View.VISIBLE);

        position_downn_textview.setVisibility(View.GONE);
        positiondowne_edit.setText(position_downn_textview.getText().toString());
        positiondowne_edit.setVisibility(View.VISIBLE);


    }

    public void density_click(View view) {

        density_textview.setVisibility(View.GONE);
        density_edit.setText(density_textview.getText().toString());
        density_edit.setVisibility(View.VISIBLE);

        visibilityAndDisable();
    }

    public void clearity_click(View view) {

        MyOptionsPickerView singlePicker = new MyOptionsPickerView(WifiSDKPartActivity.this);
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

                constract_value = "" + items.get(options1);
                defaultSelection = Integer.parseInt(constract_value);
                clearity_textview.setText(""+constract_value);
            }
        });
        singlePicker.show();
    }

    public void copies_click(View view) {
        copies_textview.setVisibility(View.GONE);
        copies_edit.setText(copies_textview.getText().toString());
        copies_edit.setVisibility(View.VISIBLE);
        visibilityAndDisable();
    }

    public void right_click(View view) {
        positionright_textview.setVisibility(View.GONE);
        positionright_edit.setText(positionright_textview.getText().toString());
        positionright_edit.setVisibility(View.VISIBLE);
        visibilityAndDisable();
    }

    public void positiondownnn_click(View view) {
        position_downn_textview.setVisibility(View.GONE);
        positiondowne_edit.setText(position_downn_textview.getText().toString());
        positiondowne_edit.setVisibility(View.VISIBLE);
        visibilityAndDisable();
    }
    public  void finishActivity(){
        check_right = false;
        value_right_margin= "0";
        check_Down = false;
        value_down_margin= "0";
        check_copies = false;
        value_copies = "0";
        is_constract = false;

        if(onclickbluetoothActivity = true)
        {
            unregisterReceiver(bluetoothState);
            onclickbluetoothActivity =false;
            is_SocketConnected = false;
            deviceAdapter.clear();
            mDatas.clear();
            mRssis.clear();
            bitmapList.clear();;
            if(mBluetoothAdapter.isDiscovering())
            {
                mBluetoothAdapter.cancelDiscovery();
            }

            receivedImages.clear();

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
            {
                Log.e(TAG, "66666");
                unregisterReceiver(bluetoothState);
                socket = null;
                socketall=null;
            }
        }
        else{
            //unregisterReceiver(bluetoothState);
            onclickbluetoothActivity =false;
            is_SocketConnected = false;
            deviceAdapter.clear();
            mDatas.clear();
            mRssis.clear();
            bitmapList.clear();;
            receivedImages.clear();
        }

        finish();

    }


    public void dialougeccc(View view) {
        finishActivity();
    }
    String selectedItem = "1";
    String selectedItemstring= languageFile.getsingledirectionMap(language_code);
    public void direction_click(View view) {



    }



    private class BluetoothDeviceAdapter extends ArrayAdapter<BluetoothDevice> {
        private LayoutInflater inflater;
        private List<String> addedMacAddresses;
        String bluetoothName;
        UserSession userSession;
        private HashMap<String, String> user;
        private String name, email, photo, mobile;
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
                view = inflater.inflate(R.layout.showwwww, parent, false);
            }
            BluetoothDevice device = getItem(position);
            BluetoothAdapter bluetoothAdapter = BluetoothAdapter.getDefaultAdapter();
            if (bluetoothAdapter != null) {
                if (ActivityCompat.checkSelfPermission(WifiSDKPartActivity.this, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
                    bluetoothName = bluetoothAdapter.getName();
                } else {
                    bluetoothName = bluetoothAdapter.getName();
                }

            } else {

                bluetoothName = "unknown";
            }

            TextView deviceNameTextView = view.findViewById(R.id.listedd);
            deviceNameTextView.setText(device.getName());
            TextView macc = view.findViewById(R.id.macc);
            macc.setText(device.getAddress());
            Button carditem = view.findViewById(R.id.carditem);
            Button burron2=(Button)view.findViewById(R.id.burron2);

            carditem.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    carditem.setVisibility(View.INVISIBLE);
                    burron2.setVisibility(View.VISIBLE);
                    userSession = new UserSession(context);
                    getValues();;

                    if (ActivityCompat.checkSelfPermission(WifiSDKPartActivity.this, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
                        Toast.makeText(v.getContext(), device.getName() + "\n" + device.getAddress(), Toast.LENGTH_SHORT).show();

                        userSession = new UserSession(context);
                        getValues();;
                        if(mBluetoothAdapter.isDiscovering() || bluetoothAdapter.isDiscovering())
                        {
                            mBluetoothAdapter.cancelDiscovery();
                            bluetoothAdapter.cancelDiscovery();
                        }

                        String sessionname = device.getName();
                        String sessionmobile =device.getAddress();
                        String sessionphoto =""+photo;
                        String sessionemail = ""+email;

                        String sessionusername = "Demo";

                        macaddresssname.setText(""+device.getAddress());

                        connedddd.setText(""+languageFile.get_Connected(language_code));
                        connectedornot.setText(""+sessionname);

                        int screenWidth = ScreenUtils.getScreenWidth(getApplicationContext());
                        if(screenWidth>720)
                        {
                            String text_2 = device.getName()+" "+device.getAddress();
                            // macdetails.setText(" "+text_2);
                        }
                        else{
                            String text_2 = device.getName()+" "+device.getAddress();

                            // macdetails.setText(" "+text_2);
                        }
                        if(device.getName().toString()==null|| device.getName().toString()=="")
                        {
                            SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), "No Name", "connectedDevice_Name");
                            SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), "" + device.getAddress().toString(), "connectedDevice_Address");
                        }
                        else{
                            SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), "" + device.getName().toString(), "connectedDevice_Name");
                            SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), "" + device.getAddress().toString(), "connectedDevice_Address");
                        }
                        socket = null;
                        meServerSocketall = null;
                        is_SocketConnected = false;

                        connectedornot.setTextColor(Color.parseColor("#006400"));
                        Drawable icon = getResources().getDrawable(R.drawable.ic_connected);
                        connectedornot.setCompoundDrawablesWithIntrinsicBounds(icon, null, null, null);
                        bottomSheetDialog11.dismiss();
                        carditem.setVisibility(View.VISIBLE);
                        burron2.setVisibility(View.INVISIBLE);

                        userSession.createLoginSession(sessionname,sessionemail,sessionmobile,sessionphoto,sessionusername);

                    }
                    else {
                        Toast.makeText(v.getContext(), device.getName() + "\n" + device.getAddress(), Toast.LENGTH_SHORT).show();

                        userSession = new UserSession(context);
                        getValues();;


                        String sessionname = device.getName();
                        String sessionmobile =device.getAddress();
                        String sessionphoto =""+photo;
                        String sessionemail = ""+email;

                        String sessionusername = "Demo";

                        macaddresssname.setText(""+device.getAddress());

                        connedddd.setText(""+languageFile.get_Connected(language_code));
                        connectedornot.setText(""+sessionname);
                        //
                        int screenWidth = ScreenUtils.getScreenWidth(getApplicationContext());
                        if(screenWidth>720)
                        {

                            Log.e("Come","12222");
                            String text_2 = device.getName()+" "+device.getAddress();

                            //macdetails.setText(" "+text_2);
                        }
                        else{
                            String text_2 = device.getName()+" "+device.getAddress();

                            //macdetails.setText(" "+text_2);
                        }
                        if(mBluetoothAdapter.isDiscovering() || bluetoothAdapter.isDiscovering())
                        {
                            mBluetoothAdapter.cancelDiscovery();
                            bluetoothAdapter.cancelDiscovery();
                        }

                        connectedornot.setTextColor(Color.parseColor("#006400"));
                        Drawable icon = getResources().getDrawable(R.drawable.ic_connected);
                        connectedornot.setCompoundDrawablesWithIntrinsicBounds(icon, null, null, null);
                        if(device.getName().toString()==null|| device.getName().toString()=="")
                        {
                            SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), "No Name", "connectedDevice_Name");
                            SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), "" + device.getAddress().toString(), "connectedDevice_Address");
                        }
                        else{
                            SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), "" + device.getName().toString(), "connectedDevice_Name");
                            SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), "" + device.getAddress().toString(), "connectedDevice_Address");
                        }  socket = null;
                        meServerSocketall = null;
                        is_SocketConnected = false;

                        bottomSheetDialog11.dismiss();
                        carditem.setVisibility(View.VISIBLE);
                        burron2.setVisibility(View.INVISIBLE);
                        userSession.createLoginSession(sessionname,sessionemail,sessionmobile,sessionphoto,sessionusername);

                    }


                }
            });
            return view;
        }
        private void getValues() {

            try {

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

            }catch (Exception e) {
            }

        }
    }

}