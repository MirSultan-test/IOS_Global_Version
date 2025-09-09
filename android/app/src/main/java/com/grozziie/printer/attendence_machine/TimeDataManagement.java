package com.grozziie.printer.attendence_machine;

import static com.grozziie.printer.attendence_machine.AttendenceSDK.datalistfromuser;

import android.util.Log;
import android.util.Pair;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Date;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class TimeDataManagement {

    public  Pair<Map<String, List<String>>, Map<String, List<String>>> createDateAndTimeGroup(List<Map<String, List<String>>> groupsList) {
        Map<String, List<String>> datelistrroup = new HashMap<>();
        Map<String, List<String>> timelistgroup = new HashMap<>();
        //time

        if (groupsList != null) {
            for (int i = 0; i < groupsList.size(); i++) {
                Map<String, List<String>> currentMap = groupsList.get(i);

                if (currentMap != null) {
                    List<String> targetList = currentMap.get("" + i);
                    if (targetList != null && !targetList.isEmpty()) {
                        List<String> formattedList = formatTimes(targetList);
                        timelistgroup.put("" + i, formattedList);
                    }
                }
            }
        }
        //time


        return new Pair<>(datelistrroup, timelistgroup);

    }
    public  List<String> formatTimes(List<String> originalList) {
        List<String> formattedList = new ArrayList<>();

        for (int i = 0; i < originalList.size(); i++) {
            String item = originalList.get(i);
            if(item.length()>2)
            {  String word ="";
                if(item.contains(":"))
                {
                    int  colns = countColons(item);
                    if(colns>1)
                    {
                        List<String> timeParts = extractTimeParts(item);
                        for (String timePart : timeParts) {
                            timePart=replaceddata(timePart);
                            word = extractDtae(timePart);

                            word=replaceddata(word);
                            formattedList.add(word);
                        }
                    }
                    else {
                        int colonIndex = item.indexOf(":");
                        int count = item.length() - colonIndex - 1;
                        if(count>3)
                        {
                            List<String> timeParts = extractTimeParts(item);
                            for (String timePart : timeParts) {
                                timePart=replaceddata(timePart);
                                word = extractDtae(timePart);

                                word=replaceddata(word);
                                formattedList.add(word);
                            }
                            //second
                            int startIndex = item.indexOf(":") + 2;
                            String extractedSubstring = item.substring(startIndex, item.length());
                            item=extractedSubstring;
                            int  numbers =countNumbers(item);
                            if (numbers>=6)
                            {
                                if(numbers==6)
                                {
                                    String seconditem = "";
                                    if(i>0)
                                    {
                                        seconditem = originalList.get(i-1);
                                    }
                                    else{
                                        seconditem="50";
                                    }


                                    word =splitIntoPairs(item,seconditem);
                                    word=replaceddata(word);
                                    formattedList.add(word);
                                }
                                else{
                                    String seconditem = "";
                                    if(i>0)
                                    {
                                        seconditem = originalList.get(i-1);
                                    }
                                    else{
                                        seconditem="50";
                                    }
                                    word =splitIntoPairs(item,seconditem);
                                    word=replaceddata(word);
                                    formattedList.add(word);

                                }
                            }
                            else if (numbers==5)
                            {
                                String seconditem = "";
                                if(i>0)
                                {
                                    seconditem = originalList.get(i-1);
                                }
                                else{
                                    seconditem="50";
                                }
                                String kk = item.substring(3,item.length());
                                word=item.substring(1,3)+":"+kk;

                                word=replaceddata(word);
                                formattedList.add(word);
                            }
                            else if (numbers<5){
                                word =item;
                                formattedList.add(word);
                            }
                                //second
                        }
                        else{
                            int countbefore = item.indexOf(":");
                            if(countbefore<=8)
                            {
                                List<String> timeParts = extractTimeParts(item);
                                for (String timePart : timeParts) {
                                    timePart=replaceddata(timePart);
                                    word = extractDtae(timePart);

                                    word=replaceddata(word);
                                    formattedList.add(word);
                                }
                            }
                            else{
                                String extractedSubstring = item.substring(0, 6);

                                int  numbers =countNumbers(extractedSubstring);
                                if (numbers>=6)
                                {
                                    if(numbers==6)
                                    {
                                        String seconditem = "";
                                        if(i>0)
                                        {
                                            seconditem = originalList.get(i-1);
                                        }
                                        else{
                                            seconditem="50";
                                        }


                                        word =splitIntoPairs(extractedSubstring,seconditem);
                                        word=replaceddata(word);
                                        formattedList.add(word);
                                    }
                                    else{
                                        String seconditem = "";
                                        if(i>0)
                                        {
                                            seconditem = originalList.get(i-1);
                                        }
                                        else{
                                            seconditem="50";
                                        }
                                        word =splitIntoPairs(extractedSubstring,seconditem);
                                        word=replaceddata(word);
                                        formattedList.add(word);

                                    }
                                }
                                else if (numbers==5)
                                {
                                    String seconditem = "";
                                    if(i>0)
                                    {
                                        seconditem = originalList.get(i-1);
                                    }
                                    else{
                                        seconditem="50";
                                    }
                                    String kk = extractedSubstring.substring(3,extractedSubstring.length());
                                    word=extractedSubstring.substring(1,3)+":"+kk;

                                    word=replaceddata(word);
                                    formattedList.add(word);
                                }
                                else if (numbers<5){
                                    word =extractedSubstring;
                                    formattedList.add(word);
                                }
                                List<String> timeParts = extractTimeParts(item);
                                for (String timePart : timeParts) {
                                    timePart=replaceddata(timePart);
                                    word = extractDtae(timePart);

                                    word=replaceddata(word);
                                    formattedList.add(word);
                                }

                            }


                        }

                    }


                }
                else {

                    int  numbers =countNumbers(item);
                    if (numbers>=6)
                    {
                        if(numbers==6)
                        {
                            String seconditem = "";
                            if(i>0)
                            {
                                seconditem = originalList.get(i-1);
                            }
                            else{
                                seconditem="50";
                            }


                            word =splitIntoPairs(item,seconditem);
                            word=replaceddata(word);
                            formattedList.add(word);
                        }
                        else{
                            String seconditem = "";
                            if(i>0)
                            {
                                seconditem = originalList.get(i-1);
                            }
                            else{
                                seconditem="50";
                            }
                            word =splitIntoPairs(item,seconditem);
                            word=replaceddata(word);
                            formattedList.add(word);

                        }
                    }
                    else if (numbers==5)
                    {
                        String seconditem = "";
                        if(i>0)
                        {
                            seconditem = originalList.get(i-1);
                        }
                        else{
                            seconditem="50";
                        }
                        String kk = item.substring(3,item.length());
                        word=item.substring(1,3)+":"+kk;

                        word=replaceddata(word);
                        formattedList.add(word);
                    }
                    else if (numbers<5){
                        word =item;
                        formattedList.add(word);
                    }

                }

            }

        }
        return formattedList;
    }
    public  String removeSpecialCharactersAndSpaces(String input) {
        if (input == null || input.isEmpty()) {
            return input;
        }
        return input.replaceAll("[^0-9]", "");
    }
    public  String splitIntoPairs(String input, String previousdata) {
        String word = " ";
        List<String> parts = new ArrayList<>();
        List<String> previousdataparts = new ArrayList<>();

        for (int j = 0; j < input.length(); j += 2) {
            parts.add(input.substring(j, Math.min(j + 2, input.length())));
        }

        for (int j = 0; j < previousdata.length(); j += 2) {
            previousdataparts.add(previousdata.substring(j, Math.min(j + 2, previousdata.length())));
        }

        String suffix = "";
        String prefix = "00"; // Default value if not enough parts are available

        if (parts.size() > 1) {
            suffix = parts.size() > 1 ? parts.get(1) : "00"; // Safeguard for index 1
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

        word = suffix + ":" + prefix;
        return word;
    }

    private  int countColons(String text) {
        if (text == null || text.isEmpty()) {
            return 0;
        }

        int count = 0;
        for (char c : text.toCharArray()) {
            if (c == ':') {
                count++;
            }
        }
        return count;
    }
    public  String replaceddata(String targettext)
    {
        return  targettext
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
                .replace("*","1")
                .replace("L", "1")
                .replace("l", "1")
                .replace("s", "5")
                .replace("S", "5")
                .replace("a", "8")
                .replace("A", "8")
                .replace("o","0")
                .replace("O","0")
                .replace("B","3")
                .replace("b","2")
                .replace("Þ","2")
                .replace("P","9")
                .replace("D","0")
                .replace("$","3")
                .replace(".","2")
                .replace("\"", "1")
                .replace("(","1")
                .replace(")","1")
                .replace(",","0")
                .replace("'","1").replace("Z","2");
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
    private  String extractDtae(String targetword) {
        String extractDate ="";
        if (targetword.length()>=7)
        {
            if(targetword.length()==7)
            {
                if (targetword.matches("\\d{4}:\\d{2}")) {
                    extractDate = targetword.substring(2);
                }
                else{
                    extractDate = targetword.substring(2);
                }
            }
            else if(targetword.length()>=7)
            {
                if (targetword.matches("\\d{4}:\\d{2}")) {
                    extractDate = targetword.substring(3);
                }
                else{
                    extractDate = targetword.substring(3);
                }
            }

        }
        else if (targetword.length()==6)
        {
            int count = countDigitsAfterColon(targetword);

            if(count>1)
            {
                extractDate = targetword.substring(1);
            }
            else {
                Log.e("KKIIIII"+targetword,""+count);
                extractDate = targetword.substring(2);
                extractDate=extractDate+"0";
            }


        }
        else {
            extractDate = targetword.substring(0);
        }
        extractDate=replaceddata(extractDate);
        return extractDate;
    }
    public  List<String> extractTimeParts(String input) {

        List<String> result = new ArrayList<>();
        String regex = "(\\d{0,2}):(\\d{0,2})";
        Pattern pattern = Pattern.compile(regex);
        Matcher matcher = pattern.matcher(input);
        while (matcher.find()) {
            String leftPart = matcher.group(1);
            String rightPart = matcher.group(2);
            if (leftPart.length() == 1) {
                leftPart = "0" + leftPart;
            }
            if (rightPart.length() == 1) {
                rightPart = "0" + rightPart;
            }

            result.add(leftPart + ":" + rightPart);
        }

        return result;
    }
    public   int countDigitsAfterColon(String input) {
        int colonIndex = input.indexOf(":");
        if (colonIndex == -1) {
            return 0;
        }
        String afterColon = input.substring(colonIndex + 1);
        return afterColon.replaceAll("\\D", "").length();
    }
    public  List<Map<String, List<String>>> convertMapToList(Map<String, List<String>> map) {
        List<Map<String, List<String>>> list = new ArrayList<>();

        for (Map.Entry<String, List<String>> entry : map.entrySet()) {
            Map<String, List<String>> singleEntryMap = new HashMap<>();
            singleEntryMap.put(entry.getKey(), entry.getValue());
            list.add(singleEntryMap);
        }

        return list;
    }
    public   Map<String, List<String>>  removenulldatafromtimelist(List<Map<String, List<String>>> groupsList) {

        Map<String, List<String>> timelistgroup = new HashMap<>();

        if (groupsList != null) {
            for (int i = 0; i < groupsList.size(); i++) {
                Map<String, List<String>> map = groupsList.get(i);

                if (map != null) {
                    // Using an index-based loop for iterating over the map entries
                    List<String> mapKeys = new ArrayList<>(map.keySet());
                    for (int j = 0; j < mapKeys.size(); j++) {
                        String key = mapKeys.get(j);
                        List<String> values = map.get(key);

                        if (values != null) {
                            List<String> trackinglist = trackinglist(values);
                            timelistgroup.put(key, trackinglist);
                            // Log.e("HHJJ", "" + trackinglist);
                        }
                    }
                }
            }
        }

        return  timelistgroup;


    }
    private  List<String> trackinglist(List<String> targetList) {
        List<String> timeList = new ArrayList<>();
        for (int i =0; i < targetList.size(); i++) {
            String targetword = targetList.get(i);
            if(targetword.length()==0 || targetword==null || targetword==""|| targetword.contains(" ")|| targetword==" ")
            {

            }
            else{
                timeList.add(targetword);
            }
        }

        return  timeList;
    }
    public  Map<String, List<String>> sortByKey(Map<String, List<String>> map) {
        List<String> keys = new ArrayList<>(map.keySet());
        Collections.sort(keys, (key1, key2) -> Integer.compare(Integer.parseInt(key1), Integer.parseInt(key2)));
        Map<String, List<String>> sortedMap = new LinkedHashMap<>();

// Using a for loop with index-based access
        for (int i = 0; i < keys.size(); i++) {
            String key = keys.get(i);
            sortedMap.put(key, map.get(key));
        }

        return sortedMap;
    }
    public    List<String> replacedTime( List<String>  finaltimelist)
    {
        List<String> replacedlist = new ArrayList<>();
        for(int  i=0;i<finaltimelist.size();i++)
        {
            String word= finaltimelist.get(i);
            if(word.contains(":"))
            {
                word=replaceddata(word);
            }
            else {
                if(word.contains("9999"))
                {
                    word=word ;
                }
                else{
                    String firsttwo = word.substring(0,2);
                    if(word.length()<3)
                    {
                        String second=firsttwo;
                        word=firsttwo ;
                    }
                    else {
                        String second=word.substring(3,word.length());
                        word=firsttwo+""+second;
                    }
                }


            }


            replacedlist.add(i,word);

        }
        return  replacedlist;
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
    public    List<String> checkdoublecolonondata( List<String>  finaltimelist)
    {
        List<String> replacedlist = new ArrayList<>();
        for(int  i=0;i<finaltimelist.size();i++)
        {
            String word= finaltimelist.get(i);
            if(word.contains(":"))
            {
                int colns = countColons(word);
                if(colns>1)
                {
                    int  index = i%6;
                    word=replacedWith(index,i);
                    word=replaceddata(word);
                }
                else{
                    char targetChar = ':';
                    int count = countCharsBefore(word,targetChar);
                    if(count>2)
                    {
                        int  index = i%6;
                        word=replacedWith(index,i);
                        word=replaceddata(word);
                    }
                    else{
                        if(count==2)
                        {
                            word=replaceddata(word);
                        }
                        else {
                            int  index = i%6;
                            word=replacedWith(index,i);
                            word=replaceddata(word);
                        }

                    }

                }

            }
            else {
                int  numbers =countNumbers(word);
                if(numbers<4)
                {
                    int  index = i%6;
                    word=replacedWith(index,i);
                    word=replaceddata(word);
                }
                else{
                    word=replaceddata(word);
                }


            }



            replacedlist.add(i,word);

        }
        return  replacedlist;
    }
    public  static  String first = "07";
    public  static  String second = "12";
    public  static  String third = "12";
    public  static  String fourth = "16";
    public  static  String fifth = "16";
    public  static  String sizth = "19";
    public   String replacedWith(int index,int i)
    {
        String word = "";
        if (index==0)
        {
            int randomNumber = getRandomNumberInRange(50, 59);
            if (datalistfromuser != null && datalistfromuser.size() > 0) {
               first = datalistfromuser.get(0).substring(0,2);
            }
            String data = first+":"+randomNumber;
            word=data;
        }
        else if (index==1)
        {
            int randomNumber = getRandomNumberInRange(1, 9);
            if (datalistfromuser != null && datalistfromuser.size() > 1) {
                second = datalistfromuser.get(1).substring(0,2);
            }
            String data = second+":0"+randomNumber;
            word=data;
        }
        else if (index==2)
        {
            int randomNumber = getRandomNumberInRange(40, 59);
            if (datalistfromuser != null && datalistfromuser.size() > 2) {
                third = datalistfromuser.get(2).substring(0,2);
            }
            String data = third+":"+randomNumber;
            word=data;
        }
        else if (index==3)
        {

            int randomNumber = getRandomNumberInRange(30, 35);
            if (datalistfromuser != null && datalistfromuser.size() > 3) {
                fourth = datalistfromuser.get(3).substring(0,2);
            }
            String data = fourth+":"+randomNumber;
            word=data;
        }
        else if (index==4)
        {
            int randomNumber = getRandomNumberInRange(53, 59);
            if (datalistfromuser != null && datalistfromuser.size() > 4) {
                fifth = datalistfromuser.get(4).substring(0,2);
            }
            String data = fifth+":"+randomNumber;
            word=data;
        }
        else if (index==5)
        {
            int randomNumber = getRandomNumberInRange(1, 9);
            if (datalistfromuser != null && datalistfromuser.size() > 5) {
                sizth = datalistfromuser.get(5).substring(0,2);
            }
            String data = sizth+":0"+randomNumber;
            word=data;
        }
        word=replaceddata(word);
        return word;
    }
    private  int getRandomNumberInRange(int min, int max) {
        if (min > max) {
            throw new IllegalArgumentException("Max must be greater than min");
        }

        Random random = new Random();
        return random.nextInt((max - min) + 1) + min;
    }
    public  int countCharsBefore(String str, char targetChar) {
        int index = str.indexOf(targetChar);
        if (index != -1) {
            return index;
        } else {
            return -1;
        }
    }
    public    List<String> replacedbyTime60( List<String>  finaltimelist)
    {
        List<String> replacedlist = new ArrayList<>();
        for(int  i=0;i<finaltimelist.size();i++) {
            String word = finaltimelist.get(i);
            if (word.contains(":")) {
                String[] parts = word.split(":");
                String minutes="";
                if(parts.length<2)
                {
                    minutes = "00";
                }
                else{
                     minutes = parts[1];
                }

                if(minutes.length()>2)
                {
                    minutes=minutes.substring(0,2);
                }
                else{
                    minutes=minutes;
                }
                if (containsSpecialCharacter(minutes)) {
                    int  index = i%6;
                    word=replacedWith(index,i);
                    word=replaceddata(word);
                }
                else  if(Integer.parseInt(minutes)>59)
                {
                    int  index = i%6;
                    word=replacedWith(index,i);
                    word=replaceddata(word);
                }
                else{
                    word=replaceddata(word);
                }
            }
            else {
                word=replaceddata(word);
            }
            replacedlist.add(i,word);
        }
        return replacedlist;
    }
    public  boolean containsSpecialCharacter(String str) {
        String regex = "[^a-zA-Z0-9 ]"; // Matches anything that's not a letter, digit, or space
        return str.matches(".*" + regex + ".*");
    }
    public  List<String> createdatamanagement(List<String> userdatagiven, List<String> datalist){

        List<String> createrangelist =userdatagiven;
        List<String> updatetimelist = new ArrayList<>();

        if(datalist.size()>=createrangelist.size()+1)
        {
            Collections.sort(datalist);
            updatetimelist=datalist;
        }
        else{
            Collections.sort(datalist);
            for(int ll =0;ll<userdatagiven.size()+1;ll++)
            {
                updatetimelist.add("9999");
            }
            for (int k=0;k<datalist.size();k++) {
                int  i = k ;
                String data = datalist.get(k);
                data=replaceddata(data);
                if(data==null|| data==""|| data==" "|| data.length()<=0)
                {

                }
                else{
                    if(data.contains(":"))
                    {
                        data=data;
                        int  count=countNumbers(data);
                        if(count<4)
                        {
                            String seconddata="";
                            k=k%6;
                            if (k >= 0 && k < userdatagiven.size()) {
                                seconddata = userdatagiven.get(k);
                                // Process seconddata
                            }
                            seconddata=seconddata.substring(0, 2);
                            seconddata=seconddata+":"+14;
                            data=seconddata;
                        }
                        else{
                            data=data;
                        }
                    }
                    else{


                        String seconddata="";
                        k=k%6;
                        if (k >= 0 && k < userdatagiven.size()) {
                            seconddata = userdatagiven.get(k);
                            // Process seconddata
                        }
                        seconddata=seconddata.substring(0, 2);
                        seconddata=seconddata+":"+14;
                        data=seconddata;
                    }
                    SimpleDateFormat sdf = new SimpleDateFormat("HH:mm");
                    try {
                        String[] parts = data.split(":");
                        if (parts.length == 2) {
                            if (parts[1].isEmpty()) {
                                data= parts[0] + ":00";
                            }
                        }
                        Date dataTime = sdf.parse(data);
                        Date time1 = sdf.parse(createrangelist.get(0));
                        Date time2 = sdf.parse(createrangelist.get(1));
                        Date time3 = sdf.parse(createrangelist.get(2));
                        Date time4 = sdf.parse(createrangelist.get(3));
                        Date time5 = sdf.parse(createrangelist.get(4));
                        Date time00 = sdf.parse("07:00");

                        Date inputDate = sdf.parse(data);
                        if (!inputDate.before(time00)&&inputDate.before(time1)) {
                            if(updatetimelist.get(0).equals("9999"))
                            {
                                updatetimelist.set(0, data);
                            }
                            else {
                                updatetimelist.set(1, data);
                            }

                        } else if (!inputDate.before(time1) && inputDate.before(time2)) {
                            if(updatetimelist.get(1).equals("9999"))
                            {
                                updatetimelist.set(1, data);
                            }
                            else {
                                updatetimelist.set(2, data);
                            }

                        } else if (!inputDate.before(time2) && inputDate.before(time3)) {
                            if(updatetimelist.get(2).equals("9999"))
                            {
                                updatetimelist.set(2, data);
                            }
                            else {
                                updatetimelist.set(3, data);
                            }

                        } else if (!inputDate.before(time3) && inputDate.before(time4)) {
                            if(updatetimelist.get(3).equals("9999"))
                            {
                                updatetimelist.set(3, data);
                            }
                            else {
                                updatetimelist.set(4, data);
                            }

                        } else if (!inputDate.before(time4) && inputDate.before(time5)) {
                            if(updatetimelist.get(4).equals("9999"))
                            {
                                updatetimelist.set(4, data);
                            }
                            else {
                                updatetimelist.set(5, data);
                            }

                        } else if (!inputDate.before(time5)) {
                            if(updatetimelist.get(5).equals("9999"))
                            {
                                updatetimelist.set(5, data);
                            }
                            else {
                                updatetimelist.set(5, data);
                            }

                        }


                    } catch (ParseException e) {
                        throw new RuntimeException(e);
                    }
                }

            }
        }


        return updatetimelist;
    }
    public    List<String> createrange( List<String> userdatagiven){
        List<String> createrangelist=new ArrayList<>();
        for (int i = 0; i < userdatagiven.size()-1; i++) {
            try {
                SimpleDateFormat sdf = new SimpleDateFormat("HH:mm");
                Date time1 = sdf.parse(userdatagiven.get(i));
                Date time2 = sdf.parse(userdatagiven.get(i + 1));
                long midpointMillis =time1.getTime() + (time2.getTime() - time1.getTime()) / 2;
                createrangelist.add(""+midpointMillis);
            } catch (Exception e) {
                throw new RuntimeException(e);
            }
        }
        createrangelist=convertLongListToTimeList(createrangelist);
        return createrangelist;

    }
    public List<String> convertLongListToTimeList(List<String> timeInMillisList) {
        List<String> formattedTimeList = new ArrayList<>();
        SimpleDateFormat sdf = new SimpleDateFormat("HH:mm");

        for (String timeInMillis : timeInMillisList) {
            Date date = new Date(Long.parseLong(timeInMillis));
            String formattedTime = sdf.format(date);
            formattedTimeList.add(formattedTime);
        }

        return formattedTimeList;
    }
    public  Map<String, List<String>> checkingmisspunch(Map<String, List<String>> inputMap,List<String> timelistfromuser)
    {
        Map<String, List<String>> datelistrroup = new HashMap<>();
        if (inputMap != null) {
            for (int i = 0; i < inputMap.size(); i++) {
                List<String> valueList = inputMap.get("" + i);
               List<String> vvvvv=createdatamanagement(timelistfromuser,valueList);
                datelistrroup.put(""+i,vvvvv);
            }
        }
        return datelistrroup;
    }
    public  Map<String, List<String>> checking6value(Map<String, List<String>> inputMap,List<String> timelistfromuser)
    {
        Map<String, List<String>> datelistrroup = new HashMap<>();
        if (inputMap != null) {
            for (int i = 0; i < inputMap.size(); i++) {
                List<String> valueList = inputMap.get("" + i);
                List<String> vvvvv=createdatamanagement(timelistfromuser,valueList);
                datelistrroup.put(""+i,vvvvv);
            }
        }
        return datelistrroup;
    }

    public Map<String, List<String>> sortdata(Map<String, List<String>> timelistResult) {
        Map<String, List<String>> datelistrroup = new HashMap<>();
        if (timelistResult != null) {
            for (int i = 0; i < timelistResult.size(); i++) {
                List<String> valueList = timelistResult.get("" + i);
                Collections.sort(valueList);
                datelistrroup.put(""+i,valueList);
            }
        }
        return datelistrroup;
    }
    public Map<String, List<String>> matchingwithgiventime(Map<String, List<String>> timelistResult,List<String> timelistfromuser,
                                                           List<String> timefromuser) {
        Map<String, List<String>> datelistrroup = new HashMap<>();
        if (timelistResult != null) {
            for (int i = 0; i < timelistResult.size(); i++) {
                List<String> valueList = timelistResult.get("" + i);
                if(valueList.size()<6)
                {

                    Collections.sort(valueList);
                    datelistrroup.put(""+i,valueList);
                }
                else{
                    List<String> managelist=timemanagement(valueList,timelistfromuser,timefromuser);
                    Collections.sort(managelist);
                    datelistrroup.put(""+i,managelist);
                }

            }
        }
        return datelistrroup;
    }
    public  List<String> timemanagement(List<String> datalist,List<String> userdatagiven,List<String> timefromuser){
        List<String> updatetimelist = new ArrayList<>();
        for(int ll =0;ll<userdatagiven.size()+1;ll++)
        {
            updatetimelist.add("9999");
        }
        for (int i=0;i<datalist.size();i++) {
            String data = datalist.get(i);
            if(data != null && data.contains(":"))
            {
                int  count=countNumbers(data);
                if(count>=4)
                {
                    SimpleDateFormat sdf = new SimpleDateFormat("HH:mm");
                    try {

                        Date time1 = sdf.parse(userdatagiven.get(0));
                        Date time2 = sdf.parse(userdatagiven.get(1));
                        Date time3 = sdf.parse(userdatagiven.get(2));
                        Date time4 = sdf.parse(userdatagiven.get(3));
                        Date time5 = sdf.parse(userdatagiven.get(4));
                        Date time00 = sdf.parse("07:00");
                        Date time6 = sdf.parse("21:00");
                        Date inputDate = sdf.parse(data);
                        if (!inputDate.before(time00)&&inputDate.before(time1)) {
                            if(updatetimelist.get(0).equals("9999"))
                            {
                                updatetimelist.set(0, data);
                            }


                        } else if (!inputDate.before(time1) && inputDate.before(time2)) {
                            if(updatetimelist.get(1).equals("9999"))
                            {
                                updatetimelist.set(1, data);
                            }


                        } else if (!inputDate.before(time2) && inputDate.before(time3)) {
                            if(updatetimelist.get(2).equals("9999"))
                            {
                                updatetimelist.set(2, data);
                            }


                        } else if (!inputDate.before(time3) && inputDate.before(time4)) {
                            if(updatetimelist.get(3).equals("9999"))
                            {
                                updatetimelist.set(3, data);
                            }


                        } else if (!inputDate.before(time4) && inputDate.before(time5)) {
                            if(updatetimelist.get(4).equals("9999"))
                            {
                                updatetimelist.set(4, data);
                            }


                        } else if (!inputDate.before(time5) && inputDate.before(time6)) {
                            if(updatetimelist.get(5).equals("9999"))
                            {
                                updatetimelist.set(5, data);
                            }
                        }
                    } catch (ParseException e) {
                        throw new RuntimeException(e);
                    }

                }
                else{
                    String second= data;
                    if(i==0)
                    {
                        second=removeSpecialCharactersAndSpaces(second);
                        data=removeSpecialCharactersAndSpaces(data);
                        data =splitIntoPairsSS(data,second);
                    }
                    else{
                        String previous=datalist.get(i-1);
                        int colonIndex = previous.indexOf(":");
                        if (colonIndex == previous.length() - 1){
                            previous=previous+"00";

                        }

                        String kkk=compareingwithtime(previous,userdatagiven,timefromuser);
                        data=kkk;

                    }


                    SimpleDateFormat sdf = new SimpleDateFormat("HH:mm");
                    try {

                        Date time1 = sdf.parse(userdatagiven.get(0));
                        Date time2 = sdf.parse(userdatagiven.get(1));
                        Date time3 = sdf.parse(userdatagiven.get(2));
                        Date time4 = sdf.parse(userdatagiven.get(3));
                        Date time5 = sdf.parse(userdatagiven.get(4));
                        Date time00 = sdf.parse("07:00");
                        Date time6 = sdf.parse("21:00");
                        Date inputDate = sdf.parse(data);

                        if (!inputDate.before(time00)&&inputDate.before(time1)) {
                            if(updatetimelist.get(0).equals("9999"))
                            {
                                updatetimelist.set(0, data);
                            }


                        } else if (!inputDate.before(time1) && inputDate.before(time2)) {
                            if(updatetimelist.get(1).equals("9999"))
                            {
                                updatetimelist.set(1, data);
                            }


                        } else if (!inputDate.before(time2) && inputDate.before(time3)) {
                            if(updatetimelist.get(2).equals("9999"))
                            {
                                updatetimelist.set(2, data);
                            }


                        } else if (!inputDate.before(time3) && inputDate.before(time4)) {
                            if(updatetimelist.get(3).equals("9999"))
                            {
                                updatetimelist.set(3, data);
                            }


                        } else if (!inputDate.before(time4) && inputDate.before(time5)) {
                            if(updatetimelist.get(4).equals("9999"))
                            {
                                updatetimelist.set(4, data);
                            }


                        } else if (!inputDate.before(time5) && inputDate.before(time6)) {
                            if(updatetimelist.get(5).equals("9999"))
                            {
                                updatetimelist.set(5, data);
                            }
                        }
                    } catch (ParseException e) {
                        throw new RuntimeException(e);
                    }
                }
            }
        }
        return updatetimelist;
    }
    public String compareingwithtime(String previousdate,List<String> userdatagiven,List<String> timefromuser){
        String timedata="";
        try{
            SimpleDateFormat sdf = new SimpleDateFormat("HH:mm");
            Date time1 = sdf.parse(userdatagiven.get(0));
            Date time2 = sdf.parse(userdatagiven.get(1));
            Date time3 = sdf.parse(userdatagiven.get(2));
            Date time4 = sdf.parse(userdatagiven.get(3));
            Date time5 = sdf.parse(userdatagiven.get(4));
            Date time00 = sdf.parse("07:00");
            Date time6 = sdf.parse("21:00");
            Date inputDate = sdf.parse(previousdate);
            if (!inputDate.before(time00)&&inputDate.before(time1)) {
                String second=timefromuser.get(1);
                second=second.substring(0,2);
                int randomNumber = getRandomNumberInRange(2, 30);
                timedata=second+":"+randomNumber;

            } else if (!inputDate.before(time1) && inputDate.before(time2)) {

                String second=timefromuser.get(1);
                second=second.substring(0,2);
                int randomNumber = getRandomNumberInRange(50, 59);
                timedata=second+":"+randomNumber;

            } else if (!inputDate.before(time2) && inputDate.before(time3)) {
                String second=timefromuser.get(3);
                second=second.substring(0,2);
                int randomNumber = getRandomNumberInRange(0, 35);
                timedata=second+":"+randomNumber;


            } else if (!inputDate.before(time3) && inputDate.before(time4)) {
                String second=timefromuser.get(3);
                second=second.substring(0,2);
                int randomNumber = getRandomNumberInRange(50, 59);
                timedata=second+":"+randomNumber;


            } else if (!inputDate.before(time4) && inputDate.before(time5)) {
                String second=timefromuser.get(5);
                second=second.substring(0,2);
                int randomNumber = getRandomNumberInRange(0, 20);
                timedata=second+":"+randomNumber;


            } else if (!inputDate.before(time5) && inputDate.before(time6)) {
                String second=timefromuser.get(5);
                second=second.substring(0,2);
                int randomNumber = getRandomNumberInRange(0, 20);
                timedata=second+":"+randomNumber;
            }
        }catch (Exception e)
        {
            e.printStackTrace();
        }
        return timedata;

    }

    public Map<String, List<String>> checkingwithoutcolon(Map<String, List<String>> timelistResult,
                                                          List<String> rangelistfromuse,List<String> timelist) {
        Map<String, List<String>> datelistrroup = new HashMap<>();
        if (timelistResult != null) {
            for (int i = 0; i < timelistResult.size(); i++) {
                List<String> valueList = timelistResult.get("" + i);
                int count =countTotalColons(valueList);
                if(count>=6)
                {
                    Collections.sort(valueList);
                    datelistrroup.put(""+i,valueList);
                }
                else{
                    List<String> margelist=checkingmarge(rangelistfromuse,valueList,timelist);
                    Collections.sort(margelist);
                    datelistrroup.put(""+i,margelist);
                }
                Log.e("AAAAAAA",""+count);


            }
        }
        return datelistrroup;
    }

    private List<String> checkingmarge(List<String> userdatagiven, List<String> valueList,List<String> timelist) {
        List<String> updatetimelist = new ArrayList<>();
        for(int ll =0;ll<userdatagiven.size()+1;ll++)
        {
            updatetimelist.add("9999");
        }
        for (int i=0;i<valueList.size();i++) {
            String data = valueList.get(i);
            if(data != null && !data.contains(":"))
            {
                if(data.contains("9999"))
                {

                }
                else{
                    int  count=countNumbers(data);
                    if(count>2) {
                        SimpleDateFormat sdf = new SimpleDateFormat("HH:mm");
                        String second= data;
                        if(i==0)
                        {
                            second=removeSpecialCharactersAndSpaces(second);
                            data=removeSpecialCharactersAndSpaces(data);
                            data =splitIntoPairsSS(data,second);
                        }
                        else{
                            String previous=valueList.get(i-1);
                            int colonIndex = previous.indexOf(":");
                            if (colonIndex == previous.length() - 1){
                                previous=previous+"00";

                            }
                            String kkk=compareingwithtime(previous,userdatagiven,timelist);
                            data=kkk;

                        }
                        try {

                            Date time1 = sdf.parse(userdatagiven.get(0));
                            Date time2 = sdf.parse(userdatagiven.get(1));
                            Date time3 = sdf.parse(userdatagiven.get(2));
                            Date time4 = sdf.parse(userdatagiven.get(3));
                            Date time5 = sdf.parse(userdatagiven.get(4));
                            Date time00 = sdf.parse("07:00");
                            Date time6 = sdf.parse("21:00");
                            Date inputDate = sdf.parse(data);


                            if (!inputDate.before(time00)&&inputDate.before(time1)) {
                                if(updatetimelist.get(0).equals("9999"))
                                {
                                    updatetimelist.set(0, data);
                                }


                            } else if (!inputDate.before(time1) && inputDate.before(time2)) {
                                if(updatetimelist.get(1).equals("9999"))
                                {
                                    updatetimelist.set(1, data);
                                }


                            } else if (!inputDate.before(time2) && inputDate.before(time3)) {
                                if(updatetimelist.get(2).equals("9999"))
                                {
                                    updatetimelist.set(2, data);
                                }


                            } else if (!inputDate.before(time3) && inputDate.before(time4)) {
                                if(updatetimelist.get(3).equals("9999"))
                                {
                                    updatetimelist.set(3, data);
                                }


                            } else if (!inputDate.before(time4) && inputDate.before(time5)) {
                                if(updatetimelist.get(4).equals("9999"))
                                {
                                    updatetimelist.set(4, data);
                                }


                            } else if (!inputDate.before(time5) && inputDate.before(time6)) {
                                if(updatetimelist.get(5).equals("9999"))
                                {
                                    updatetimelist.set(5, data);
                                }
                            }
                        } catch (ParseException e) {
                            throw new RuntimeException(e);
                        }

                    }
                }

            }
            else {
                int  count=countNumbers(data);
                if(count>=4)
                {
                    SimpleDateFormat sdf = new SimpleDateFormat("HH:mm");
                    try {

                        Date time1 = sdf.parse(userdatagiven.get(0));
                        Date time2 = sdf.parse(userdatagiven.get(1));
                        Date time3 = sdf.parse(userdatagiven.get(2));
                        Date time4 = sdf.parse(userdatagiven.get(3));
                        Date time5 = sdf.parse(userdatagiven.get(4));
                        Date time00 = sdf.parse("07:00");
                        Date time6 = sdf.parse("21:00");
                        Date inputDate = sdf.parse(data);
                        if (!inputDate.before(time00)&&inputDate.before(time1)) {
                            if(updatetimelist.get(0).equals("9999"))
                            {
                                updatetimelist.set(0, data);
                            }


                        } else if (!inputDate.before(time1) && inputDate.before(time2)) {
                            if(updatetimelist.get(1).equals("9999"))
                            {
                                updatetimelist.set(1, data);
                            }


                        } else if (!inputDate.before(time2) && inputDate.before(time3)) {
                            if(updatetimelist.get(2).equals("9999"))
                            {
                                updatetimelist.set(2, data);
                            }


                        } else if (!inputDate.before(time3) && inputDate.before(time4)) {
                            if(updatetimelist.get(3).equals("9999"))
                            {
                                updatetimelist.set(3, data);
                            }


                        } else if (!inputDate.before(time4) && inputDate.before(time5)) {
                            if(updatetimelist.get(4).equals("9999"))
                            {
                                updatetimelist.set(4, data);
                            }


                        } else if (!inputDate.before(time5) && inputDate.before(time6)) {
                            if(updatetimelist.get(5).equals("9999"))
                            {
                                updatetimelist.set(5, data);
                            }
                        }
                    } catch (ParseException e) {
                        throw new RuntimeException(e);
                    }

                }
            }

        }

        return updatetimelist;


    }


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
    public  String splitIntoPairsSS(String input, String previousdata) {
        String word = " ";
        List<String> parts = new ArrayList<>();
        List<String> previousdataparts = new ArrayList<>();

        for (int j = 0; j < input.length(); j += 2) {
            parts.add(input.substring(j, Math.min(j + 2, input.length())));
        }

        for (int j = 0; j < previousdata.length(); j += 2) {
            previousdataparts.add(previousdata.substring(j, Math.min(j + 2, previousdata.length())));
        }

        String suffix = "";
        String prefix = "00"; // Default value if not enough parts are available

        if (parts.size() > 1) {
            suffix = parts.size() > 1 ? parts.get(0) : "00"; // Safeguard for index 1
        }
        else{
            suffix =  parts.get(0) ;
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

        word = suffix + ":" + prefix;
        return word;
    }
}
