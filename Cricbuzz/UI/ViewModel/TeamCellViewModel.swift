//
//  TeamCellViewModel.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import UIKit
import Combine

class TeamCellViewModel {
    @Published var flagImage: UIImage?
    @Published var isLoading = false
    @Published var error: Error?
    
    let team: Team
    private let fetchImageUC = FetchImageUC()
    private var cancellables = Set<AnyCancellable>()
    private var imageTask: Task<Void, Never>?
    
    init(team: Team) {
        self.team = team
    }
    
    func loadImage() {
        isLoading = true
        error = nil
        
        guard let url = URL(string: team.flagURL) else {
            error = ParsingError.invalidData
            isLoading = false
            return
        }
        
        Task {
            do {
                let output = try await fetchImageUC.execute(params: FetchTeamsImageInput(url: url, source: .either))
                await MainActor.run {
                    self.flagImage = output.getResult()
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.error = error
                    self.isLoading = false
                    self.flagImage = UIImage(systemName: "flag.fill")
                }
            }
        }
    }
    
    func cancelLoading() {
            imageTask?.cancel()
            isLoading = false
        }
}
