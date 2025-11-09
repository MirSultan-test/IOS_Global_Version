import Foundation
import UIKit

class SharedPreferencesManager {


    static func saveTextToUserDefaults(preferencesName: String, text: String, key: String) {
        let defaults = UserDefaults.standard
        defaults.set(text, forKey: "\(preferencesName)_\(key)")
    }

    // Retrieve text from UserDefaults
    static func retrieveTextFromUserDefaults( preferencesName: String, key: String) -> String? {
        let defaults = UserDefaults.standard
        return defaults.string(forKey: "\(preferencesName)_\(key)")
    }

    // Save list to UserDefaults
    static func saveListToUserDefaults<T: Codable>(preferencesName: String, list: [T], key: String) {
        let defaults = UserDefaults.standard
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(list) {
            defaults.set(encoded, forKey: "\(preferencesName)_\(key)")
        }
    }

    // Retrieve list from UserDefaults
    static func retrieveListFromUserDefaults<T: Codable>(preferencesName: String, key: String, modelType: T.Type) -> [T]? {
        let defaults = UserDefaults.standard
        if let savedData = defaults.data(forKey: "\(preferencesName)_\(key)") {
            let decoder = JSONDecoder()
            return try? decoder.decode([T].self, from: savedData)
        }
        return nil
    }

    // Clear UserDefaults entry
    static func clearUserDefaults(context: UIViewController, preferencesName: String, key: String) {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: "\(preferencesName)_\(key)")
    }
}
