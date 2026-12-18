@testable import Cachi
import XCTest

final class ParseRequestsTests: XCTestCase {
    func testTheFirstRequestStartsParsing() {
        var requests = ParseRequests()

        XCTAssertTrue(requests.request())
        XCTAssertTrue(requests.isParsing)
    }

    func testARequestDuringAParseDoesNotStartAnotherOne() {
        var requests = ParseRequests()
        _ = requests.request()

        XCTAssertFalse(requests.request())
    }

    func testTheParseEndsAfterAPassWithoutRequests() {
        var requests = ParseRequests()
        _ = requests.request()

        XCTAssertFalse(requests.finishPass())
        XCTAssertFalse(requests.isParsing)
    }

    func testARequestDuringAPassMakesTheParseRunAnotherPass() {
        var requests = ParseRequests()
        _ = requests.request()
        _ = requests.request()

        XCTAssertTrue(requests.finishPass())
        XCTAssertTrue(requests.isParsing)
        XCTAssertFalse(requests.finishPass())
        XCTAssertFalse(requests.isParsing)
    }

    func testTheRequestsDuringOnePassShareOneExtraPass() {
        var requests = ParseRequests()
        _ = requests.request()
        _ = requests.request()
        _ = requests.request()

        XCTAssertTrue(requests.finishPass())
        XCTAssertFalse(requests.finishPass())
    }

    func testARequestAfterTheParseEndsStartsANewOne() {
        var requests = ParseRequests()
        _ = requests.request()
        _ = requests.finishPass()

        XCTAssertTrue(requests.request())
    }
}
