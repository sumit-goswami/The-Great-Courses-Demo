//
//  ImageCacheManager.swift
//  The Great Courses Demo
//
//  Created by Sumit Gosai on 06/10/25.
//

import UIKit
import Foundation

class ImageCacheManager {
    static let shared = ImageCacheManager()
    private let cache = NSCache<NSString, UIImage>()
    private init() {}
    
    func getImage(forKey key: String) -> UIImage? {
        return cache.object(forKey: key as NSString)
    }
    
    func setImage(_ image: UIImage, forKey key: String) {
        cache.setObject(image, forKey: key as NSString)
    }
}
