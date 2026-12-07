import XCTest

final class PoseUpNavigationTests: XCTestCase {
    @MainActor
    func testOnboardingCanGoBackAndOpenStarterWithFrontCamera() {
        let app = launch(onboardingVersion: 0)
        let continueButton = app.buttons["Continue"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 8))
        app.buttons["Show me both"].tap()
        XCTAssertTrue(continueButton.isEnabled)
        continueButton.tap()

        let poseTitle = app.staticTexts["Find a pose for the moment"]
        XCTAssertTrue(poseTitle.waitForExistence(timeout: 5))
        app.buttons["Back"].tap()
        XCTAssertTrue(app.staticTexts["What would you like to shoot?"].waitForExistence(timeout: 5))
        XCTAssertTrue(continueButton.isEnabled)

        let titles = [
            "Find a pose for the moment",
            "Get into the frame",
            "Find your strongest shot",
            "Make the finishing touches",
            "Your first shoot is ready"
        ]
        for title in titles {
            continueButton.tap()
            XCTAssertTrue(app.staticTexts[title].waitForExistence(timeout: 5), title)
        }

        app.buttons["Try my first pose"].tap()
        let frontFromPose = app.buttons["camera.open.pose.front"]
        XCTAssertTrue(frontFromPose.waitForExistence(timeout: 6))
        if !frontFromPose.isHittable { app.swipeUp() }
        frontFromPose.tap()
        let switchButton = app.buttons["camera.switch"]
        XCTAssertTrue(switchButton.waitForExistence(timeout: 8))
        XCTAssertEqual(switchButton.label, "Switch to rear camera")
        app.buttons["camera.close"].tap()
        XCTAssertTrue(app.buttons["tab.Explore"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testDirectCameraEntriesAndTutorialReplay() {
        let app = launch(onboardingVersion: 2)
        let shoot = app.buttons["tab.Shoot"]
        XCTAssertTrue(shoot.waitForExistence(timeout: 8))
        shoot.tap()
        let switchButton = app.buttons["camera.switch"]
        for (entry, opposite) in [("front", "rear"), ("rear", "front")] {
            let camera = app.buttons["camera.open.\(entry)"]
            XCTAssertTrue(camera.waitForExistence(timeout: 5))
            camera.tap()
            XCTAssertTrue(switchButton.waitForExistence(timeout: 8))
            XCTAssertEqual(switchButton.label, "Switch to \(opposite) camera")
            if app.staticTexts["\(entry.capitalized) camera is unavailable on this device."].exists {
                switchButton.tap()
                waitForLabel("Switch to \(entry) camera", on: switchButton)
            }
            app.buttons["camera.close"].tap()
        }

        app.buttons["tab.You"].tap()
        app.buttons["onboarding.replay"].tap()
        XCTAssertTrue(app.buttons["Skip"].waitForExistence(timeout: 5))
        app.buttons["Skip"].tap()
        XCTAssertTrue(app.buttons["tab.Explore"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testPoseFiltersAndPhotosTabRespond() {
        let app = launch(onboardingVersion: 2)
        let poses = app.buttons["tab.Poses"]
        XCTAssertTrue(poses.waitForExistence(timeout: 8))
        poses.tap()
        XCTAssertTrue(app.staticTexts["116 poses"].waitForExistence(timeout: 5))
        app.buttons["Men"].tap()
        XCTAssertTrue(app.staticTexts["54 poses"].waitForExistence(timeout: 5))
        app.buttons["Seated"].tap()
        XCTAssertTrue(app.staticTexts["18 poses"].waitForExistence(timeout: 5))
        app.buttons["tab.Photos"].tap()
        XCTAssertTrue(app.buttons["Import photos"].waitForExistence(timeout: 5))
    }

    @MainActor
    private func waitForLabel(_ label: String, on element: XCUIElement) {
        let expectation = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label == %@", label), object: element)
        XCTAssertEqual(XCTWaiter.wait(for: [expectation], timeout: 5), .completed)
    }

    @MainActor
    private func launch(onboardingVersion: Int) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-poseup.onboardingVersion", String(onboardingVersion)]
        app.launch()
        return app
    }
}
