@testable import Cachi
import XCTest

final class ResultStoreBranchTests: XCTestCase {
    func testStatsTestsWithoutBranchIncludesEveryRun() {
        let tests = store.statsTests(target: "UITests", deviceModel: "iPhone 12", deviceOs: "26.2", windowSize: 20)

        XCTAssertEqual(tests.map(\.summaryIdentifier), ["unnamed-1", "develop-3", "develop-2", "feature-1", "develop-1"])
    }

    func testStatsTestsWithBranchOnlyIncludesThatBranchRuns() {
        let tests = store.statsTests(target: "UITests", deviceModel: "iPhone 12", deviceOs: "26.2", windowSize: 20, branch: "develop")

        XCTAssertEqual(tests.map(\.status), [.success, .failure, .success])
        XCTAssertEqual(tests.map(\.summaryIdentifier), ["develop-3", "develop-2", "develop-1"])
    }

    func testStatsTestsWithBranchAppliesTheWindowToThatBranchRuns() {
        let tests = store.statsTests(target: "UITests", deviceModel: "iPhone 12", deviceOs: "26.2", windowSize: 2, branch: "develop")

        XCTAssertEqual(tests.map(\.summaryIdentifier), ["develop-3", "develop-2"])
    }

    func testStatsTestsWithUnknownBranchIsEmpty() {
        let tests = store.statsTests(target: "UITests", deviceModel: "iPhone 12", deviceOs: "26.2", windowSize: 20, branch: "unknown")

        XCTAssertTrue(tests.isEmpty)
    }

    func testTestHistoryWithBranchOnlyIncludesThatBranchRuns() {
        let runs = store.testHistory(routeIdentifier: "route", limit: 51, branch: "develop")

        XCTAssertEqual(runs.map(\.identifier), ["develop-run-3", "develop-run-2", "develop-run-1"])
        XCTAssertEqual(Set(runs.compactMap(\.branchName)), ["develop"])
    }

    func testTestHistoryWithoutBranchIncludesEveryRun() {
        let runs = store.testHistory(routeIdentifier: "route", limit: 51)

        XCTAssertEqual(runs.count, 5)
    }

    func testAllBranchesListsTheBranchesWithMostRunsFirst() {
        XCTAssertEqual(store.allBranches(), ["develop", "feature/a"])
    }

    func testAllBranchesIsEmptyWhenNoRunHasABranch() throws {
        let baseUrl = try makeBaseUrl()
        let database = try Database(baseUrl: baseUrl)
        try insertRun(database, identifier: "run", branch: nil, startDate: 1, status: "success")

        XCTAssertEqual(ResultStore(database: database).allBranches(), [])
    }

    // Setup and helpers

    private var store: ResultStore!
    private var baseUrls = [URL]()

    override func setUpWithError() throws {
        let database = try Database(baseUrl: makeBaseUrl())
        try insertRun(database, identifier: "develop-run-1", branch: "develop", startDate: 1, status: "success")
        try insertRun(database, identifier: "feature-run-1", branch: "feature/a", startDate: 2, status: "failure")
        try insertRun(database, identifier: "develop-run-2", branch: "develop", startDate: 3, status: "failure")
        try insertRun(database, identifier: "develop-run-3", branch: "develop", startDate: 4, status: "success")
        try insertRun(database, identifier: "unnamed-run-1", branch: nil, startDate: 5, status: "failure")
        store = ResultStore(database: database)
    }

    override func tearDown() {
        store = nil
        baseUrls.forEach { try? FileManager.default.removeItem(at: $0) }
    }

    private func makeBaseUrl() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        baseUrls.append(url)
        return url
    }

    private func insertRun(_ database: Database, identifier: String, branch: String?, startDate: Double, status: String) throws {
        let summaryIdentifier = identifier.replacingOccurrences(of: "-run", with: "")
        try database.write { db in
            try db.run("""
            INSERT INTO result_bundle (identifier, test_start_date, test_end_date, total_execution_time, destinations,
                                       branch, ingested_at, source_xcresult_paths)
            VALUES (?, ?, ?, 1, 'iPhone 12 (26.2)', ?, 0, '');
            """, [.text(identifier), .real(startDate), .real(startDate + 1), branch.map { .text($0) } ?? .null])
            try db.run("""
            INSERT INTO test (result_identifier, xcresult_path, test_identifier, route_identifier, summary_identifier,
                              target_name, group_name, group_identifier, name, device_name, device_model, device_os,
                              device_identifier, start_date, duration, status)
            VALUES (?, '', 'test', 'route', ?, 'UITests', 'SomeUITests', 'SomeUITests', 'testSomething()', 'iPhone 12',
                    'iPhone 12', '26.2', 'device', ?, 10, ?);
            """, [.text(identifier), .text(summaryIdentifier), .real(startDate), .text(status)])
        }
    }
}
