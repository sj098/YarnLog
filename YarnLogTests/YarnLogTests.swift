//
//  YarnLogTests.swift
//  YarnLogTests
//
//  Created by Suvin Jeon on 11/12/25.
//

import XCTest
@testable import YarnLog

final class YarnStashTests: XCTestCase {
    
    var testYarn: YarnStash?
    
    override func setUp() {
        super.setUp()
    }
    
    override func tearDown() {
        testYarn = nil
        super.tearDown()
    }
    
    // MARK: - displayLength Tests
    
    // verify basic yards display works
    func testDisplayLengthInYards() {
        let testYarn =
        YarnStash(
                name: "testName",
                brand: "testBrand",
                yardage: 164,
                meterage: 0,
                weight: 50,
                dateAdded: Date.now,
                yarnColor: "Black",
                fiberContent: "testFiber",
                thickness: "Fingering",
                quantity: 1)
        let result = testYarn.displayLength(unit: "yards")
        XCTAssertEqual(result, "164 yards")
    }
    
    // verify basic meters display works
    func testDisplayLengthInMeters() {
        let testYarn =
        YarnStash(
                name: "testName",
                brand: "testBrand",
                yardage: 0,
                meterage: 150,
                weight: 50,
                dateAdded: Date.now,
                yarnColor: "Black",
                fiberContent: "testFiber",
                thickness: "Fingering",
                quantity: 1)
        let result = testYarn.displayLength(unit: "meters")
        XCTAssertEqual(result, "150 meters")
    }
    
    // verify yards to meters conversion logic
    func testConvertYardsToMeters() {
        let testYarn =
        YarnStash(
                name: "testName",
                brand: "testBrand",
                yardage: 164,
                weight: 50,
                dateAdded: Date.now,
                yarnColor: "Black",
                fiberContent: "testFiber",
                thickness: "Fingering",
                quantity: 1)
        let result = testYarn.displayLength(unit: "meters")
        XCTAssertEqual(result, "149 meters")
    }
    
    // verify meters to yards conversion logic
    func testConvertMetersToYards() {
        let testYarn =
        YarnStash(
                name: "testName",
                brand: "testBrand",
                meterage: 150,
                weight: 50,
                dateAdded: Date.now,
                yarnColor: "Black",
                fiberContent: "testFiber",
                thickness: "Fingering",
                quantity: 1)
        let result = testYarn.displayLength(unit: "yards")
        XCTAssertEqual(result, "164 yards")
    }
    
//    // MARK: - displayTotalLength Tests
//    
    func testDisplayTotalLengthInYards() {
        let testYarn =
        YarnStash(
                name: "testName",
                brand: "testBrand",
                yardage: 164,
                weight: 50,
                dateAdded: Date.now,
                yarnColor: "Black",
                fiberContent: "testFiber",
                thickness: "Fingering",
                quantity: 3)
        let result = testYarn.displayTotalLength(unit: "yards")
        XCTAssertEqual(result, "492 yards")
    }
    
    func testDisplayTotalLengthInMeters() {
        let testYarn =
        YarnStash(
                name: "testName",
                brand: "testBrand",
                meterage: 150,
                weight: 50,
                dateAdded: Date.now,
                yarnColor: "Black",
                fiberContent: "testFiber",
                thickness: "Fingering",
                quantity: 2)
        let result = testYarn.displayTotalLength(unit: "meters")
        XCTAssertEqual(result, "300 meters")
    }
    
    func testTotalLengthConversion() {
        let testYarn =
        YarnStash(
                name: "testName",
                brand: "testBrand",
                yardage: 164,
                weight: 50,
                dateAdded: Date.now,
                yarnColor: "Black",
                fiberContent: "testFiber",
                thickness: "Fingering",
                quantity: 2)
        let result = testYarn.displayTotalLength(unit: "meters")
        XCTAssertEqual(result, "299 meters")
    }
    
    func testTotalLengthWithZeroQuantity() {
        let testYarn =
        YarnStash(
                name: "testName",
                brand: "testBrand",
                yardage: 164,
                weight: 50,
                dateAdded: Date.now,
                yarnColor: "Black",
                fiberContent: "testFiber",
                thickness: "Fingering",
                quantity: 0)
        let result = testYarn.displayTotalLength(unit: "yards")
        XCTAssertEqual(result, "0 yards")
        // Setup yarn with quantity = 0
        // Call displayTotalLength
        // Assert returns "0 yards" or "0 meters"
    }
}
