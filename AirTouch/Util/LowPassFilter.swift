//
//  LowPassFilter.swift
//  AirTouch
//
//  Created by Aryan Pathak on 03/06/26.
//


final class LowPassFilter {

    private var alpha: Double
    private var y: Double?
    private var s: Double?

    init(alpha: Double) {
        self.alpha = alpha
    }

    func filter(
        _ value: Double,
        alpha newAlpha: Double? = nil
    ) -> Double {

        if let newAlpha {
            alpha = newAlpha
        }

        let result: Double

        if let previous = s {
            result = alpha * value +
                (1.0 - alpha) * previous
        } else {
            result = value
        }

        y = value
        s = result

        return result
    }

    var lastFilteredValue: Double? {
        s
    }

    func reset() {
        y = nil
        s = nil
    }
}