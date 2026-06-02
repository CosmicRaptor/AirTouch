//
//  OneEuroFilter.swift
//  AirTouch
//
//  Created by Aryan Pathak on 03/06/26.
//


import Foundation

final class OneEuroFilter {

    private var frequency: Double
    private var minCutoff: Double
    private var beta: Double
    private var derivativeCutoff: Double

    private let xFilter: LowPassFilter
    private let dxFilter: LowPassFilter

    private var lastTimestamp: TimeInterval?

    init(
        frequency: Double = 30,
        minCutoff: Double = 1.0,
        beta: Double = 0.01,
        derivativeCutoff: Double = 1.0
    ) {

        self.frequency = frequency
        self.minCutoff = minCutoff
        self.beta = beta
        self.derivativeCutoff = derivativeCutoff

        self.xFilter = LowPassFilter(
            alpha: OneEuroFilter.alpha(
                cutoff: minCutoff,
                frequency: frequency
            )
        )

        self.dxFilter = LowPassFilter(
            alpha: OneEuroFilter.alpha(
                cutoff: derivativeCutoff,
                frequency: frequency
            )
        )
    }

    func filter(
        _ value: Double,
        timestamp: TimeInterval
    ) -> Double {

        if let lastTimestamp {

            let dt = timestamp - lastTimestamp

            if dt > 0 {
                frequency = 1.0 / dt
            }
        }

        self.lastTimestamp = timestamp

        let previous =
            xFilter.lastFilteredValue

        let derivative: Double

        if let previous {
            derivative =
                (value - previous) * frequency
        } else {
            derivative = 0
        }

        let filteredDerivative =
            dxFilter.filter(
                derivative,
                alpha: Self.alpha(
                    cutoff: derivativeCutoff,
                    frequency: frequency
                )
            )

        let cutoff =
            minCutoff +
            beta * abs(filteredDerivative)

        return xFilter.filter(
            value,
            alpha: Self.alpha(
                cutoff: cutoff,
                frequency: frequency
            )
        )
    }

    func reset() {
        xFilter.reset()
        dxFilter.reset()
        lastTimestamp = nil
    }

    private static func alpha(
        cutoff: Double,
        frequency: Double
    ) -> Double {

        let te = 1.0 / frequency
        let tau = 1.0 / (2.0 * .pi * cutoff)

        return 1.0 / (1.0 + tau / te)
    }
}