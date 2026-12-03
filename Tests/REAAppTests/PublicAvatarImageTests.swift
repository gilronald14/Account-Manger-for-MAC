import AppKit
import Foundation
import XCTest
@testable import REA

final class PublicAvatarImageTests: XCTestCase {
    func testBoundedPNGDecodesAndOtherFormatsDoNot() throws {
        let bitmap = try XCTUnwrap(NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1, pixelsHigh: 1,
            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 4, bitsPerPixel: 32))
        bitmap.setColor(.clear, atX: 0, y: 0)
        let png = try XCTUnwrap(bitmap.representation(using: .png, properties: [:]))
        XCTAssertNotNil(boundedPublicAvatarImage(png))
        let opaque = try XCTUnwrap(NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1, pixelsHigh: 1,
            bitsPerSample: 8, samplesPerPixel: 3, hasAlpha: false, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 3, bitsPerPixel: 24))
        opaque.setColor(.black, atX: 0, y: 0)
        let jpeg = try XCTUnwrap(opaque.representation(using: .jpeg, properties: [:]))
        XCTAssertNil(boundedPublicAvatarImage(jpeg))
        XCTAssertNil(boundedPublicAvatarImage(Data(repeating: 0, count: 262_145)))
        XCTAssertNil(boundedPublicAvatarImage(Data([137, 80, 78, 71, 13, 10, 26, 10])))
    }

    func testOversizedImageDimensionsAreRejectedBeforeDisplay() throws {
        let bitmap = try XCTUnwrap(NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 257, pixelsHigh: 1,
            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 1028, bitsPerPixel: 32))
        let png = try XCTUnwrap(bitmap.representation(using: .png, properties: [:]))
        XCTAssertLessThan(png.count, 262_144)
        XCTAssertNil(boundedPublicAvatarImage(png))
    }
}
