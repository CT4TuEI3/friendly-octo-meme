//
//  WeatherHourlyCell.swift
//  FriendlyOctoMeme
//
//  Created by CT4TuEI3 on 31.03.2026.
//

import UIKit

final class WeatherHourlyCell: UICollectionViewCell {
    
    static let reuseIdentifier = "WeatherHourlyCell"
    
    // MARK: - UI Elements
    
    private let timeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.textColor = .label
        label.textAlignment = .center
        return label
    }()
    
    private let iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let temperatureLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .semibold)
        label.textColor = .label
        label.textAlignment = .center
        return label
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
    
    override func prepareForReuse() {
        super.prepareForReuse()
        iconImageView.image = nil
    }
    
    // MARK: - Public Methods
    
    func configure(viewModel: WeatherHourlyItemViewModel,
                   imageLoader: ImageLoaderProtocol) {
        timeLabel.text = viewModel.timeText
        temperatureLabel.text = viewModel.temperatureText
        iconImageView.image = nil
        imageLoader.loadImage(urlString: viewModel.iconURLString) { [weak self] image in
            self?.iconImageView.image = image
        }
    }
    
    // MARK: - Private Methods
    
    private func setupUI() {
        contentView.addSubview(timeLabel)
        contentView.addSubview(iconImageView)
        contentView.addSubview(temperatureLabel)
    }
}

// MARK: - Layout

private extension WeatherHourlyCell {
    
    func setupConstraints() {
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        temperatureLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            timeLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            timeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            timeLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            
            iconImageView.topAnchor.constraint(equalTo: timeLabel.bottomAnchor, constant: 6),
            iconImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 36),
            iconImageView.heightAnchor.constraint(equalToConstant: 36),
            
            temperatureLabel.topAnchor.constraint(equalTo: iconImageView.bottomAnchor, constant: 6),
            temperatureLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            temperatureLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            temperatureLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -4)
        ])
    }
}
