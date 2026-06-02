//
//  AirTouchViewModel.swift
//  AirTouch
//
//  Created by Aryan Pathak on 02/06/26.
//


import Foundation
import Combine

final class AirTouchViewModel: ObservableObject {

    let cameraManager = CameraManager()
    let handTracker = HandTrackingManager()

    @Published var indexTip: CGPoint?
    @Published var thumbTip: CGPoint?
    @Published var isPinching: Bool = false

    private var cancellables = Set<AnyCancellable>()

    init() {

        handTracker.$indexTip
            .receive(on: DispatchQueue.main)
            .assign(to: &$indexTip)

        handTracker.$thumbTip
            .receive(on: DispatchQueue.main)
            .assign(to: &$thumbTip)
        
        handTracker.$isPinching
            .receive(on: DispatchQueue.main)
            .assign(to: &$isPinching)

        cameraManager.framePublisher
            .sink { [weak self] buffer in
                self?.handTracker.processFrame(buffer)
            }
            .store(in: &cancellables)
    }
}
