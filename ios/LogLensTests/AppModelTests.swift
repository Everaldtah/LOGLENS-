import XCTest
import LogLensKit
@testable import LogLens

@MainActor
final class AppModelTests: XCTestCase {
    func testLoadTenantsSelectsPrimaryTenant() async {
        let model = AppModel(api: MockAPIClient())
        await model.loadTenants()
        XCTAssertEqual(model.selectedTenant?.id, MockData.primaryTenantID)
    }

    func testLoadTenantsFailureShowsError() async {
        let model = AppModel(api: MockAPIClient(failure: .offline))
        await model.loadTenants()
        guard case .failed(let error) = model.tenants else { return XCTFail("Expected failure") }
        XCTAssertEqual(error, .offline)
    }

    func testLoadableKeepsPreviousValueOnRefreshFailure() async {
        let result = await loadable(from: .loaded(42)) { () async throws -> Int in throw APIError.offline }
        XCTAssertEqual(result.value, 42)
    }

    func testLoadableWrapsUnknownErrors() async {
        struct Boom: Error {}
        let result: Loadable<Int> = await loadable { throw Boom() }
        guard case .failed(.server) = result else { return XCTFail("Expected server error") }
    }
}
