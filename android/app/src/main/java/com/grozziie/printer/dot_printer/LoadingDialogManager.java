/*
package com.grozziie.printer.dot_printer;

import android.app.Dialog;
import android.content.Context;
import android.util.Log;
import android.view.Window;
import android.widget.TextView;

import com.app.adprogressbarlib.AdCircleProgress;
import com.grozziie.printer.LanguageFile;
import com.grozziie.printer.R;


public class LoadingDialogManager {
    private Dialog loadingDialogue;
    private AdCircleProgress adCircleProgress4;
    private TextView webPrintDialogueText;
    private TextView webPrintDetailsText;
    private  AdCircleProgress pgb_progress4;

    public LoadingDialogManager(Context context, LanguageFile languageFile, String languageCode) {
        setupLoadingDialog(context, languageFile, languageCode);
    }

    private void setupLoadingDialog(Context context, LanguageFile languageFile, String languageCode) {
        loadingDialogue = new Dialog(context);
        Log.e("AAAA",""+languageCode+""+languageFile.getprintConvert(languageCode));
        Log.e("AAAA",""+languageCode+""+languageFile.getprintConvertDetails(languageCode));
        loadingDialogue.requestWindowFeature(Window.FEATURE_NO_TITLE);
        loadingDialogue.setContentView(R.layout.layoutialouge);
        loadingDialogue.setCancelable(false);

        adCircleProgress4 = loadingDialogue.findViewById(R.id.pgb_progress4);
        webPrintDialogueText = loadingDialogue.findViewById(R.id.web_print_dilouge);
        webPrintDetailsText = loadingDialogue.findViewById(R.id.web_printDetails);
        pgb_progress4=loadingDialogue.findViewById(R.id.pgb_progress4);


        webPrintDialogueText.setText(languageFile.getprintConvert(languageCode));
        webPrintDetailsText.setText(languageFile.getprintConvertDetails(languageCode));
    }

    public void showLoadingDialog() {
        if (loadingDialogue != null && !loadingDialogue.isShowing()) {
            adCircleProgress4.setAdProgress(0);
            new Thread(new Runnable() {
                @Override
                public void run() {
                    for (int lop = 0;true; lop++) {
                        adCircleProgress4.setAdProgress(0);
                        for (int i = 0; i <= 100; i++) {
                            try {
                                Thread.sleep(100); // Adjust the sleep time as needed
                            } catch (InterruptedException e) {
                                e.printStackTrace();
                            }
                            final int progress = i;
                            adCircleProgress4.post(new Runnable() {
                                @Override
                                public void run() {
                                    adCircleProgress4.setAdProgress(progress); // Update progress in UI thread
                                }
                            });

                            if (progress == 100) {
                                try {
                                    Thread.sleep(500); // Optional delay before resetting
                                } catch (InterruptedException e) {
                                    e.printStackTrace();
                                }
                                adCircleProgress4.post(new Runnable() {
                                    @Override
                                    public void run() {
                                        adCircleProgress4.setAdProgress(0); // Reset progress to 0
                                    }
                                });
                            }
                        }
                    }
                }
            }).start();
            loadingDialogue.show();
        }
    }

    public void dismissLoadingDialog() {
        if (loadingDialogue != null && loadingDialogue.isShowing()) {
            loadingDialogue.dismiss();
        }
    }
}
 */
package com.grozziie.printer.dot_printer;


import android.app.Dialog;
import android.content.Context;
import android.graphics.Color;
import android.util.Log;
import android.view.Window;
import android.widget.TextView;

import com.app.adprogressbarlib.AdCircleProgress;
import com.grozziie.printer.LanguageFile;
import com.grozziie.printer.R;
import android.content.Context;
import android.content.DialogInterface;
import android.content.SharedPreferences;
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
import android.util.Base64;
import android.util.Log;
import android.view.View;
import android.view.Window;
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
public class LoadingDialogManager {
    private Dialog loadingDialogue;
    private AdCircleProgress adCircleProgress4;
    private TextView webPrintDialogueText;
    private TextView webPrintDetailsText;
    private AdCircleProgress pgbProgress4;
    LanguageFile languageFile= new LanguageFile();

    public LoadingDialogManager(Context context, LanguageFile languageFile, String languageCode) {
        setupLoadingDialog(context, languageFile, languageCode);
    }

    private void setupLoadingDialog(Context context, LanguageFile languageFile, String languageCode) {
        loadingDialogue = new Dialog(context);
        Log.e("AAAA", "" + languageCode + "" + languageFile.getprintConvert(languageCode));
        Log.e("AAAA", "" + languageCode + "" + languageFile.getprintConvertDetails(languageCode));
        loadingDialogue.requestWindowFeature(Window.FEATURE_NO_TITLE);
        loadingDialogue.setContentView(R.layout.layoutialouge);
        loadingDialogue.setCancelable(false);
        adCircleProgress4 = loadingDialogue.findViewById(R.id.pgb_progress4);
        webPrintDialogueText = loadingDialogue.findViewById(R.id.web_print_dilouge);
        webPrintDetailsText = loadingDialogue.findViewById(R.id.web_printDetails);
        pgbProgress4=loadingDialogue.findViewById(R.id.pgb_progress4);

        setWebPrintDialogueText(languageFile, languageCode);
        setWebPrintDetailsText(languageFile, languageCode);
        //setProgressBarUnfinishedColor(0x004368);
    }

    public void setWebPrintDialogueText(LanguageFile languageFile, String languageCode) {
        webPrintDialogueText.setText(languageFile.getprintConvert(languageCode));
    }

    public void setWebPrintDetailsText(LanguageFile languageFile, String languageCode) {
        webPrintDetailsText.setText(languageFile.getprintConvertDetails(languageCode));
    }
    //all callback element

    public void sethavepaperPrinting(String language_copde) {
        Handler handler = new Handler(Looper.getMainLooper());
        handler.post(new Runnable() {
            @Override
            public void run() {


                webPrintDialogueText.setText(languageFile.getprintConvert(language_copde));
                webPrintDialogueText.setTextColor(Color.parseColor("#808080"));
            }
        });

    }
    public void setnopaperPrinting(String language_code) {
        webPrintDialogueText.setText(languageFile.getNotPrinting(language_code));
        webPrintDialogueText.setTextColor(Color.RED);
    }
    public void setNoPaperColor() {
        pgbProgress4.setUnfinishedStrokeColor(Color.parseColor("#69081B"));
    }
    public void setYESPaperColor() {
        pgbProgress4.setUnfinishedStrokeColor(Color.parseColor("#004368"));
    }
    public void setCallbackYes(String language_code) {
        webPrintDetailsText.setText(languageFile.getprintConvertDetails(language_code));
        webPrintDetailsText.setTextColor(Color.parseColor("#808080"));
    }
    public void setCallBackNo( String language_code) {
        webPrintDetailsText.setText(languageFile.getNopaperAvailable(language_code));
        webPrintDetailsText.setTextColor(Color.RED);
    }
    public void setProgressBarUnfinishedColor(int unfinishedColor) {
        pgbProgress4.setUnfinishedStrokeColor(unfinishedColor);
    }

    public void showLoadingDialog() {
        if (loadingDialogue != null && !loadingDialogue.isShowing()) {
            adCircleProgress4.setAdProgress(0);
            new Thread(new Runnable() {
                @Override
                public void run() {
                    for (int lop = 0; true; lop++) {
                        adCircleProgress4.setAdProgress(0);
                        for (int i = 0; i <= 100; i++) {
                            try {
                                Thread.sleep(100); // Adjust the sleep time as needed
                            } catch (InterruptedException e) {
                                e.printStackTrace();
                            }
                            final int progress = i;
                            adCircleProgress4.post(new Runnable() {
                                @Override
                                public void run() {
                                    adCircleProgress4.setAdProgress(progress); // Update progress in UI thread
                                }
                            });
                            if (progress == 100) {
                                try {
                                    Thread.sleep(500); // Optional delay before resetting
                                } catch (InterruptedException e) {
                                    e.printStackTrace();
                                }
                                adCircleProgress4.post(new Runnable() {
                                    @Override
                                    public void run() {
                                        adCircleProgress4.setAdProgress(0); // Reset progress to 0
                                    }
                                });
                            }
                        }
                    }
                }
            }).start();
            loadingDialogue.show();
        }
    }

    public void dismissLoadingDialog() {
        if (loadingDialogue != null && loadingDialogue.isShowing()) {
            loadingDialogue.dismiss();
        }
    }
}