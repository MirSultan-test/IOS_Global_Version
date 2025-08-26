//
//  BluetoothDatabaseSave.swift
//  Runner
//
//  Created by Tht on 1/20/24.
//

import Foundation
//
//  BluetoothDatabaseSave.swift
//  Runner
//
//  Created by sang on 13/11/23.
//

import Foundation
import Foundation
import SQLite3

import Foundation
import SQLite3

class BluetoothDatabaseNameManager {
    var db: OpaquePointer?
    let bluetoothName: String
    
    init(bluetoothName: String) {
        self.bluetoothName = bluetoothName
        if let documentDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
            let databaseURL = documentDirectory.appendingPathComponent("bluetoothNamedatabase.db")
            
            if sqlite3_open(databaseURL.path, &db) == SQLITE_OK {
               // print("Successfully opened connection to database.")
                createTable()
            } else {
               // print("Unable to open database.")
            }
        }
    }
    
    deinit {
        sqlite3_close(db)
    }

     func createTable() {
        let createTableSQL = """
            CREATE TABLE IF NOT EXISTS PrintData (
                SerialNumber TEXT PRIMARY KEY,
                PrintCopy TEXT,
                PrintDensity REAL,
                PrintSpeed REAL
            );
        """

        if sqlite3_exec(db, createTableSQL, nil, nil, nil) == SQLITE_OK {
            //print("Table created successfully.")
        } else {
            let errorMessage = String(cString: sqlite3_errmsg(db))
          //  print("Error creating table: \(errorMessage)")
        }
    }
    func fetchPrintData() -> [(serialNumber: String, printCopy: String, printDensity: Double, printSpeed: Double)] {
            var result: [(serialNumber: String, printCopy: String, printDensity: Double, printSpeed: Double)] = []
            let selectSQL = "SELECT SerialNumber, PrintCopy, PrintDensity, PrintSpeed FROM PrintData;"
            var statement: OpaquePointer?

            guard sqlite3_prepare_v2(db, selectSQL, -1, &statement, nil) == SQLITE_OK else {
                let errorMessage = String(cString: sqlite3_errmsg(db))
                //print("Error preparing select statement: \(errorMessage)")
                return result
            }

            defer {
                sqlite3_finalize(statement)
            }

            while sqlite3_step(statement) == SQLITE_ROW {
                let serialNumber = String(cString: sqlite3_column_text(statement, 0))
                let printCopy = String(cString: sqlite3_column_text(statement, 1))
                let printDensity = Double(sqlite3_column_double(statement, 2))
                let printSpeed = Double(sqlite3_column_double(statement, 3))

                result.append((serialNumber, printCopy, printDensity, printSpeed))
            }

            return result
        }
    func insertPrintData(serialNumber: String, printCopy: String, printDensity: Double, printSpeed: Double) -> Bool {
            let insertSQL = "INSERT INTO PrintData (SerialNumber, PrintCopy, PrintDensity, PrintSpeed) VALUES (?, ?, ?, ?);"
            var statement: OpaquePointer?

            guard sqlite3_prepare_v2(db, insertSQL, -1, &statement, nil) == SQLITE_OK else {
                let errorMessage = String(cString: sqlite3_errmsg(db))
               // print("Error preparing insert statement: \(errorMessage)")
                return false
            }

            defer {
                sqlite3_finalize(statement)
            }

            sqlite3_bind_text(statement, 1, serialNumber, -1, nil)
            sqlite3_bind_text(statement, 2, printCopy, -1, nil)
            sqlite3_bind_double(statement, 3, printDensity)
            sqlite3_bind_double(statement, 4, printSpeed)

            if sqlite3_step(statement) == SQLITE_DONE {
              //  print("Data inserted successfully.")
                return true
            } else {
                let errorMessage = String(cString: sqlite3_errmsg(db))
              //  print("Error inserting data: \(errorMessage)")
                return false
            }
        }
    
    func updatePrintData(serialNumber: String, printCopy: String, printDensity: Double, printSpeed: Double) -> Bool {
            let updateSQL = "UPDATE PrintData SET PrintCopy = ?, PrintDensity = ?, PrintSpeed = ? WHERE SerialNumber = ?;"
            var statement: OpaquePointer?

            guard sqlite3_prepare_v2(db, updateSQL, -1, &statement, nil) == SQLITE_OK else {
                let errorMessage = String(cString: sqlite3_errmsg(db))
               // print("Error preparing update statement: \(errorMessage)")
                return false
            }

            defer {
                sqlite3_finalize(statement)
            }

            sqlite3_bind_text(statement, 1, printCopy, -1, nil)
            sqlite3_bind_double(statement, 2, printDensity)
            sqlite3_bind_double(statement, 3, printSpeed)
            sqlite3_bind_text(statement, 4, serialNumber, -1, nil)

            if sqlite3_step(statement) == SQLITE_DONE {
              //  print("Data updated successfully.")
                return true
            } else {
                let errorMessage = String(cString: sqlite3_errmsg(db))
               // print("Error updating data: \(errorMessage)")
                return false
            }
        }
    }
func retrievePreviousData(key: String) -> String? {
    let defaults = UserDefaults.standard
    return defaults.string(forKey: key)
}

func savePreviousData(copy: String,density: String,speed: String, key: String) {
    let defaults = UserDefaults.standard
    defaults.set(copy, forKey: key)
    defaults.set(density, forKey: key)
    defaults.set(speed, forKey: key)
    // Synchronize to persist the data immediately (optional, as it's automatically done periodically)
    defaults.synchronize()
}

func saveTextToUserDefaults(text: String, key: String) {
    let defaults = UserDefaults.standard
    defaults.set(text, forKey: key)
    // Synchronize to persist the data immediately (optional, as it's automatically done periodically)
    defaults.synchronize()
}

// Retrieve a text from UserDefaults
func retrieveTextFromUserDefaults(key: String) -> String? {
    let defaults = UserDefaults.standard
    return defaults.string(forKey: key)
}

func deleteKeyFromUserDefaults(key : String) {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: key)
        defaults.synchronize()  // Optional: Ensure immediate persistence (usually not needed)
        
        print("Key '\(key)' has been deleted from UserDefaults.")
    }
