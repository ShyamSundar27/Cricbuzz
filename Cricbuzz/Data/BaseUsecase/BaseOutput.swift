//
//  BaseOutput.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation

struct BaseOutput<T>: OutputProtocol {
    let source: DataSource
    let result: T
    
    init(source: DataSource = .remote, result: T) {
        self.source = source
        self.result = result
    }
    
    func getResult() -> T {
        return result
    }
    
}
