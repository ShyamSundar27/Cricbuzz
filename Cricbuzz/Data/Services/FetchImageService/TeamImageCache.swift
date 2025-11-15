//
//  TeamImageCache.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import UIKit

enum TeamImageCache {
    
    static public let cache: LRUCache<String, UIImage> = {
        let cache = LRUCache<String, UIImage>(capacity: 20)
        return cache
    }()
    
}
