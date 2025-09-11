package com.grozziie.printer.dot_printer;
import android.app.Dialog;
import android.content.Context;
import android.graphics.Color;
import android.util.Log;
import android.view.Window;
import android.widget.TextView;

import com.airbnb.lottie.LottieAnimationView;
import com.app.adprogressbarlib.AdCircleProgress;
import com.grozziie.printer.LanguageFile;
import com.grozziie.printer.R;
public class WaittingDialougeManager {
    private Dialog loadingDialogue;
    private AdCircleProgress adCircleProgress4;
    private TextView webPrintDialogueText;
    private TextView webPrintDetailsText;

    LanguageFile languageFile= new LanguageFile();
    public WaittingDialougeManager(Context context, LanguageFile languageFile, String languageCode) {
        setupLoadingDialog(context, languageFile, languageCode);
    }
    private void setupLoadingDialog(Context context, LanguageFile languageFile, String languageCode) {
        loadingDialogue = new Dialog(context);
        Log.e("AAAA", "" + languageCode + "" + languageFile.getprintConvert(languageCode));
        Log.e("AAAA", "" + languageCode + "" + languageFile.getprintConvertDetails(languageCode));
        loadingDialogue.requestWindowFeature(Window.FEATURE_NO_TITLE);
        loadingDialogue.setContentView(R.layout.waitingdialouge);
        loadingDialogue.setCancelable(false);
        adCircleProgress4 = loadingDialogue.findViewById(R.id.pgb_progress4);
        webPrintDialogueText = loadingDialogue.findViewById(R.id.web_print_dilouge);
        webPrintDetailsText = loadingDialogue.findViewById(R.id.web_printDetails);


        setWebPrintDialogueText(languageFile, languageCode);
        setWebPrintDetailsText(languageFile, languageCode);
        //setProgressBarUnfinishedColor(0x004368);
    }
    public void setWebPrintDialogueText(LanguageFile languageFile, String languageCode) {
        webPrintDialogueText.setText(languageFile.getConnecting(languageCode));
    }

    public void setWebPrintDetailsText(LanguageFile languageFile, String languageCode) {
        webPrintDetailsText.setText(languageFile.getWaitingfor(languageCode));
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
