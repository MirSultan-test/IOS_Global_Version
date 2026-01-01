//
//  APISettings.swift
//  Runner
//
//  Created by Tht on 5/5/24.
//

import Foundation
//
//  APISettings.swift
//  Runner
//
//  Created by sang on 5/5/24.
//

import Foundation
//
//  APIcallExtensions.swift
//  Runner
//
//  Created by sang on 12/2/24.
//

import Foundation
import UIKit
//PRO

extension LabelWithFullController{
//    func fetchModelInfo(blue_name: String?, completion: @escaping ([String: Any]?) -> Void) {
//        let apiURLString = "https://grozziieget.zjweiting.com:8033/tht/modelInfo/" + (blue_name ?? "")
//        guard let apiUrl = URL(string: apiURLString) else {
//            completion(nil)
//            return
//        }
//        let session = URLSession.shared
//        let task = session.dataTask(with: apiUrl) { (data, response, error) in
//            if let error = error {
//                completion(nil)
//                return
//            }
//            guard let data = data else {
//                completion(nil)
//                return
//            }
//            do {
//                let json = try JSONSerialization.jsonObject(with: data, options: [])
//                if let jsonArray = json as? [[String: Any]] {
//                    completion(jsonArray.first)
//                } else {
//                    completion(nil)
//                }
//            } catch let jsonError {
//                completion(nil)
//            }
//        }
//        task.resume()
//    }
    func fetchModelInfo(blue_name: String?, completion: @escaping ([String: Any]?) -> Void) {
        let apiURLString = "https://grozziieget.zjweiting.com:8033/tht/modelInfo/" + (blue_name ?? "")
        
        // 如果字符串转换为 URL 失败，则尝试读取本地
        guard let apiUrl = URL(string: apiURLString) else {
            if let storedData = UserDefaults.standard.data(forKey: "MyModelInfoKey"),
               let storedDict = try? JSONSerialization.jsonObject(with: storedData, options: []) as? [String: Any],
               !storedDict.isEmpty {
                completion(storedDict)
            } else {
                completion(nil)
            }
            return
        }

        let session = URLSession.shared
        let task = session.dataTask(with: apiUrl) { (data, response, error) in
            // 网络请求出错，回退本地
            if let _ = error {
                if let storedData = UserDefaults.standard.data(forKey: "MyModelInfoKey"),
                   let storedDict = try? JSONSerialization.jsonObject(with: storedData, options: []) as? [String: Any],
                   !storedDict.isEmpty {
                    completion(storedDict)
                } else {
                    completion(nil)
                }
                return
            }
            
            // data 为空，回退本地
            guard let data = data else {
                if let storedData = UserDefaults.standard.data(forKey: "MyModelInfoKey"),
                   let storedDict = try? JSONSerialization.jsonObject(with: storedData, options: []) as? [String: Any],
                   !storedDict.isEmpty {
                    completion(storedDict)
                } else {
                    completion(nil)
                }
                return
            }
            
            // JSON 解析
            do {
                let json = try JSONSerialization.jsonObject(with: data, options: [])
                
                if let jsonArray = json as? [[String: Any]],
                   let firstDict = jsonArray.first {
                    
                    // 拿到的字典非空则判定是否需要存储
                    if !firstDict.isEmpty {
                        // 先从本地取出旧数据
                        if let storedData = UserDefaults.standard.data(forKey: "MyModelInfoKey"),
                           let storedDict = try? JSONSerialization.jsonObject(with: storedData, options: []) as? [String: Any],
                           !storedDict.isEmpty {
                            // 已有本地数据，是否需要比较？可根据业务需求决定
                            // 如果你只想保证“本地有就不覆盖”，那下面这样即可：
                            print("本地已有非空数据，不再覆盖存储。")
                        } else {
                            // 本地没有或为空，则进行存储
                            let dataForStore = try JSONSerialization.data(withJSONObject: firstDict, options: [])
                            UserDefaults.standard.set(dataForStore, forKey: "MyModelInfoKey")
                        }
                        
                        // 无论是否存储，都把服务器返回的数据回调给外部使用
                        completion(firstDict)
                        
                    } else {
                        // firstDict 为空时回退本地
                        if let storedData = UserDefaults.standard.data(forKey: "MyModelInfoKey"),
                           let storedDict = try? JSONSerialization.jsonObject(with: storedData, options: []) as? [String: Any],
                           !storedDict.isEmpty {
                            completion(storedDict)
                        } else {
                            completion(nil)
                        }
                    }
                } else {
                    // 解析不出 [[String: Any]]，回退本地
                    if let storedData = UserDefaults.standard.data(forKey: "MyModelInfoKey"),
                       let storedDict = try? JSONSerialization.jsonObject(with: storedData, options: []) as? [String: Any],
                       !storedDict.isEmpty {
                        completion(storedDict)
                    } else {
                        completion(nil)
                    }
                }
            } catch {
                // 解析出错，回退本地
                if let storedData = UserDefaults.standard.data(forKey: "MyModelInfoKey"),
                   let storedDict = try? JSONSerialization.jsonObject(with: storedData, options: []) as? [String: Any],
                   !storedDict.isEmpty {
                    completion(storedDict)
                } else {
                    completion(nil)
                }
            }
        }
        task.resume()
    }

}
