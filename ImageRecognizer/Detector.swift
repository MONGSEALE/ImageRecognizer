//
//  Classifier.swift
//  ImageRecognizer
//
//  Created by 황동혁 on 8/7/25.
//

import Foundation
import Vision
import CoreImage

class Detector: ObservableObject {
    @Published var result: String?
    @Published var confidence: Float?
    @Published var isAnalyzing = false
    
    public func detect(ciImage: CIImage) {
        print("실행")
        isAnalyzing = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            guard let model = try? VNCoreMLModel(for: MobileNetV2(configuration: MLModelConfiguration()).model) else {
                DispatchQueue.main.async {
                    self.isAnalyzing = false
                }
                return
            }
            
            let request = VNCoreMLRequest(model: model) { request, error in
                guard error == nil,
                      let results = request.results as? [VNClassificationObservation],
                      let firstResult = results.first else {
                    DispatchQueue.main.async {
                        self.isAnalyzing = false
                    }
                    return
                }
                
                DispatchQueue.main.async {
                    self.confidence = firstResult.confidence
                    self.result = firstResult.identifier
                    self.isAnalyzing = false
                }
            }
            
            let handler = VNImageRequestHandler(ciImage: ciImage, options: [:])
            try? handler.perform([request])
        }
    }
}
