package com.grozziie.printer.attendence_machine;

import android.util.Log;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

public class CheckinTwoRationmanagement {
    static  Datamanagement datamanagement;
    static FirstTimeManagement firstTimeManagement;
    static SecondDateManagement secondDateManagement;
    static MargedateAndTime margedateAndTime;
    public      List<String> checkingxandy( List<Map<String, List<String>>> groupsList,List<String>ylist,List<String> usergivendtaa){
        datamanagement=new Datamanagement();
        firstTimeManagement=new FirstTimeManagement();
        secondDateManagement=new SecondDateManagement();
        margedateAndTime=new MargedateAndTime();
        List<String> finalResultFromSDK=new ArrayList<>();
        if(finalResultFromSDK!=null)
        {
            finalResultFromSDK.clear();
        }

        groupsList=datamanagement.datamanagementfromrationxandy(groupsList,ylist);
        groupsList = removeDuplicates(groupsList);


        if(!groupsList.isEmpty())
        {
            Map<String, List<String>> finaltimelist=new HashMap<>();
            if(finaltimelist!=null)
            {
                finaltimelist.clear();
            }
            Log.e("checkingxandy",""+groupsList);
            finaltimelist = firstTimeManagement.managementTime(groupsList,usergivendtaa);
            Map<String, List<String>> datelist=new HashMap<>();
            if(datelist!=null)
            {
                datelist.clear();
            }
            datelist =    secondDateManagement.managementdate(groupsList,usergivendtaa);
            Log.e("datelist",""+datelist);

            if(finaltimelist.size()==datelist.size())
            {
                Map<String, List<String>> mergedMap = mergeMaps(finaltimelist, datelist);
                finalResultFromSDK   = Dateconverttolist(mergedMap);
                int detector = firstTimeManagement.countspecificnumber(finalResultFromSDK);
                if(detector<2000)
                {
                    finalResultFromSDK=finalResultFromSDK;
                    finalResultFromSDK   = margedateAndTime.determinepercentages(finalResultFromSDK);
                }
                else{
                    finalResultFromSDK.clear();
                    finalResultFromSDK.add("Please take image again");
                }


                Log.e("mergedMap",""+mergedMap);
            }
            else{
                finalResultFromSDK.clear();
                finalResultFromSDK.add("Please take image again");
            }


            //int detector = firstTimeManagement.countspecificnumber(finaltimelist);
            // Log.e("detector",""+detector);




          /*
            List<String> datelist=new ArrayList<>();
            if(datelist!=null)
            {
                datelist.clear();
            }
      datelist =    secondDateManagement.managementdate(groupsList,usergivendtaa);

         finalResultFromSDK=   margedateAndTime.dateandtimemarge(finaltimelist,datelist);
           */


        }

        return finalResultFromSDK;
    }
    public    List<String> Dateconverttolist( Map<String, List<String>> datelistResult)
    {
        List<String> flattenedList = new ArrayList<>();
        if(datelistResult!=null)
        {
            for(int i=0;i<datelistResult.size();i++)
            {

                List<String> list=datelistResult.get(""+i);
                flattenedList.addAll(list);

            }
        }

        return  flattenedList;
    }
    public Map<String, List<String>> mergeMaps(Map<String, List<String>> finaltimelist, Map<String, List<String>> datelist) {
        Map<String, List<String>> mergedMap = new HashMap<>();
        List<String> keys = new ArrayList<>(finaltimelist.keySet());
        for (int i = 0; i < keys.size(); i++) {
            String key = keys.get(i);
            List<String> dateList = datelist.get(key);
            List<String> timeList = finaltimelist.get(key);

            List<String> mergedList = new ArrayList<>();
            int maxSize = Math.min(dateList.size(), timeList.size());
            for (int j = 0; j < maxSize; j++) {
                String mergedValue = dateList.get(j) + "" + timeList.get(j);
                mergedList.add(mergedValue);
            }

            mergedMap.put(key, mergedList);
        }

        return mergedMap;
    }


    public static List<Map<String, List<String>>> removeDuplicates(List<Map<String, List<String>>> groupsList) {
        List<Map<String, List<String>>> resultList = new ArrayList<>();

        for (int i = 0; i < groupsList.size(); i++) {
            Map<String, List<String>> currentMap = groupsList.get(i);
            Map<String, List<String>> resultMap = new HashMap<>();

            for (String key : currentMap.keySet()) {
                List<String> list = currentMap.get(key);
                Set<String> seen = new HashSet<>();
                List<String> newList = new ArrayList<>();

                for (String s : list) {
                    if (seen.add(s)) {
                        newList.add(s);
                    }
                }
                resultMap.put(key, newList);
            }

            resultList.add(resultMap);
        }

        return resultList;
    }
}
