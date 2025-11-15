//
//  BaseUseCase.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//


import Foundation

enum DataSource: Int {
    case local
    case remote
    case both
    case either
    
    public var isLocal: Bool {
        return self != .remote
    }
    
    public var isRemote: Bool {
        return self != .local
    }
}

protocol InputProtocol {
    var source: DataSource { get }
}

protocol OutputProtocol {
    var source: DataSource { get }
}

class BaseUseCase<Input: InputProtocol, Output: OutputProtocol> {
    
    func execute(params: Input) async throws -> Output {
        return try await Task.detached(priority: .userInitiated) {
            try await self.performTask(params: params)
        }.value
    }
    
    func performTask(params: Input) async throws -> Output {
        fatalError("Subclasses must implement this method")
    }
}

