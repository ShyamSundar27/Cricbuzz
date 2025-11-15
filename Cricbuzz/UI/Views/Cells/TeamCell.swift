//
//  TeamCell.swift
//  Cricbuzz
//
//  Created by shyam-15059 on 27/07/25.
//


import UIKit
import Foundation
import Combine

class TeamCell: UITableViewCell {
    static let reuseID = "TeamCell"
    
    // MARK: - UI Components
    private let flagImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.backgroundColor = .systemGray6
        iv.layer.cornerRadius = 4
        iv.clipsToBounds = true
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let ai = UIActivityIndicatorView(style: .medium)
        ai.hidesWhenStopped = true
        ai.translatesAutoresizingMaskIntoConstraints = false
        return ai
    }()
    
    private var viewModel: TeamCellViewModel?
    private var cancellables = Set<AnyCancellable>()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        contentView.addSubview(flagImageView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(activityIndicator)
        
        NSLayoutConstraint.activate([
            flagImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            flagImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            flagImageView.widthAnchor.constraint(equalToConstant: 40),
            flagImageView.heightAnchor.constraint(equalToConstant: 24),
            
            nameLabel.leadingAnchor.constraint(equalTo: flagImageView.trailingAnchor, constant: 12),
            nameLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            nameLabel.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -16),
            
            activityIndicator.centerXAnchor.constraint(equalTo: flagImageView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: flagImageView.centerYAnchor)
        ])
    }
    
    func configure(with viewModel: TeamCellViewModel, isSelected: Bool) {
        resetCell()
        self.viewModel = viewModel
        
        nameLabel.text = viewModel.team.name
        accessoryType = isSelected ? .checkmark : .none
        
        bindViewModel()
        viewModel.loadImage()
    }
    
    private func bindViewModel() {
        viewModel?.$flagImage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] image in
                self?.flagImageView.image = image
            }
            .store(in: &cancellables)
        
        viewModel?.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                isLoading ? self?.activityIndicator.startAnimating() : self?.activityIndicator.stopAnimating()
            }
            .store(in: &cancellables)
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        viewModel?.cancelLoading()
        resetCell()
    }
    
    private func resetCell() {
        flagImageView.image = nil
        nameLabel.text = nil
        accessoryType = .none
        activityIndicator.stopAnimating()
        cancellables.removeAll()
    }
    
    deinit {
        viewModel?.cancelLoading()
    }
}
