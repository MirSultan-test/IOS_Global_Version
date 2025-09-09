import Foundation

protocol FetchAllModelInfoCallback: AnyObject {
    func onModelInfoListFetched(modelNoList: [String], dotPrinterList: [String], defaultHeightList: [String])
}

class DotFetchAllModelInfoTask {
    weak var callback: FetchAllModelInfoCallback?
    init(callback: FetchAllModelInfoCallback?) {
        self.callback = callback
    }
//    func execute() {
//        let apiUrlString = "https://grozziieget.zjweiting.com:8033/tht/allWifiModelInfo"
//        guard let apiUrl = URL(string: apiUrlString) else {
//            print("Invalid URL string")
//            return
//        }
//        let task = URLSession.shared.dataTask(with: apiUrl) { [weak self] data, response, error in
//            guard let self = self else { return }
//            var modelNoList = [String]()
//            var dotPrinterList = [String]()
//            var defaultHeightList = [String]()
//            if let error = error {
//                print("Error fetching all model info: \(error.localizedDescription)")
//                return
//            }
//            guard let data = data else {
//                print("No data received")
//                return
//            }
//            do {
//                if let jsonArray = try JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]] {
//                    print("Total number of items: \(jsonArray.count)")
//                    for jsonObject in jsonArray {
//                        if let modelNo = jsonObject["modelNo"] as? String,
//                           let type = jsonObject["type"] as? String,
//                           type.lowercased() == "dot plus" {
//                            modelNoList.append(modelNo)
//                            if let defaultHeight = jsonObject["defaultHeight"] as? String {
//                                dotPrinterList.append(modelNo)
//                                defaultHeightList.append(defaultHeight)
//                            }
//                        }
//                    }
//                }
//                
//            } catch {
//                print("Error parsing JSON: \(error.localizedDescription)")
//            }
//            DispatchQueue.main.async {
//                self.callback?.onModelInfoListFetched(modelNoList: modelNoList, dotPrinterList: dotPrinterList, defaultHeightList: defaultHeightList)
//            }
//        }
//        
//        task.resume()
//    }
    
    func execute() {
        let apiUrlString = "https://grozziieget.zjweiting.com:8033/tht/allWifiModelInfo"
        guard let apiUrl = URL(string: apiUrlString) else {
            print("Invalid URL string")
            // 如果 URL 无效，可以尝试回退本地（下面写一个函数 loadFromLocal() 供演示）
            loadFromLocal()
            return
        }
        
        let task = URLSession.shared.dataTask(with: apiUrl) { [weak self] data, response, error in
            guard let self = self else { return }

            // 临时收集数据的三个数组
            var modelNoList = [String]()
            var dotPrinterList = [String]()
            var defaultHeightList = [String]()
            
            if let error = error {
                print("Error fetching all model info: \(error.localizedDescription)")
                // 回退到本地数据
                DispatchQueue.main.async {
                    self.loadFromLocal()
                }
                return
            }
            
            guard let data = data else {
                print("No data received")
                // 回退到本地数据
                DispatchQueue.main.async {
                    self.loadFromLocal()
                }
                return
            }
            
            do {
                if let jsonArray = try JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]] {
                    print("Total number of items: \(jsonArray.count)")
                    for jsonObject in jsonArray {
                        if let modelNo = jsonObject["modelNo"] as? String,
                           let type = jsonObject["type"] as? String,
                           type.lowercased() == "dot plus" {
                            
                            modelNoList.append(modelNo)
                            
                            // 如果有 defaultHeight，就顺带存入
                            if let defaultHeight = jsonObject["defaultHeight"] as? String {
                                dotPrinterList.append(modelNo)
                                defaultHeightList.append(defaultHeight)
                            }
                        }
                    }
                }
            } catch {
                print("Error parsing JSON: \(error.localizedDescription)")
                // 解析失败 => 回退本地
                DispatchQueue.main.async {
                    self.loadFromLocal()
                }
                return
            }

            // 在主线程里进行后续操作（更新UI或回调）
            DispatchQueue.main.async {
                
                // 1. 如果网络返回的 3 个数组都不为空，就判断本地是否已有数据，不覆盖就不写，覆盖就写
                //    这里演示“只要有新数据，就看本地是否有数据，没有再存储”逻辑
                if !modelNoList.isEmpty || !dotPrinterList.isEmpty || !defaultHeightList.isEmpty {
                    
                    // 从本地读取现有的值
                    let storedModelNoList = UserDefaults.standard.array(forKey: "DotModelNoListKey") as? [String] ?? []
                    let storedDotPrinterList = UserDefaults.standard.array(forKey: "DotPrinterListKey") as? [String] ?? []
                    let storedDefaultHeightList = UserDefaults.standard.array(forKey: "DotDefaultHeightListKey") as? [String] ?? []
                    
                    // 如果本地全部都为空，才写入（示例逻辑）
                    if storedModelNoList.isEmpty && storedDotPrinterList.isEmpty && storedDefaultHeightList.isEmpty {
                        // 分别存储
                        UserDefaults.standard.set(modelNoList, forKey: "DotModelNoListKey")
                        UserDefaults.standard.set(dotPrinterList, forKey: "DotPrinterListKey")
                        UserDefaults.standard.set(defaultHeightList, forKey: "DotDefaultHeightListKey")
                        print("本地为空，已存储新数据。")
                    } else {
                        // 如果本地不空，就打印一下，不做覆盖
                        print("本地已有数据，不覆盖存储。")
                    }
                    
                    // 无论存储与否，都把这三个数组回调给外部
                    self.callback?.onModelInfoListFetched(
                        modelNoList: modelNoList,
                        dotPrinterList: dotPrinterList,
                        defaultHeightList: defaultHeightList
                    )
                    
                } else {
                    // 2. 如果网络返回为空，就回退到本地
                    self.loadFromLocal()
                }
            }
        }
        
        task.resume()
    }
    func loadFromLocal() {
        // 从 UserDefaults 里分别取出 3 个数组
        let storedModelNoList = UserDefaults.standard.array(forKey: "DotModelNoListKey") as? [String] ?? []
        let storedDotPrinterList = UserDefaults.standard.array(forKey: "DotPrinterListKey") as? [String] ?? []
        let storedDefaultHeightList = UserDefaults.standard.array(forKey: "DotDefaultHeightListKey") as? [String] ?? []
        
        // 如果都为空，可以视情况提示用户或返回空数组
        if storedModelNoList.isEmpty, storedDotPrinterList.isEmpty, storedDefaultHeightList.isEmpty {
            print("本地也没有数据，返回空。")
        }
        
        // 把读到的数据交给回调（或直接使用）
        self.callback?.onModelInfoListFetched(
            modelNoList: storedModelNoList,
            dotPrinterList: storedDotPrinterList,
            defaultHeightList: storedDefaultHeightList
        )
    }

}
