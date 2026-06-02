//
//  PointOneEuroFilter.swift
//  AirTouch
//
//  Created by Aryan Pathak on 03/06/26.
//


import CoreGraphics
import QuartzCore

final class PointOneEuroFilter {

    private let xFilter: OneEuroFilter
    private let yFilter: OneEuroFilter

    init(
        frequency: Double = 30,
        minCutoff: Double = 1.0,
        beta: Double = 0.01
    ) {

        xFilter = OneEuroFilter(
            frequency: frequency,
            minCutoff: minCutoff,
            beta: beta
        )

        yFilter = OneEuroFilter(
            frequency: frequency,
            minCutoff: minCutoff,
            beta: beta
        )
    }

    func filter(
        _ point: CGPoint
    ) -> CGPoint {

        let timestamp =
            CACurrentMediaTime()

        return CGPoint(
            x: xFilter.filter(
                point.x,
                timestamp: timestamp
            ),
            y: yFilter.filter(
                point.y,
                timestamp: timestamp
            )
        )
    }
}
