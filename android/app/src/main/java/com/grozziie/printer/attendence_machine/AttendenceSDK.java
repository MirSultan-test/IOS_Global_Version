package com.grozziie.printer.attendence_machine;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.os.Handler;
import android.os.Looper;
import android.text.TextUtils;
import android.util.Log;
import android.util.Pair;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

public class AttendenceSDK {
    public interface SuccessCallback {
        void onSuccess(List<String> processedTextList);
    }

    public interface FailureCallback {
        void onFailure(String e);
    }
    static  TextRecognitionManager textRecognitionManager ;
    static    TextClassificationManager  textClassificationManager;
    static  Datamanagement datamanagement;
    public  static  int count_index = 0 ;
    static TimeDataManagement timeDataManagement;
    static  FirstTimeManagement firstTimeManagement;
    static   SecondDateManagement secondDateManagement;
    static  CheckinTwoRationmanagement checkinTwoRationmanagement;
    public  static  List<String> datalistfromuser = new ArrayList<>();
    private Handler handler = new Handler(Looper.getMainLooper());
    public  static  String kkk = "";
    public static void SendBitmap(List<String> usergivendtaa, Bitmap bitmapw, Context context,
                                  SuccessCallback successCallback, FailureCallback failureCallback) {
        count_index = 0;
        textRecognitionManager = new TextRecognitionManager();
        textClassificationManager = new TextClassificationManager();
        datamanagement=new Datamanagement();
        timeDataManagement=new TimeDataManagement();
        firstTimeManagement=new FirstTimeManagement();
        secondDateManagement=new SecondDateManagement();
        checkinTwoRationmanagement=new CheckinTwoRationmanagement();
        datalistfromuser.clear();;
        Bitmap bitmap = bitmapw;
       // bitmap = BitmapFactory.decodeResource(getResources(), R.drawable.newtesting);
        kkk="";
        textRecognitionManager.recognizeText(bitmap, new TextRecognitionManager.TextRecognitionCallback() {
            @Override
            public void onSuccess(String getfromextractapi,List<String>xlist) {
                if(getfromextractapi.equals("111"))
                {
                    List<String> processedTextList =new ArrayList<>();
                    processedTextList.add("Please take image again");
                    failureCallback.onFailure("processedTextList");
                }
                else{
                    kkk=getfromextractapi;
                    Thread myThread = new Thread(new Runnable() {
                        @Override
                        public void run() {
                            kkk=textClassificationManager.replaced(kkk);
                            List<Map<String, List<String>>> groupsList=new ArrayList<>();
                            groupsList.clear();
                            groupsList = textClassificationManager.rowManagement(kkk);
                            Log.e("groupsList",""+groupsList);
                            List<String> listfromx = new ArrayList<>();
                            listfromx.clear();
                            listfromx=checkinTwoRationmanagement.checkingxandy(groupsList,xlist,usergivendtaa);
                            int detector = firstTimeManagement.countspecificnumber(listfromx);
                            if(detector>2000)
                            {
                                List<String> processedTextList =new ArrayList<>();
                                processedTextList.add("Please take image again");
                                failureCallback.onFailure("processedTextList");
                            }
                            else{
                                successCallback.onSuccess(listfromx);
                            }
                        }
                    });
                    myThread.start();
                }
            }
            @Override
            public void onError(String errorMessage) {
                failureCallback.onFailure(errorMessage);
            }
        });
    }
}

