import XCTest

final class MiixUITests: XCTestCase {
    @MainActor func testMeasurementFlow() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.buttons["manualMeasurement"].waitForExistence(timeout: 10))
        capture("01-home", app)
        app.buttons["manualMeasurement"].tap()
        XCTAssertTrue(app.buttons["useVessel"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["503 ml"].exists)
        capture("02-manual", app)
        app.buttons["useVessel"].tap()
        XCTAssertTrue(app.buttons["targetVolume"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["50 ml 더 따라주세요"].exists)
        capture("04-pouring", app)
        app.buttons["목표 용량 10 ml 늘리기"].tap()
        XCTAssertTrue(app.staticTexts["60 ml 더 따라주세요"].exists)
        app.buttons["targetVolume"].tap()
        let volume = app.textFields["volumeEntry"]
        XCTAssertTrue(volume.waitForExistence(timeout: 5))
        volume.tap()
        let old = volume.value as? String ?? ""
        volume.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: old.count) + "250")
        app.buttons["적용"].tap()
        XCTAssertTrue(app.staticTexts["100 ml 더 따라주세요"].waitForExistence(timeout: 5))
        app.buttons["finishMeasurement"].tap()
        app.alerts.buttons["기록하기"].tap()
        XCTAssertTrue(app.buttons["기록했어요"].waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()
        app.navigationBars.buttons.firstMatch.tap()
        app.buttons["automaticMeasurement"].tap()
        XCTAssertTrue(app.buttons["correctDimensions"].waitForExistence(timeout: 5))
        capture("03-automatic", app)
        app.buttons["correctDimensions"].tap()
        XCTAssertTrue(app.navigationBars["치수 보정"].waitForExistence(timeout: 5))
        app.buttons["닫기"].tap()
        app.navigationBars.buttons.firstMatch.tap()
        app.tabBars.buttons["기록"].tap()
        XCTAssertTrue(app.staticTexts["250 ml"].waitForExistence(timeout: 5))
        app.terminate()
        app.launch()
        app.tabBars.buttons["기록"].tap()
        XCTAssertTrue(app.staticTexts["250 ml"].waitForExistence(timeout: 5))
    }

    @MainActor private func capture(_ name: String, _ app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
