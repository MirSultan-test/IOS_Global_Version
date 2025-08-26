package com.grozziie.printer;


import android.os.Bundle;
import androidx.appcompat.app.AppCompatActivity;
import androidx.recyclerview.widget.RecyclerView;
import com.grozziie.printer.view.ImageAdapter;

import java.util.List;

public class ImageDisplayActivity extends AppCompatActivity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_image_display);

        RecyclerView recyclerView = findViewById(R.id.recyclerView);
        List<byte[]> bitmapDataList = DataManager.getInstance().getImageList();
        ImageAdapter adapter = new ImageAdapter(this, bitmapDataList);
        recyclerView.setAdapter(adapter);
    }
}

