//
//  CounterSessionStoreTests.swift
//  NyndroTests
//
//  Verifies remembering of unfinished counter sessions
//

import XCTest
@testable import Nyndro

final class CounterSessionStoreTests: XCTestCase {
    
    private let suiteName = "CounterSessionStoreTests"
    private let practiceID = UUID()
    private var store: CounterSessionStore!
    
    override func setUp() {
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        store = CounterSessionStore(defaults: defaults)
    }
    
    override func tearDown() {
        UserDefaults.standard.removePersistentDomain(forName: suiteName)
    }
    
    func testSavedSessionIsReadByAnotherStore() {
        let session = CounterSession(count: 216, duration: 90)
        store.save(session, for: practiceID)
        let other = CounterSessionStore(defaults: UserDefaults(suiteName: suiteName)!)
        XCTAssertEqual(other.session(for: practiceID), session)
    }
    
    func testSessionsOfPracticesAreSeparate() {
        let otherID = UUID()
        store.save(CounterSession(count: 1, duration: 1), for: practiceID)
        store.save(CounterSession(count: 2, duration: 2), for: otherID)
        store.remove(for: practiceID)
        XCTAssertNil(store.session(for: practiceID))
        XCTAssertEqual(store.session(for: otherID)?.count, 2)
    }
    
    func testEmptySessionIsNotKept() {
        store.save(CounterSession(count: 108, duration: 1), for: practiceID)
        store.save(CounterSession(count: 0, duration: 2), for: practiceID)
        XCTAssertNil(store.session(for: practiceID))
    }
    
    func testRemoveAll() {
        store.save(CounterSession(count: 108, duration: 1), for: practiceID)
        store.removeAll()
        XCTAssertNil(store.session(for: practiceID))
    }
}
