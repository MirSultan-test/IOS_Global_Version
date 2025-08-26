package com.grozziie.printer.attendence_machine.multiple_image;

import android.util.Log;
import android.util.Pair;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class MultipleImageClass {
    public String CheckingAllImagesData(Map<String, List<String>> groupsList) {
        List<String> listtt = new ArrayList<>();
        if (groupsList != null) {
            for (int i = 0; i < groupsList.size(); i++) {
                List<String> currentMap = groupsList.get("" + i);

                if (currentMap != null) {
                    int get80 =  checkinghowmuch80(currentMap);

                    listtt.add(""+get80);
                }
            }
        }
        //time
        //testing data
        List<String> list1 = groupsList.get("" + 0);
        List<String> list2 = groupsList.get("" + 1);
        List<String> list3 = groupsList.get("" + 2);
        List<String> mergedList = mergeLists(list1, list2, list3);

        // Print the result
        System.out.println(mergedList);

        //testing data


        Log.e("CheckingAllImagesData",""+listtt);
        int minIndex = getMinIndex(listtt);
        System.out.println("Index with minimum value: " + minIndex);
        return ""+minIndex;

    }
    public static int getMinIndex(List<String> list) {
        if (list == null || list.isEmpty()) {
            throw new IllegalArgumentException("List cannot be null or empty");
        }

        int minIndex = 0; // Assume the first index is the minimum
        String minValue = list.get(0); // Start with the first value

        for (int i = 1; i < list.size(); i++) {
            // Compare the current value with the minimum value
            if (list.get(i).compareTo(minValue) < 0) {
                minValue = list.get(i); // Update the minimum value
                minIndex = i;           // Update the index
            }
        }

        return minIndex;
    }
    private int checkinghowmuch80(List<String> targetlist) {
        int  count = 0;
        for(int  i=0;i<targetlist.size();i++)
        {
            String timeanddates = targetlist.get(i);
            if(timeanddates.contains("80%"))
            {
                count++;
            }
        }
        return  count;
    }
    public static List<String> mergeLists11(List<String> list1, List<String> list2, List<String> list3) {
        List<String> result = new ArrayList<>();
        int minSize = Math.max(list1.size(), Math.max(list2.size(), list3.size()));
        Log.e("minSize",""+minSize);
        Log.e("list1",""+list1.size());
        Log.e("list2",""+list2.size());
        Log.e("list3",""+list3.size());
        for (int i = 0; i < minSize; i++) {
            String time1 = "";
            if (i>=list1.size())
            {
                int n  = list1.size() - 1;
                time1 = list1.get(n);

            }
            else {
                 time1 = list1.get(i);
            }

            String time2 = "";
            if (i>=list2.size())
            {
                int n  = list2.size() - 1;
                time2 = list2.get(n);

            }
            else {
                time2 = list2.get(i);
            }
            String time3 = "";
            if (i>=list3.size())
            {
                int n  = list3.size() - 1;
                time3 = list3.get(n);

            }
            else {
                time3 = list3.get(i);
            }

            if (time1.equals(time2) && time2.equals(time3)) {
                result.add(time1);
            }

            else if (time1.equals(time2)) {
                result.add(time1);
            } else if (time2.equals(time3)) {
                result.add(time2);
            } else if (time1.equals(time3)) {
                result.add(time1);
            }
            else {
                String kk = getMiddleValue(time1, time2, time3);
                Log.e("getMiddleValue",time1+""+time2+""+time3+""+kk);
                result.add(kk);
            }
        }
        return result;
    }
    public static String getMiddleValue(String time1, String time2, String time3) {
        List<String> times = new ArrayList<>(Arrays.asList(time1, time2, time3));
        times.sort(String::compareTo);
        return times.get(1);
    }
    public static boolean isStringDigitsOnly(String str) {
        for (int i = 0; i < str.length(); i++) {
            char ch = str.charAt(i);
            if (ch < '0' || ch > '9') {
                return false;
            }
        }
        return true;
    }
    public static List<String> mergeLists(List<String> list1, List<String> list2, List<String> list3) {
        List<String> result = new ArrayList<>();



            String min_Min_1=list1.get(0).toString();//0107:58
            String min_Max_1=list1.get(list1.size()-1).toString();//079999


            String min_Min_2=list2.get(0).toString();//0207:58
            String min_Max_2=list2.get(list2.size()-1).toString();//059999


            String min_Min_3=list3.get(0).toString();//0107:58
            String min_Max_3=list3.get(list3.size()-1).toString();//069999

            //String get_Min_Index="01";
            String get_Min_Index_1=min_Min_1.substring(0,2);
            String get_Min_Index_2=min_Min_2.substring(0,2);
            String get_Min_Index_3=min_Min_3.substring(0,2);
            //1
        if(isStringDigitsOnly(get_Min_Index_1))
        {
            get_Min_Index_1=get_Min_Index_1;
        }
        else{
            if(isStringDigitsOnly(get_Min_Index_2)) {
                get_Min_Index_1 = get_Min_Index_2;
            }
            else  if(isStringDigitsOnly(get_Min_Index_3)) {
                get_Min_Index_1 = get_Min_Index_3;
            }
            else{
                get_Min_Index_1 = "01";
            }

        }
        //2
        if(isStringDigitsOnly(get_Min_Index_2))
        {
            get_Min_Index_2=get_Min_Index_2;
        }
        else{
            if(isStringDigitsOnly(get_Min_Index_1)) {
                get_Min_Index_2 = get_Min_Index_2;
            }
            else  if(isStringDigitsOnly(get_Min_Index_3)) {
                get_Min_Index_2 = get_Min_Index_3;
            }
            else{
                get_Min_Index_2 = "01";
            }
        }
        //3
        if(isStringDigitsOnly(get_Min_Index_3))
        {
            get_Min_Index_3=get_Min_Index_3;
        }
        else{
            if(isStringDigitsOnly(get_Min_Index_1)) {
                get_Min_Index_3 = get_Min_Index_2;
            }
            else  if(isStringDigitsOnly(get_Min_Index_2)) {
                get_Min_Index_3 = get_Min_Index_2;
            }
            else{
                get_Min_Index_3 = "01";
            }
        }
        int get_Min_int_1=Integer.parseInt(get_Min_Index_1);
        int get_Min_int_2=Integer.parseInt(get_Min_Index_2);
        int get_Min_int_3=Integer.parseInt(get_Min_Index_3);
        //
        //get max
        String get_Max_Index_1=min_Max_1.substring(0,2);
        String get_Max_Index_2=min_Max_2.substring(0,2);
        String get_Max_Index_3=min_Max_3.substring(0,2);
        //get max


        if(isStringDigitsOnly(get_Max_Index_1))
        {
            get_Max_Index_1=get_Max_Index_1;
        }
        else{
            if(isStringDigitsOnly(get_Max_Index_2)) {
                get_Max_Index_1 = get_Max_Index_2;
            }
            else  if(isStringDigitsOnly(get_Max_Index_3)) {
                get_Max_Index_1 = get_Max_Index_3;
            }
            else{
                get_Max_Index_1 = "01";
            }

        }
        //2
        if(isStringDigitsOnly(get_Max_Index_2))
        {
            get_Max_Index_2=get_Max_Index_2;
        }
        else{
            if(isStringDigitsOnly(get_Max_Index_1)) {
                get_Max_Index_2 = get_Max_Index_1;
            }
            else  if(isStringDigitsOnly(get_Max_Index_3)) {
                get_Max_Index_2 = get_Max_Index_3;
            }
            else{
                get_Max_Index_2 = "01";
            }
        }
        //3
        if(isStringDigitsOnly(get_Max_Index_3))
        {
            get_Max_Index_3=get_Max_Index_3;
        }
        else{
            if(isStringDigitsOnly(get_Max_Index_1)) {
                get_Max_Index_3 = get_Max_Index_1;
            }
            else  if(isStringDigitsOnly(get_Max_Index_2)) {
                get_Max_Index_3 = get_Max_Index_2;
            }
            else{
                get_Max_Index_3 = "01";
            }
        }

        int get_Max_int_1=Integer.parseInt(get_Max_Index_1);
        int get_Max_int_2=Integer.parseInt(get_Max_Index_2);
        int get_Max_int_3=Integer.parseInt(get_Max_Index_3);

            /*
            int get_Max_int_1=Integer.parseInt(min_Max_1.substring(0,2));
            int get_Max_int_2=Integer.parseInt(min_Max_2.substring(0,2));
            int get_Max_int_3=Integer.parseInt(min_Max_3.substring(0,2));
             */

            int get_Min_String=1;
            int get_Max_String=1;

            if(get_Min_int_1<get_Min_int_2)
            {
                get_Min_String=get_Min_int_1;
            }
            else
            {
                get_Min_String=get_Min_int_2;
            }


            if(get_Min_String<get_Min_int_3)
            {

            }
            else
            {
                get_Min_String=get_Min_int_3;
            }


            if(get_Max_int_1>get_Max_int_2)
            {
                get_Max_String=get_Max_int_1;
            }
            else
            {
                get_Max_String=get_Max_int_2;
            }
            if(get_Max_String>get_Max_int_3)
            {

            }
            else
            {
                get_Max_String=get_Max_int_3;
            }

        list1 = normalizeList(list1,get_Min_String,get_Max_String);
        list2 = normalizeList(list2,get_Min_String,get_Max_String);
        list3 = normalizeList(list3,get_Min_String,get_Max_String);
        Log.e("get_Max_String",list1+"\n\n"+list2+"\n\n"+list3);
        int minSize = Math.max(list1.size(), Math.max(list2.size(), list3.size()));
        for (int i = 0; i < minSize; i++) {
            String time1 = "";
            if (i>=list1.size())
            {
                int n  = list1.size() - 1;
                time1 = list1.get(n).replaceAll("\\(.*?\\)", "").trim();

            }
            else {
                time1 = list1.get(i).replaceAll("\\(.*?\\)", "").trim();
            }

            String time2 = "";
            if (i>=list2.size())
            {
                int n  = list2.size() - 1;
                time2 = list2.get(n).replaceAll("\\(.*?\\)", "").trim();

            }
            else {
                time2 = list2.get(i).replaceAll("\\(.*?\\)", "").trim();
            }
            String time3 = "";
            if (i>=list3.size())
            {
                int n  = list3.size() - 1;
                time3 = list3.get(n).replaceAll("\\(.*?\\)", "").trim();

            }
            else {
                time3 = list3.get(i).replaceAll("\\(.*?\\)", "").trim();
            }
            Log.e("Timinggg",time1+"\n"+time2+"\n"+time3);
            if (time1.equals(time2) && time2.equals(time3)) {
                result.add(time1+"(100%)");
            }

            else if (time1.equals(time2)) {
                if(time1.contains("8888"))
                {
                    result.add(time3+"(80%)");
                }
                else{
                    result.add(time1+"(80%)");
                }

            } else if (time2.equals(time3)) {
                if(time2.contains("8888"))
                {
                    result.add(time1+"(80%)");
                }
                else{
                    result.add(time2+"(80%)");
                }

            } else if (time1.equals(time3)) {

                if(time1.contains("8888"))
                {
                    result.add(time2+"(80%)");
                }
                else{
                    result.add(time1+"(80%)");
                }
            }
            else {
                String kk = findStringWithout8888And9999(time1, time2, time3);
                Log.e("getMiddleValue",time1+""+time2+""+time3+""+kk);
                result.add(kk+"(50%)");
            }
        }
        return result;
    }
    public static String findStringWithout8888And9999(String str1, String str2, String str3) {
        String[] strings = {str1, str2, str3};

        for (String s : strings) {
            if (!s.contains("8888") && !s.contains("9999")) {
                return s;
            }
        }

        return null; // Return null if no string matches the criteria
    }
    public static List<String> normalizeList(List<String> secondList, int min, int max) {
        Map<String, List<String>> sectionMap = new HashMap<>();
        for (String entry : secondList) {
            String section = entry.substring(0, 2);
            sectionMap.computeIfAbsent(section, k -> new ArrayList<>()).add(entry);
        }
        for (int i = min; i <= max; i++) {
            String sectionKey = String.format("%02d", i);
            List<String> sectionData = sectionMap.getOrDefault(sectionKey, new ArrayList<>());
            while (sectionData.size() < 6) {
                sectionData.add(sectionKey + "8888(100%)");
            }

            sectionMap.put(sectionKey, sectionData);
        }
        List<String> normalizedList = new ArrayList<>();
        for (int i = min; i <= max; i++) {
            String sectionKey = String.format("%02d", i);
            normalizedList.addAll(sectionMap.get(sectionKey));
        }
        return normalizedList;
    }
}
