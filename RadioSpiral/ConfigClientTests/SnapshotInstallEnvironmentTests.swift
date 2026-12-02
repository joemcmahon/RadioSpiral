// RadioSpiral/ConfigClientTests/SnapshotInstallEnvironmentTests.swift
import XCTest
@testable import RadioSpiral

/// App Store screenshots come from Debug builds run by fastlane. Those must look like a
/// listener's copy: no server selector, no "Environment:" line, production stations.
final class SnapshotInstallEnvironmentTests: XCTestCase {

    func testADebugBuildRunByFastlaneCountsAsTheAppStore() {
        let arguments = ["/path/to/RadioSpiral", "-FASTLANE_SNAPSHOT", "YES", "-ui_testing"]
        XCTAssertEqual(InstallEnvironment.forDebugBuild(arguments: arguments), .appStore)
    }

    func testADebugBuildRunAnyOtherWayCountsAsXcode() {
        XCTAssertEqual(InstallEnvironment.forDebugBuild(arguments: ["/path/to/RadioSpiral"]), .xcode)
        XCTAssertEqual(InstallEnvironment.forDebugBuild(arguments: ["/path/to/RadioSpiral", "-stationServer", "test"]),
                       .xcode)
    }

    func testTheSnapshotEnvironmentHidesEverythingTestersSee() {
        let environment = InstallEnvironment.forDebugBuild(arguments: ["-FASTLANE_SNAPSHOT", "YES"])
        XCTAssertFalse(environment.allowsTestServer)
        XCTAssertEqual(StationServer.effective(selected: .test, environment: environment), .production)
        XCTAssertNil(StationServer.bannerLabel(for: .production, usingFallback: true, environment: environment))
        XCTAssertEqual(BuildInfo.text(version: "3.4.8", build: "90", commit: "abcd", environment: environment),
                       "Version 3.4.8 (90) abcd")
    }
}
