//
//  EuclidianDistance.swift
//  AirTouch
//
//  Created by Aryan Pathak on 03/06/26.
//

import CoreGraphics

final class EuclidianDistance {
    
    static func distance(p1: CGPoint, p2: CGPoint) -> CGFloat {
        return sqrt(pow(p1.x - p2.x, 2) + pow(p1.y - p2.y, 2))
    }
}
