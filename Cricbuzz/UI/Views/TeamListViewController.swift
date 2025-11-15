//
//  TeamListViewController.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//


import UIKit
import Combine

class TeamListViewController: UIViewController {
    private let viewModel = TeamListViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    private let tableView = UITableView()
    private let proceedButton = UIButton(type: .system)
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let errorLabel = UILabel()
    private let offlineButton = UIButton(type: .system)
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindViewModel()
        viewModel.loadTeams()
    }
    
    private func setupUI() {
        title = "ICC Cricket World Cup 2019"
        view.backgroundColor = .systemBackground
        
        tableView.register(TeamCell.self, forCellReuseIdentifier: TeamCell.reuseID)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorStyle = .singleLine
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        proceedButton.setTitle("Start Match", for: .normal)
        proceedButton.backgroundColor = .systemBlue
        proceedButton.setTitleColor(.white, for: .normal)
        proceedButton.layer.cornerRadius = 8
        proceedButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        proceedButton.isEnabled = false
        proceedButton.alpha = 0.5
        proceedButton.translatesAutoresizingMaskIntoConstraints = false
        proceedButton.addTarget(self, action: #selector(proceedTapped), for: .touchUpInside)
        
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        errorLabel.textColor = .systemRed
        errorLabel.textAlignment = .center
        errorLabel.numberOfLines = 0
        errorLabel.isHidden = true
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let retryButton = UIButton(type: .system)
        retryButton.setTitle("Retry", for: .normal)
        retryButton.addTarget(self, action: #selector(retryTapped), for: .touchUpInside)
        retryButton.translatesAutoresizingMaskIntoConstraints = false
        retryButton.isHidden = true
        
        view.addSubview(tableView)
        view.addSubview(proceedButton)
        view.addSubview(activityIndicator)
        view.addSubview(errorLabel)
        view.addSubview(retryButton)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: proceedButton.topAnchor, constant: -16),
            
            proceedButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            proceedButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            proceedButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            proceedButton.heightAnchor.constraint(equalToConstant: 50),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            errorLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -30),
            errorLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            errorLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20),
            
            retryButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            retryButton.topAnchor.constraint(equalTo: errorLabel.bottomAnchor, constant: 16)
        ])
    }
    
    private func bindViewModel() {
        viewModel.$teams
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
        
        viewModel.$selectedTeams
            .receive(on: DispatchQueue.main)
            .sink { [weak self] teams in
                let canProceed = teams.count == 2
                self?.proceedButton.isEnabled = canProceed
                self?.proceedButton.alpha = canProceed ? 1.0 : 0.5
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
        
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                if isLoading {
                    self?.activityIndicator.startAnimating()
                } else {
                    self?.activityIndicator.stopAnimating()
                }
                self?.tableView.isHidden = isLoading
                self?.errorLabel.isHidden = isLoading
            }
            .store(in: &cancellables)
        
        viewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                if let error = error {
                    self?.errorLabel.text = error
                    self?.errorLabel.isHidden = false
                } else {
                    self?.errorLabel.isHidden = true
                }
            }
            .store(in: &cancellables)
    }
    
    @objc private func proceedTapped() {
        let teams = viewModel.selectedTeams
        let matchVC = MatchViewController(homeTeam: teams[0], awayTeam: teams[1])
        navigationController?.pushViewController(matchVC, animated: true)
    }
    
    @objc private func retryTapped() {
        viewModel.retryLoading()
    }
    
    @objc private func loadOfflineData() {
        viewModel.loadTeams(preferOffline: true)
    }
}

extension TeamListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.teams.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let team = viewModel.teams[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: TeamCell.reuseID, for: indexPath) as! TeamCell
        let isSelected = viewModel.selectedTeams.contains { $0.id == team.id }
        cell.configure(with: TeamCellViewModel(team: team), isSelected: isSelected)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        viewModel.select(viewModel.teams[indexPath.row])
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
}
