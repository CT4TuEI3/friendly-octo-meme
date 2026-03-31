//
//  WeatherModuleBuilder.swift
//  FriendlyOctoMeme
//
//  Created by CT4TuEI3 on 31.03.2026.
//

import UIKit

enum WeatherModuleBuilder {
    static func build() -> UIViewController {
        let weatherService: WeatherServiceProtocol = WeatherService(apiKey: WeatherAPIConfig.apiKey,
                                                                    urlSession: .shared)
        let presenter = WeatherPresenter(weatherService: weatherService,
                                         coordinates: WeatherAPIConfig.defaultCoordinates)
        let viewController = WeatherViewController(presenter: presenter)
        presenter.view = viewController
        return UINavigationController(rootViewController: viewController)
    }
}
