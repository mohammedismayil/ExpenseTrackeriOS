//
//  ImageFeedService.swift
//  ExpenseTracker
//
//  Created by Mohammed Ismayil on 04/12/26.
//

import Foundation
import UIKit
final class ImageFeedService {
    static let shared = ImageFeedService()
    
    private let cache =  NSCache<NSURL,UIImage>()
    
    @discardableResult
    func fetch(url: URL, completion: @escaping (UIImage?) -> Void) -> URLSessionDataTask? {
        if let cached = cache.object(forKey: url as NSURL) {
            completion(cached)
            return nil
        }
        let myTask = URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            if let error = error as? URLError, error.code == .cancelled { return }
            guard let data = data, let image = UIImage(data: data) else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            self?.cache.setObject(image, forKey: url as NSURL)
            DispatchQueue.main.async { completion(image) }
        }
        myTask.resume()
        return myTask
    }
}
