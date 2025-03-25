//
//  DataManagement.swift
//  Runner
//
//  Created by sang on 10/9/24.
//

import Foundation
//
//  DataManagement .swift
//  AttendencePartSDK
//
//  Created by sang on 1/9/24.
//

import Foundation
import Foundation
public class DataManagement {
    func extractTimeSequence(from input: String, using sequence: [[String]]) -> [String] {
        let pattern = #"(\d{2,4}:\d{2})(?:\((\d+)\))?"#
        let regex = try! NSRegularExpression(pattern: pattern)
        let nsRange = NSRange(input.startIndex..<input.endIndex, in: input)
        let matches = regex.matches(in: input, range: nsRange)
        let flatSequence = sequence.flatMap { $0 }
        var result: [String] = []
        var sequenceIndex = 0
        for match in matches {
            if let timeRange = Range(match.range(at: 1), in: input),
               let numberRange = Range(match.range(at: 2), in: input) {
                let time = String(input[timeRange])
                let number = String(input[numberRange])
                if sequenceIndex < flatSequence.count && number == flatSequence[sequenceIndex] {
                    result.append(time)
                    sequenceIndex += 1
                }
            }
        }
        
        return result
    }
    
    func sortDictionaryByKeys(dictionary: [String: [String]]) -> [(key: String, value: [String])] {
        let sortedDictionary = dictionary.sorted {
            guard let firstKey = Int($0.key), let secondKey = Int($1.key) else {
                return false
            }
            return firstKey < secondKey
        }
        return sortedDictionary
    }
    static func createMapUsingSize(_ integerList: [Int], detector: Int) -> [String: [String]] {
        var xListMap: [String: [String]] = [:]
        var index = 0
        var i = 0
        while i < integerList.count {
            var currentGroup: [String] = []
            var currentValue = integerList[i]
            currentGroup.append(String(currentValue))
            while i + 1 < integerList.count && abs(integerList[i + 1] - currentValue) < detector {
                i += 1
                currentValue = integerList[i]
                currentGroup.append(String(currentValue))
            }
            xListMap[String(index)] = currentGroup
            index += 1
            i += 1
        }
        return xListMap
    }
    static func createMapUsingSize11(_ integerList: [Int], detector: Int) -> [String: [String]] {
        var xListMap: [String: [String]] = [:]
        var index = 0
        var i = 0
        
        while i < integerList.count {
            var currentGroup: [String] = []
            let startValue = integerList[i]
            currentGroup.append(String(startValue))
            
            // Group consecutive values within the detector range
            while i + 1 < integerList.count && abs(integerList[i + 1] - startValue) <= detector {
                i += 1
                currentGroup.append(String(integerList[i]))
            }
            
            xListMap[String(index)] = currentGroup
            index += 1
            i += 1
        }
        
        return xListMap
    }
    func createSubArrayGroups(from dataArray: [String], differenceThreshold: Int) -> [[String]] {
        var groupedArray = [[String]]()
        var currentGroup = [String]()
        for (index, element) in dataArray.enumerated() {
            if currentGroup.isEmpty {
                currentGroup.append(element)
            } else {
                if let lastElement = currentGroup.last,
                   let currentElementInt = Int(element),
                   let lastElementInt = Int(lastElement),
                   abs(currentElementInt - lastElementInt) <  differenceThreshold {
                    currentGroup.append(element)
                } else {
                    groupedArray.append(currentGroup)
                    currentGroup = [element]
                }
            }
            if index == dataArray.count - 1 {
                groupedArray.append(currentGroup)
            }
        }
        return groupedArray
    }
    func workingOnebyoneArray(groupedData: [[String]], cordinatedarray: [String], dataarray: [String]) -> [String] {
        var result: [String] = []
        var add_element:String  = " "
        
        for group in groupedData {
            add_element = " "
            for element in group {
                if let index = cordinatedarray.firstIndex(of: element) {
                   if index < dataarray.count {
                       let value = dataarray[index]
                       add_element = add_element + " " + value
                       
                   }
                }
            }
            result.append(add_element)
        }
        
        return result
    }
    func createArrayOfArrays(_ inputArray: [String]) -> [[String]] {
        var result: [[String]] = []
       
        for line in inputArray {
            let trimmedLine = line.trimmingCharacters(in: .whitespaces)
            result.append([trimmedLine])
        }
        return result
    }
    func splitArrayElements(_ datamanagementTaskList: [[String]]) -> [[String]] {
        var result: [[String]] = []
        
        for array in datamanagementTaskList {
            var splitArray: [String] = []
            
            for element in array {
                let splitElements = element.split(separator: " ").map(String.init)
                splitArray.append(contentsOf: splitElements)
            }
            
            result.append(splitArray)
        }
        
        return result
    }
    func formatTimeLists(_ timeLists: [[String]]) -> [[String]] {
        var formattedLists: [[String]] = []
        
        for sublist in timeLists {
            var formattedSublist: [String] = []
            
            for time in sublist {
                let parts = time.split(separator: ":").map(String.init)
                let hours = parts[0]
                var minutes = parts.count > 1 ? parts[1] : "00" // Default to "00" if minutes are not present
                
                // Ensure minutes are always two digits
                if minutes.count < 2 {
                    minutes = String(format: "%02d", Int(minutes) ?? 0) // Pad minutes to two digits
                }
                
                formattedSublist.append("\(hours):\(minutes)")
            }
            
            formattedLists.append(formattedSublist)
        }
        
        return formattedLists
    }
    func extractFirstTwoDigits(from timeArrays: [[String]]) -> [String] {
        var firstTwoDigitsList: [String] = []

        for timeArray in timeArrays {
           
            for time in timeArray {
          
                if timeArray.count > 1 {
                    if time.count >= 2 {
                        let index = time.startIndex
                        let firstTwoDigits = String(time[index..<time.index(index, offsetBy: 2)])
                        firstTwoDigitsList.append(firstTwoDigits)
                    }
                }
                else {
                    for i in 0..<6 {
                        let index = time.startIndex
                        let firstTwoDigits = String(time[index..<time.index(index, offsetBy: 2)])
                        firstTwoDigitsList.append(firstTwoDigits)
                    }
                   
                  
                }
                
            }
        }
        print("ULima \(firstTwoDigitsList)")
        return firstTwoDigitsList
    }
    func determineCount(datelistResult: [String]) -> Int {
        var countZeroTo15 = 0
        var count15To31 = 0
        var detector = 0

        for kk in datelistResult {
            var kkModified = kk
            if kk.count > 2 {
                kkModified = String(kk.prefix(2))
            }
            if !kkModified.isEmpty {
                if let number = Int(kkModified) {
                    if number > 15 {
                        count15To31 += 1
                    } else {
                        countZeroTo15 += 1
                    }
                }
            }
        }

        if countZeroTo15 > count15To31 {
            detector = 1
        } else {
            detector = 16
        }

        return detector
    }
    func elementsRepeatingMoreThanThreeTimes(from list: [String]) -> [String] {
        var elementCount: [String: Int] = [:] // Dictionary to hold the count of each element
        var result: [String] = [] // Array to hold the elements that repeat more than 3 times

        // Count occurrences of each element
        for element in list {
            elementCount[element, default: 0] += 1
        }

        // Check which elements repeat more than 3 times and add them to the result list
        for (element, count) in elementCount {
            if count > 2 {
                result.append(element)
            }
        }

        return result.sorted()
    }
    func repeatElements(_ optionalArray: [String]?, times: Int) -> [String] {
        // If the array is not nil, repeat each element; otherwise return an empty array
        if let unwrappedArray = optionalArray {
            return unwrappedArray.flatMap { Array(repeating: $0, count: times) }
        } else {
            return []
        }
    }
    func convertTimeArraysToFormatted(timeArrays: [[String]]) -> [[String]] {
        var formattedTimeArrays: [[String]] = []
        
        for timeArray in timeArrays {
            var formattedTimes: [String] = []
            for time in timeArray {
                // Extract the hour and minute parts
                let hours = time.prefix(4).suffix(2)
                let minutes = time.suffix(2)           
                formattedTimes.append("\(hours):\(minutes)")
            }
            // Append the formatted times for this array to the formattedTimeArrays
            formattedTimeArrays.append(formattedTimes)
        }
        
        return formattedTimeArrays
    }
    func createRange(userdataGiven: [String]) -> [String] {
        var createRangeList: [String] = []

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "HH:mm"

        for i in 0..<userdataGiven.count - 1 {
            do {
                if let time1 = dateFormatter.date(from: userdataGiven[i]),
                   let time2 = dateFormatter.date(from: userdataGiven[i + 1]) {
                    let time1Millis = time1.timeIntervalSince1970 * 1000
                    let time2Millis = time2.timeIntervalSince1970 * 1000
                    let midpointMillis = time1Millis + (time2Millis - time1Millis) / 2
                    createRangeList.append(String(midpointMillis))
                }
            } catch {
                print("Error parsing dates: \(error)")
            }
        }

        createRangeList = convertLongListToTimeList(timeInMillisList: createRangeList)
        return createRangeList
    }
    func convertLongListToTimeList(timeInMillisList: [String]) -> [String] {
        var formattedTimeList: [String] = []

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "HH:mm"

        for timeInMillis in timeInMillisList {
            if let millis = Double(timeInMillis) {
                let date = Date(timeIntervalSince1970: millis / 1000)
                let formattedTime = dateFormatter.string(from: date)
                formattedTimeList.append(formattedTime)
            }
        }

        return formattedTimeList
    }
    func checkingTimeRange(timelistResult: [[String]], rangelist: [String]) -> [[String]] {
        var timelistrroup: [[String]] = []
        
        for (i, datevalueList) in timelistResult.enumerated() {
            var datevalueList = datevalueList
           
            if datevalueList.count > 6 {
                        datevalueList = makesix(listtarget: datevalueList)
                    }
            datevalueList = Array(Set(datevalueList)).sorted()
            print("datevalueList \(datevalueList)")
            let hourRange = ["07", "12", "12", "17", "17", "20"]
            var (hours, minutes) = splitTimes(datevalueList)
            hours = adjustHours(hours, within: hourRange)
            datevalueList = combineHoursAndMinutes(hours: hours, minutes: minutes)
            
            let validTimes = getValidTimes(datevalueList: datevalueList, rangelist: rangelist)
            timelistrroup.append(validTimes)
        }
        return timelistrroup
    }
    func makesix(listtarget: [String]) -> [String] {
        var listupdate: [String] = []
        let size = 6
        var sortedList = Array(Set(listtarget)).sorted()
        print("makesix \(sortedList)")
        for i in 0..<size {
            let kkk = sortedList[i]
            if !kkk.isEmpty {
                listupdate.append(kkk)
            }
        }
        print("listupdate \(listupdate)")
        let hourRange = ["07", "12", "12", "17", "17", "20"]
        var (hours, minutes) = splitTimes(listupdate)
        hours = adjustHours(hours, within: hourRange)
        listupdate = combineHoursAndMinutes(hours: hours, minutes: minutes)
        return listupdate
    }
    func combineHoursAndMinutes(hours: [String], minutes: [String]) -> [String] {
        var combinedTimes: [String] = []
        let count = min(hours.count, minutes.count)
        for i in 0..<count {
            let minute = Int(minutes[i]) ?? 0
                   let adjustedMinute = minute > 59 ? "55" : String(format: "%02d", minute)
                   let time = "\(hours[i]):\(adjustedMinute)"
                   combinedTimes.append(time)
        }
        return combinedTimes
    }
    func adjustHours(_ hours: [String], within range: [String]) -> [String] {
        guard let minHour = range.first, let maxHour = range.last else {
            return hours
        }
        
        var adjustedHours: [String] = []
        
        for hour in hours {
            if hour < minHour {
                adjustedHours.append(minHour)
            } else if hour > maxHour {
                adjustedHours.append(maxHour)
            } else {
                adjustedHours.append(hour)
            }
        }
        
        return adjustedHours
    }
    func splitTimes(_ times: [String]) -> ([String], [String]) {
        var hours: [String] = []
        var minutes: [String] = []
        
        for time in times {
            let components = time.split(separator: ":")
            
            if components.count == 2 {
                hours.append(String(components[0]))
                minutes.append(String(components[1]))
            }
        }
        
        return (hours, minutes)
    }
    private func getValidTimes(datevalueList: [String]?, rangelist: [String]) -> [String] {
        var validTimes = Array(repeating: "9999", count: 6)
        
        if let datevalueList = datevalueList {
            let timePattern = "^\\d{2}:\\d{2}$"
            
            for k in 0..<datevalueList.count {
                var time = datevalueList[k]
               
                var second = ""
                
                let matches = time.range(of: timePattern, options: .regularExpression) != nil
                if matches {
                    if let range = time.range(of: "(B)") {
                        let parts = time[..<range.lowerBound].trimmingCharacters(in: .whitespaces)
                        time = String(parts)
                        second = "(B)"
                    } else {
                        time = time.trimmingCharacters(in: .whitespaces)
                        second = ""
                    }

                    
                    let index = checkingTimeration(rangelist: rangelist, targettime: time)
                
                    
                    if index != "000" {
                        if let mainindex = Int(index) {
                            if validTimes[mainindex] == "9999" {
                                validTimes[mainindex] = time + second
                            } else {
                            
                                if mainindex == 5 {
                                    validTimes[mainindex] = time + second
                                } else {
                                    validTimes[mainindex + 1] = time + second
                                }
                            }
                        }
                    }
                } else {
                    var k = k
                    if k >= 6 {
                        k = 5
                    }
                    if validTimes[k] == "9999" {
                        validTimes[k] = time + second
                    } else {
                        validTimes[k] = time + second
                    }
                }
            }
        }
        return validTimes
    }
    func checkingTimeration(rangelist: [String], targettime: String) -> String {
        var index = "000"
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "HH:mm"
        
        do {
            guard let inputDate = dateFormatter.date(from: targettime),
                  let time1 = dateFormatter.date(from: rangelist[0]),
                  let time2 = dateFormatter.date(from: rangelist[1]),
                  let time3 = dateFormatter.date(from: rangelist[2]),
                  let time4 = dateFormatter.date(from: rangelist[3]),
                  let time5 = dateFormatter.date(from: rangelist[4]),
                  let time00 = dateFormatter.date(from: "07:00"),
                  let time06 = dateFormatter.date(from: "21:00") else {
                return index
            }
            
            if inputDate >= time00 && inputDate < time1 {
                index = "0"
            } else if inputDate >= time1 && inputDate < time2 {
                index = "1"
            } else if inputDate >= time2 && inputDate < time3 {
                index = "2"
            } else if inputDate >= time3 && inputDate < time4 {
                index = "3"
            } else if inputDate >= time4 && inputDate < time5 {
                index = "4"
            } else if inputDate >= time5 && inputDate < time06 {
                index = "5"
            }
            
        } catch {
            print("Error parsing dates: \(error)")
        }
        
        return index
    }
}
