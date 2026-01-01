package com.grozziie.printer.dot_printer;

import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;

public class BitmapUtils {

    public static Bitmap fillBitmapWithWhite(Bitmap bitmap, int targetWidth) {
        int width = bitmap.getWidth();
        int height = bitmap.getHeight();
        Bitmap newBitmap = Bitmap.createBitmap(targetWidth, height, Bitmap.Config.ARGB_8888);
        Canvas canvas = new Canvas(newBitmap);
        canvas.drawColor(Color.WHITE);
        canvas.drawBitmap(bitmap, 0, 0, null);

        return newBitmap;
    }

    public Bitmap fillupMarginTopandBottom(Bitmap mergedBitmap, int mergeValue) {
        int newHeight = mergedBitmap.getHeight() + mergeValue;
        int newWidth = mergedBitmap.getWidth();
        Bitmap newBitmap = Bitmap.createBitmap(newWidth, newHeight, Bitmap.Config.ARGB_8888);
        Canvas canvas = new Canvas(newBitmap);
        Paint paint = new Paint();
        paint.setColor(Color.WHITE);
        canvas.drawRect(0, 0, newWidth, mergeValue, paint);
        canvas.drawBitmap(mergedBitmap, 0, mergeValue, null);
        return newBitmap;
    }

    public Bitmap fillupMarginLeftAndRight(Bitmap mergedBitmap, int marginLeftAndRight) {
        Bitmap newBitmap = null;
        if (marginLeftAndRight >= 0) {
            int newWidth = mergedBitmap.getWidth();
            int newHeight = mergedBitmap.getHeight();
            newBitmap = Bitmap.createBitmap(newWidth, newHeight, Bitmap.Config.ARGB_8888);
            Canvas canvas = new Canvas(newBitmap);
            Paint paint = new Paint();
            paint.setColor(Color.WHITE);
            canvas.drawRect(marginLeftAndRight, 0, 0, newHeight, paint);
            canvas.drawBitmap(mergedBitmap, marginLeftAndRight, 0, null);
        } else {
            int newWidth = mergedBitmap.getWidth() - marginLeftAndRight;
            int newHeight = mergedBitmap.getHeight();
            newBitmap = Bitmap.createBitmap(newWidth, newHeight, Bitmap.Config.ARGB_8888);
            Canvas canvas = new Canvas(newBitmap);
            Paint paint = new Paint();
            paint.setColor(Color.WHITE);
            canvas.drawRect(marginLeftAndRight, 0, 0, newHeight, paint);
            canvas.drawBitmap(mergedBitmap, marginLeftAndRight, 0, null);
            if (mergedBitmap.getWidth() > newBitmap.getWidth()) {
                int rightMargin = 1440 - newBitmap.getWidth(); // Assuming the target width is 1440 pixels
                canvas.drawRect(newBitmap.getWidth(), 0, newBitmap.getWidth() + rightMargin, newHeight, paint);
            }
        }
        return newBitmap;
    }

    public static int[][] combineArrays(int[][] huiDuColour, int[][] whiteColour, int mergeIndex) {
        int rows = Math.min(huiDuColour.length, whiteColour.length);
        int cols = Math.min(huiDuColour[0].length, whiteColour[0].length);
        int[][] combinedArray = new int[rows][cols];
        mergeIndex = Math.abs(mergeIndex);
        for (int i = mergeIndex; i < rows; i++) {
            int targetIndex = i - mergeIndex;
            System.arraycopy(huiDuColour[i], 0, combinedArray[targetIndex], 0, cols);
        }
        for (int i = 1; i < mergeIndex; i++) {
            int targetIndex = i + (rows - mergeIndex);
            System.arraycopy(whiteColour[i], 0, combinedArray[targetIndex], 0, cols);
        }
        return combinedArray;
    }

    public Bitmap processImage(Bitmap resizedBitmap, int positiondowneEdit, double heightDotsPerMM, int positionrightEdit, double widthDotsPerMM, int[][] huiDuColour, int[][] whiteColour) {
        Bitmap mergedBitmap = fillBitmapWithWhite(resizedBitmap, 1440);
        double vallueTopBottom = Double.parseDouble(String.valueOf(positiondowneEdit)) ;
        int marginBottomAndTop = (int) vallueTopBottom;
        mergedBitmap = fillupMarginTopandBottom(mergedBitmap, marginBottomAndTop);

        if (Integer.parseInt(String.valueOf(positionrightEdit)) > 0) {
            double vallueLeftRight = Double.parseDouble(String.valueOf(positionrightEdit)) ;
            int marginLeftAndRight = (int) vallueLeftRight;
            mergedBitmap = fillupMarginLeftAndRight(mergedBitmap, marginLeftAndRight);
        }



        // You can use the processed mergedBitmap and mixedColour here
        return mergedBitmap;
    }
}