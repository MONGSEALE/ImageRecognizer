//
//  CameraManager.swift
//  ImageRecognizer
//
//  Created by 황동혁 on 8/7/25.
//


import AVFoundation
import UIKit

class CameraManager: NSObject, ObservableObject {
    @Published var session = AVCaptureSession()
    @Published var hasPermission : Bool = false
    private var photoOutput = AVCapturePhotoOutput()
    private var photoCaptureDelegate: NSObject?
    
    override init() {
        super.init()
        checkPermission()
    }
    
    func checkPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            DispatchQueue.main.async {
                self.hasPermission = true
                self.setupCamera()
            }
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    self.hasPermission = granted
                    if granted {
                        self.setupCamera()
                    }
                }
            }
        default:
            DispatchQueue.main.async {
                self.hasPermission = false
            }
        }
    }
    
    func openAppSetting() {
         guard let url = URL(string: UIApplication.openSettingsURLString),
               UIApplication.shared.canOpenURL(url) else { return }
         UIApplication.shared.open(url, options: [:], completionHandler: nil)
     }
    
    func setupCamera() {
        DispatchQueue.global(qos: .userInitiated).async {
            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                  let input = try? AVCaptureDeviceInput(device: device),
                  self.session.canAddInput(input) else { return }
            
            self.session.addInput(input)
            
            // 사진 출력 추가
            if self.session.canAddOutput(self.photoOutput) {
                self.session.addOutput(self.photoOutput)
            }
            
            self.session.startRunning()
        }
    }
    
    // 현재 화면 캡처 함수
    func capturePhoto(completion: @escaping (CIImage?) -> Void) {
         let settings = AVCapturePhotoSettings()
         class PhotoCaptureDelegate: NSObject, AVCapturePhotoCaptureDelegate {
             let completion: (CIImage?) -> Void

             init(completion: @escaping (CIImage?) -> Void) {
                 self.completion = completion
             }

             func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
                 guard error == nil,
                       let imageData = photo.fileDataRepresentation(),
                       let uiImage = UIImage(data: imageData),
                       let ciImage = CIImage(image: uiImage) else {
                     completion(nil)
                     return
                 }
                 completion(ciImage)
             }
         }

         // 속성에 할당 (strong reference 유지)
         let delegate = PhotoCaptureDelegate(completion: completion)
         self.photoCaptureDelegate = delegate
         photoOutput.capturePhoto(with: settings, delegate: delegate)
     }
}
