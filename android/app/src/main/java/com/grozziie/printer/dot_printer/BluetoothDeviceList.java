/*
package com.grozziie.printer.dot_printer;

import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothGatt;
import android.bluetooth.BluetoothManager;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.graphics.Color;
import android.graphics.drawable.Drawable;
import android.text.TextUtils;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ArrayAdapter;
import android.widget.Button;
import android.widget.EditText;
import android.widget.TextView;
import android.widget.Toast;

import com.google.android.material.bottomsheet.BottomSheetDialog;
import com.grozziie.printer.DotPrinterBluetoothSectionActivity;
import com.grozziie.printer.LanguageFile;
import com.grozziie.printer.R;
import com.grozziie.printer.UserSession;
import com.grozziie.printer.UserSession2;

import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;

public class BluetoothDeviceList extends ArrayAdapter<BluetoothDevice> {
    private LayoutInflater inflater;
    private List<String> addedMacAddresses;
    private Context context;
    private BottomSheetDialog bottomSheetDialog11;
    private DotPrinterBluetoothSectionActivity.BottomSheetDismissListener bottomSheetDismissListener;
    UserSession session;
    private HashMap<String, String> user;
    private String name, email, photo, mobile, username;
    UserSession2 scason2;
    private  TextView connectedornot, connedddd,macaddresssname;
    LanguageFile languageFile=new LanguageFile();
    String language_code;
    BluetoothAdapter mBluetoothAdapter;
    BluetoothManager mBluetoothManager;
    public BluetoothDeviceList(Context context, List<BluetoothDevice> devices,BottomSheetDialog bottomSheetDialog11
    ,TextView connectedornot, TextView connedddd, TextView macaddresssname, String language_code) {
        super(context, 0, devices);
        inflater = LayoutInflater.from(context);
        this.context = context;
        addedMacAddresses = new ArrayList<>();
        this.bottomSheetDialog11=bottomSheetDialog11;
        this.connectedornot =connectedornot;
        this.connedddd=connedddd;
        this.macaddresssname=macaddresssname;
        this.language_code=language_code;
        languageFile=new LanguageFile();
        session = new UserSession(context);
        getValues();;

        Log.e("DevicAdapter","SSSSSS");
    }
    public void setBottomSheetDismissListener(DotPrinterBluetoothSectionActivity.BottomSheetDismissListener listener) {
        this.bottomSheetDismissListener = listener;
    }
    @Override
    public View getView(int position, View convertView, ViewGroup parent) {
        View view = convertView;
        if (view == null) {
            view = inflater.inflate(R.layout.showwwww, parent, false);
        }

        BluetoothDevice device = getItem(position);
        TextView deviceNameTextView = view.findViewById(R.id.listedd);
        deviceNameTextView.setText(device.getName());
        TextView macTextView = view.findViewById(R.id.macc);
        macTextView.setText(device.getAddress());
        Button cardItem = view.findViewById(R.id.carditem);
        Button button2 = view.findViewById(R.id.burron2);

        cardItem.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                cardItem.setVisibility(View.INVISIBLE);
                button2.setVisibility(View.VISIBLE);
                session = new UserSession(context);
                getValues();;
                String sessionname = device.getName();
                String sessionmobile =device.getAddress();
                String sessionphoto =""+photo;
                String sessionemail = ""+email;

                String sessionusername = "Demo";
                macaddresssname.setText(""+device.getAddress());

                connedddd.setText(""+languageFile.get_Connected(language_code));
                connectedornot.setText(""+sessionname);
                connectedornot.setTextColor(Color.parseColor("#006400"));
                Drawable icon = context.getResources().getDrawable(R.drawable.ic_connected);
                connectedornot.setCompoundDrawablesWithIntrinsicBounds(icon, null, null, null);
                session.createLoginSession(sessionname,sessionemail,sessionmobile,sessionphoto,sessionusername);

                //Toast.makeText(context, "Pairing with " + device.getName(), Toast.LENGTH_SHORT).show();
               bottomSheetDialog11.dismiss();

               //


                // Get the BluetoothDevice instance
                BluetoothDevice selectedDevice = device;

                // Get the BluetoothAdapter instance
                BluetoothAdapter bluetoothAdapter = BluetoothAdapter.getDefaultAdapter();

                // Check if Bluetooth is enabled
                if (bluetoothAdapter != null && bluetoothAdapter.isEnabled()) {
                    // Check if the device is already paired
                    if (selectedDevice.getBondState() != BluetoothDevice.BOND_BONDED) {
                        // Start pairing with the selected device
                        selectedDevice.createBond();

                        // Set up a BroadcastReceiver to listen for the pairing result
                        // ... (same as before)
                    } else {
                        // Device is already paired
                        BluetoothGatt gatt = selectedDevice.connectGatt(context, false, null);
                        if (gatt != null) {
                            int connectionState = gatt.getConnectionState(selectedDevice);
                            if (connectionState == BluetoothGatt.STATE_CONNECTED) {
                                // Device is connected but not paired
                                selectedDevice.createBond();

                                // Set up a BroadcastReceiver to listen for the pairing result
                                BroadcastReceiver pairingReceiver = new BroadcastReceiver() {
                                    @Override
                                    public void onReceive(Context context, Intent intent) {
                                        String action = intent.getAction();

                                        if (BluetoothDevice.ACTION_BOND_STATE_CHANGED.equals(action)) {
                                            BluetoothDevice device = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);
                                            int bondState = device.getBondState();

                                            if (bondState == BluetoothDevice.BOND_BONDED) {
                                                // Pairing successful
                                                Toast.makeText(context, "Device added to paired devices: " + device.getName(), Toast.LENGTH_SHORT).show();
                                                // Remove the BroadcastReceiver
                                                context.unregisterReceiver(this);
                                            } else if (bondState == BluetoothDevice.BOND_NONE) {
                                                // Pairing failed
                                                Toast.makeText(context, "Failed to add device to paired devices: " + device.getName(), Toast.LENGTH_SHORT).show();
                                                // Remove the BroadcastReceiver
                                                context.unregisterReceiver(this);
                                            }
                                        }
                                    }
                                };

                                // Register the BroadcastReceiver
                                context.registerReceiver(pairingReceiver, new IntentFilter(BluetoothDevice.ACTION_BOND_STATE_CHANGED));
                            } else {
                                // Device is paired but not connected
                                Toast.makeText(context, "Device is paired but not connected", Toast.LENGTH_SHORT).show();
                            }
                            gatt.close();
                        } else {
                            // Could not get BluetoothGatt instance
                            Toast.makeText(context, "Could not get BluetoothGatt instance", Toast.LENGTH_SHORT).show();
                        }
                    }
                } else {
                    // Bluetooth is not enabled
                    Toast.makeText(context, "Bluetooth is not enabled", Toast.LENGTH_SHORT).show();
                }


            }
        });
        return view;
    }
    private void getValues() {

        try {

            session.isLoggedIn();
            user = session.getUserDetails();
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
 */

package com.grozziie.printer.dot_printer;

import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothGatt;
import android.bluetooth.BluetoothGattCallback;
import android.bluetooth.BluetoothManager;
import android.bluetooth.BluetoothProfile;
import android.bluetooth.BluetoothSocket;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.graphics.Color;
import android.graphics.drawable.Drawable;
import android.text.TextUtils;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ArrayAdapter;
import android.widget.Button;
import android.widget.EditText;
import android.widget.TextView;
import android.widget.Toast;

import com.google.android.material.bottomsheet.BottomSheetDialog;
import com.grozziie.printer.DotPrinterBluetoothSectionActivity;
import com.grozziie.printer.LanguageFile;
import com.grozziie.printer.R;
import com.grozziie.printer.UserSession;
import com.grozziie.printer.UserSession2;

import java.io.IOException;
import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;

public class BluetoothDeviceList extends ArrayAdapter<BluetoothDevice> {
    private LayoutInflater inflater;
    private List<String> addedMacAddresses;
    private Context context;
    private BottomSheetDialog bottomSheetDialog11;
    private DotPrinterBluetoothSectionActivity.BottomSheetDismissListener bottomSheetDismissListener;
    UserSession session;
    private HashMap<String, String> user;
    private String name, email, photo, mobile, username;
    UserSession2 scason2;
    private  TextView connectedornot, connedddd,macaddresssname;
    LanguageFile languageFile=new LanguageFile();
    String language_code;
    BluetoothAdapter mBluetoothAdapter;
    BluetoothManager mBluetoothManager;
    public BluetoothDeviceList(Context context, List<BluetoothDevice> devices,BottomSheetDialog bottomSheetDialog11
            ,TextView connectedornot, TextView connedddd, TextView macaddresssname, String language_code) {
        super(context, 0, devices);
        inflater = LayoutInflater.from(context);
        this.context = context;
        addedMacAddresses = new ArrayList<>();
        this.bottomSheetDialog11=bottomSheetDialog11;
        this.connectedornot =connectedornot;
        this.connedddd=connedddd;
        this.macaddresssname=macaddresssname;
        this.language_code=language_code;
        languageFile=new LanguageFile();
        session = new UserSession(context);
        getValues();;

        Log.e("DevicAdapter","SSSSSS");
    }
    public void setBottomSheetDismissListener(DotPrinterBluetoothSectionActivity.BottomSheetDismissListener listener) {
        this.bottomSheetDismissListener = listener;
    }
    @Override
    public View getView(int position, View convertView, ViewGroup parent) {
        View view = convertView;
        if (view == null) {
            view = inflater.inflate(R.layout.showwwww, parent, false);
        }

        BluetoothDevice device = getItem(position);
        TextView deviceNameTextView = view.findViewById(R.id.listedd);
        deviceNameTextView.setText(device.getName());
        TextView macTextView = view.findViewById(R.id.macc);
        macTextView.setText(device.getAddress());
        Button cardItem = view.findViewById(R.id.carditem);
        Button button2 = view.findViewById(R.id.burron2);
        cardItem.setText(languageFile.getconneted(language_code));

        cardItem.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                cardItem.setVisibility(View.INVISIBLE);
                button2.setVisibility(View.VISIBLE);
                session = new UserSession(context);
                getValues();;
                String sessionname = device.getName();
                String sessionmobile =device.getAddress();
                String sessionphoto =""+photo;
                String sessionemail = ""+email;

                String sessionusername = "Demo";
                macaddresssname.setText(""+device.getAddress());

                connedddd.setText(""+languageFile.get_Connected(language_code));
                connectedornot.setText(""+sessionname);
                connectedornot.setTextColor(Color.parseColor("#006400"));
                session.createLoginSession(sessionname,sessionemail,sessionmobile,sessionphoto,sessionusername);


                //Toast.makeText(context, "Pairing with " + device.getName(), Toast.LENGTH_SHORT).show();
                bottomSheetDialog11.dismiss();

                BluetoothDevice selectedDevice = device;
                BluetoothAdapter bluetoothAdapter = BluetoothAdapter.getDefaultAdapter();
                if (bluetoothAdapter != null && bluetoothAdapter.isEnabled()) {
                    if (selectedDevice.getBondState() != BluetoothDevice.BOND_BONDED) {
                        selectedDevice.createBond();

                    } else {
                        BluetoothDevice target_device = BluetoothPairedDeviceChecker.getPairedDeviceByMacAddress(mobile);
                        if (target_device != null) {
                            try {
                                Method method = target_device.getClass().getMethod("removeBond", (Class[]) null);
                                method.invoke(target_device, (Object[]) null);
                                // Bond removal successful
                                Log.e("Sssss","Sone");
                                BluetoothGatt gatt = selectedDevice.connectGatt(context, false, gattCallback);
                                if (gatt != null) {
                                    BluetoothManager bluetoothManager = (BluetoothManager) context.getSystemService(Context.BLUETOOTH_SERVICE);

                                    int connectionState = bluetoothManager.getConnectionState(selectedDevice, BluetoothProfile.GATT);
                                    if (connectionState == BluetoothGatt.STATE_CONNECTED) {
                                        selectedDevice.createBond();
                                        BroadcastReceiver pairingReceiver = new BroadcastReceiver() {
                                            @Override
                                            public void onReceive(Context context, Intent intent) {
                                                String action = intent.getAction();

                                                if (BluetoothDevice.ACTION_BOND_STATE_CHANGED.equals(action)) {
                                                    BluetoothDevice device = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);
                                                    int bondState = device.getBondState();
                                                    if (bondState == BluetoothDevice.BOND_BONDED) {
                                                        Toast.makeText(context, languageFile.getSocketConnetced(language_code) + device.getName(), Toast.LENGTH_SHORT).show();
                                                        context.unregisterReceiver(this);
                                                    } else if (bondState == BluetoothDevice.BOND_NONE) {
                                                        Toast.makeText(context, languageFile.getFailedSocketConnetced(language_code) + device.getName(), Toast.LENGTH_SHORT).show();
                                                        context.unregisterReceiver(this);
                                                    }
                                                }
                                            }
                                        };
                                        context.registerReceiver(pairingReceiver, new IntentFilter(BluetoothDevice.ACTION_BOND_STATE_CHANGED));
                                    } else {
                                        Toast.makeText(context, languageFile.getPairedButNotconnected(language_code), Toast.LENGTH_SHORT).show();
                                    }
                                    gatt.close();
                                } else {
                                    Toast.makeText(context, "Could not get BluetoothGatt instance", Toast.LENGTH_SHORT).show();
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                                Log.e("Sssss",""+e.getMessage());
                                // Bond removal failed
                            }
                        }
                        else{
                            //
                            BluetoothGatt gatt = selectedDevice.connectGatt(context, false, gattCallback);
                            if (gatt != null) {
                                BluetoothManager bluetoothManager = (BluetoothManager) context.getSystemService(Context.BLUETOOTH_SERVICE);

                                int connectionState = bluetoothManager.getConnectionState(selectedDevice, BluetoothProfile.GATT);
                                if (connectionState == BluetoothGatt.STATE_CONNECTED) {
                                    selectedDevice.createBond();
                                    BroadcastReceiver pairingReceiver = new BroadcastReceiver() {
                                        @Override
                                        public void onReceive(Context context, Intent intent) {
                                            String action = intent.getAction();

                                            if (BluetoothDevice.ACTION_BOND_STATE_CHANGED.equals(action)) {
                                                BluetoothDevice device = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);
                                                int bondState = device.getBondState();
                                                if (bondState == BluetoothDevice.BOND_BONDED) {
                                                    Toast.makeText(context, languageFile.getSocketConnetced(language_code) + device.getName(), Toast.LENGTH_SHORT).show();
                                                    context.unregisterReceiver(this);
                                                } else if (bondState == BluetoothDevice.BOND_NONE) {
                                                    Toast.makeText(context, languageFile.getFailedSocketConnetced(language_code)+ device.getName(), Toast.LENGTH_SHORT).show();
                                                    context.unregisterReceiver(this);
                                                }
                                            }
                                        }
                                    };
                                    context.registerReceiver(pairingReceiver, new IntentFilter(BluetoothDevice.ACTION_BOND_STATE_CHANGED));
                                } else {
                                    Toast.makeText(context, languageFile.getPairedButNotconnected(language_code), Toast.LENGTH_SHORT).show();
                                }
                                gatt.close();
                            } else {
                                Toast.makeText(context, languageFile.getCouldnotget(language_code), Toast.LENGTH_SHORT).show();
                            }
                            //
                        }





                    }


                } else {
                    // Bluetooth is not enabled
                    Toast.makeText(context, "Bluetooth is not enabled", Toast.LENGTH_SHORT).show();
                }


            }
        });
        return view;
    }


    private final BluetoothGattCallback gattCallback = new BluetoothGattCallback() {
        @Override
        public void onConnectionStateChange(BluetoothGatt gatt, int status, int newState) {
            if (newState == BluetoothProfile.STATE_DISCONNECTED) {
                // Device is disconnected
                gatt.close();
            }
        }
        // ... other callback methods
    };
    private void getValues() {

        try {

            session.isLoggedIn();
            user = session.getUserDetails();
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