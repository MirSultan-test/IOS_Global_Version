package com.grozziie.printer.attendence_machine;

import android.text.TextUtils;
import android.util.Log;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Collections;
import java.util.Date;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class TimecheUnderContraction {
    public  static  List<String> gettingsmodificationarray = new ArrayList<>();
    public Map<String, List<String>> checkingwithhour(Map<String, List<String>> timelistResult) {
        Map<String, List<String>> timelistrroup = new HashMap<>();
        if (timelistResult != null) {
            for (int i = 0; i < timelistResult.size(); i++) {
                List<String> datevalueList = timelistResult.get("" + i);
                if(datevalueList.isEmpty())
                {}
                else{
                    datevalueList=checkinghourdigit(datevalueList);
                    timelistrroup.put("" + i, datevalueList);
                }

            }
        }
        return timelistrroup;
    }
    public  List<String> checkinghourdigit(List<String> listtarget) {
        List<String> listupdate = new ArrayList<>();
        int size = 6;
        for (int i = 0; i < listtarget.size(); i++) {
            String kkk = listtarget.get(i);
            if(kkk.contains(":"))
            {
                String[] parts = kkk.split(":");
                String firstpart = parts[0];
                if(Integer.parseInt(firstpart)>24)
                {
                    String aaaa= firstpart.substring(1,2);
                    aaaa="1"+aaaa+":"+parts[1];
                    listupdate.add(aaaa);
                }
                else {
                    listupdate.add(kkk);
                }
            }
            else{
                listupdate.add(kkk);
            }
        }
        return listupdate;
    }
    public Map<String, List<String>> checkingAlignment(Map<String, List<String>> timelistResult) {


        Map<String, List<String>> timelistrroup = new HashMap<>();
        if (timelistResult != null) {
            for (int i = 0; i < timelistResult.size(); i++) {
                List<String> datevalueList = timelistResult.get("" + i);
                int countTotalColons=countTotalColons(datevalueList);
                int length=datevalueList.size();
                if (countTotalColons == length) {
                    Collections.sort(datevalueList);

                    datevalueList = validateAndReplaceDigits(datevalueList);
                    timelistrroup.put(""+i,datevalueList);
                }
                else{
                    Log.e("EEEEEE",""+datevalueList);
                    datevalueList = updateListWithColons(datevalueList);
                    Collections.sort(datevalueList);
                    datevalueList = validateAndReplaceDigits(datevalueList);
                    timelistrroup.put("" + i, datevalueList);
                }

            }

        }
        Log.e("gettingsmod",""+gettingsmodificationarray);
        Log.e("gettingsmod",""+gettingsmodificationarray.size());
        timelistrroup=sortByKey(timelistrroup);
        return timelistrroup;
    }
    public  List<String> makesix(List<String> listtarget)
    {
        List<String> listupdate=new ArrayList<>();
        int  size = 6 ;
        for(int  i=0;i<size;i++){
            String kkk = listtarget.get(i);
            if(!TextUtils.isEmpty(kkk))
            {
                listupdate.add(kkk);
            }

    }
        return listupdate;
    }
    public Map<String, List<String>> CheckingTimeRange(Map<String, List<String>> timelistResult,List<String> rangelist,List<String> timelistfromuser) {
        Map<String, List<String>> timelistrroup = new HashMap<>();
        if (timelistResult != null) {
            for (int i = 0; i < timelistResult.size(); i++) {
                List<String> datevalueList = timelistResult.get("" + i);
                Log.e("datevalueList: "+i,""+datevalueList);
                if(datevalueList.size()>6)
                {
                    datevalueList=makesix(datevalueList);
                }
                List<String> validTimes = getValidTimes(datevalueList,rangelist,timelistfromuser);

                if (!validTimes.isEmpty()) {

                    timelistrroup.put(""+i, validTimes);
                    Log.e("validTimes"+timelistResult.size(),""+timelistrroup);
                }
            }
            Log.e("timelistrroup",""+timelistrroup);
            timelistrroup=sortByKey(timelistrroup);

        }

        return timelistrroup;
    }
    private List<String> getValidTimes(List<String> datevalueList,List<String> rangelist,List<String> timelistfromuser) {
        List<String> validTimes = new ArrayList<>();
        for (int j = 0; j < 6; j++) {
            validTimes.add("9999");
        }
        if (datevalueList != null) {
            Pattern timePattern = Pattern.compile("^\\d{2}:\\d{2}$");
            for (int k=0;k<datevalueList.size();k++) {
                String time=datevalueList.get(k);
                Matcher matcher = timePattern.matcher(time);
                String  second = "";
                if (matcher.matches()) {
                    if (time.contains("(B)")) {
                        String[] parts = time.split("\\(B\\)");
                        time = parts[0].trim();
                       second = "(B)";
                    } else {
                        time = time.trim();
                        second = "";
                    }
                    String index=checkingTimeration(rangelist,time,timelistfromuser);

                    if(index.equals("000"))
                    {

                    }
                    else{
                        int mainindex=Integer.parseInt(index);
                        if(validTimes.get(mainindex).equals("9999"))
                        {
                            validTimes.set(mainindex, time+second);
                        }
                        else {
                            if(mainindex==5)
                            {
                                validTimes.set(mainindex, time+second);
                            }
                            else{
                                validTimes.set(mainindex+1, time+second);
                            }

                        }
                    }
                }
                else{
if(k>=6)
{
    k=5;
}
                    if(validTimes.get(k).equals("9999"))
                    {
                        validTimes.set(k, time+second);
                    }
                    else {
                        validTimes.set(k, time+second);
                    }
                }
            }
        }
        return validTimes;
    }

    public String checkingTimeration(List<String> rangelist,String targettime,List<String>timelistfromuser){
        String index="000";
        try{
            SimpleDateFormat sdf = new SimpleDateFormat("HH:mm");
            Date inputDate = sdf.parse(targettime);
            Date time1 = sdf.parse(rangelist.get(0));
            Date time2 = sdf.parse(rangelist.get(1));
            Date time3 = sdf.parse(rangelist.get(2));
            Date time4 = sdf.parse(rangelist.get(3));
            Date time5 = sdf.parse(rangelist.get(4));
            Date time00 = sdf.parse(timelistfromuser.get(0));
            //
            Calendar calendar = Calendar.getInstance();
            calendar.setTime(time00);
            calendar.add(Calendar.HOUR_OF_DAY, -1);
            time00 = calendar.getTime();

            //
            Date time06 = sdf.parse("21:00");
            if(timelistfromuser.size()>=6)
            {
                time06 = sdf.parse(timelistfromuser.get(5));
                calendar.setTime(time06);
                calendar.add(Calendar.HOUR_OF_DAY, 1);
                time06 = calendar.getTime();
            }
            else{
                time06 = sdf.parse("21:00");
            }


            if (!inputDate.before(time00)&&inputDate.before(time1)) {
                index="0";

            } else if (!inputDate.before(time1) && inputDate.before(time2)) {
                index="1";

            } else if (!inputDate.before(time2) && inputDate.before(time3)) {
                index="2";

            } else if (!inputDate.before(time3) && inputDate.before(time4)) {
                index="3";


            } else if (!inputDate.before(time4) && inputDate.before(time5)) {
                index="4";

            } else if (!inputDate.before(time5)&& inputDate.before(time06)) {
                index="5";

            }
        }catch (Exception e)
        {
            e.printStackTrace();
        }
        Log.e("time06","time06 : "+index);
        return index ;
    }
    public  String replaceddata(String data){
        return  data
                .replace("#","0")
                .replace("X",":")
                .replace("x",":")
                .replace("J","1")
                .replace("j","1")
                .replace("L", "1")
                .replace("l", "|")
                .replace("s", "5")
                .replace("S", "5")
                .replace("s", "5")
                .replace("a", "8")
                .replace("A", "8")
                .replace("o","0")
                .replace("O","0")
                .replace("B","8")
                .replace("b","2")
                .replace("Þ","2")
                .replace("P","9")
                .replace("D","0")
                .replace("$","3")
                .replace(".",":")
                .replace("H","4")
                .replace("\"", ":")
                .replace("*\"", " ")
                .replace("\'",":")
                .replace("("," ")
                .replace(")"," ")
                .replace("I","1").
                replace("T","1")
                .replace("Z","2").
                replace("z","2")
                .replace("|","")
                .replace("į","1")
                .replace("|","1")
                .replace("þ","1")
                .replace("?","2")
                .replace("%","3")
                .replace("p","2")
                .replace("h","1")
                .replace("I","1")
                .replace("İ","1")
                .replace("i","1")
                .replace("*",":")
                .replace("\\", " ")
                .replace("/", " ")
                .replace("g", "0")
                .replace("U"," ")
                .replace("::",":0")
                .replace("-",":")
                ;
    }
    public  Map<String, List<String>> sortByKey(Map<String, List<String>> map) {
        List<String> keys = new ArrayList<>(map.keySet());
        Collections.sort(keys, (key1, key2) -> Integer.compare(Integer.parseInt(key1), Integer.parseInt(key2)));
        Map<String, List<String>> sortedMap = new LinkedHashMap<>();
        for (int i = 0; i < keys.size(); i++) {
            String key = keys.get(i);
            sortedMap.put(key, map.get(key));
        }
        return sortedMap;
    }
    private  int countNumbers(String text) {
        Pattern pattern = Pattern.compile("[0-9]");
        Matcher matcher = pattern.matcher(text);
        int count = 0;
        while (matcher.find()) {
            count++;
        }
        return count;
    }
    private List<String> validateAndReplaceDigits(List<String> list) {
        for (int j = 0; j < list.size(); j++) {
            String value = list.get(j);
            Log.e("AAAAAA"+value,""+value);
            int  numbers =countNumbers(value);
            if (numbers<4) {
                gettingsmodificationarray.add("B");
                int  numbers222 =countNumbers(value);
                if(numbers222==3)
                {
                    if(value.contains(":"))
                    {
                        String[] parts = value.split(":");
                        if(parts[1].length()<2)
                        {
                            value=value+"0";
                            list.set(j, value);

                        }

                    }

                }
                else{
                    String getprevious= "";
                    if(j-1<0)
                    {
                        getprevious="07:58";
                    }
                    else{
                        getprevious=list.get(j-1);
                    }
                    if(getprevious.contains(":")){
                        int colonIndex = getprevious.indexOf(":");
                        if(colonIndex<2)
                        {
                            if(colonIndex==0)
                            {
                                getprevious="00"+getprevious;
                            }
                            else{
                                getprevious="0"+getprevious;
                            }
                        }
                        else{
                            getprevious=getprevious+"00";
                        }
                    }

                    getprevious=removeSpecialCharactersAndSpaces(getprevious);
                    value =splitIntoPairs(value,getprevious);
                    value =value;

                    list.set(j, value);
                }


            }
            else{
                gettingsmodificationarray.add("A");
            }
        }
        return list;
    }
    public  String splitIntoPairs(String input, String previousdata) {
        String word = " ";
        List<String> parts = new ArrayList<>();
        List<String> previousdataparts = new ArrayList<>();
        if (input.contains("(B)")) {
            String[] parts22 = input.split("\\(B\\)");
            input = parts22[0].trim();
        }
        if (previousdata.contains("(B)")) {
            String[] parts22 = previousdata.split("\\(B\\)");
            previousdata = parts22[0].trim();
        }
        for (int j = 0; j < input.length(); j += 2) {
            parts.add(input.substring(j, Math.min(j + 2, input.length())));
        }

        for (int j = 0; j < previousdata.length(); j += 2) {
            previousdataparts.add(previousdata.substring(j, Math.min(j + 2, previousdata.length())));
        }

        String suffix = "";
        String prefix = "00";

        if (parts.size() > 1) {
            suffix = parts.size() > 1 ? parts.get(1) : "00";
        }
        if (parts.size() > 2) {
            prefix = parts.get(2); // Safeguard for index 2
            if (previousdataparts.size() > 1) {
                String previousmin = previousdataparts.get(1);
                if (prefix.length() < 2) {
                    previousmin=removeSpecialCharactersAndSpaces(previousmin);
                    if (Integer.parseInt(previousmin) > 30) {
                        prefix = "5" + prefix;
                    } else {
                        prefix = "0" + prefix;
                    }
                }
            }
        }

        word = suffix + ":" + prefix + "(B)";
        return word;
    }
    public  String removeSpecialCharactersAndSpaces(String input) {
        if (input == null || input.isEmpty()) {
            return input;
        }
        return input.replaceAll("[^0-9]", "");
    }
    private List<String> updateListWithColons(List<String> list) {
        for (int j = 0; j < list.size(); j++) {
            String value = list.get(j);
            if (!value.contains(":")) {
                String getprevious= "";
                if(j-1<0)
                {
                    getprevious="07:58";
                }
                else{
                    getprevious=list.get(j-1);
                }
              // getprevious=list.get(j-1);
                if(getprevious.contains(":")){
                    int colonIndex = getprevious.indexOf(":");
                    if(colonIndex<2)
                    {
                        if(colonIndex==0)
                        {
                            getprevious="00"+getprevious;
                        }
                        else{
                            getprevious="0"+getprevious;
                        }
                    }
                    else{
                        getprevious=getprevious+"00";
                    }
                }
                getprevious=removeSpecialCharactersAndSpaces(getprevious);
                value =splitIntoPairs(value,getprevious);
                value=value;
                list.set(j, value);
            }
            else{

            }
        }
        return list; // Return the updated list
    }
    public void arif(){}

    public static int countTotalColons(List<String> valueList) {
        int totalColons = 0;
        for (String value : valueList) {
            totalColons += countColonskk(value);
        }
        return totalColons;
    }
    public static int countColonskk(String str) {
        int colonCount = 0;
        for (int j = 0; j < str.length(); j++) {
            if (str.charAt(j) == ':') {
                colonCount++;
            }
        }
        return colonCount;
    }
}
