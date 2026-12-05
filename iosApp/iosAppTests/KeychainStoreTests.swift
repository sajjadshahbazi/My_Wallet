import XCTest
@testable import My_Wallet

final class KeychainStoreTests: XCTestCase {

    private let store = KeychainStore()
    private let key = "unit_test_key"

    override func tearDown() {
        _ = store.removeSecret(key: key)
        _ = store.removeValue(key: key)
        super.tearDown()
    }

    func testSecretRoundTrip() {
        XCTAssertTrue(store.putSecret(key: key, secret: "value"))
        XCTAssertTrue(store.secretExists(key: key))
        XCTAssertEqual(store.getSecret(key: key), "value")
        XCTAssertTrue(store.removeSecret(key: key))
        XCTAssertFalse(store.secretExists(key: key))
        XCTAssertNil(store.getSecret(key: key))
    }

    func testPutSecretOverwritesExistingValue() {
        XCTAssertTrue(store.putSecret(key: key, secret: "first"))
        XCTAssertTrue(store.putSecret(key: key, secret: "second"))
        XCTAssertEqual(store.getSecret(key: key), "second")
    }

    func testValuesAreStoredSeparatelyFromSecrets() {
        XCTAssertTrue(store.putValue(key: key, value: "public"))
        XCTAssertNil(store.getSecret(key: key))
        XCTAssertEqual(store.getValue(key: key), "public")
    }

    func testRemovingMissingItemSucceeds() {
        XCTAssertTrue(store.removeSecret(key: "never_stored"))
        XCTAssertTrue(store.removeValue(key: "never_stored"))
    }
}
