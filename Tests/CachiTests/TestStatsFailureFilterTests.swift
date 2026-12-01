@testable import Cachi
import XCTest

final class TestStatsFailureFilterTests: XCTestCase {
    func testFailedSinceKeepsTheTestsThatFailedFromThatDateOn() {
        let stats = [makeStats(name: "old", lastFailure: 99), makeStats(name: "exact", lastFailure: 100), makeStats(name: "recent", lastFailure: 150)]

        XCTAssertEqual(stats.failed(since: Date(timeIntervalSince1970: 100)).map(\.test_name), ["exact", "recent"])
    }

    func testFailedSinceLeavesOutTheTestsThatNeverFailed() {
        let stats = [makeStats(name: "never", lastFailure: nil), makeStats(name: "recent", lastFailure: 150)]

        XCTAssertEqual(stats.failed(since: Date(timeIntervalSince1970: 100)).map(\.test_name), ["recent"])
    }

    func testLastFailureSinceGoesBackTheGivenDays() {
        let now = Date(timeIntervalSince1970: 1_000_000)

        XCTAssertEqual(State.lastFailureSince(days: 10, now: now), Date(timeIntervalSince1970: 1_000_000 - 10 * 24 * 60 * 60))
    }

    func testLastFailureSinceDoesNotRestrictWithoutPositiveDays() {
        XCTAssertNil(State.lastFailureSince(days: nil))
        XCTAssertNil(State.lastFailureSince(days: 0))
        XCTAssertNil(State.lastFailureSince(days: -1))
    }

    private func makeStats(name: String, lastFailure: TimeInterval?) -> ResultBundle.TestStats {
        ResultBundle.TestStats(first_summary_identifier: name,
                               group_name: "SomeUITests",
                               test_name: name,
                               average_s: 10,
                               success_average_s: 10,
                               success_min_s: 10,
                               success_max_s: 10,
                               success_count: 1,
                               failure_min_s: 10,
                               failure_max_s: 10,
                               failure_count: lastFailure == nil ? 0 : 1,
                               success_ratio: lastFailure == nil ? 1 : 0.5,
                               execution_sequence: lastFailure == nil ? "S" : "FS",
                               last_failure_timestamp: lastFailure)
    }
}
