//
//  ContentView.swift
//  ImageRecognizer
//
//  Created by 황동혁 on 8/7/25.
//

import SwiftUI
import PhotosUI

struct ContentView: View {
    @StateObject private var cameraManager = CameraManager()
    @StateObject private var detector = Detector()
    
    var body: some View {
        ZStack {
            if(cameraManager.hasPermission == true){
                ZStack {
                    CameraPreviewView(session: cameraManager.session)
                        .ignoresSafeArea()
                    
                    VStack {
                        Spacer()
                        
                        // 분석 결과 표시
                        if detector.isAnalyzing {
                            VStack {
                                ProgressView()
                                    .scaleEffect(1.5)
                                Text("분석 중...")
                                    .foregroundColor(.white)
                                    .padding(.top, 8)
                            }
                            .padding()
                            .background(Color.black.opacity(0.7))
                            .cornerRadius(10)
                            .padding(.bottom, 20)
                        } else if let result = detector.result, let confidence = detector.confidence {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("분석 결과:\(result)")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                Text("신뢰도: \(String(format: "%.1f%%", confidence * 100))")
                                    .foregroundColor(.white)
                            }
                            .padding()
                            .background(Color.black.opacity(0.7))
                            .cornerRadius(10)
                            .padding(.bottom, 20)
                        }
                        
                        Button {
                            // 현재 화면 캡처 및 분석
                            cameraManager.capturePhoto { ciImage in
                                if let ciImage = ciImage {
                                    detector.detect(ciImage: ciImage)
                                }
                            }
                        } label: {
                            Text("분석하기")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 30)
                                .padding(.vertical, 15)
                                .background(Color.blue)
                                .cornerRadius(25)
                        }
                        .disabled(detector.isAnalyzing)
                        .padding(.bottom, 50)
                    }
                }
            }
            else{
                VStack{
                    Text("권한을 허용해주세요")
                    Button{
                        cameraManager.openAppSetting()
                    } label: {
                        Text("권한 허용하기")
                    }
                }
            }
        }
        .onAppear {
            cameraManager.checkPermission()
        }
    }
}



#Preview {
    ContentView()
}
