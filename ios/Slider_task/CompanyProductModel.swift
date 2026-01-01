import Foundation

class CompanyProductModel: Codable, Hashable {
    let printerName: String
    let flag: String
    var time: String

    init(printerName: String, flag: String, time: String) {
        self.printerName = printerName
        self.flag = flag
        self.time = time
    }

    // Required for Hashable conformance if using in Set
    static func == (lhs: CompanyProductModel, rhs: CompanyProductModel) -> Bool {
        return lhs.printerName == rhs.printerName && lhs.flag == rhs.flag && lhs.time == rhs.time
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(printerName)
        hasher.combine(flag)
        hasher.combine(time)
    }

    // Convert to dictionary if needed for other use cases
    func toDictionary() -> [String: Any] {
        return [
            "printerName": printerName,
            "flag": flag,
            "time": time
        ]
    }
}
