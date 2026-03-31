//
//  TemperatureFormatting.swift
//  FriendlyOctoMeme
//
//  Created by CT4TuEI3 on 31.03.2026.
//

import Foundation

enum TemperatureFormatting {
    static func celsiusText(_ value: Double) -> String {
        let rounded = Int(value.rounded())
        return "\(rounded)°C"
    }
}
