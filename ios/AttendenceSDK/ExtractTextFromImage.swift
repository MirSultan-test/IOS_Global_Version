//
//  ExtractTextFromImage.swift
//  Runner
//
//  Created by sang on 10/9/24.
//

import Foundation
//
//  ExtractTextFromImage.swift
//  AttendencePartSDK
//
//  Created by sang on 1/9/24.
//

import Foundation
protocol TextClassificationelegate: AnyObject {
    func canextractdata(extracttext : String,xcordinated : String)
    func cannotgetdata()
   
}
import Vision
import UIKit
class TextClassification{
    weak var delegate: TextClassificationelegate?
    static let shared = TextClassification()
    func recognizeText(from cgImage: CGImage, completion: @escaping (String, String) -> Void) {
        let textRecognitionRequest = VNRecognizeTextRequest { (request, error) in
            if let error = error {
                print("Error during text recognition: \(error)")
                self.delegate?.cannotgetdata()
                completion("0", "0") // Returning 0 if there is an error
                return
            }
            
            guard let observations = request.results as? [VNRecognizedTextObservation] else {
                print("No text recognized")
                self.delegate?.cannotgetdata()
                completion("0", "0") // Returning 0 if no text is recognized
                return
            }
            
            var groupedTimes = [String: [String]]()
            var recognizedText = ""
            var xcordinated = ""
            
            for observation in observations {
                if let topCandidate = observation.topCandidates(1).first {
                    var nextString = topCandidate.string

                    let countAlphabets = self.countAlphabets(in: nextString)
                    let countNumbers = self.countNumbers(in: nextString)
                    let countSpecialCharacters = self.countSpecialCharacters(in: nextString)
                    
                    if countNumbers > countAlphabets && countNumbers > countSpecialCharacters {
                        if countNumbers >= 3 {
                            nextString = self.replaceCharacters(in: nextString)

                            let boundingBox = observation.boundingBox
                            let x = boundingBox.origin.x * 100
                            let y = boundingBox.origin.y * 100
                            let xString = String(format: "%.0f", y)
                            let xcordinatedArray = nextString.components(separatedBy: " ")
                            
                            for data in xcordinatedArray {
                                let datakk = data + "(" + xString.description + ")"
                                recognizedText += datakk + " "
                                xcordinated += xString.description + " "
                            }
                        }
                    }
                }
            }
            
            if recognizedText.isEmpty {
                // Return 0 if no valid text is recognized
                completion("0", "0")
            } else {
                // Return the recognized text and coordinates
                completion(recognizedText, xcordinated)
            }
        }
        
        textRecognitionRequest.recognitionLevel = .accurate
        let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        
        do {
            try requestHandler.perform([textRecognitionRequest])
        } catch {
            print("Failed to perform text recognition request: \(error)")
            self.delegate?.cannotgetdata()
            completion("0", "0") // Returning 0 in case of failure
        }
    }

    func recognizeText(from cgImage: CGImage) {
        let textRecognitionRequest = VNRecognizeTextRequest { (request, error) in
            if let error = error {
                print("Error during text recognition: \(error)")
                self.delegate?.cannotgetdata()
                return
            }
            guard let observations = request.results as? [VNRecognizedTextObservation] else {
                print("No text recognized")
                self.delegate?.cannotgetdata()
                return
            }
            var groupedTimes = [String: [String]]()
            var recognizedText = ""
            var xcordinated = ""
            for observation in observations {
                if let topCandidate = observation.topCandidates(1).first {
                    var nextString = topCandidate.string

                    let countAlphabets = self.countAlphabets(in: nextString)
                    let countNumbers = self.countNumbers(in: nextString)
                    let countSpecialCharacters = self.countSpecialCharacters(in: nextString)
                    if countNumbers > countAlphabets && countNumbers > countSpecialCharacters{
                        if countNumbers >= 3 {
                            nextString = self.replaceCharacters(in: nextString)
                          
                            let boundingBox = observation.boundingBox
                                                    let x = boundingBox.origin.x * 100
                                                    let y = boundingBox.origin.y * 100
                            let xString = String(format: "%.0f", y)
                            let xcordinatedArray = nextString.components(separatedBy: " ")
                            for data in xcordinatedArray {
                              var   datakk = data + "(" + xString.description + ")"
                                recognizedText += datakk + " "
                                
                                xcordinated += xString.description + " "
                            }
                            
//print("Recognized string: \(nextString) at coordinates: (\(x), \(y))")
                                                    
                        
                        }
                    }
                }
            }
            self.delegate?.canextractdata(extracttext: recognizedText,xcordinated: xcordinated)
        }
        textRecognitionRequest.recognitionLevel = .accurate
        let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        do {
            try requestHandler.perform([textRecognitionRequest])
        } catch {
            print("Failed to perform text recognition request: \(error)")
            self.delegate?.cannotgetdata()
        }
        
    }
    func countSpecialCharacters(in string: String) -> Int {
        let specialCharacters = CharacterSet.alphanumerics.inverted
        let specialCharCount = string.unicodeScalars.filter { specialCharacters.contains($0) }.count
        return specialCharCount
    }

    private func countNumbers(in text: String) -> Int {
        let pattern = "[0-9]"
        do {
            let regex = try NSRegularExpression(pattern: pattern)
            let matches = regex.matches(in: text, range: NSRange(text.startIndex..., in: text))
            return matches.count
        } catch {
            print("Invalid regex pattern")
            return 0
        }
    }
    private func countAlphabets(in text: String) -> Int {
        return text.filter { $0.isLetter }.count
    }
    func replaceCharacters(in input: String) -> String {
        return input
            .replacingOccurrences(of: "X", with: ":")
            .replacingOccurrences(of: "x", with: ":")
            .replacingOccurrences(of: "J", with: "1")
            .replacingOccurrences(of: "j", with: "1")
            .replacingOccurrences(of: "L", with: "1")
            .replacingOccurrences(of: "l", with: "1")
            .replacingOccurrences(of: "s", with: "5")
            .replacingOccurrences(of: "S", with: "5")
            .replacingOccurrences(of: "a", with: "8")
            .replacingOccurrences(of: "A", with: "8")
            .replacingOccurrences(of: "o", with: "0")
            .replacingOccurrences(of: "O", with: "0")
            .replacingOccurrences(of: "B", with: "8")
            .replacingOccurrences(of: "b", with: "2")
            .replacingOccurrences(of: "Þ", with: "2")
            .replacingOccurrences(of: "P", with: "9")
            .replacingOccurrences(of: "D", with: "0")
            .replacingOccurrences(of: "$", with: "3")
            .replacingOccurrences(of: ".", with: ":")
            .replacingOccurrences(of: "H", with: "4")
            .replacingOccurrences(of: "\"", with: ":")
            .replacingOccurrences(of: "*\"", with: " ")
            .replacingOccurrences(of: "\'", with: ":")
            .replacingOccurrences(of: "(", with: " ")
            .replacingOccurrences(of: ")", with: " ")
            .replacingOccurrences(of: "I", with: "1")
            .replacingOccurrences(of: "T", with: "1")
            .replacingOccurrences(of: "Z", with: "2")
            .replacingOccurrences(of: "z", with: "2")
            .replacingOccurrences(of: "|", with: " ")
            .replacingOccurrences(of: "į", with: "1")
            .replacingOccurrences(of: "þ", with: "1")
            .replacingOccurrences(of: "?", with: "2")
            .replacingOccurrences(of: "%", with: "3")
            .replacingOccurrences(of: "p", with: "2")
            .replacingOccurrences(of: "h", with: "1")
            .replacingOccurrences(of: "İ", with: "1")
            .replacingOccurrences(of: "i", with: "1")
            .replacingOccurrences(of: "*", with: ":")
            .replacingOccurrences(of: "\\", with: " ")
            .replacingOccurrences(of: "/", with: " ")
            .replacingOccurrences(of: "g", with: "0")
            .replacingOccurrences(of: "U", with: " ")
            .replacingOccurrences(of: "::", with: ":0")
            .replacingOccurrences(of: "-", with: ":")
            .replacingOccurrences(of: "N", with: ":")
            .replacingOccurrences(of: "[", with: ":")
            .replacingOccurrences(of: "\\/:", with: ":")
            .replacingOccurrences(of: "|/", with: " ")
            .replacingOccurrences(of: "T\"\\", with: ":")
            .replacingOccurrences(of: "|(", with: " ")
            .replacingOccurrences(of: " \"", with: ":")
            .replacingOccurrences(of: "#", with: "0")
            .replacingOccurrences(of: "]", with: "1")
    }
    func recognizeTextSub(from cgImage: CGImage, completion: @escaping (String, String) -> Void) {
        let textRecognitionRequest = VNRecognizeTextRequest { (request, error) in
            if let error = error {
                print("Error during text recognition: \(error)")
                self.delegate?.cannotgetdata()
                completion("0", "0") // Returning 0 if there is an error
                return
            }

            guard let observations = request.results as? [VNRecognizedTextObservation] else {
                print("No text recognized")
                self.delegate?.cannotgetdata()
                completion("0", "0") // Returning 0 if no text is recognized
                return
            }

            // Group the recognized text by row (y-coordinate)
            var rows = [String: [String]]() // Dictionary to store rows by their y-coordinate range
            var recognizedText = ""
            var xcordinated = ""

            for observation in observations {
                if let topCandidate = observation.topCandidates(1).first {
                    var nextString = topCandidate.string

                    let countAlphabets = self.countAlphabets(in: nextString)
                    let countNumbers = self.countNumbers(in: nextString)
                    let countSpecialCharacters = self.countSpecialCharacters(in: nextString)
                   
                    if countNumbers > countAlphabets && countNumbers > countSpecialCharacters {
                        if countNumbers >= 3 {
                        
                            nextString = self.replaceCharacters(in: nextString)

                            let boundingBox = observation.boundingBox
                            let y = boundingBox.origin.y * 100
                            let yString = String(format: "%.0f", y)
                            if rows[yString] == nil {
                                rows[yString] = []
                            }
                            rows[yString]?.append(nextString)
                        }
                    }
                }
            }

            let sortedRows = rows.sorted { Double($0.key)! > Double($1.key)! }
            for (yString, rowTexts) in sortedRows {
                let rowText = rowTexts.joined(separator: " ")
                recognizedText += rowText + "\n"
                xcordinated += yString + " "
            }

            if recognizedText.isEmpty {
                // Return 0 if no valid text is recognized
                completion("0", "0")
            } else {
                // Return the recognized text (line by line) and coordinates
                completion(recognizedText, xcordinated)
            }
        }

        textRecognitionRequest.recognitionLevel = .accurate
        let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])

        do {
            try requestHandler.perform([textRecognitionRequest])
        } catch {
            print("Failed to perform text recognition request: \(error)")
            self.delegate?.cannotgetdata()
            completion("0", "0") // Returning 0 in case of failure
        }
    }
    func recognizeText1111111(from cgImage: CGImage, completion: @escaping (String, String) -> Void) {
        let textRecognitionRequest = VNRecognizeTextRequest { (request, error) in
            if let error = error {
                print("Error during text recognition: \(error)")
                self.delegate?.cannotgetdata()
                completion("0", "0") // Returning 0 if there is an error
                return
            }

            guard let observations = request.results as? [VNRecognizedTextObservation] else {
                print("No text recognized")
                self.delegate?.cannotgetdata()
                completion("0", "0") // Returning 0 if no text is recognized
                return
            }

            // Group the recognized text by row (y-coordinate)
            var rows = [(y: Double, x: Double, text: String)]() // Store tuples of (y, x, text)
            var recognizedText = ""
            var xcordinated = ""

            for observation in observations {
                if let topCandidate = observation.topCandidates(1).first {
                    var nextString = topCandidate.string

                    let countAlphabets = self.countAlphabets(in: nextString)
                    let countNumbers = self.countNumbers(in: nextString)
                    let countSpecialCharacters = self.countSpecialCharacters(in: nextString)

                    if countNumbers > countAlphabets && countNumbers > countSpecialCharacters {
                        if countNumbers >= 3 {
                            nextString = self.replaceCharacters(in: nextString)

                            let boundingBox = observation.boundingBox
                            let x = boundingBox.origin.x * 100 // Get x position
                            let y = boundingBox.origin.y * 100 // Get y position

                            // Append text along with its x and y position to the rows array
                            rows.append((y: y, x: x, text: nextString))
                        }
                    }
                }
            }

            // Sort rows first by y (top to bottom) and then by x (left to right) within each row
            let sortedRows = rows.sorted {
                if $0.y == $1.y {
                    return $0.x < $1.x // Sort by x if y is the same
                }
                return $0.y > $1.y // Otherwise, sort by y (top to bottom)
            }

            // Collect the text and coordinates
            for row in sortedRows {
                recognizedText += row.text + " " // Adding recognized text
                let xString = String(format: "%.0f", row.x) // x-coordinate
                let yString = String(format: "%.0f", row.y) // y-coordinate
                xcordinated += "(" + xString + ", " + yString + ") " // Store (x, y) coordinates
            }

            if recognizedText.isEmpty {
                // Return 0 if no valid text is recognized
                completion("0", "0")
            } else {
                // Return the recognized text and x, y coordinates
                completion(recognizedText, xcordinated)
            }
        }

        textRecognitionRequest.recognitionLevel = .accurate
        let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])

        do {
            try requestHandler.perform([textRecognitionRequest])
        } catch {
            print("Failed to perform text recognition request: \(error)")
            self.delegate?.cannotgetdata()
            completion("0", "0") // Returning 0 in case of failure
        }
    }

}
