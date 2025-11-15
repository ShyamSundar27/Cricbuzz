//
//  ScorecardViewController.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//


import UIKit
import Combine

class ScorecardViewController: UIViewController {
    private let viewModel: ScorecardViewModel
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let resultLabel = UILabel()
    private let homeTeamScoreLabel = UILabel()
    private let awayTeamScoreLabel = UILabel()
    private let detailsStackView = UIStackView()
    
    init(viewModel: ScorecardViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        populateData()
    }
    
    private func setupUI() {
        title = "Match Result"
        view.backgroundColor = .systemBackground
        
        navigationItem.hidesBackButton = true
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "New Match",
            style: .plain,
            target: self,
            action: #selector(newMatchTapped)
        )
        
        resultLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        resultLabel.textAlignment = .center
        resultLabel.textColor = .systemGreen
        resultLabel.numberOfLines = 0
        
        homeTeamScoreLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        homeTeamScoreLabel.textAlignment = .center
        
        awayTeamScoreLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        awayTeamScoreLabel.textAlignment = .center
        
        detailsStackView.axis = .vertical
        detailsStackView.spacing = 16
        detailsStackView.alignment = .fill
        
        [scrollView, contentView, resultLabel, homeTeamScoreLabel, 
         awayTeamScoreLabel, detailsStackView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        [resultLabel, homeTeamScoreLabel, awayTeamScoreLabel, detailsStackView].forEach {
            contentView.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            resultLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 30),
            resultLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            resultLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            homeTeamScoreLabel.topAnchor.constraint(equalTo: resultLabel.bottomAnchor, constant: 30),
            homeTeamScoreLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            homeTeamScoreLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            awayTeamScoreLabel.topAnchor.constraint(equalTo: homeTeamScoreLabel.bottomAnchor, constant: 10),
            awayTeamScoreLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            awayTeamScoreLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            detailsStackView.topAnchor.constraint(equalTo: awayTeamScoreLabel.bottomAnchor, constant: 30),
            detailsStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            detailsStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            detailsStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func populateData() {
        resultLabel.text = viewModel.winnerText
        
        let homeInnings = viewModel.scorecard.homeInnings
        let awayInnings = viewModel.scorecard.awayInnings
        
        homeTeamScoreLabel.text = "\(viewModel.homeTeam.name): \(homeInnings.totalRuns)/\(homeInnings.totalWickets) (\(String(format: "%.1f", homeInnings.oversCompleted)) overs)"
        awayTeamScoreLabel.text = "\(viewModel.awayTeam.name): \(awayInnings.totalRuns)/\(awayInnings.totalWickets) (\(String(format: "%.1f", awayInnings.oversCompleted)) overs)"
        
        addInningsDetails(title: "\(viewModel.homeTeam.name) Innings", innings: homeInnings)
        addInningsDetails(title: "\(viewModel.awayTeam.name) Innings", innings: awayInnings)
    }
    
    private func addInningsDetails(title: String, innings: Innings) {
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        titleLabel.textColor = .systemBlue
        detailsStackView.addArrangedSubview(titleLabel)
        
        let eventsByOver = Dictionary(grouping: innings.events) { $0.over }
        
        for over in eventsByOver.keys.sorted() {
            let overEvents = eventsByOver[over] ?? []
            let overLabel = UILabel()
            let outcomes = overEvents.map { event in
                switch event.outcome {
                case .dotBall: return "•"
                case .runs(let r): return "\(r)"
                case .wicket: return "W"
                case .wide(let r): return "W\(r > 0 ? "+\(r)" : "")"
                case .noBall(let r): return "N\(r > 0 ? "+\(r)" : "")"
                }
            }.joined(separator: " ")
            
            overLabel.text = "Over \(over): \(outcomes)"
            overLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
            overLabel.textColor = .systemGray
            detailsStackView.addArrangedSubview(overLabel)
        }
        
        let spacerView = UIView()
        spacerView.translatesAutoresizingMaskIntoConstraints = false
        spacerView.heightAnchor.constraint(equalToConstant: 10).isActive = true
        detailsStackView.addArrangedSubview(spacerView)
    }
    
    @objc private func newMatchTapped() {
        navigationController?.popToRootViewController(animated: true)
    }
}
