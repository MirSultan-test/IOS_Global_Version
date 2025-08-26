package com.grozziie.printer;

import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;
import androidx.recyclerview.widget.RecyclerView;

import android.Manifest;
import android.app.AlertDialog;
import android.app.Dialog;
import android.app.ProgressDialog;
import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothGatt;
import android.bluetooth.BluetoothManager;
import android.bluetooth.BluetoothServerSocket;
import android.bluetooth.BluetoothSocket;
import android.content.Context;
import android.content.DialogInterface;
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.drawable.ColorDrawable;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.text.TextUtils;
import android.util.Log;
import android.view.View;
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
import com.grozziie.printer.dot_printer.ArifulSocketManager;
import com.grozziie.printer.dot_printer.BluetoothDeviceDiscoverer;
import com.grozziie.printer.dot_printer.BluetoothPairedDeviceChecker;
import com.grozziie.printer.dot_printer.LoadingDialogManager;
import com.grozziie.printer.dot_printer.PrintManager;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.ObjectInputStream;
import java.io.ObjectOutputStream;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.UUID;

import es.dmoral.toasty.Toasty;

public class DotPrinterLabelActivity extends AppCompatActivity implements  ArifulSocketManager.ArifulSocketCallback{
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
    //private int[][] HuiDu_Colour;
    //private int[][] White_Colour;
    //private int[][] Mixed_Colour;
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
        // closeOtherSockets();
        Log.e("mBluetoothSocket", ""+mBluetoothSocket);

    }

    TextView direction_textview;
    Spinner spinner_textview;


    RadioButton radio_1_single, radio_button_double;
    RadioGroup radioGroup;
    RadioButton genderradioButton;
    ProgressDialog progressDialog;

    private BluetoothAdapter bluetoothAdapter;
    private BluetoothDevice targetDevice;
    int checkCount = 0;
    private BluetoothDeviceDiscoverer discoverer;
    private List<BluetoothSocket> openSockets = new ArrayList<>();
    TextView cotivity_textview;
    TextView print_direction;
    String rotationDegree = "0" ;
    Button btnCancel,btnSubmit;
    ListView list_view_get ;
    private ArrayAdapter<String> adapter;
    TextView clearity_textviewpage_height,print_copy_textpage_height;
    private  boolean is_checkforpaper = false;
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_dot_printer_label);
        showDialougeWithListView = new BottomSheetDialog(DotPrinterLabelActivity.this);
        showDialougeWithListView.setContentView(R.layout.layoutforlistitem);
        btnCancel=(Button)showDialougeWithListView.findViewById(R.id.btnCancel);
        btnSubmit=(Button)showDialougeWithListView.findViewById(R.id.btnSubmit);
        list_view_get=(ListView) showDialougeWithListView.findViewById(R.id.list_view_get);


        btnCancel.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                showDialougeWithListView.dismiss();
            }
        });
        initUI();
        bottomsheetsetup();
        getIntentValueFromInten();
        languageChangeWithLanguageCode();
        discoverer = new BluetoothDeviceDiscoverer(this, bottomSheetDialog11, connectedornot
                , connedddd, macaddresssname, language_code,modelNoList);
        session = new UserSession(DotPrinterLabelActivity.this);
        getValues();
        imageSection();
        onclicklister();
        closeAndRereshing();
        getDataFromSharedReference();
        List<String> data = dot_printerList;

        adapter = new ArrayAdapter<>(this, R.layout.list_item, R.id.item_text, data);
        list_view_get.setAdapter(adapter);

       btnCancel.setText(languageFile.getCancel(language_code));
        btnSubmit.setText(languageFile.getSelect(language_code));
        if (is_checkforpaper == false)
        {
            String retrievedselect_paper_index = SharedPreferencesManager.retrieveTextFromSharedPreferences(getApplicationContext(), "select_paper_index");
            if( retrievedselect_paper_index == null || retrievedselect_paper_index== " " ||retrievedselect_paper_index==""|| TextUtils.isEmpty(retrievedselect_paper_index))
            {
                clearity_textviewpage_height.setText(dot_printerList.get(0));
                String originalString = dot_printerList.get(0);
                String trimmedString = originalString.substring(0, originalString.indexOf("mm"));
                double new_paperHeight = Double.parseDouble(""+trimmedString) * HeightDotsPerMM;
                int kkkk  = (int)new_paperHeight;
                main_paper_size = ""+kkkk;
                Log.e("HHHHHHHHH",""+trimmedString);
            }
            else {
                int index_int = Integer.parseInt(retrievedselect_paper_index);
                clearity_textviewpage_height.setText(dot_printerList.get(index_int));
                String originalString = dot_printerList.get(0);
                String trimmedString = originalString.substring(0, originalString.indexOf("mm"));
                double new_paperHeight = Double.parseDouble(""+trimmedString) * HeightDotsPerMM;
                int kkkk  = (int)new_paperHeight;
                main_paper_size = ""+kkkk;
                Log.e("HHHHHHHHH",""+trimmedString);
            }


        }
        else {
            String retrievedselect_paper_index = SharedPreferencesManager.retrieveTextFromSharedPreferences(getApplicationContext(), "select_paper_index");
            if( retrievedselect_paper_index == null || retrievedselect_paper_index== " " ||retrievedselect_paper_index==""|| TextUtils.isEmpty(retrievedselect_paper_index))
            {
                clearity_textviewpage_height.setText(dot_printerList.get(0));
                String originalString = dot_printerList.get(0);
                String trimmedString = originalString.substring(0, originalString.indexOf("mm"));
                double new_paperHeight = Double.parseDouble(""+trimmedString) * HeightDotsPerMM;
                int kkkk  = (int)new_paperHeight;
                main_paper_size = ""+kkkk;
                Log.e("HHHHHHHHH",""+trimmedString);
            }
            else {
                int index_int = Integer.parseInt(retrievedselect_paper_index);
                clearity_textviewpage_height.setText(dot_printerList.get(index_int));
                String originalString = dot_printerList.get(0);
                String trimmedString = originalString.substring(0, originalString.indexOf("mm"));
                double new_paperHeight = Double.parseDouble(""+trimmedString) * HeightDotsPerMM;
                int kkkk  = (int)new_paperHeight;
                main_paper_size = ""+kkkk;
                Log.e("HHHHHHHHH",""+trimmedString);
            }
        }

        list_view_get.setOnItemClickListener(new AdapterView.OnItemClickListener() {
            @Override
            public void onItemClick(AdapterView<?> parent, View view, int position, long id) {
                is_checkforpaper = true;
                String selectedItem = adapter.getItem(position);
                Log.e("position",""+position);
                Log.e("selectedItem",""+selectedItem);
                clearity_textviewpage_height.setText(""+selectedItem);
                String originalString = selectedItem;
                String trimmedString = originalString.substring(0, originalString.indexOf("mm"));
                double new_paperHeight = Double.parseDouble(""+trimmedString) * HeightDotsPerMM;
                int kkkk  = (int)new_paperHeight;
                SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), ""+position, "select_paper_index");
                main_paper_size = ""+kkkk;
                showDialougeWithListView.dismiss();



            }
        });

    }



    private void getDataFromSharedReference() {
        // SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), ""+clearity_textview.getText().toString(), "dot_constract");
        if (Integer.parseInt(rotationDegree)>=1)
        {
            String retrieveddot_constract = SharedPreferencesManager.retrieveTextFromSharedPreferences(getApplicationContext(), "dot_constract1");
            if( retrieveddot_constract == null || retrieveddot_constract== " " ||retrieveddot_constract==""|| TextUtils.isEmpty(retrieveddot_constract))
            {
                if (Integer.parseInt(rotationDegree)>=1)
                {
                    defaultSelection = 210 ;
                    clearity_textview.setText(""+defaultSelection);
                }
                else{
                    defaultSelection = 247 ;
                    clearity_textview.setText(""+defaultSelection);
                }

            }
            else{
                int  value_forconstract = Integer.parseInt(retrieveddot_constract);
                defaultSelection = value_forconstract ;
                clearity_textview.setText(""+defaultSelection);

            }
        }
        else
        {
            String retrieveddot_constract = SharedPreferencesManager.retrieveTextFromSharedPreferences(getApplicationContext(), "dot_constract");
            if( retrieveddot_constract == null || retrieveddot_constract== " " ||retrieveddot_constract==""|| TextUtils.isEmpty(retrieveddot_constract))
            {
                if (Integer.parseInt(rotationDegree)>=1)
                {
                    defaultSelection = 210 ;
                    clearity_textview.setText(""+defaultSelection);
                }
                else{
                    defaultSelection = 247 ;
                    clearity_textview.setText(""+defaultSelection);
                }

            }
            else{
                int  value_forconstract = Integer.parseInt(retrieveddot_constract);
                defaultSelection = value_forconstract ;
                clearity_textview.setText(""+defaultSelection);

            }
        }

    }
    List<String> modelNoList;
    private List<String> dot_printerList = new ArrayList<>();
    private void closeAndRereshing() {
        searchagain.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
                mBluetoothAdapter = mBluetoothManager.getAdapter();
                mDialouge = new Dialog(DotPrinterLabelActivity.this);
                mDialouge.requestWindowFeature(Window.FEATURE_NO_TITLE);
                mDialouge.setContentView(R.layout.initilizeallinformation);
                TextView web_print = (TextView) mDialouge.findViewById(R.id.web_print);
                web_print.setText(languageFile.get_Sync(language_code));
                TextView web_print2 = (TextView) mDialouge.findViewById(R.id.web_print2);
                web_print2.setText(languageFile.get_Sync_Message(language_code));
                mDialouge.getWindow().setBackgroundDrawable(new ColorDrawable(Color.TRANSPARENT));
                mBluetoothAdapter.cancelDiscovery();
                isScaning = false;
                discoveryDevices();


                mDialouge.create();
                mDialouge.show();

                Handler handler = new Handler();
                handler.postDelayed(new Runnable() {
                    @Override
                    public void run() {
                        //  if(listView.le)

                        mDialouge.dismiss();

                        Toasty.success(getApplicationContext(), languageFile.getDone_Map(language_code), Toasty.LENGTH_SHORT, true).show();


                    }
                }, 11000);
            }
        });

    }

    private void bottomsheetsetup() {
        bottomSheetDialog11 = new BottomSheetDialog(DotPrinterLabelActivity.this);
        bottomSheetDialog11.setContentView(R.layout.secondd);

        listView = (ListView) bottomSheetDialog11.findViewById(R.id.list_view);
        closedialouge1 = (RelativeLayout) bottomSheetDialog11.findViewById(R.id.closedialouge__1);

        searchagain = (RelativeLayout) bottomSheetDialog11.findViewById(R.id.searchagain);
        closedialouge1.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
                mBluetoothAdapter = mBluetoothManager.getAdapter();
                if (mBluetoothAdapter.isEnabled()) {
                    if (ActivityCompat.checkSelfPermission(DotPrinterLabelActivity.this, Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
                        mBluetoothAdapter.cancelDiscovery();
                        bottomSheetDialog11.dismiss();
                    } else {
                        mBluetoothAdapter.cancelDiscovery();
                        bottomSheetDialog11.dismiss();
                    }

                } else {
                    bottomSheetDialog11.dismiss();
                }
            }
        });


    }

    public void dialougeccc(View view) {
        finishActivityGet();
        finish();
    }
    int backspacke =0;
    private void finishActivityGet() {
        is_checkforpaper = false;
        bitmapList.clear();
        if (backspacke == 1)
        {
            String macAddress = "00:11:22:33:AA:BB"; // Replace with the actual MAC address
            BluetoothDevice target_device = mBluetoothAdapter.getRemoteDevice(macAddress);
            manager = ArifulSocketManager.getInstance(target_device, this, this);
            manager.cancelSocketConnection();
            manager.cleanUp();
        }
        backspacke = 0 ;

        if (ActivityCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN) != PackageManager.PERMISSION_GRANTED) {
            if(check_for_bluetooth==1)
            {
                if (mBluetoothAdapter.isDiscovering()) {
                    mBluetoothAdapter.cancelDiscovery();
                }
                if (discoverer != null) {
                    discoverer.unregisterReceiver();
                }
            }

            receivedImages.clear();
            if (targetSocket != null) {
                try {
                    if (targetSocket.isConnected()) {
                        targetSocket.close();
                        closeOtherSockets();
                    }
                } catch (IOException e) {
                    e.printStackTrace();
                }
            }
        }
        else{
            if(check_for_bluetooth==1)
            {
                if (mBluetoothAdapter.isDiscovering()) {
                    mBluetoothAdapter.cancelDiscovery();
                }
                if (discoverer != null) {
                    discoverer.unregisterReceiver();
                }
            }

            receivedImages.clear();
            if (targetSocket != null) {
                try {
                    if (targetSocket.isConnected()) {

                        targetSocket.close();
                        closeOtherSockets();
                    }
                } catch (IOException e) {
                    e.printStackTrace();
                }
            }
        }
    }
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
    public void close(View view) {
        finishActivityGet();
        finish();


    }

    @Override
    public void onBackPressed() {
        finishActivityGet();
        super.onBackPressed();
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
    @Override
    protected void onDestroy() {
        //finishActivityGet();
        Log.e("onDestroy","OnDestroy");
        finish();
        super.onDestroy();
    }

    public void clearity_click(View view) {
        MyOptionsPickerView singlePicker = new MyOptionsPickerView(DotPrinterLabelActivity.this);
        final ArrayList<String> items = new ArrayList<String>();
        for (int i = 1; i <= 254; i++) {
            items.add(""+i);
        }
        singlePicker.setPicker(items);
        singlePicker.setCyclic(false);
        singlePicker.setCancelButtonText(languageFile.getCancel(language_code));
        singlePicker.setSubmitButtonText(languageFile.getSelect(language_code));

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
    int defaultSelection = 247 - 1;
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
    int flag_forloadfing  = 0 ;

    @Override
    public void onSocketConnected(BluetoothSocket socket) {
        Log.e("onSocketConnected",""+socket);
        BluetoothDevice target_device = BluetoothPairedDeviceChecker.getPairedDeviceByMacAddress(mobile);
        if (target_device != null) {
            UUID uuid = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB");
            manager = ArifulSocketManager.getInstance(target_device, this, this);
            manager.cancelSocketConnection();
        }
        BluetoothSocket callbacksocket = socket;
        // manager.cancelSocketConnection();
        socketConnectedWork(callbacksocket);
    }

    @Override
    public void onSocketConnectionFailed(String errorMessage) {
        Log.e("errorMessage",""+errorMessage);
        getValues();
        String macaddress = mobile;
        BluetoothDevice target_device = BluetoothPairedDeviceChecker.getPairedDeviceByMacAddress(mobile);
        if (target_device != null) {
            UUID uuid = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB");
            manager = ArifulSocketManager.getInstance(target_device, this, this);
            manager.cancelSocketConnection();
            // Call initiateSocketConnection with the UUID of the device's service
            manager.initiateSocketConnection(uuid);
        }
    }
    BottomSheetDialog showDialougeWithListView;
    public void clearity_clickpage_height(View view) {

       Log.e("ALLDataaaa",""+dot_printerList);

        showDialougeWithListView.create();
        showDialougeWithListView.show();
    }

    public interface BottomSheetDismissListener {
        void onBottomSheetDismissed();
    }

    private DotPrinterBluetoothSectionActivity.BottomSheetDismissListener bottomSheetDismissListener;

    public void setBottomSheetDismissListener(DotPrinterBluetoothSectionActivity.BottomSheetDismissListener listener) {
        this.bottomSheetDismissListener = listener;
    }
    private void handleBluetoothDevices() {
        mHandler.postDelayed(new Runnable() {
            @Override
            public void run() {
                bluuetoothTask();
            }
        }, 200);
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



    }
    private void searchDEvices() {

        isScaning = true;
        if (ActivityCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN)
                != PackageManager.PERMISSION_GRANTED) {
        }
        mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
        mBluetoothAdapter = mBluetoothManager.getAdapter();
        if(mBluetoothAdapter.isEnabled())
        {
            discoveryDevices();

        }
        else{
            android.app.AlertDialog.Builder mybuilder = new android.app.AlertDialog.Builder(DotPrinterLabelActivity.this);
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
                    if (ActivityCompat.checkSelfPermission(DotPrinterLabelActivity.this, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
                        mBluetoothAdapter.enable();
                        discoveryDevices();
                        Toasty.info(getApplicationContext(), languageFile.get_bluetooth_is_open(language_code), Toasty.LENGTH_SHORT, true).show();
                    } else {
                        mBluetoothAdapter.enable();
                        discoveryDevices();
                        Toasty.info(getApplicationContext(), languageFile.get_bluetooth_is_open(language_code), Toasty.LENGTH_SHORT, true).show();
                    }

                }
            }).create().show();
        }

    }

    private void discoveryDevices() {
        if (ActivityCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_SCAN)
                != PackageManager.PERMISSION_GRANTED) {
            mBluetoothAdapter.startDiscovery();
            discoverer = new BluetoothDeviceDiscoverer(this,bottomSheetDialog11,connectedornot
                    ,connedddd,macaddresssname,language_code,modelNoList);
            discoverer.registerReceiver();
            Log.e("Cone", "nooooo");
            mHandler.postDelayed(new Runnable() {
                @Override
                public void run() {
                    //listView.setAdapter(deviceAdapter);
                    listView.setAdapter(discoverer.getAdapter());
                }
            }, 100);
        }
        else{
            mBluetoothAdapter.startDiscovery();
            discoverer = new BluetoothDeviceDiscoverer(this,bottomSheetDialog11,connectedornot
                    ,connedddd,macaddresssname,language_code,modelNoList);
            discoverer.registerReceiver();
            Log.e("Cone", "nooooo");
            mHandler.postDelayed(new Runnable() {
                @Override
                public void run() {
                    //listView.setAdapter(deviceAdapter);
                    listView.setAdapter(discoverer.getAdapter());
                }
            }, 100);
        }

    }
    int check_for_bluetooth = 0;
    private void onclicklister() {
        searchdevices.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                check_for_bluetooth = 1;
                mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
                mBluetoothAdapter = mBluetoothManager.getAdapter();
                if(mBluetoothAdapter.isEnabled())
                {
                    handleBluetoothDevices();
                    onclickbluetoothActivity = true;
                    bottomSheetDialog11.show();

                }
                else  {
                    android.app.AlertDialog.Builder mybuilder = new android.app.AlertDialog.Builder(DotPrinterLabelActivity.this);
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
                            if (ActivityCompat.checkSelfPermission(DotPrinterLabelActivity.this, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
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

    private void imageSection() {
        receivedImages = DataManager.getInstance().getImageList();
        for (byte[] imageBytes : receivedImages) {
            Bitmap bitmap = BitmapFactory.decodeByteArray(imageBytes, 0, imageBytes.length);
            bitmap  =  Bitmap.createBitmap(Integer.parseInt(mywidth), Integer.parseInt(myheight), Bitmap.Config.ARGB_8888);
            Log.e("data3gg3", "" + bitmap);
            bitmapList.add(bitmap);
        }

        Log.e("Bitmaps", "" + bitmapList.get(0).getHeight());
        Log.e("Bitmaps", "" + bitmapList.get(0).getWidth());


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
    private Bitmap rotateBitmap(Bitmap sourceBitmap, float angle) {
        Matrix matrix = new Matrix();
        matrix.postRotate(angle);

        // Create a new rotated Bitmap
        return Bitmap.createBitmap(sourceBitmap, 0, 0, sourceBitmap.getWidth(), sourceBitmap.getHeight(), matrix, true);
    }

    private void updateImageView(ImageView imageView, byte[] bitmapData, float rotationAngle) {
        Bitmap originalBitmap = BitmapFactory.decodeByteArray(bitmapData, 0, bitmapData.length);
        Bitmap rotatedBitmap = rotateBitmap(originalBitmap, rotationAngle);
        imageView.setImageBitmap(rotatedBitmap);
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




                connedddd.setText("  " + languageFile.get_Not_Connected(language_code));
                connedddd.setTextColor(Color.parseColor("#004368"));
                connectedornot.setText("  " + languageFile.get_Not_Connected(language_code));



            } else {
                mobile = mobile;
            }
            if (TextUtils.isEmpty(name) || name.toString() == null) {
                name = "Unknown";



                connedddd.setText("  " + languageFile.get_Not_Connected(language_code));
                connedddd.setTextColor(Color.parseColor("#004368"));
                connectedornot.setText("  " + languageFile.get_Not_Connected(language_code));
            } else {
                name = name;
                // macdetails.setText("  " + name + " " + mobile);
                connedddd.setText(" " + languageFile.get_Connected(language_code));
                connectedornot.setText(" " + name);
                connectedornot.setTextColor(Color.parseColor("#006400"));


            }

        } catch (Exception e) {
        }

    }



    private void languageChangeWithLanguageCode() {
        print_copy_textpage_height.setText("  " + languageFile.getSelectPapers(language_code));
        print_direction.setText("  " + languageFile.getDirection(language_code));
        cotivity_textview.setText("  " + languageFile.getConnectedVia(language_code));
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



    }

    private void getIntentValueFromInten() {
        try {
            rotationDegree = getIntent().getStringExtra("rotationDegree");
            if (Integer.parseInt(rotationDegree)>=1)
            {
                defaultSelection = 210 - 1;

            }
            else {
                defaultSelection = 247 - 1;
            }
            modelNoList = DataManager.getInstance().getModelNoList();
            dot_printerList = DataManager.getInstance().getPrinterListt();
            Log.e("modellll",""+modelNoList);
            Log.e("rotationDegree",""+rotationDegree);
            Log.e("rotationDegree",""+dot_printerList);

            main_paper_size = getIntent().getStringExtra("main_paper_size");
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

            myheight = getIntent().getStringExtra("myheight");
            mywidth = getIntent().getStringExtra("mywidth");


        } catch (Exception e) {
            language_code = language_code;
        }
    }

    private void initUI() {
        print_copy_textpage_height=findViewById(R.id.print_copy_textpage_height);
        clearity_textviewpage_height=findViewById(R.id.clearity_textviewpage_height);
        print_direction=findViewById(R.id.print_direction);
        cotivity_textview=findViewById(R.id.cotivity_textview);
        radioGroup = findViewById(R.id.radioGroup);
        radio_button_double = findViewById(R.id.radio_button_double);
        radio_1_single = findViewById(R.id.radio_1_single);
        spinner_textview = findViewById(R.id.spinner_textview);
        print_setup = findViewById(R.id.print_setup);
        direction_textview = findViewById(R.id.direction_textview);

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
    BluetoothSocket targetSocket;
    int  flag_callback = 0 ;
    ArifulSocketManager.ArifulSocketCallback callback;
    LoadingDialogManager loadingDialogManager;
    ArifulSocketManager manager;

    public void dot_Print(View view) {
        backspacke = 1;
        loadingDialogManager = new LoadingDialogManager(this, languageFile, language_code);
        loadingDialogManager.showLoadingDialog();

        closeOtherSockets();
        getValues();
        if(TextUtils.isEmpty(positionright_edit.getText().toString())||TextUtils.isEmpty(positiondowne_edit.getText().toString())||TextUtils.isEmpty(copies_edit.getText().toString())|| Integer.parseInt(copies_edit.getText().toString())==0)
        {
            loadingDialogManager.dismissLoadingDialog();
            Toast.makeText(this, ""+languageFile.getCopyErorMessage(language_code), Toast.LENGTH_SHORT).show();
        }
        else{
            mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
            mBluetoothAdapter = mBluetoothManager.getAdapter();
            if(mBluetoothAdapter.isEnabled())
            {
                onclickbluetoothActivity = true;
                if (connedddd.getText().toString() == "Not Connected")
                {
                    loadingDialogManager.dismissLoadingDialog();
                    Toast.makeText(DotPrinterLabelActivity.this, languageFile.get_no_printer(language_code), Toast.LENGTH_SHORT).show();
                }
                else{
                    if (Integer.parseInt(rotationDegree)>=1)
                    {
                        SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), ""+clearity_textview.getText().toString(), "dot_constract1");
                    }
                    else{
                        SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), ""+clearity_textview.getText().toString(), "dot_constract");
                    }

                    SharedPreferencesManager.saveTextToSharedPreferences(getApplicationContext(), ""+rotationDegree, "constracttype");
                    //Toast.makeText(this, "ggggggg", Toast.LENGTH_SHORT).show();
                    getValues();
                    String macaddress = mobile;
                    BluetoothDevice target_device = BluetoothPairedDeviceChecker.getPairedDeviceByMacAddress(mobile);
                    if (target_device != null) {
                        Log.e("DeviceStatus1", "Paired");
                        try{


                            callback = new ArifulSocketManager.ArifulSocketCallback() {
                                @Override
                                public void onSocketConnected(BluetoothSocket socket) {
                                    Log.e("DeviceStatus2", "Paired");

                                }

                                @Override
                                public void onSocketConnectionFailed(String errorMessage) {
                                    Log.e("DeviceStatuscallback", ""+errorMessage);
                                    Handler mainHandler = new Handler(Looper.getMainLooper());
                                    // Post a runnable to show the loading dialog on the UI thread
                                    mainHandler.post(new Runnable() {
                                        @Override
                                        public void run() {
                                            AlertDialog.Builder newee =new AlertDialog.Builder(DotPrinterLabelActivity.this);
                                            newee.setTitle("uiuiiui")
                                                    .setMessage("ioioioioi")
                                                    .create().show();
                                        }
                                    });

                                }
                            };


                            UUID uuid = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB");
                            manager = ArifulSocketManager.getInstance(target_device, this, this);

                            // Call initiateSocketConnection with the UUID of the device's service
                            manager.initiateSocketConnection(uuid);



                     /*
                        ArifulSocketManager socketManager = ArifulSocketManager.getInstance(target_device, DotPrinterBluetoothSectionActivity.this, language_code, callback);

                        UUID uuid = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB"); // Example UUID for Bluetooth RFCOMM
                        BluetoothSocket callbacksocket = socketManager.getSocket(uuid);
                        socketConnectedWork(callbacksocket);
                      */
                        }catch(ArithmeticException e){

                        }

                    } else {
                        loadingDialogManager.dismissLoadingDialog();
                        Toast.makeText(this, ""+languageFile.getNoPrinterFound(language_code), Toast.LENGTH_SHORT).show();
                    }


                }



            }
            else  {
                android.app.AlertDialog.Builder mybuilder = new android.app.AlertDialog.Builder(DotPrinterLabelActivity.this);
                mybuilder.setTitle(languageFile.getConfirmation(language_code))
                        .setMessage(languageFile.getConfirmation_Message(language_code));
                mybuilder.setPositiveButton(languageFile.get_Not_now(language_code), new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface dialog, int which) {
                        dialog.dismiss();
                        loadingDialogManager.dismissLoadingDialog();
                    }
                }).setNegativeButton(languageFile.get_Right_now(language_code), new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface dialog, int which) {
                        dialog.dismiss();
                        if (ActivityCompat.checkSelfPermission(DotPrinterLabelActivity.this, Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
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

        //





    }

    public static BluetoothSocket mBluetoothSocket;
    private byte[] serializeBluetoothSocket(BluetoothSocket socket) {
        ByteArrayOutputStream bytesOut = new ByteArrayOutputStream();
        try {
            ObjectOutputStream objOut = new ObjectOutputStream(bytesOut);
            objOut.writeObject(socket);
            objOut.flush();
            return bytesOut.toByteArray();
        } catch (IOException e) {
            e.printStackTrace();
        }
        return null;
    }
    private BluetoothSocket deserializeBluetoothSocket(byte[] socketBytes) {
        ByteArrayInputStream bytesIn = new ByteArrayInputStream(socketBytes);
        try {
            ObjectInputStream objIn = new ObjectInputStream(bytesIn);
            return (BluetoothSocket) objIn.readObject();
        } catch (IOException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return null;
    }
    long delayTimeChecker = 1000;
    long buffer_size = 0;
    public  static  int check_flag = 0;

    private void socketConnectedWork(BluetoothSocket callbacksocket) {
        check_flag = 0;
        if (callbacksocket != null && callbacksocket.isConnected()) {
            Log.e("socketConnectedWork", ""+callbacksocket);
            if(mBluetoothSocket == null)
            {

            }
            mBluetoothSocket = callbacksocket;
            //
            Log.e("mBluetoothSocket", ""+mBluetoothSocket);

            Log.e("socketsaved", ""+callbacksocket);
            //
            PrintManager printManager = new PrintManager();
            printManager.setPrintCallback(new PrintManager.PrintCallback() {
                @Override
                public void onPrintComplete(int length, int flag) {
                    if(length>1)
                    {
                        buffer_size= length;
                        Log.e("BufferSize",""+buffer_size);


                        Handler handler = new Handler(Looper.getMainLooper());
                        handler.postDelayed(new Runnable() {
                            @Override
                            public void run() {
                                loadingDialogManager.dismissLoadingDialog();
                                check_flag = 1;
                                closeOtherSockets();
                                Log.e("Comeeee", "kkkkkk");
                            }
                        }, 1000);
                    }
                    else{
                        Log.e("BufferSize",""+length);
                        check_flag = 1;
                        if(length==0)
                        {
                            Log.e("BufferSize0",""+length);
                            //loadingDialogManager.setnopaperPrinting(language_code);
                            loadingDialogManager.setNoPaperColor();
                            //loadingDialogManager.setCallBackNo(language_code);

                        }
                        else if(length==1)
                        {
                            Log.e("BufferSize1",""+length);
                            loadingDialogManager.sethavepaperPrinting(language_code);
                            loadingDialogManager.setYESPaperColor();
                            loadingDialogManager.setCallbackYes(language_code);
                        }
                    }

                }

                @Override
                public void onPrintError(String errorMessage, int flag) {
                    if(check_flag==0)
                    {
                        Log.e("Print",""+errorMessage);
                        loadingDialogManager.dismissLoadingDialog();
                        if(errorMessage =="Broken")
                        {
                            Log.e("Print","MyBroken");
                            handlebroken();
                        }
                    }

                }
            });
          /*
            printManager.setPrintCallback(new PrintManager.PrintCallback() {
                @Override
                public void onPrintComplete(int length,int flag) {

                    buffer_size= length;
                    Log.e("BufferSize",""+buffer_size);
                    //double xxy=0.01*buffer_size*1000;
                    //delayTimeChecker=10;
                    delayTimeChecker=buffer_size*13;
                   // Log.e("delayTimeChecker",""+delayTimeChecker);

                    Handler handler = new Handler(Looper.getMainLooper());
                    handler.postDelayed(new Runnable() {
                        @Override
                        public void run() {
                            loadingDialogManager.dismissLoadingDialog();
                            closeOtherSockets();
                            Log.e("Comeeee", "kkkkkk");
                        }
                    }, 1000);
                }

                @Override
                public void onPrintError(String errorMessage) {
                    Log.e("Print",""+errorMessage);
                    loadingDialogManager.dismissLoadingDialog();
                    if(errorMessage =="Broken")
                    {
                        Log.e("Print","MyBroken");
                        handlebroken();
                    }
                }
            });
           */
           /*
            printManager.setPrintCallback(new PrintManager.PrintCallback() {
                @Override
                public void onPrintComplete() {
                    // Handle print completion

                    loadingDialogManager.dismissLoadingDialog();
                   buffer_size= HuiDu_Colour.length;
                   if(buffer_size <=1000)
                   {
                       delayTimeChecker = 1000;
                   }
                  else  if(buffer_size >1000)
                   {
                       delayTimeChecker = 2000;
                   }
                   else  if(buffer_size >2000)
                   {
                       delayTimeChecker = 3000;
                   }
                    else  if(buffer_size >3000)
                    {
                        delayTimeChecker = 4000;
                    }
                   else if(buffer_size >4000)
                    {
                        delayTimeChecker = 5000;
                    }
                   else if(buffer_size >5000)
                    {
                        delayTimeChecker = 6000;
                    }
                    else if(buffer_size >6000)
                    {
                        delayTimeChecker = 7000;
                    }
                   else  if(buffer_size >7000)
                    {
                        delayTimeChecker = 8000;
                    }
                    else if(buffer_size >8000)
                    {
                        delayTimeChecker = 9000;
                    }
                    else if(buffer_size >9000)
                    {
                        delayTimeChecker = 10000;
                    }
                   else  if(buffer_size >10000)
                    {
                        delayTimeChecker = 11000;
                    }
                   else {
                       delayTimeChecker =  12000;
                   }


                    Handler handler=new Handler();
                    handler.postDelayed(new Runnable() {
                        @Override
                        public void run() {
                            closeOtherSockets();
                            Log.e("Comeeee","kkkkkk");
                        }
                    },delayTimeChecker);


                }


                @Override
                public void onPrintError(String errorMessage) {
                    // Handle print error
                    Log.e("Print",""+errorMessage);
                    loadingDialogManager.dismissLoadingDialog();
                    if(errorMessage =="Broken")
                    {
                        Log.e("Print","MyBroken");
                        handlebroken();
                    }
                }
            });
            */

            int selectedId = radioGroup.getCheckedRadioButtonId();
            genderradioButton = (RadioButton) findViewById(selectedId);
            String selectedItem = "0";
            if(genderradioButton.getText().toString().contains("Double") ||
                    genderradioButton.getText().toString().contains("Ganda")||genderradioButton.getText().toString().contains("Berganda")
                    ||genderradioButton.getText().toString().contains("Đôi")||genderradioButton.getText().toString().contains("Doble")||
                    genderradioButton.getText().toString().contains("สองเท่า")||genderradioButton.getText().toString().contains("双向"))
            {
                selectedItem = "0";
            }
            else{
                selectedItem = "1";
            }
            double topandbottomDouble= Double.parseDouble(positiondowne_edit.getText().toString())*HeightDotsPerMM;
            double leftAndRightDouble= Double.parseDouble(positionright_edit.getText().toString())*widthDotsPerMM;
            //
            double width = Double.parseDouble(mywidth) ;
            double height = Double.parseDouble(myheight);
// Prepare the required parameters
            String bl = mobile; //

            Bitmap bitmap_get = bitmapList.get(0);
            double mainimagewidth = bitmap_get.getWidth();
            double mainimageheight = bitmap_get.getHeight();
            BluetoothSocket socket_tobe = callbacksocket;
            int marginLeftAndRight = (int)leftAndRightDouble;
            int marginTopAndBottom = (int)topandbottomDouble;
            double paperHeight = Double.parseDouble(main_paper_size);
            int direction = Integer.parseInt(selectedItem);
            int numberofcopy = Integer.parseInt(copies_edit.getText().toString());
            List<Bitmap> bitmapList2= bitmapList;
            Context context = DotPrinterLabelActivity.this;
            int constract_value = Integer.parseInt(clearity_textview.getText().toString());
            openSockets.add(callbacksocket);
            double kkkkkkk = Double.parseDouble(main_paper_size);


// Call the print method
            printManager.print(bl, mainimagewidth, mainimageheight, callbacksocket, marginLeftAndRight, marginTopAndBottom, kkkkkkk, direction, numberofcopy, bitmapList2, context, constract_value);
            Log.e("Print","start");



        }
    }
    int checkfor_disconnectAnotherDevice =  0;

    private void handlebroken() {
        closeOtherSockets();
        getValues();
        mBluetoothManager = (BluetoothManager) getSystemService(BLUETOOTH_SERVICE);
        mBluetoothAdapter = mBluetoothManager.getAdapter();
        getValues();
        String macaddress = mobile;
        BluetoothDevice target_device = BluetoothPairedDeviceChecker.getPairedDeviceByMacAddress(mobile);
        if (target_device != null) {
            Log.e("handlebroken", "Paired");
            callback = new ArifulSocketManager.ArifulSocketCallback() {
                @Override
                public void onSocketConnected(BluetoothSocket socket) {
                    Log.e("DeviceStatus", "Paired");
                }

                @Override
                public void onSocketConnectionFailed(String errorMessage) {
                    Log.e("handlebroken", "" + errorMessage);
                }
            };
           /*
            ArifulSocketManager socketManager = ArifulSocketManager.getInstance(target_device, DotPrinterBluetoothSectionActivity.this, language_code, callback);

            UUID uuid = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB"); // Example UUID for Bluetooth RFCOMM
            BluetoothSocket callbacksocket = socketManager.getSocket(uuid);
            socketConnectedWork(callbacksocket);
            */

        }

    }



}