import Foundation
import Vision
import Combine

final class HandTrackingManager: ObservableObject {

    @Published var indexTip: CGPoint?
    @Published var thumbTip: CGPoint?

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

                    self.indexTip = CGPoint(
                        x: index.location.x,
                        y: 1 - index.location.y
                    )
                }

                if thumb.confidence > 0.5 {

                    self.thumbTip = CGPoint(
                        x: thumb.location.x,
                        y: 1 - thumb.location.y
                    )
                }
            }

        } catch {
            print(error)
        }
    }
}