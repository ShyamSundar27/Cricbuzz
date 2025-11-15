//
//  TeamListViewModel.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//


import Foundation
import Combine

@MainActor
class TeamListViewModel: ObservableObject {
    @Published var teams: [Team] = []
    @Published var selectedTeams: [Team] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let fetchTeamsUseCase: FetchTeamsUseCase
    private var cancellables = Set<AnyCancellable>()
    
    init(fetchTeamsUseCase: FetchTeamsUseCase = FetchTeamsUseCase()) {
        self.fetchTeamsUseCase = fetchTeamsUseCase
    }
    
    func loadTeams(preferOffline: Bool = false) {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            defer { isLoading = false }
            
            do {
                let output = try await fetchTeamsUseCase.execute(params: .init(source: .local))
                self.teams = output.getResult()
                
                maintainPreviousSelection()
                
            } catch {
                handleError(error)
            }
        }
    }
    
    func retryLoading() {
        loadTeams()
    }
    
    func select(_ team: Team) {
        if let idx = selectedTeams.firstIndex(where: { $0.id == team.id }) {
            selectedTeams.remove(at: idx)
        } else if selectedTeams.count < 2 {
            selectedTeams.append(team)
        } else {
            selectedTeams[0] = selectedTeams[1]
            selectedTeams[1] = team
        }
    }
    
    var canProceed: Bool {
        selectedTeams.count == 2
    }
    
    var selectedTeamsPair: (Team, Team)? {
        guard selectedTeams.count == 2 else { return nil }
        return (selectedTeams[0], selectedTeams[1])
    }
    
    func clearSelections() {
        selectedTeams.removeAll()
    }
    
    
    private func maintainPreviousSelection() {
        selectedTeams = selectedTeams.filter { selectedTeam in
            teams.contains { $0.id == selectedTeam.id }
        }
    }
    
    private func handleError(_ error: Error) {
        switch error {
        case let networkError as NetworkError:
            errorMessage = networkError.errorDescription
        case let jsonError as ParsingError:
            errorMessage = jsonError.errorDescription
        case is URLError:
            errorMessage = "Network connection failed. Please check your internet connection."
        default:
            errorMessage = "Failed to load teams: \(error.localizedDescription)"
        }
    }
}
