//
//  ContentView.swift
//  AirTouch
//
//  Created by Aryan Pathak on 02/06/26.
//

import SwiftUI

struct ContentView: View {

    @StateObject
    private var vm = AirTouchViewModel()

    var body: some View {

        GeometryReader { geo in

            ZStack {

                CameraView(
                    session: vm.cameraManager.session
                )
                .ignoresSafeArea()

                if let point =
                    vm.indexTip {
                    VStack {
                        Circle()
                            .fill(.red)
                            .frame(
                                width: 30,
                                height: 30
                            )
                            .position(
                                x: point.x * geo.size.width,
                                y: point.y * geo.size.height
                            )
                        Text("Index")
                    }
                }

                if let point =
                    vm.thumbTip {

                    VStack {
                        Circle()
                            .fill(.blue)
                            .frame(
                                width: 30,
                                height: 30
                            )
                            .position(
                                x: point.x * geo.size.width,
                                y: point.y * geo.size.height
                            )
                        Text("Thumb")
                    }
                }
                
                if vm.isPinching {
                    VStack {
                        Text("Pinch")
                            .font(.largeTitle)
                            .bold()
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.black.opacity(0.5))
                            .cornerRadius(20)
                            .padding()
                    }
                }
            }
        }
//        .onAppear {
//
//            vm.cameraManager.startSession()
//        }
    }
}
