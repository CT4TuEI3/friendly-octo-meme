//
//  WeatherViewController.swift
//  FriendlyOctoMeme
//
//  Created by CT4TuEI3 on 31.03.2026.
//

import UIKit

protocol WeatherViewProtocol: AnyObject {
    func render(state: WeatherViewState)
}

final class WeatherViewController: UIViewController {
    
    // MARK: - Dependencies
    
    private let presenter: WeatherPresenterProtocol
    
    // MARK: - UI Elements
    
    private let mainView = WeatherView()
    
    // MARK: - Lifecycle
    
    init(presenter: WeatherPresenterProtocol) {
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func loadView() {
        view = mainView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        mainView.delegate = self
        presenter.viewDidLoad()
    }
}

// MARK: - WeatherViewProtocol

extension WeatherViewController: WeatherViewProtocol {
    func render(state: WeatherViewState) {
        title = "Weather"
        mainView.render(state: state)
    }
}

// MARK: - WeatherViewDelegate

extension WeatherViewController: WeatherViewDelegate {
    func weatherViewDidTapRetry() {
        presenter.didTapRetry()
    }
}
