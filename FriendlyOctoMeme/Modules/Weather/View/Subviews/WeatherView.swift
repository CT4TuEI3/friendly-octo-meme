//
//  WeatherView.swift
//  FriendlyOctoMeme
//
//  Created by CT4TuEI3 on 31.03.2026.
//

import UIKit

protocol WeatherViewDelegate: AnyObject {
    func weatherViewDidTapRetry()
}

final class WeatherView: UIView {
    
    // MARK: - Dependencies
    
    weak var delegate: WeatherViewDelegate?
    
    // MARK: - Private Properties
    
    private var hourlyItems: [WeatherHourlyItemViewModel] = []
    private var dailyItems: [WeatherDailyItemViewModel] = []
    
    private let imageLoader: ImageLoaderProtocol = ImageLoader.shared
    
    // MARK: - UI Elements
    
    private let backgroundGradientView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        return view
    }()
    
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.alwaysBounceVertical = true
        return scrollView
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        return view
    }()
    
    private let contentStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        return stackView
    }()
    
    private let currentCardView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.secondarySystemBackground.withAlphaComponent(0.75)
        view.layer.cornerRadius = 16
        view.layer.masksToBounds = true
        return view
    }()
    
    private let currentStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 6
        return stackView
    }()
    
    private let locationLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 20, weight: .semibold)
        label.textColor = .label
        label.numberOfLines = 2
        return label
    }()
    
    private let temperatureLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 56, weight: .thin)
        label.textColor = .label
        label.numberOfLines = 1
        return label
    }()
    
    private let feelsLikeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .regular)
        label.textColor = .secondaryLabel
        label.numberOfLines = 1
        return label
    }()
    
    private let conditionLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 17, weight: .medium)
        label.textColor = .label
        label.numberOfLines = 2
        return label
    }()
    
    private let currentIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .label
        return imageView
    }()
    
    private let currentTopRowStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.alignment = .top
        stackView.spacing = 12
        return stackView
    }()
    
    private let currentTextStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 6
        return stackView
    }()
    
    private let hourlyTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.textColor = .secondaryLabel
        label.text = "HOURLY FORECAST"
        return label
    }()
    
    private let hourlyContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.secondarySystemBackground.withAlphaComponent(0.75)
        view.layer.cornerRadius = 16
        view.layer.masksToBounds = true
        return view
    }()
    
    private let hourlyCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        return collectionView
    }()
    
    private let dailyTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.textColor = .secondaryLabel
        label.text = "3-DAY FORECAST"
        return label
    }()
    
    private let dailyContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.secondarySystemBackground.withAlphaComponent(0.75)
        view.layer.cornerRadius = 16
        view.layer.masksToBounds = true
        return view
    }()
    
    private let dailyStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 0
        return stackView
    }()
    
    private let loadingContainerView: UIView = {
        let view = UIView()
        view.isHidden = true
        return view
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    private let errorContainerView: UIView = {
        let view = UIView()
        view.isHidden = true
        return view
    }()
    
    private let errorTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        label.textColor = .label
        label.textAlignment = .center
        label.numberOfLines = 0
        label.text = "Couldn’t Load Weather"
        return label
    }()
    
    private let errorMessageLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .regular)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    private lazy var retryButton: UIButton = {
        let button = UIButton(type: .system)
        button.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        button.setTitle("Retry", for: .normal)
        button.addTarget(self, action: #selector(retryButtonTapped), for: .touchUpInside)
        return button
    }()
    
    // MARK: - Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupConstraints()
        configureCollectionView()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Public Methods
    
    func render(state: WeatherViewState) {
        switch state {
            case .loading:
                showLoading()
            case .error(let message):
                showError(message: message)
            case .content(let viewModel):
                showContent(viewModel: viewModel)
        }
    }
    
    // MARK: - Private Methods
    
    private func setupUI() {
        backgroundColor = .systemBackground
        
        addSubview(backgroundGradientView)
        addSubview(scrollView)
        addSubview(loadingContainerView)
        addSubview(errorContainerView)
        
        scrollView.addSubview(contentView)
        contentView.addSubview(contentStackView)
        
        contentStackView.addArrangedSubview(currentCardView)
        contentStackView.addArrangedSubview(hourlyTitleLabel)
        contentStackView.addArrangedSubview(hourlyContainerView)
        contentStackView.addArrangedSubview(dailyTitleLabel)
        contentStackView.addArrangedSubview(dailyContainerView)
        
        currentCardView.addSubview(currentStackView)
        currentStackView.addArrangedSubview(currentTopRowStackView)
        currentStackView.addArrangedSubview(feelsLikeLabel)
        currentStackView.addArrangedSubview(conditionLabel)
        
        currentTopRowStackView.addArrangedSubview(currentTextStackView)
        currentTopRowStackView.addArrangedSubview(currentIconImageView)
        
        currentTextStackView.addArrangedSubview(locationLabel)
        currentTextStackView.addArrangedSubview(temperatureLabel)
        
        hourlyContainerView.addSubview(hourlyCollectionView)
        
        dailyContainerView.addSubview(dailyStackView)
        
        loadingContainerView.addSubview(activityIndicator)
        
        errorContainerView.addSubview(errorTitleLabel)
        errorContainerView.addSubview(errorMessageLabel)
        errorContainerView.addSubview(retryButton)
    }
    
    private func configureCollectionView() {
        hourlyCollectionView.dataSource = self
        hourlyCollectionView.delegate = self
        hourlyCollectionView.register(WeatherHourlyCell.self,
                                      forCellWithReuseIdentifier: WeatherHourlyCell.reuseIdentifier)
    }
    
    private func showLoading() {
        scrollView.isHidden = true
        errorContainerView.isHidden = true
        loadingContainerView.isHidden = false
        activityIndicator.startAnimating()
    }
    
    private func showError(message: String) {
        activityIndicator.stopAnimating()
        loadingContainerView.isHidden = true
        scrollView.isHidden = true
        errorContainerView.isHidden = false
        errorMessageLabel.text = message
    }
    
    private func showContent(viewModel: WeatherScreenViewModel) {
        activityIndicator.stopAnimating()
        loadingContainerView.isHidden = true
        errorContainerView.isHidden = true
        scrollView.isHidden = false
        
        locationLabel.text = viewModel.current.locationTitle
        temperatureLabel.text = viewModel.current.temperatureText
        feelsLikeLabel.text = viewModel.current.feelsLikeText
        conditionLabel.text = viewModel.current.conditionText
        
        currentIconImageView.image = nil
        imageLoader.loadImage(urlString: viewModel.current.iconURLString) { [weak self] image in
            self?.currentIconImageView.image = image
        }
        
        hourlyItems = viewModel.hourly
        hourlyCollectionView.reloadData()
        
        dailyItems = viewModel.daily
        reloadDailyRows()
    }
    
    private func reloadDailyRows() {
        dailyStackView.arrangedSubviews.forEach { view in
            dailyStackView.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
        
        for (index, item) in dailyItems.enumerated() {
            let row = WeatherDailyRowView()
            row.configure(viewModel: item, imageLoader: imageLoader)
            dailyStackView.addArrangedSubview(row)
            
            if index < dailyItems.count - 1 {
                let separator = UIView()
                separator.backgroundColor = UIColor.separator.withAlphaComponent(0.35)
                dailyStackView.addArrangedSubview(separator)
                let scale = max(traitCollection.displayScale, 1.0)
                separator.heightAnchor.constraint(equalToConstant: 1.0 / scale).isActive = true
            }
        }
    }
    
    @objc private func retryButtonTapped() {
        delegate?.weatherViewDidTapRetry()
    }
}

// MARK: - UICollectionViewDataSource

extension WeatherView: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        hourlyItems.count
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: WeatherHourlyCell.reuseIdentifier,
                                                            for: indexPath) as? WeatherHourlyCell else {
            return UICollectionViewCell()
        }
        cell.configure(viewModel: hourlyItems[indexPath.item], imageLoader: imageLoader)
        return cell
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension WeatherView: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: 68, height: 92)
    }
}

// MARK: - Layout

private extension WeatherView {
    
    func setupConstraints() {
        backgroundGradientView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        contentStackView.translatesAutoresizingMaskIntoConstraints = false
        currentStackView.translatesAutoresizingMaskIntoConstraints = false
        hourlyCollectionView.translatesAutoresizingMaskIntoConstraints = false
        dailyStackView.translatesAutoresizingMaskIntoConstraints = false
        loadingContainerView.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        errorContainerView.translatesAutoresizingMaskIntoConstraints = false
        errorTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        errorMessageLabel.translatesAutoresizingMaskIntoConstraints = false
        retryButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            backgroundGradientView.topAnchor.constraint(equalTo: topAnchor),
            backgroundGradientView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundGradientView.trailingAnchor.constraint(equalTo: trailingAnchor),
            backgroundGradientView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            scrollView.topAnchor.constraint(equalTo: topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            
            contentStackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            contentStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            contentStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            contentStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24),
            
            currentStackView.topAnchor.constraint(equalTo: currentCardView.topAnchor, constant: 16),
            currentStackView.leadingAnchor.constraint(equalTo: currentCardView.leadingAnchor, constant: 16),
            currentStackView.trailingAnchor.constraint(equalTo: currentCardView.trailingAnchor, constant: -16),
            currentStackView.bottomAnchor.constraint(equalTo: currentCardView.bottomAnchor, constant: -16),
            
            currentIconImageView.widthAnchor.constraint(equalToConstant: 64),
            currentIconImageView.heightAnchor.constraint(equalToConstant: 64),
            
            hourlyCollectionView.topAnchor.constraint(equalTo: hourlyContainerView.topAnchor),
            hourlyCollectionView.leadingAnchor.constraint(equalTo: hourlyContainerView.leadingAnchor),
            hourlyCollectionView.trailingAnchor.constraint(equalTo: hourlyContainerView.trailingAnchor),
            hourlyCollectionView.bottomAnchor.constraint(equalTo: hourlyContainerView.bottomAnchor),
            hourlyCollectionView.heightAnchor.constraint(equalToConstant: 116),
            
            dailyStackView.topAnchor.constraint(equalTo: dailyContainerView.topAnchor, constant: 8),
            dailyStackView.leadingAnchor.constraint(equalTo: dailyContainerView.leadingAnchor),
            dailyStackView.trailingAnchor.constraint(equalTo: dailyContainerView.trailingAnchor),
            dailyStackView.bottomAnchor.constraint(equalTo: dailyContainerView.bottomAnchor, constant: -8),
            
            loadingContainerView.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor),
            loadingContainerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            loadingContainerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            loadingContainerView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            activityIndicator.centerXAnchor.constraint(equalTo: loadingContainerView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: loadingContainerView.centerYAnchor),
            
            errorContainerView.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor),
            errorContainerView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            errorContainerView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            errorContainerView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            errorTitleLabel.centerXAnchor.constraint(equalTo: errorContainerView.centerXAnchor),
            errorTitleLabel.centerYAnchor.constraint(equalTo: errorContainerView.centerYAnchor, constant: -40),
            errorTitleLabel.leadingAnchor.constraint(equalTo: errorContainerView.leadingAnchor),
            errorTitleLabel.trailingAnchor.constraint(equalTo: errorContainerView.trailingAnchor),
            
            errorMessageLabel.topAnchor.constraint(equalTo: errorTitleLabel.bottomAnchor, constant: 8),
            errorMessageLabel.leadingAnchor.constraint(equalTo: errorContainerView.leadingAnchor),
            errorMessageLabel.trailingAnchor.constraint(equalTo: errorContainerView.trailingAnchor),
            
            retryButton.topAnchor.constraint(equalTo: errorMessageLabel.bottomAnchor, constant: 16),
            retryButton.centerXAnchor.constraint(equalTo: errorContainerView.centerXAnchor)
        ])
    }
}
