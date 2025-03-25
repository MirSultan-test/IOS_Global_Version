package com.grozziie.printer.attendence_machine;

import android.graphics.Bitmap;
import android.graphics.Point;
import android.graphics.Rect;
import android.util.Log;
import androidx.annotation.NonNull;
import com.google.android.gms.tasks.OnFailureListener;
import com.google.android.gms.tasks.OnSuccessListener;
import com.google.mlkit.vision.common.InputImage;
import com.google.mlkit.vision.text.Text;
import com.google.mlkit.vision.text.TextRecognition;
import com.google.mlkit.vision.text.TextRecognizer;
import com.google.mlkit.vision.text.latin.TextRecognizerOptions;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class TextRecognitionManager {

    private static final String TAG = "TextRecognitionManager";

    private TextRecognizer textRecognizer;

    public TextRecognitionManager() {
        textRecognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS);
    }

    public void recognizeText(Bitmap bitmap, final TextRecognitionCallback callback) {
        InputImage image = InputImage.fromBitmap(bitmap, 0);
        textRecognizer.process(image)
                .addOnSuccessListener(new OnSuccessListener<Text>() {
                    @Override
                    public void onSuccess(Text visionText) {
                        // Task completed successfully
                        //
                        String seconddata="";
                        List<String> xlist = new ArrayList<>();
                        List<String> ylist = new ArrayList<>();
                        for (Text.TextBlock block : visionText.getTextBlocks()) {
                            for (Text.Line line : block.getLines()) {
                                Rect boundingBox = line.getBoundingBox();
                                if (boundingBox != null) {

                                    int x = boundingBox.left;  // x-coordinate
                                    int y = boundingBox.top;   // y-coordinate
                                    String lineText = line.getText();
                                    if(lineText.length()>3)
                                    {

                                        if (seconddata==null || seconddata=="")
                                        {
                                            int numbers= countNumbers(lineText);
                                            int alphabet = countAlphabets(lineText);
                                            if(numbers>alphabet)
                                            {
                                                if(seconddata.equals("")){
                                                    seconddata=seconddata+""+lineText;
                                                    xlist.add(""+x);
                                                    ylist.add(""+y);
                                                }
                                                else{
                                                    seconddata=seconddata+"\n"+lineText;
                                                    xlist.add(""+x);
                                                    ylist.add(""+y);
                                                }

                                            }

                                        }
                                        else{
                                            int numbers= countNumbers(lineText);
                                            int alphabet = countAlphabets(lineText);
                                            if(numbers>alphabet)
                                            {
                                                if(seconddata.equals("")){
                                                    seconddata=seconddata+""+lineText;
                                                    xlist.add(""+x);
                                                    ylist.add(""+y);
                                                }
                                                else{
                                                    seconddata=seconddata+"\n"+lineText;
                                                    xlist.add(""+x);
                                                    ylist.add(""+y);
                                                }
                                            }
                                        }


                                        Log.d("LineData", "Text: " + lineText + ", x: " + x + ", y: " + y);
                                    }

                                }
                            }
                        }
                        Log.d("LineData", ""+seconddata);
                        seconddata =  seconddata
                                .replace("!","1")
                                .replace(";",":")
                                .replace("X",":")
                                .replace("x",":")
                                .replace("J","1")
                                .replace("j","1")
                                .replace("L", "1")
                                .replace("l", "1")
                                .replace("s", "5")
                                .replace("S", "5")
                                .replace("s", "5")
                                .replace("a", "8")
                                .replace("A", "8")
                                .replace("o","0")
                                .replace("O","0")
                                .replace("B","8")
                                .replace("b","2")
                                .replace("Þ","2")
                                .replace("P","9")
                                .replace("D","0")
                                .replace("$","3")
                                .replace(".",":")
                                .replace("H","4")
                                .replace("\"", ":")
                                .replace("*\"", " ")
                                .replace("\'",":")
                                .replace("("," ")
                                .replace(")"," ")
                                .replace("I","1").
                                replace("T","1")
                                .replace("Z","2").
                                replace("z","2")
                                .replace("|"," ")
                                .replace("į","1")
                                .replace("l","1")
                                .replace("þ","1")
                                .replace("?","2")
                                .replace("%","3")
                                .replace("p","2")
                                .replace("h","1")
                                .replace("I","1")
                                .replace("İ","1")
                                .replace("i","1")
                                .replace("*",":")
                                .replace("\\", " ")
                                .replace("/", " ")
                                .replace("g", "0")
                                .replace("U"," ")
                                .replace("::",":0")
                                .replace("-",":")
                                .replace("N",":")
                                .replace("[",":")
                                .replace("\\/:",":")
                                .replace("|/"," ")
                                .replace("T\"\\",":")
                                .replace("|("," ")
                                .replace(" \"",":") .replace("\"",":")
                                .replace("#","0")
                                ;
                       if(xlist.isEmpty())
                       {
                           callback.onSuccess("111", ylist);
                       }
                       else{
                           String XmaxValue = Collections.max(xlist);
                           String YmaxValue = Collections.max(ylist);
                           if (Integer.parseInt(XmaxValue) > Integer.parseInt(YmaxValue)) {
                               Log.e("XmaxValue",""+XmaxValue);
                               callback.onSuccess(seconddata, xlist);
                           } else {
                               Log.e("YmaxValue",""+YmaxValue);
                               callback.onSuccess(seconddata, ylist);
                           }
                       }



                    }
                })
                .addOnFailureListener(new OnFailureListener() {
                    @Override
                    public void onFailure(@NonNull Exception e) {
                        // Task failed with an exception
                        Log.e(TAG, "Text recognition failed: " + e.getMessage());
                        callback.onError(e.getMessage());
                    }
                });
    }
    public int countAlphabets(String str) {
        return (int) str.chars().filter(Character::isLetter).count();
    }
    private  int countNumbers(String text) {
        Pattern pattern = Pattern.compile("[0-9]");
        Matcher matcher = pattern.matcher(text);
        int count = 0;
        while (matcher.find()) {
            count++;
        }
        return count;
    }
    public interface TextRecognitionCallback {
        void onSuccess(String resultText, List<String>xlist);
        void onError(String errorMessage);
    }
}
