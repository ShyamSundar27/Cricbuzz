//
//  FetchImageUC.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//


import Foundation
import UIKit

protocol FetchImageService {
    func fetchImage(_ url: URL) async throws -> UIImage
} 

class FetchImageUC: BaseUseCase<FetchTeamsImageInput, BaseOutput<UIImage>> {
    private let imageService: FetchImageService
    
    init(imageService: FetchImageService = ImageService()) {
        self.imageService = imageService
    }
    
    override func performTask(params: FetchTeamsImageInput) async throws -> BaseOutput<UIImage> {
        let image = try await imageService.fetchImage(params.url)
        return BaseOutput(source: params.source, result: image) 
    }
    
}

struct FetchTeamsImageInput: InputProtocol {
    let url: URL 
    var source: DataSource
    
    init(url: URL, source: DataSource) {
        self.source = source
        self.url = url
    }
}

class ImageService: FetchImageService {
    
    private let networkService: NetworkService = BaseNetworkService()
    
    func fetchImage(_ url: URL) async throws -> UIImage {
        let cacheKey = url.absoluteString
        
        if let cachedImage = TeamImageCache.cache[cacheKey] {
            return cachedImage
        }
        
        let data = try await networkService.fetchData(from: url)
        
        guard let image = UIImage(data: data) else {
            throw ParsingError.invalidData
        }
        
        TeamImageCache.cache[cacheKey] = image
        
        return image
    }
    
    
}
