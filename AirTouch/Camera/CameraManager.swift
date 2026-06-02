//
//  CameraManager.swift
//  AirTouch
//
//  Created by Aryan Pathak on 02/06/26.
//

import Foundation
import AVFoundation
import Combine

final class CameraManager: NSObject, ObservableObject {
    let session = AVCaptureSession()
    let framePublisher = PassthroughSubject<CVPixelBuffer, Never>()
    
    private let videoOutput = AVCaptureVideoDataOutput()
    
    private let sessionQueue = DispatchQueue(
        label: "com.airtouch.camera"
    )
    
    @Published var isAuthorized = false
    
    override init() {
        super.init()
        checkPermissions()
    }
    
    private func checkPermissions() {
        
        switch AVCaptureDevice.authorizationStatus(for: .video) {
            
        case .authorized:
            isAuthorized = true
            setupCamera()
            
        case .notDetermined:
            
            AVCaptureDevice.requestAccess(for: .video) { granted in
                
                DispatchQueue.main.async {
                    self.isAuthorized = granted
                    
                    if granted {
                        self.setupCamera()
                    }
                }
            }
            
        default:
            isAuthorized = false
        }
    }
    
    private func setupCamera() {
        
        sessionQueue.async {
            
            self.session.beginConfiguration()
            
            guard let camera =
                    AVCaptureDevice.default(
                        .builtInWideAngleCamera,
                        for: .video,
                        position: .back
                    )
            else {
                return
            }
            
            do {
                
                let input = try AVCaptureDeviceInput(
                    device: camera
                )
                
                if self.session.canAddInput(input) {
                    self.session.addInput(input)
                }
                
            } catch {
                print(error)
                return
            }
            
            self.videoOutput.videoSettings = [
                kCVPixelBufferPixelFormatTypeKey as String:
                    kCVPixelFormatType_32BGRA
            ]
            
            self.videoOutput.setSampleBufferDelegate(
                self,
                queue: self.sessionQueue
            )
            
            if self.session.canAddOutput(self.videoOutput) {
                self.session.addOutput(self.videoOutput)
            }
            
            if let connection = self.videoOutput.connection(with: .video) {
                print("FOUND VIDEO CONNECTION")

                if connection.isVideoRotationAngleSupported(0) {
                    print("Rotation supported")
                    connection.videoRotationAngle = 0
                }
            }
            
            self.session.commitConfiguration()
            self.session.startRunning()
        }
    }
    
    func startSession() {
        
        sessionQueue.async {
            
            if !self.session.isRunning {
                self.session.startRunning()
            }
        }
    }
    
    func stopSession() {
        
        sessionQueue.async {
            
            if self.session.isRunning {
                self.session.stopRunning()
            }
        }
    }}

extension CameraManager:
    AVCaptureVideoDataOutputSampleBufferDelegate {
    
    func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        
        guard let pixelBuffer =
                CMSampleBufferGetImageBuffer(sampleBuffer)
        else {
            return
        }
        
        framePublisher.send(pixelBuffer)
    }
}
