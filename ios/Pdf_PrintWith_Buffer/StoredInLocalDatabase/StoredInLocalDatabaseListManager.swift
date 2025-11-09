import Foundation

class StoredInLocalDatabaseListManager {
    private let userDefaultsKey = "StoredInLocalDatabaseModelList"
    
    // Function to retrieve the current list, returning default value if the stored data is empty
    func getPreviousDataList() -> [StoredInLocalDatabaseModel] {
        let decoder = JSONDecoder()
        
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let decodedList = try? decoder.decode([StoredInLocalDatabaseModel].self, from: data) {
            return decodedList
        }
        
        // Return default value if no stored data
        return [
            StoredInLocalDatabaseModel(
                BLE_name: "Default",
                maxHeight: 9999,
                maxWidth: 9999,
                command: "DefaultCommand",
                sliderImageMark: "DefaultMark"
            )
        ]
    }

    // Function to add a new item to the list if its BLE_name is not already present
    func addData(_ newData: StoredInLocalDatabaseModel) {
        var currentList = getPreviousDataList()
        
        // Check if an entry with the same BLE_name already exists
        if !currentList.contains(where: { $0.BLE_name == newData.BLE_name }) {
            currentList.append(newData)  // Add new data if no match found
            saveDataList(currentList)   // Save updated list to UserDefaults
        } else {
            print("Entry with BLE_name '\(newData.BLE_name)' already exists. Skipping addition.")
        }
    }
    
    // Private helper function to save the list to UserDefaults
    private func saveDataList(_ list: [StoredInLocalDatabaseModel]) {
        let encoder = JSONEncoder()
        
        if let encodedData = try? encoder.encode(list) {
            UserDefaults.standard.set(encodedData, forKey: userDefaultsKey)
        }
    }
    func searchByBLEName(_ BLE_name: String) -> StoredInLocalDatabaseModel {
           let currentList = getPreviousDataList()
           
           if let foundItem = currentList.first(where: { $0.BLE_name == BLE_name }) {
               return foundItem
           }
           
           // Return default value if not found
           return StoredInLocalDatabaseModel(
               BLE_name: "NotFound",
               maxHeight: 9999,
               maxWidth: 9999,
               command: "NotFound",
               sliderImageMark: "NotFound"
           )
       }
}
