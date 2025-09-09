package com.grozziie.printer.attendence_machine;

import android.util.Log;
import android.util.Pair;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class SecondDateManagement {
    static DateManagement dateManagement;
    public  static    Map<String, List<String>> managementdate(List<Map<String, List<String>>> groupsList,List<String> userdatagiven){
        List<String> datelist = new ArrayList<>();
        if(datelist!=null)
        {
            datelist.clear();
        }
        Map<String, List<String>> datelistResult=new HashMap<>();
        if(datelistResult!=null)
        {
            datelistResult.clear();
        }
        if(!groupsList.isEmpty())
        {
            dateManagement=new DateManagement();
            Pair<Map<String, List<String>>, Map<String, List<String>>> resultDate = null;
            if (resultDate != null) {
                if (resultDate.first != null) {
                    resultDate.first.clear();
                }
                if (resultDate.second != null) {
                    resultDate.second.clear();
                }
                resultDate = null;
            }

          resultDate= dateManagement.createDateAndTimeGroup(groupsList);

           datelistResult = resultDate.first;
           Log.e("datelistResult",""+datelistResult);


            /// 21 (0-21)
            //15(0-15)

            datelistResult=dateManagement.sortByKey(datelistResult);
            datelistResult=dateManagement.margeDateList(datelistResult);

            datelistResult=dateManagement.sortByKey(datelistResult);
            datelistResult=dateManagement.replacedAndMakeDateClear(datelistResult);
            datelistResult=dateManagement.sortByKey(datelistResult);

            List<String> flatteneddateList= new ArrayList<>();
            if(flatteneddateList!=null)
            {
                flatteneddateList.clear();
            }
             flatteneddateList   = dateManagement.Dateconverttolist(datelistResult);
            int detector =  dateManagement.determinecount(flatteneddateList);

            List<String> foundDatesList =dateManagement.gettingalldatesthatismatches(datelistResult,detector);//populateFlattenedDateList(flatteneddateList,detector);//


            datelistResult=dateManagement.replacedDate(datelistResult,detector,userdatagiven.size(),foundDatesList);
            datelistResult=dateManagement.sortByKey(datelistResult);
            Log.e("dateManagement",""+datelistResult);
           //datelist=dateManagement.Dateconverttolist(datelistResult);;

        }
        return datelistResult;

    }
    public  static  List<String> populateFlattenedDateList(List<String> numbers,int detector) {
        List<String> flatteneddateList = new ArrayList<>();
        int start = 1;
        int end= 15;
        if(detector>15)
        {
            start = 16;
            end=31;
        }

        for (int i = start; i <= end; i++) {
            String target = String.valueOf(i);
            if(i>9)
            {
                target=target;
            }
            else{
                target="0"+target;
            }
            String finalTarget = target;
            int  countkkk=countNumbers(finalTarget);
            if(countkkk>1)
            {
                if(Integer.parseInt(finalTarget)>end)
                {
                    long count = numbers.stream().filter(num -> num.equals(finalTarget)).count();
                    if (count >= 3) {
                        flatteneddateList.add(target);
                    }
                }
            }


        }
        return flatteneddateList;
    }
    private static int countNumbers(String text) {
        Pattern pattern = Pattern.compile("[0-9]");
        Matcher matcher = pattern.matcher(text);
        int count = 0;
        while (matcher.find()) {
            count++;
        }
        return count;
    }
    public static List<Integer> findMissingNumbers(List<String> determinelist) {
        Set<Integer> numberSet = new HashSet<>();
        for (String value : determinelist) {
            if (value != null && !value.isEmpty()) {
                int num = Integer.parseInt(value);
                numberSet.add(num);
            }
        }
        List<Integer> missingNumbers = new ArrayList<>();
        for (int i = 0; i <= 15; i++) {
            if (!numberSet.equals(i)) {
                missingNumbers.add(i);
            }
        }

        return missingNumbers;
    }
}
