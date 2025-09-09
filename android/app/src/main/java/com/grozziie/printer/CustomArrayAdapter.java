package com.grozziie.printer;

import android.content.Context;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ArrayAdapter;
import android.widget.TextView;

public class CustomArrayAdapter extends ArrayAdapter<String> {

    private int dropdownItemHeight;  // Set your desired height here

    public CustomArrayAdapter(Context context, int resource, String[] objects) {
        super(context, resource, objects);
        dropdownItemHeight = 50;  // Set your desired height here
    }

    @Override
    public View getDropDownView(int position, View convertView, ViewGroup parent) {
        View view = super.getDropDownView(position, convertView, parent);

        if (view instanceof TextView) {
            TextView textView = (TextView) view;
            textView.setHeight(dropdownItemHeight);
            // You can also customize other properties of the TextView here if needed
        }

        return view;
    }
}
