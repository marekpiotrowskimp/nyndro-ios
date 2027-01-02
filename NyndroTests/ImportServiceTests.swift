//
//  ImportServiceTests.swift
//  NyndroTests
//
//  Verifies how a backup is combined with the data already in the app
//

import XCTest
import SwiftData
@testable import Nyndro

@MainActor
final class ImportServiceTests: XCTestCase {
    
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }
    
    override func setUp() async throws {
        container = try ModelContainer(
            for: Practice.self, HistoryEntry.self, Reminder.self, UserSettings.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        context.insert(UserSettings())
    }
    
    override func tearDown() async throws {
        container = nil
    }
    
    func testMergeRestoresDeletedPractice() throws {
        let practice = try addPractice()
        let backup = try makeBackup()
        practice.isActive = false
        try context.save()
        
        let result = try merge(backup)
        
        XCTAssertEqual(result.practicesImported, 1)
        XCTAssertEqual(result.historyEntriesImported, 1)
        XCTAssertEqual(result.remindersImported, 1)
        let restored = try XCTUnwrap(fetch(Practice.self).first)
        XCTAssertEqual(try fetch(Practice.self).count, 1)
        XCTAssertTrue(restored.isActive)
        XCTAssertEqual(restored.progress, 108)
        XCTAssertEqual(restored.history.count, 1)
        XCTAssertEqual(restored.reminders.count, 1)
        XCTAssertEqual(try fetch(HistoryEntry.self).count, 1)
        XCTAssertEqual(try fetch(Reminder.self).count, 1)
    }
    
    func testMergeRestoresPracticeNextToDeletedOneWithSameName() throws {
        let practice = try addPractice()
        let backup = try makeBackup()
        context.delete(practice)
        context.insert(Practice(name: "Alpha", isActive: false))
        try context.save()
        
        XCTAssertEqual(try merge(backup).practicesImported, 1)
        XCTAssertEqual(try fetch(Practice.self).filter(\.isActive).map(\.progress), [108])
    }
    
    func testMergeKeepsExistingPractice() throws {
        let practice = try addPractice()
        let backup = try makeBackup()
        _ = practice.addRepetitions(21)
        try context.save()
        
        XCTAssertEqual(try merge(backup).practicesImported, 0)
        XCTAssertEqual(try fetch(Practice.self).map(\.progress), [129])
        XCTAssertEqual(try fetch(HistoryEntry.self).count, 2)
    }
    
    func testMergeKeepsRenamedPractice() throws {
        let practice = try addPractice()
        let backup = try makeBackup()
        practice.name = "Renamed"
        try context.save()
        
        XCTAssertEqual(try merge(backup).practicesImported, 0)
        XCTAssertEqual(try fetch(Practice.self).map(\.name), ["Renamed"])
    }
    
    func testMergeDoesNotBringBackPracticeDeletedBeforeBackup() throws {
        let practice = try addPractice()
        practice.isActive = false
        try context.save()
        
        XCTAssertEqual(try merge(makeBackup()).practicesImported, 0)
        XCTAssertEqual(try fetch(Practice.self).filter(\.isActive).count, 0)
    }
    
    func testInvalidFileLeavesDataUntouched() throws {
        _ = try addPractice()
        XCTAssertThrowsError(try ImportService(modelContext: context).importFromJSON(Data("{}".utf8), mode: .replace))
        XCTAssertEqual(try fetch(Practice.self).map(\.progress), [108])
    }
    
    // MARK: - Helpers
    
    private func addPractice() throws -> Practice {
        let practice = Practice(name: "Alpha")
        context.insert(practice)
        _ = practice.addRepetitions(108)
        context.insert(Reminder(practice: practice, scheduledDate: Date(), repeatType: .daily))
        try context.save()
        return practice
    }
    
    private func makeBackup() throws -> Data {
        try ExportService(modelContext: context).exportToJSON()
    }
    
    private func merge(_ backup: Data) throws -> ImportResult {
        try ImportService(modelContext: context).importFromJSON(backup, mode: .merge)
    }
    
    private func fetch<Model: PersistentModel>(_ type: Model.Type) throws -> [Model] {
        try context.fetch(FetchDescriptor<Model>())
    }
}
