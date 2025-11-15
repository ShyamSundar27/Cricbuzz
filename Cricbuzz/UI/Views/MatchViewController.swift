//
//  MatchViewController.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//

import UIKit
import Combine

class MatchViewController: UIViewController {
    private let viewModel: MatchViewModel
    private var cancellables = Set<AnyCancellable>()
    
    private let tableView = UITableView()
    private let lastOutcomeView = UIView()
    private let lastOutcomeLabel = UILabel()
    private let nextBallButton = UIButton(type: .system)
    
    init(homeTeam: Team, awayTeam: Team) {
        self.viewModel = MatchViewModel(home: homeTeam, away: awayTeam)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindViewModel()
        updateUI()
    }
    
    private func setupUI() {
        title = "Match Centre"
        view.backgroundColor = .systemBackground
        
        // Configure Table View
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(MatchHeaderCell.self, forCellReuseIdentifier: MatchHeaderCell.reuseIdentifier)
        tableView.register(ScoreCardCell.self, forCellReuseIdentifier: ScoreCardCell.reuseIdentifier)
        tableView.register(BowlerCell.self, forCellReuseIdentifier: BowlerCell.reuseIdentifier)
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        lastOutcomeView.backgroundColor = .systemGray6
        lastOutcomeView.layer.cornerRadius = 8
        lastOutcomeView.translatesAutoresizingMaskIntoConstraints = false
        
        lastOutcomeLabel.font = UIFont.systemFont(ofSize: 20, weight: .medium)
        lastOutcomeLabel.textAlignment = .center
        lastOutcomeLabel.textColor = .systemGreen
        lastOutcomeLabel.numberOfLines = 0
        lastOutcomeLabel.text = "Ready to start!"
        lastOutcomeLabel.translatesAutoresizingMaskIntoConstraints = false
        
        lastOutcomeView.addSubview(lastOutcomeLabel)
        
        nextBallButton.setTitle("Next Ball", for: .normal)
        nextBallButton.backgroundColor = .systemGreen
        nextBallButton.setTitleColor(.white, for: .normal)
        nextBallButton.layer.cornerRadius = 8
        nextBallButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        nextBallButton.addTarget(self, action: #selector(nextBallTapped), for: .touchUpInside)
        nextBallButton.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(tableView)
        view.addSubview(lastOutcomeView)
        view.addSubview(nextBallButton)
        
        // Set constraints
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            lastOutcomeView.topAnchor.constraint(equalTo: tableView.bottomAnchor, constant: 8),
            lastOutcomeView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            lastOutcomeView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            lastOutcomeView.heightAnchor.constraint(greaterThanOrEqualToConstant: 200),
            
            lastOutcomeLabel.topAnchor.constraint(equalTo: lastOutcomeView.topAnchor, constant: 8),
            lastOutcomeLabel.leadingAnchor.constraint(equalTo: lastOutcomeView.leadingAnchor, constant: 8),
            lastOutcomeLabel.trailingAnchor.constraint(equalTo: lastOutcomeView.trailingAnchor, constant: -8),
            lastOutcomeLabel.bottomAnchor.constraint(equalTo: lastOutcomeView.bottomAnchor, constant: -8),
            
            nextBallButton.topAnchor.constraint(equalTo: lastOutcomeView.bottomAnchor, constant: 16),
            nextBallButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            nextBallButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            nextBallButton.heightAnchor.constraint(equalToConstant: 50),
            nextBallButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
    }
    
    private func bindViewModel() {
        viewModel.$lastOutcomeText
            .receive(on: DispatchQueue.main)
            .sink { [weak self] text in
                if !text.isEmpty {
                    self?.lastOutcomeLabel.text = text
                }
                self?.updateUI()
            }
            .store(in: &cancellables)
    }
    
    private func updateUI() {
        tableView.reloadData()
        
        if viewModel.isMatchOver {
            nextBallButton.setTitle("Match Complete!", for: .normal)
            nextBallButton.backgroundColor = .systemBlue
            lastOutcomeLabel.text = getMatchResultText()
        }
    }
    
    func getMatchResultText() -> String {
        if let name = viewModel.match.state.winner?.name {
            return "\(name) Wins"
        }
        return "Match Tied"
    }
    
    @objc private func nextBallTapped() {
        if !viewModel.isMatchOver {
            viewModel.playNextBall()
        }
    }
}

extension MatchViewController: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 3 // Header, Scorecards, Bowler
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: return 1 // Header
        case 1: return min(2, viewModel.match.state.innings.count) // Scorecards
        case 2: return 1 // Bowler
        default: return 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch indexPath.section {
        case 0:
            let cell = tableView.dequeueReusableCell(withIdentifier: MatchHeaderCell.reuseIdentifier, for: indexPath) as! MatchHeaderCell
            cell.configure(homeTeam: viewModel.match.state.homeTeam.name, 
                          awayTeam: viewModel.match.state.awayTeam.name)
            return cell
            
        case 1:
            let cell = tableView.dequeueReusableCell(withIdentifier: ScoreCardCell.reuseIdentifier, for: indexPath) as! ScoreCardCell
            let innings = viewModel.match.state.innings[indexPath.row]
            let isBatting = viewModel.match.state.currentInningsNumber == indexPath.row
            let overs = String(format: "%.1f", innings.oversCompleted)
            
            cell.configure(teamName: indexPath.row == 0 ? viewModel.match.state.homeTeam.name : viewModel.match.state.awayTeam.name,
                          score: "\(innings.totalRuns)/\(innings.totalWickets)",
                          status: isBatting ? "Batting (\(overs) overs)" : "Bowling",
                          isBatting: isBatting)
            return cell
            
        case 2:
            let cell = tableView.dequeueReusableCell(withIdentifier: BowlerCell.reuseIdentifier, for: indexPath) as! BowlerCell
            if let bowler = viewModel.match.playerController.currentBowler {
                cell.configure(bowlerName: bowler.name)
            }
            return cell
            
        default:
            return UITableViewCell()
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        switch indexPath.section {
        case 0: return 100
        case 1: return 80
        case 2: return 60
        default: return 0
        }
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 1: return "Scorecards"
        case 2: return "Current Bowler"
        default: return nil
        }
    }
}

// MARK: - Custom Table View Cells

class MatchHeaderCell: UITableViewCell {
    static let reuseIdentifier = "MatchHeaderCell"
    
    private let homeTeamLabel = UILabel()
    private let awayTeamLabel = UILabel()
    private let vsLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews() {
        homeTeamLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        awayTeamLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        vsLabel.text = "vs"
        vsLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        vsLabel.textColor = .systemGray
        
        let stackView = UIStackView(arrangedSubviews: [homeTeamLabel, vsLabel, awayTeamLabel])
        stackView.axis = .horizontal
        stackView.spacing = 8
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    
    func configure(homeTeam: String, awayTeam: String) {
        homeTeamLabel.text = homeTeam
        awayTeamLabel.text = awayTeam
    }
}

class ScoreCardCell: UITableViewCell {
    static let reuseIdentifier = "ScoreCardCell"
    
    private let teamNameLabel = UILabel()
    private let scoreLabel = UILabel()
    private let statusLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews() {
        teamNameLabel.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        scoreLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        scoreLabel.textColor = .systemBlue
        statusLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        statusLabel.textColor = .systemGray
        
        let stackView = UIStackView(arrangedSubviews: [teamNameLabel, scoreLabel, statusLabel])
        stackView.axis = .vertical
        stackView.spacing = 4
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    
    func configure(teamName: String, score: String, status: String, isBatting: Bool) {
        teamNameLabel.text = teamName
        scoreLabel.text = score
        statusLabel.text = status
        
        if isBatting {
            contentView.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.1)
        } else {
            contentView.backgroundColor = .clear
        }
    }
}

class BowlerCell: UITableViewCell {
    static let reuseIdentifier = "BowlerCell"
    
    private let bowlerLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews() {
        bowlerLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        
        contentView.addSubview(bowlerLabel)
        bowlerLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            bowlerLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            bowlerLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    
    func configure(bowlerName: String) {
        bowlerLabel.text = "Current Bowler: \(bowlerName)"
    }
}
