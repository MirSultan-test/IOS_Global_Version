import Foundation
import UIKit

class ListOperation {

    var preferencesName: String
    var key: String

    init( preferencesName: String = "ModelInformation", key: String = "userdetailsKey") {
        self.preferencesName = preferencesName
        self.key = key
    }

    func getPreviousDataFromList() -> [CompanyProductModel]? {
        if let retrievedModelList = SharedPreferencesManager.retrieveListFromUserDefaults( preferencesName: preferencesName, key: key, modelType: CompanyProductModel.self) {
            let uniqueSet = Set(retrievedModelList)
            let uniqueList = Array(uniqueSet)
            return uniqueList
        } else {
            return nil
        }
    }

    func updateList(previousList: [CompanyProductModel]?, newList: [CompanyProductModel]) -> [CompanyProductModel] {
        var mergedMap: [String: CompanyProductModel] = [:]

        if let prevList = previousList {
            for item in prevList {
                mergedMap[item.time] = item
            }
        }
        
        for item in newList {
            mergedMap[item.time] = item
        }
        
        let mergedList = Array(mergedMap.values)
        SharedPreferencesManager.saveListToUserDefaults(preferencesName: preferencesName, list: mergedList, key: key)
        return mergedList
    }
}
