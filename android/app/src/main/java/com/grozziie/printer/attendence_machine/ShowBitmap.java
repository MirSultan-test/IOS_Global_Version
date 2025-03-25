package com.grozziie.printer.attendence_machine;

import androidx.appcompat.app.AppCompatActivity;

import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.os.Bundle;
import android.util.Log;
import android.widget.ImageView;

import com.grozziie.printer.DataManager;
import com.grozziie.printer.R;

import java.util.List;

public class ShowBitmap extends AppCompatActivity {
    ImageView imageposit;
    List<byte[]> receivedImages;
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_show_bitmap);
        imageposit=findViewById(R.id.imageposit);
        receivedImages = DataManager.getInstance().getImageList();


    }
}