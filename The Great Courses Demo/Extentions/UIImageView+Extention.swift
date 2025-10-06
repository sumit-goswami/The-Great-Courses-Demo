//
//  UIImageView+Extention.swift
//  The Great Courses Demo
//
//  Created by Sumit Gosai on 06/10/25.
//

import UIKit

extension UIImageView {
    
    func loadImage(from url: URL, placeholder: UIImage? = nil) {
        self.image = placeholder
        let cacheKey = url.absoluteString
        // Check if the image is already in the cache
        if let cachedImage = ImageCacheManager.shared.getImage(forKey: cacheKey) {
            self.image = cachedImage
            return
        }
        // Download the image if it's not in the cache
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self, let data = data, let image = UIImage(data: data) else {
                return
            }
            // Cache the image
            ImageCacheManager.shared.setImage(image, forKey: cacheKey)
            // Update the UI on the main thread
            DispatchQueue.main.async {
                self.image = image
            }
        }.resume()
    }
}
