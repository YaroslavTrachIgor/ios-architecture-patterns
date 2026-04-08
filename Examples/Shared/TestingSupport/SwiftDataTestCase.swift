import XCTest
import SwiftData

/// Base XCTestCase subclass that provides an in-memory SwiftData container
/// and model context for deterministic, isolated testing.
///
/// Subclass this in any test target that needs SwiftData access.
/// The `Note` model class must be imported from the target under test.
///
/// Usage:
/// ```swift
/// final class MyTests: SwiftDataTestCase {
///     func testSomething() throws {
///         let note = Note(title: "Hello", content: "World")
///         context.insert(note)
///         try context.save()
///
///         let fetched = try context.fetch(FetchDescriptor<Note>())
///         XCTAssertEqual(fetched.count, 1)
///     }
/// }
/// ```
open class SwiftDataTestCase: XCTestCase {
    public var container: ModelContainer!
    public var context: ModelContext!

    /// Override this to provide additional model types if your schema has multiple entities.
    open var modelTypes: [any PersistentModel.Type] {
        []
    }

    open override func setUp() {
        super.setUp()
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        do {
            let schema = Schema(modelTypes)
            container = try ModelContainer(for: schema, configurations: config)
            context = ModelContext(container)
            context.autosaveEnabled = false
        } catch {
            XCTFail("Failed to create in-memory ModelContainer: \(error)")
        }
    }

    open override func tearDown() {
        context = nil
        container = nil
        super.tearDown()
    }
}

// MARK: - Convenience Helpers

extension SwiftDataTestCase {
    /// Insert a model and immediately save so it's queryable.
    public func insertAndSave<T: PersistentModel>(_ model: T) throws {
        context.insert(model)
        try context.save()
    }

    /// Fetch all instances of a given model type.
    public func fetchAll<T: PersistentModel>(_ type: T.Type) throws -> [T] {
        try context.fetch(FetchDescriptor<T>())
    }
}
