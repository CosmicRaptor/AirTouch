import Foundation
import Combine

final class AirTouchViewModel: ObservableObject {

    let cameraManager = CameraManager()
    let handTracker = HandTrackingManager()

    private var cancellables =
        Set<AnyCancellable>()

    init() {

        cameraManager.framePublisher
            .sink { [weak self] buffer in

                self?.handTracker
                    .processFrame(buffer)

            }
            .store(in: &cancellables)
    }
}