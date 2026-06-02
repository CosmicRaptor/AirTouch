//
//  HandTrackingManager.swift
//  AirTouch
//
//  Created by Aryan Pathak on 02/06/26.
//


import Foundation
import Vision
import Combine

final class HandTrackingManager: ObservableObject {

    @Published var indexTip: CGPoint?
    @Published var thumbTip: CGPoint?
    @Published var isPinching: Bool = false
    
    let pinchThreshold = 0.06
    
    private let indexFilter =
        PointOneEuroFilter(
            frequency: 30,
            minCutoff: 1.0,
            beta: 0.01
        )

    private let thumbFilter =
        PointOneEuroFilter(
            frequency: 30,
            minCutoff: 1.0,
            beta: 0.01
        )

    func processFrame(
        _ pixelBuffer: CVPixelBuffer
    ) {

        let request = VNDetectHumanHandPoseRequest()

        let handler = VNImageRequestHandler(
            cvPixelBuffer: pixelBuffer,
            orientation: .up
        )

        do {

            try handler.perform([request])

            guard let observation =
                request.results?.first
            else {
                return
            }
            

            let index =
                try observation.recognizedPoint(.indexTip)

            let thumb =
                try observation.recognizedPoint(.thumbTip)

            DispatchQueue.main.async {

                if index.confidence > 0.5 {

                    let rawPoint = CGPoint(
                        x: index.location.x,
                        y: 1 - index.location.y
                    )

                    let smoothedPoint =
                        self.indexFilter.filter(rawPoint)

                    self.indexTip = smoothedPoint
                }

                if thumb.confidence > 0.5 {

                    let rawPoint = CGPoint(
                        x: thumb.location.x,
                        y: 1 - thumb.location.y
                    )

                    let smoothedPoint =
                        self.thumbFilter.filter(rawPoint)

                    self.thumbTip = smoothedPoint
                }
                
                if self.indexTip != nil, self.thumbTip != nil {
                    let distance = EuclidianDistance.distance(p1: self.thumbTip!, p2: self.indexTip!)
                    if distance < self.pinchThreshold {
                        self.isPinching = true
                        return
                    }
                }
                self.isPinching = false
            }

        } catch {
            print(error)
        }
    }
}
