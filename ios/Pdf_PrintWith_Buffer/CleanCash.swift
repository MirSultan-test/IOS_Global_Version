//
//  CleanCash.swift
//  Runner
//
//  Created by Tht on 5/5/24.
//

import Foundation
import UIKit

extension PDFBufferCompleteController
{
    func cleanfullmemory()
    {
        DispatchQueue.main.async {
            let cachePath = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
            let fileManager = FileManager.default
            do {
                let contents = try fileManager.contentsOfDirectory(at: cachePath, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)
                for item in contents {
                    do {
                        try fileManager.removeItem(at: item)
                    } catch {
                        print("Error removing \(item.lastPathComponent): \(error)")
                    }
                }
            } catch {
                print("Error clearing cache: \(error)")
            }
            ImageCache.shared.removeAllImages()
            ImageCache.shared.clearMemoryCache()
            URLCache.shared.removeAllCachedResponses()
            URLCache.shared.removeCachedResponse(for: URLRequest(url: URL(string: "https://example.com")!))
            UIApplication.shared.delegate?.applicationDidReceiveMemoryWarning?(UIApplication.shared)
            }
      
    }
    class ImageCache {
        static let shared = ImageCache()
        private let cache = NSCache<NSString, UIImage>()
        
        private init() {
            cache.countLimit = 100
            cache.totalCostLimit = 1024 * 1024 * 100
        }
        func getImage(for key: String) -> UIImage? {
            return cache.object(forKey: key as NSString)
        }
        
        func removeImage(for key: String) {
            cache.removeObject(forKey: key as NSString)
        }
        
        func clearMemoryCache() {
            cache.removeAllObjects()
        }
        func image(forKey key: String) -> UIImage? {
                return cache.object(forKey: key as NSString)
            }
            func setImage(_ image: UIImage, forKey key: String) {
                cache.setObject(image, forKey: key as NSString)
            }
            func removeAllImages() {
                cache.removeAllObjects()
            }
    }
}
