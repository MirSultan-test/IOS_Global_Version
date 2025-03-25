package com.grozziie.printer;

import android.content.Context;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ArrayAdapter;
import android.widget.SpinnerAdapter;
import android.widget.TextView;

import java.util.List;

public class CustomSpinnerAdapter extends ArrayAdapter<String> {

    private int dropdownItemHeight;  // Set your desired height here
    private List<String> items;

    public CustomSpinnerAdapter(Context context, int resource, List<String> objects) {
        super(context, resource, objects);
        this.items = objects;
        // Set your desired height here
        dropdownItemHeight = calculateDropdownItemHeight(objects.size());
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

    private int calculateDropdownItemHeight(int itemCount) {
        // Set your desired number of visible items
        int visibleItemCount = 5;
        // Calculate the height based on the number of visible items
        return itemCount > 0 ? (int) Math.ceil((float) itemCount / visibleItemCount) * 50 : 50;
    }
}