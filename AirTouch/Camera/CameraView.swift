import SwiftUI
import AVFoundation

/// A SwiftUI view that displays a live camera preview for the provided AVCaptureSession.
/// This view is platform-agnostic at the call site and uses the appropriate hosting under the hood.
public struct CameraView: View {
    public let session: AVCaptureSession
    public var videoGravity: AVLayerVideoGravity

    public init(session: AVCaptureSession, videoGravity: AVLayerVideoGravity = .resizeAspectFill) {
        self.session = session
        self.videoGravity = videoGravity
    }

    public var body: some View {
        GeometryReader { _ in
            CameraPreviewHost(session: session, videoGravity: videoGravity)
                .clipped()
        }
        .ignoresSafeArea()
    }
}

// MARK: - Internal hosting views per platform

#if canImport(UIKit)
import UIKit

fileprivate struct CameraPreviewHost: UIViewRepresentable {
    let session: AVCaptureSession
    let videoGravity: AVLayerVideoGravity

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.videoPreviewLayer.session = session
        view.videoPreviewLayer.videoGravity = videoGravity
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {
        print("UpdateUIView called")
        if uiView.videoPreviewLayer.session !== session {
            uiView.videoPreviewLayer.session = session
        }
        if uiView.videoPreviewLayer.videoGravity != videoGravity {
            uiView.videoPreviewLayer.videoGravity = videoGravity
        }
    }
}

fileprivate final class PreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    override func layoutSubviews() {
        super.layoutSubviews()

        if let connection = videoPreviewLayer.connection {
            print("Preview connection found")

            if connection.isVideoRotationAngleSupported(0) {
                connection.videoRotationAngle = 0
            }
        }
    }

    var videoPreviewLayer: AVCaptureVideoPreviewLayer {
        return layer as! AVCaptureVideoPreviewLayer
    }
}

#elseif canImport(AppKit)
import AppKit

fileprivate struct CameraPreviewHost: NSViewRepresentable {
    let session: AVCaptureSession
    let videoGravity: AVLayerVideoGravity

    func makeNSView(context: Context) -> PreviewNSView {
        let view = PreviewNSView()
        view.videoPreviewLayer.session = session
        view.videoPreviewLayer.videoGravity = videoGravity
        return view
    }

    func updateNSView(_ nsView: PreviewNSView, context: Context) {
        if nsView.videoPreviewLayer.session !== session {
            nsView.videoPreviewLayer.session = session
        }
        if nsView.videoPreviewLayer.videoGravity != videoGravity {
            nsView.videoPreviewLayer.videoGravity = videoGravity
        }
    }
}

fileprivate final class PreviewNSView: NSView {
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        if layer == nil { layer = AVCaptureVideoPreviewLayer() }
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        wantsLayer = true
        if layer == nil { layer = AVCaptureVideoPreviewLayer() }
    }

    var videoPreviewLayer: AVCaptureVideoPreviewLayer {
        if let l = layer as? AVCaptureVideoPreviewLayer { return l }
        let newLayer = AVCaptureVideoPreviewLayer()
        layer = newLayer
        return newLayer
    }
}

#endif
