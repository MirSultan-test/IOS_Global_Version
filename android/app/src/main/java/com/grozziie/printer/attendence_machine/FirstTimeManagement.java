package com.grozziie.printer.attendence_machine;

import static com.grozziie.printer.attendence_machine.TimecheUnderContraction.gettingsmodificationarray;

import android.util.Log;
import android.util.Pair;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class FirstTimeManagement {
    static TimeDataManagement timeDataManagement;
    static  TimecheUnderContraction timecheUnderContraction;
    public    Map<String, List<String>> managementTime(List<Map<String, List<String>>> groupsList,List<String> timelistfromuser){
        timeDataManagement=new TimeDataManagement();
        timecheUnderContraction=new TimecheUnderContraction();
        List<String> finaltimelist = new ArrayList<>();
        if (finaltimelist != null) {
            finaltimelist.clear();
        }
        Map<String, List<String>> timelistResult=new HashMap<>();
        if (timelistResult != null) {
            timelistResult.clear();
        }
        if(!groupsList.isEmpty())
        {
            Pair<Map<String, List<String>>, Map<String, List<String>>> resultTime = null;
            if (resultTime != null) {
                if (resultTime.first != null) {
                    resultTime.first.clear();
                }
                if (resultTime.second != null) {
                    resultTime.second.clear();
                }
                resultTime = null;
            }
             resultTime = timeDataManagement.createDateAndTimeGroup(groupsList);

             timelistResult = resultTime.second;
            List<Map<String, List<String>>> finaltimetList=new ArrayList<>();
            if (finaltimetList != null) {
                finaltimetList.clear();
            }
            gettingsmodificationarray.clear();;
            List<String>timerangelist=timeDataManagement.createrange(timelistfromuser);
            finaltimetList = timeDataManagement.convertMapToList(timelistResult);
            timelistResult=timeDataManagement.removenulldatafromtimelist(finaltimetList);
            timelistResult=timeDataManagement.sortByKey(timelistResult);
            //timelistResult=timecheUnderContraction.checkingwithhour(timelistResult);
            timelistResult=timecheUnderContraction.checkingAlignment(timelistResult);
            Log.e("checkingAlignment",""+timelistResult);
            timelistResult=timecheUnderContraction.CheckingTimeRange(timelistResult,timerangelist,timelistfromuser);

            Log.e("timelistResult",""+timelistResult);
        }
        return timelistResult;
    }
    public static Map<String, List<String>> removeValueFromMap(Map<String, List<String>> map, String valueToRemove) {
        if (map != null) {
            for (int i = 0; i < map.size(); i++) {
                List<String> valueList = map.get("" + i);
                if (valueList != null) {
                    valueList.removeIf(value -> value.equals(valueToRemove));
                }
            }
        }
        return map;
    }
    public  int countspecificnumber( List<String> finaltimelist){
        int count = 0;
        for(int i=0;i<finaltimelist.size();i++)
        {
            if(finaltimelist.get(i).contains("9999")){
                count++;
            }

        }
        return count;

    }
}
