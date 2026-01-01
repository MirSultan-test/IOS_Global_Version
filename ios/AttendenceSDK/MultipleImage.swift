//
//  MultipleImage.swift
//  Runner
//
//  Created by sang on 6/10/24.
//

import Foundation
import UIKit

class MultipleImage{
    func getMiddleValue(_ time1: String, _ time2: String, _ time3: String) -> String {
        let times = [time1, time2, time3].sorted()
        return times[1]
    }

    func isStringDigitsOnly(_ str: String) -> Bool {
        for ch in str {
            if ch < "0" || ch > "9" {
                return false
            }
        }
        return true
    }
    func mergeLists(list1: [String], list2: [String], list3: [String]) -> [String] {
        var result: [String] = []
        
        var list1 = list1
        var list2 = list2
        var list3 = list3

        let min_Min_1 = list1.first ?? "" // 0107:58
        let min_Max_1 = list1.last ?? ""  // 079999

        let min_Min_2 = list2.first ?? "" // 0207:58
        let min_Max_2 = list2.last ?? ""  // 059999

        let min_Min_3 = list3.first ?? "" // 0107:58
        let min_Max_3 = list3.last ?? ""  // 069999

        var get_Min_Index_1 = String(min_Min_1.prefix(2))
        var get_Min_Index_2 = String(min_Min_2.prefix(2))
        var get_Min_Index_3 = String(min_Min_3.prefix(2))
        print("KKKKKKKKKKKKKKKKKK")

        // 1
        if !isStringDigitsOnly(get_Min_Index_1) {
            get_Min_Index_1 = isStringDigitsOnly(get_Min_Index_2) ? get_Min_Index_2 : (isStringDigitsOnly(get_Min_Index_3) ? get_Min_Index_3 : "01")
        }
        
        // 2
        if !isStringDigitsOnly(get_Min_Index_2) {
            get_Min_Index_2 = isStringDigitsOnly(get_Min_Index_1) ? get_Min_Index_1 : (isStringDigitsOnly(get_Min_Index_3) ? get_Min_Index_3 : "01")
        }

        // 3
        if !isStringDigitsOnly(get_Min_Index_3) {
            get_Min_Index_3 = isStringDigitsOnly(get_Min_Index_1) ? get_Min_Index_1 : (isStringDigitsOnly(get_Min_Index_2) ? get_Min_Index_2 : "01")
        }

        let get_Min_int_1 = Int(get_Min_Index_1) ?? 1
        let get_Min_int_2 = Int(get_Min_Index_2) ?? 1
        let get_Min_int_3 = Int(get_Min_Index_3) ?? 1

        // Max values
        var get_Max_Index_1 = String(min_Max_1.prefix(2))
        var get_Max_Index_2 = String(min_Max_2.prefix(2))
        var get_Max_Index_3 = String(min_Max_3.prefix(2))

        if !isStringDigitsOnly(get_Max_Index_1) {
            get_Max_Index_1 = isStringDigitsOnly(get_Max_Index_2) ? get_Max_Index_2 : (isStringDigitsOnly(get_Max_Index_3) ? get_Max_Index_3 : "01")
        }

        if !isStringDigitsOnly(get_Max_Index_2) {
            get_Max_Index_2 = isStringDigitsOnly(get_Max_Index_1) ? get_Max_Index_1 : (isStringDigitsOnly(get_Max_Index_3) ? get_Max_Index_3 : "01")
        }

        if !isStringDigitsOnly(get_Max_Index_3) {
            get_Max_Index_3 = isStringDigitsOnly(get_Max_Index_1) ? get_Max_Index_1 : (isStringDigitsOnly(get_Max_Index_2) ? get_Max_Index_2 : "01")
        }

        let get_Max_int_1 = Int(get_Max_Index_1) ?? 1
        let get_Max_int_2 = Int(get_Max_Index_2) ?? 1
        let get_Max_int_3 = Int(get_Max_Index_3) ?? 1

        var get_Min_String = min(get_Min_int_1, get_Min_int_2, get_Min_int_3)
        var get_Max_String = max(get_Max_int_1, get_Max_int_2, get_Max_int_3)

        list1 = normalizeList(list1, min: get_Min_String, max: get_Max_String)
        list2 = normalizeList(list2, min: get_Min_String, max: get_Max_String)
        list3 = normalizeList(list3, min: get_Min_String, max: get_Max_String)

        let minSize = max(list1.count, max(list2.count, list3.count))

        for i in 0..<minSize {
            let time1 = (i < list1.count) ? list1[i].replacingOccurrences(of: "\\(.*?\\)", with: "", options: .regularExpression).trimmingCharacters(in: .whitespaces) : list1.last!.replacingOccurrences(of: "\\(.*?\\)", with: "", options: .regularExpression).trimmingCharacters(in: .whitespaces)
            let time2 = (i < list2.count) ? list2[i].replacingOccurrences(of: "\\(.*?\\)", with: "", options: .regularExpression).trimmingCharacters(in: .whitespaces) : list2.last!.replacingOccurrences(of: "\\(.*?\\)", with: "", options: .regularExpression).trimmingCharacters(in: .whitespaces)
            let time3 = (i < list3.count) ? list3[i].replacingOccurrences(of: "\\(.*?\\)", with: "", options: .regularExpression).trimmingCharacters(in: .whitespaces) : list3.last!.replacingOccurrences(of: "\\(.*?\\)", with: "", options: .regularExpression).trimmingCharacters(in: .whitespaces)

            if time1 == time2 && time2 == time3 {
                result.append("\(time1)(100%)")
            } else if time1 == time2 {
                result.append(time1.contains("8888") ? "\(time3)(80%)" : "\(time1)(80%)")
            } else if time2 == time3 {
                result.append(time2.contains("8888") ? "\(time1)(80%)" : "\(time2)(80%)")
            } else if time1 == time3 {
                result.append(time1.contains("8888") ? "\(time2)(80%)" : "\(time1)(80%)")
            } else {
                let kk = findStringWithout8888And9999(time1, time2, time3)
                result.append("\(kk!)(50%)")
            }
        }

        return result
    }
    func normalizeList(_ secondList: [String], min: Int, max: Int) -> [String] {
        var sectionMap = [String: [String]]()

        for entry in secondList {
            let section = String(entry.prefix(2))
            if sectionMap[section] != nil {
                sectionMap[section]?.append(entry)
            } else {
                sectionMap[section] = [entry]
            }
        }

        for i in min...max {
            let sectionKey = String(format: "%02d", i)
            var sectionData = sectionMap[sectionKey] ?? [String]()
            
            while sectionData.count < 6 {
                sectionData.append("\(sectionKey)8888(100%)")
            }
            
            sectionMap[sectionKey] = sectionData
        }

        var normalizedList = [String]()
        for i in min...max {
            let sectionKey = String(format: "%02d", i)
            if let section = sectionMap[sectionKey] {
                normalizedList.append(contentsOf: section)
            }
        }

        return normalizedList
    }
    func findStringWithout8888And9999(_ str1: String, _ str2: String, _ str3: String) -> String? {
        let strings = [str1, str2, str3]

        for s in strings {
            if !s.contains("8888") && !s.contains("9999") {
                return s
            }
        }

        return nil // Return nil if no string matches the criteria
    }

}
