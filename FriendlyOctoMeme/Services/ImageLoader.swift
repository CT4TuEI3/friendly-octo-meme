//
//  ImageLoader.swift
//  FriendlyOctoMeme
//
//  Created by CT4TuEI3 on 31.03.2026.
//

import UIKit

protocol ImageLoaderProtocol {
    func loadImage(urlString: String?,
                   completion: @escaping (UIImage?) -> Void)
}

final class ImageLoader: ImageLoaderProtocol {
    
    static let shared = ImageLoader()
    
    private let cache = NSCache<NSString, UIImage>()
    private let urlSession: URLSession
    
    init(urlSession: URLSession = .shared) {
        self.urlSession = urlSession
    }
    
    func loadImage(urlString: String?,
                   completion: @escaping (UIImage?) -> Void) {
        guard let urlString, !urlString.isEmpty else {
            DispatchQueue.main.async { completion(nil) }
            return
        }
        
        let normalized = urlString.hasPrefix("http") ? urlString : "https:\(urlString)"
        if let cached = cache.object(forKey: normalized as NSString) {
            DispatchQueue.main.async { completion(cached) }
            return
        }
        
        guard let url = URL(string: normalized) else {
            DispatchQueue.main.async { completion(nil) }
            return
        }
        
        urlSession.dataTask(with: url) { [weak self] data, _, _ in
            guard let self else { return }
            guard let data, let image = UIImage(data: data) else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            self.cache.setObject(image, forKey: normalized as NSString)
            DispatchQueue.main.async { completion(image) }
        }.resume()
    }
}
