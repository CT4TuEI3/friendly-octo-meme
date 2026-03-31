//
//  WeatherDailyRowView.swift
//  FriendlyOctoMeme
//
//  Created by CT4TuEI3 on 31.03.2026.
//

import UIKit

final class WeatherDailyRowView: UIView {
    
    // MARK: - UI Elements
    
    private let dayLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .label
        return label
    }()
    
    private let conditionLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        label.numberOfLines = 1
        return label
    }()
    
    private let iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let minMaxLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .semibold)
        label.textColor = .label
        label.textAlignment = .right
        return label
    }()
    
    private let leftStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 2
        return stackView
    }()
    
    private let rootStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 12
        return stackView
    }()
    
    // MARK: - Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        directionalLayoutMargins = NSDirectionalEdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 12)
    }
    
    // MARK: - Configure
    
    func configure(viewModel: WeatherDailyItemViewModel,
                   imageLoader: ImageLoaderProtocol) {
        dayLabel.text = viewModel.dayTitle
        conditionLabel.text = viewModel.conditionText
        minMaxLabel.text = viewModel.minMaxText
        iconImageView.image = nil
        imageLoader.loadImage(urlString: viewModel.iconURLString) { [weak self] image in
            self?.iconImageView.image = image
        }
    }
    
    // MARK: - Private Methods
    
    private func setupUI() {
        addSubview(rootStackView)
        leftStackView.addArrangedSubview(dayLabel)
        leftStackView.addArrangedSubview(conditionLabel)
        rootStackView.addArrangedSubview(leftStackView)
        rootStackView.addArrangedSubview(iconImageView)
        rootStackView.addArrangedSubview(minMaxLabel)
    }
}

// MARK: - Layout

private extension WeatherDailyRowView {
    func setupConstraints() {
        rootStackView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            rootStackView.topAnchor.constraint(equalTo: topAnchor, constant: 10),
            rootStackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            rootStackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            rootStackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -10),
            
            iconImageView.widthAnchor.constraint(equalToConstant: 32),
            iconImageView.heightAnchor.constraint(equalToConstant: 32)
        ])
    }
}
