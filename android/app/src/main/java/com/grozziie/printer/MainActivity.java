package com.grozziie.printer;

import android.content.Intent;

import android.os.Build;
import android.util.Log;

import androidx.annotation.NonNull;
import androidx.annotation.RequiresApi;

import java.util.HashMap;
import java.util.List;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;

import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugins.GeneratedPluginRegistrant;


/*
public class MainActivity extends FlutterActivity {
    int width;
    int height;
    String category;
    String language_code="en-US";
    private static final String CHANNEL_NAME = "com.github.Arifuljava:GrozziieBlutoothSDk:v1.0.1";



    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        GeneratedPluginRegistrant.registerWith(flutterEngine);

        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL_NAME).setMethodCallHandler(
                (call, result) -> {
                    if (call.method.equals("receiveBitmap")) {
                        labelPrintBitmap(call, result);
                    }
                    else  if(call.method.equals("sendImagesToJava"))
                    {
                        FetchAllModelInfoTask fetchAllModelInfoTask = new FetchAllModelInfoTask(new FetchAllModelInfoTask.FetchAllModelInfoCallback() {
                            @Override
                            public void onModelInfoListFetched(List<String> modelNoList) {
                                // Use the fetched list of model numbers as needed
                                Log.d("MyFetches", modelNoList.toString());
                                documentPrintBitmap(call, result,modelNoList);
                                // You can call other functions or update UI elements here
                            }
                        });
                        fetchAllModelInfoTask.execute();

                    }
                }
        );
    }


    private void documentPrintBitmap(MethodCall call, MethodChannel.Result result, List<String> modelNoList) {
        List<byte[]> images = call.argument("images");
        double width = call.argument("width");
        double height = call.argument("height");
        int rotationDegree = call.argument("rotationDegree");
        boolean isLoading = call.argument("isLoading");
        String language_transfer = call.argument("language_code");

        DataManager.getInstance().setImageList(images);
        DataManager.getInstance().setModelList(modelNoList);

        Intent intent = new Intent(this, PdfPrintGetPrintOutActivity.class);
        intent.putExtra("mywidth", ""+width);
        intent.putExtra("myheight", ""+height);
        intent.putExtra("rotationDegree", ""+rotationDegree);
        intent.putExtra("language_code",""+language_transfer);
        Log.e("ggggg",""+images);
        startActivity(intent);

        isLoading = false;
        result.success(isLoading);


        // Optionally, send a result back to Flutter
        result.success("Images received and processed in Java"+images);

    }


    private void labelPrintBitmap(MethodCall call, MethodChannel.Result result) {

        List<byte[]> bitmapData = call.argument("bitmapData");
        width=call.argument("width");
        height=call.argument("height");
        category=call.argument("printercategory");
        String language_transfer = call.argument("language_code");

        DataManager.getInstance().setImageList(bitmapData);
        Intent intent = new Intent(MainActivity.this, LabelPrintingESCAndCPCLActivity.class);

        intent.putExtra("mywidth", ""+width);
        intent.putExtra("myheight", ""+height);
        intent.putExtra("myCategory", category);
        intent.putExtra("language_code",""+language_transfer);
        startActivity(intent);

        // Process the bitmap data here
        result.success("Images received and processed in Java"+bitmapData);
    }




}


 */




import android.graphics.Bitmap;
import android.graphics.BitmapFactory;

import android.text.TextUtils;

import com.grozziie.printer.attendence_machine.AttendenceSDK;
import com.grozziie.printer.attendence_machine.ImageBitmapManager;
import com.grozziie.printer.attendence_machine.TimecheUnderContraction;
import com.grozziie.printer.attendence_machine.multiple_image.MultipleImageClass;

import java.io.ByteArrayOutputStream;

import java.nio.ByteBuffer;

import java.util.ArrayList;
import java.util.Map;


public class MainActivity extends FlutterActivity    {
    int width;
    int height;
    String category;
    String language_code="en-US";
    private static final String CHANNEL_NAME = "com.github.Arifuljava:GrozziieBlutoothSDk:v1.0.1";



    @RequiresApi(api = Build.VERSION_CODES.N)
    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        GeneratedPluginRegistrant.registerWith(flutterEngine);
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL_NAME).setMethodCallHandler(
                (call, result) -> {

                    if(call.method.equals("attendencemachineAndroidSDK"))
                    {
                        handleSendImages33(call,result);
                        Log.d("AttendenceMachine","GETdATA");

                    }

                   else  if (call.method.equals("receiveBitmap")) {
                        //byte[] bitmapData = call.argument("bitmapData");
                        List<byte[]> bitmapData = call.argument("bitmapData");
                        width=call.argument("width");
                        height=call.argument("height");
                        String language_transfer = call.argument("language_code");
                        if(language_transfer==null || TextUtils.isEmpty(language_transfer)){
                            language_code= "en-US";
                        }
                        else {
                            language_code= language_transfer;
                        }

                        category=call.argument("printercategory");

                        Log.e("Printer Categories",""+category);



                        /*
                        if (bitmapData != null) {
                            Bitmap bitmap = getBitmapFromByteArray(bitmapData);
                            handleReceivedBitmap(bitmap,width,height,category,language_code,bitmapData);
                        }
                         */
                        if (bitmapData != null) {

                            Log.e("AASASA",""+bitmapData);
                            FetchAllModelInfoTask fetchAllModelInfoTask = new FetchAllModelInfoTask(new FetchAllModelInfoTask.FetchAllModelInfoCallback() {
                                @Override
                                public void onModelInfoListFetched(List<String> modelNoList) {
                                    // Use the fetched list of model numbers as needed
                                    Log.d("MyFetches", modelNoList.toString());
                                    handleSendImages2(bitmapData,width,height,category,
                                            language_code,modelNoList);
                                    // You can call other functions or update UI elements here
                                }
                            });
                            fetchAllModelInfoTask.execute();

                        }

                    }
                    else  if(call.method.equals("sendImagesToJava"))
                    {
                        Log.d("MyFetches", "modelNoList.toString()");
                        FetchAllModelInfoTask fetchAllModelInfoTask = new FetchAllModelInfoTask(new FetchAllModelInfoTask.FetchAllModelInfoCallback() {
                            @Override
                            public void onModelInfoListFetched(List<String> modelNoList) {
                                // Use the fetched list of model numbers as needed
                                Log.d("MyFetches", modelNoList.toString());
                                handleSendImages(call, result,modelNoList);
                                // You can call other functions or update UI elements here
                            }
                        });
                        fetchAllModelInfoTask.execute();

                    }
                    //
                    else  if(call.method.equals("sendDataToDotPrinter"))
                    {


                        DotFetchAllModelInfoTask fetchAllModelInfoTask = new DotFetchAllModelInfoTask(new DotFetchAllModelInfoTask.FetchAllModelInfoCallback() {
                            @Override
                            public void onModelInfoListFetched(List<String> modelNoList, List<String> dotPrinterList) {
                                // Use the fetched list of model numbers as needed
                                Log.d("DotPrinters", modelNoList.toString());
                                handleSendImagesForDotPrinter(call, result,modelNoList,dotPrinterList);

                                // handleSendImagesForDotPrinterlabel(call, result,modelNoList);
                            }
                        });
                        fetchAllModelInfoTask.execute();


                    }
                    else  if(call.method.equals("dotReceiveBitmap"))
                    {
                        Log.d("MyFetches", "modelNoList.toString()");
                        DotFetchAllModelInfoTask fetchAllModelInfoTask = new DotFetchAllModelInfoTask(new DotFetchAllModelInfoTask.FetchAllModelInfoCallback() {
                            @Override
                            public void onModelInfoListFetched(List<String> modelNoList, List<String> dotPrinterList) {
                                Log.d("DotPrinters", modelNoList.toString());
                                handleSendImagesForDotPrinterlabel(call, result,modelNoList,dotPrinterList);
                            }
                        });
                        fetchAllModelInfoTask.execute();



                    }
                }
        );
    }

    Bitmap targetbitmap = null;
    Bitmap bitmap = null;
    static MultipleImageClass multipleImageClass;

    @RequiresApi(api = Build.VERSION_CODES.N)
    private void handleSendImages33(MethodCall call, MethodChannel.Result result) {
        multipleImageClass =new MultipleImageClass();
        Map<String, List<String>> returndatagroup = new HashMap<>();
       if  (returndatagroup!=null || !returndatagroup.isEmpty())
       {
           returndatagroup.clear();
       }

        List<byte[]> images = call.argument("images");
        DataManager.getInstance().setImageList(images);
        List<byte[]> receivedImages = DataManager.getInstance().getImageList();
        List<Bitmap> bitmapList = new ArrayList<>();
        for (byte[] imageBytes : receivedImages) {
            Bitmap bitmap = BitmapFactory.decodeByteArray(imageBytes, 0, imageBytes.length);
            Log.e("data3gg3",""+bitmap);
            bitmapList.add(bitmap);
        }
         targetbitmap = bitmapList.get(0) ;
         bitmap = targetbitmap;
        List<String> timeList=call.argument("timeList");
        Log.e("SSSSSSS",""+timeList);

        if(timeList!=null)
        {
            if (bitmapList.size()==1)
            {
                //using 1 bitmap
                AttendenceSDK.SendBitmap(timeList,bitmap, getApplicationContext(), new AttendenceSDK.SuccessCallback() {
                    @Override
                    public void onSuccess(List<String> processedTextList) {
                         result.success(processedTextList);
                    }
                }, new AttendenceSDK.FailureCallback() {
                    @Override
                    public void onFailure(String e) {
                        List<String> processedTextList =new ArrayList<>();
                        processedTextList.add("Please take image again");
                        result.success(processedTextList);

                    }
                });

                //using 1 bitmap

            }
            else  if (bitmapList.size()>1)
            {
                //using 3 bitmap
                AttendenceSDK.SendBitmap(timeList,bitmap, getApplicationContext(), new AttendenceSDK.SuccessCallback() {
                    @Override
                    public void onSuccess(List<String> processedTextList) {
                        //   result.success(processedTextList);
                        if(processedTextList.contains("Please take image again"))
                        {
                            List<String> processedTextListrr =new ArrayList<>();
                            processedTextListrr.add("Please take image again");
                            result.success(processedTextListrr);
                        }
                        else{
                            //

                            returndatagroup.put("0" , processedTextList);


                            Log.e("returndatagroup",""+returndatagroup);
                            if (bitmapList.size()>=2)
                            {
                                targetbitmap = bitmapList.get(1) ;
                                bitmap = targetbitmap;
                            }
                            else{
                                targetbitmap = bitmapList.get(0) ;
                                bitmap = targetbitmap;
                            }
                            AttendenceSDK.SendBitmap(timeList,bitmap, getApplicationContext(), new AttendenceSDK.SuccessCallback() {
                                @Override
                                public void onSuccess(List<String> processedTextList) {
                                    //result.success(processedTextList);

                                        returndatagroup.put("1", processedTextList);

                                        Log.e("returndatagroup",""+returndatagroup);
                                        //
                                        if (bitmapList.size()>=3)
                                        {
                                            targetbitmap = bitmapList.get(2) ;
                                            bitmap = targetbitmap;
                                        }
                                        else{
                                            targetbitmap = bitmapList.get(0) ;
                                            bitmap = targetbitmap;
                                        }

                                        AttendenceSDK.SendBitmap(timeList,bitmap, getApplicationContext(), new AttendenceSDK.SuccessCallback() {
                                            @Override
                                            public void onSuccess(List<String> processedTextList) {
                                                //result.success(processedTextList);

                                                    returndatagroup.put("2", processedTextList);



                                                Log.e("returndatagroup",""+returndatagroup);
                                                String jj =  multipleImageClass.CheckingAllImagesData(returndatagroup);
                                                ;
                                                List<String> currentMap = returndatagroup.get("" + jj);
                                                List<String> list1 = returndatagroup.get("" + 0);
                                                List<String> list2 = returndatagroup.get("" + 1);
                                                List<String> list3 = returndatagroup.get("" + 2);
                                                Log.e("multipleImageClass",""+list1+"\n"+list2+"\n"+list3);
                                                List<String> mergedList = multipleImageClass.mergeLists(list1, list2, list3);
                                                result.success(mergedList);
                                            }
                                        }, new AttendenceSDK.FailureCallback() {
                                            @Override
                                            public void onFailure(String e) {
                                                List<String> processedTextList =new ArrayList<>();
                                                processedTextList.add("Please take image again");
                                                //  result.success(processedTextList);
                                                returndatagroup.put("2", processedTextList);
                                            }
                                        });
                                    }

                                    //


                            }, new AttendenceSDK.FailureCallback() {
                                @Override
                                public void onFailure(String e) {
                                    List<String> processedTextList =new ArrayList<>();
                                    processedTextList.add("Please take image again");
                                    result.success(processedTextList);

                                }
                            });
                            //

                        }

                    }
                }, new AttendenceSDK.FailureCallback() {
                    @Override
                    public void onFailure(String e) {
                        List<String> processedTextList =new ArrayList<>();
                        processedTextList.add("Please take image again");
                        result.success(processedTextList);

                    }
                });

                //using 3 bitmap
            }





        }
        else{
            List<String> processedTextList =new ArrayList<>();
            processedTextList.add("Please take image again");
            result.success(processedTextList);
        }


    }


    private void handleSendImagesForDotPrinterlabel(MethodCall call, MethodChannel.Result result, List<String> modelNoList,List<String> dotPrinterList) {

        List<byte[]> images = call.argument("bitmapData");
        double width = call.argument("width");
        double height = call.argument("height");
        DataManager.getInstance().setImageList(images);
        DataManager.getInstance().setModelList(modelNoList);
        DataManager.getInstance().setPrinterList(dotPrinterList);
        //dotPrinterList
        String language_transfer = call.argument("language_code");
        if(language_transfer==null || TextUtils.isEmpty(language_transfer)){
            language_code= "en-US";
        }
        else {
            language_code= language_transfer;
        }

        Log.e("width" ,""+width);
        Log.e("height" ,""+height);
        DataManager.getInstance().setModelList(modelNoList);
        if (width > 0 && height > 0 )
        {

        }


            int  main_width=(int) Math.round(width);
            int  main_Height=(int) Math.round(height);

            Intent intent = new Intent(this, DotPrinterLabelActivity.class);
            intent.putExtra("mywidth", ""+main_width);
            intent.putExtra("myheight", ""+main_Height);
            intent.putExtra("main_paper_size","0");
            intent.putExtra("rotationDegree", "0");
            intent.putExtra("language_code",""+language_code);

            Log.e("ggggg",""+images);
            startActivity(intent);


        result.success("Images received and processed in Java"+images);

    }
    private void handleSendImagesForDotPrinter(MethodCall call, MethodChannel.Result result, List<String> modelNoList,List<String> dotPrinterList) {
        List<byte[]> images = call.argument("images");
        double width = call.argument("width");
        double height = call.argument("height");
        double paper_size = call.argument("paper_size");
        int rotationDegree = call.argument("rotationDegree");
        boolean isLoading = call.argument("isLoading");
        DataManager.getInstance().setImageList(images);
        DataManager.getInstance().setModelList(modelNoList);
        DataManager.getInstance().setPrinterList(dotPrinterList);
        String language_transfer = call.argument("language_code");
        if(language_transfer==null || TextUtils.isEmpty(language_transfer)){
            language_code= "en-US";
        }
        else {
            language_code= language_transfer;
        }
        int connection_type = call.argument("connection_type");
        Log.e("connection_type" ,""+connection_type);
        Log.e("width" ,""+width);
        Log.e("height" ,""+height);
        DataManager.getInstance().setModelList(modelNoList);

        if(connection_type==0)
        {
            int  main_width=(int) Math.round(width);
            int  main_Height=(int) Math.round(height);
            int  main_paper_size=(int) Math.round(paper_size);
            Intent intent = new Intent(this, DotPrinterBluetoothSectionActivity.class);
            intent.putExtra("mywidth", ""+main_width);
            intent.putExtra("myheight", ""+main_Height);
            intent.putExtra("main_paper_size",""+main_paper_size);
            intent.putExtra("rotationDegree", ""+rotationDegree);
            intent.putExtra("language_code",""+language_code);

            Log.e("ggggg",""+images);
            startActivity(intent);
        }

        // Optionally, send a result back to Flutter
        result.success("Images received and processed in Java"+images);
       isLoading = false;
    }


    private void handleSendImages2(List<byte[]> bitmapData, int width, int height,
                                   String category, String languageCode, List<String> modelNoList) {
        List<byte[]> images = bitmapData;
        imagessss.clear();;
        imagessss =  images;


        DataManager.getInstance().setImageList(imagessss);
        DataManager.getInstance().setModelList(modelNoList);
        Log.e("Send",""+imagessss);

        Intent intent = new Intent(MainActivity.this, LabelPrintingESCAndCPCLActivity.class);


        //  intent.putExtra("bitmapData", byteArray);//intent.putExtra("bitmapData", byteArray);
        intent.putExtra("mywidth", ""+width);
        intent.putExtra("myheight", ""+height);
        intent.putExtra("myCategory", category);
        intent.putExtra("language_code",""+languageCode);
        startActivity(intent);
    }



    private Bitmap getBitmapFromByteArray(byte[] bitmapData) {
        ByteBuffer buffer = ByteBuffer.wrap(bitmapData);
        return BitmapFactory.decodeByteArray(bitmapData, 0, buffer.limit());
    }

    private void handleSendImages(MethodCall call, MethodChannel.Result result, List<String> modelNoList) {
        List<byte[]> images = call.argument("images");
        double width = call.argument("width");
        double height = call.argument("height");
        int rotationDegree = call.argument("rotationDegree");
        // boolean isLoading = call.argument("isLoading");
        DataManager.getInstance().setImageList(images);
        DataManager.getInstance().setModelList(modelNoList);
        String language_transfer = call.argument("language_code");
        if(language_transfer==null || TextUtils.isEmpty(language_transfer)){
            language_code= "en-US";
        }
        else {
            language_code= language_transfer;
        }
        Intent intent = new Intent(this, PdfPrintGetPrintOutActivity.class);
        intent.putExtra("mywidth", ""+width);
        intent.putExtra("myheight", ""+height);
        intent.putExtra("rotationDegree", ""+rotationDegree);
        intent.putExtra("language_code",""+language_code);
        Log.e("ggggg",""+images);
        startActivity(intent);

        // Optionally, send a result back to Flutter
        result.success("Images received and processed in Java"+images);

        //  isLoading = false;
    }


    List<byte[]> imagessss = new ArrayList<>();

    private void handleReceivedBitmap(Bitmap bitmap,int mywidth,int myheight, String myCategory,String language_code_send,byte[]byteArray ) {
        Log.e(" DataPrevious",""+imagessss);
        imagessss.clear();;
        Log.e(" DataAfter",""+imagessss);
        //Toast.makeText(this, ""+language_code_send, Toast.LENGTH_SHORT).show();
        Log.e("dolon_wwww",""+mywidth);
        Log.e("dolon_hhh",""+myheight);
        Log.e("Bitmap Data Height",""+bitmap.getHeight());
        Log.e("Bitmap Data Width",""+bitmap.getWidth());
        Log.e("Bitmap Data Width",""+byteArray);
        ByteArrayOutputStream stream = new ByteArrayOutputStream();
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream);
        byte[] byteArray1 = stream.toByteArray();
        for(int i=0;i<3;i++)
        {
            imagessss.add(byteArray1);
        }

        Log.e(" Data Width",""+imagessss);
        Log.e(" Data",""+byteArray1);






        DataManager.getInstance().setImageList(imagessss);
        Intent intent = new Intent(MainActivity.this, LabelPrintingESCAndCPCLActivity.class);


        intent.putExtra("bitmapData", byteArray);//intent.putExtra("bitmapData", byteArray);
        intent.putExtra("mywidth", ""+mywidth);
        intent.putExtra("myheight", ""+myheight);
        intent.putExtra("myCategory", myCategory);
        intent.putExtra("language_code",""+language_code_send);


        startActivity(intent);

        // Process the bitmap data here
        //Toast.makeText(MainActivity.this, "Image Load Done", Toast.LENGTH_SHORT).show();
    }





}

