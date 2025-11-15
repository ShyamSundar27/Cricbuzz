//
//  Untitled.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import Foundation

struct BaseInput: InputProtocol {
    let source: DataSource
    
    init(source: DataSource = .remote) {
        self.source = source
    }
    
}
