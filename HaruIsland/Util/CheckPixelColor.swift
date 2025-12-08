//
//  CheckPixelColor.swift
//  HaruIsland
//
//  Created by Angelo Andrioli Netho on 08/12/25.
//

import UIKit

func isPixelTargetGreen(at point: CGPoint, in image: UIImage) -> Bool {
    guard let cgImage = image.cgImage else { return false }
    
    let width = cgImage.width
    let height = cgImage.height
    
    let x = Int(point.x)
    let y = Int(point.y)
    
    guard x >= 0, x < width, y >= 0, y < height else { return false }
    
    guard let dataProvider = cgImage.dataProvider,
          let data = dataProvider.data else { return false }
    
    let ptr: UnsafePointer<UInt8> = CFDataGetBytePtr(data)
    
    let bytesPerPixel = 4
    let bytesPerRow = cgImage.bytesPerRow
    
    let offset = y * bytesPerRow + x * bytesPerPixel
    
    let b = ptr[offset + 0]
    let g = ptr[offset + 1]
    let r = ptr[offset + 2]
    
    return r == 4 && g == 128 && b == 0
}
