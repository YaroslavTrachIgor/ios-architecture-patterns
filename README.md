<div align="center">

# iOS Architecture Patterns

**A practical guide to SwiftUI architecture patterns — same Notes app, four architectures, one SwiftData backend.**

[![Swift](https://img.shields.io/badge/Swift-5.9+-F05138?style=flat-square&logo=swift&logoColor=white)](https://swift.org)
[![Platform](https://img.shields.io/badge/Platform-iOS_17+-007AFF?style=flat-square&logo=apple&logoColor=white)](https://developer.apple.com/ios/)
[![SwiftData](https://img.shields.io/badge/SwiftData-Enabled-34C759?style=flat-square&logo=apple&logoColor=white)](https://developer.apple.com/xcode/swiftdata/)
[![License](https://img.shields.io/badge/License-MIT-yellow?style=flat-square)](LICENSE)
[![XCTest](https://img.shields.io/badge/Tests-XCTest-FF3B30?style=flat-square&logo=apple&logoColor=white)](https://developer.apple.com/documentation/xctest)

</div>

---

## Overview

This repository demonstrates how to build the **same Notes app** using four different architecture patterns in SwiftUI. Each implementation uses **SwiftData** for persistence and includes **XCTest** coverage, making it easy to compare patterns side-by-side.

Whether you're choosing an architecture for a new project or studying how different patterns handle the same requirements, this repo gives you concrete, runnable examples to learn from.

---

## Architectures at a Glance

| Pattern | Complexity | Testability | Scalability | Best For |
|:--------|:----------:|:-----------:|:-----------:|:---------|
| **MV** | Low | Moderate | Moderate | Prototypes, small apps |
| **MVVM** | Medium | High | High | Most SwiftUI apps |
| **Clean / VIPER** | High | Very High | Very High | Large teams, enterprise |
| **TCA / Redux** | Medium-High | Very High | High | Complex state management |

---

## MV (Model-View)

```
┌───────────────────────────────────────┐
│                 View                  │
│                                       │
│   @Query ←── SwiftData ──→ @Environment  │
│   (reads)                  (writes)   │
└───────────────────────────────────────┘
```

The **native SwiftUI** approach. Views directly query SwiftData with `@Query` and mutate through `ModelContext`. Minimal boilerplate, maximum simplicity.

| Pros | Cons |
|------|------|
| Zero abstraction overhead | Business logic lives in Views |
| Leverages SwiftUI's built-in capabilities | Harder to unit test |
| Fastest to prototype | Doesn't scale well to large teams |

> **Location:** [`Examples/MV/`](Examples/MV/)

---

## MVVM (Model-View-ViewModel)

```
┌────────┐       ┌──────────────┐       ┌───────────┐
│  View  │  ←→   │  ViewModel   │  ←→   │   Model   │
│        │       │  @Observable  │       │ SwiftData │
└────────┘       └──────────────┘       └───────────┘
```

The **most popular** SwiftUI pattern. ViewModels encapsulate business logic and state, keeping Views focused purely on presentation.

| Pros | Cons |
|------|------|
| Clear separation of concerns | Can lead to "Massive ViewModel" |
| ViewModels are easily testable | Extra layer of indirection |
| Familiar to most iOS developers | Binding boilerplate |

> **Location:** [`Examples/MVVM/`](Examples/MVVM/)

---

## Clean Architecture / VIPER

```
┌─────────────────────────────────────────────────┐
│              Presentation Layer                  │
│   ┌────────┐       ┌──────────────┐             │
│   │  View  │  ←→   │  ViewModel   │             │
│   └────────┘       └──────┬───────┘             │
├────────────────────────────┼────────────────────┤
│                Domain Layer                      │
│   ┌──────────┐      ┌─────┴──────────┐          │
│   │ Entities │      │   Use Cases    │          │
│   └──────────┘      └─────┬──────────┘          │
│                      ┌─────┴──────────┐          │
│                      │   Protocols    │          │
├──────────────────────┼────────────────┼─────────┤
│                   Data Layer                     │
│   ┌────────────────────┴────────────────┐       │
│   │       Repository Implementation      │       │
│   │             (SwiftData)              │       │
│   └─────────────────────────────────────┘       │
└─────────────────────────────────────────────────┘
```

**Enterprise-grade** separation with distinct layers. The domain logic is completely isolated from frameworks, enabling maximum testability through protocol-based dependency injection.

| Pros | Cons |
|------|------|
| Highly testable with mock injection | More boilerplate code |
| Framework-independent domain layer | Steeper learning curve |
| Scales to large teams and features | Over-engineering for small apps |

> **Location:** [`Examples/Clean/`](Examples/Clean/)

---

## TCA / Redux

```
┌────────┐  Action   ┌─────────┐  new State  ┌────────┐
│  View  │ ────────→ │ Reducer │ ──────────→ │ Store  │
│        │ ←──────── │         │             │(State) │
└────────┘   State   └────┬────┘             └────────┘
                          │
                     ┌────┴────┐
                     │ Effect  │
                     │ (async) │
                     └─────────┘
```

**Unidirectional data flow** inspired by Redux and [The Composable Architecture](https://github.com/pointfreeco/swift-composable-architecture). All state mutations go through pure reducer functions, making behavior completely predictable and testable.

| Pros | Cons |
|------|------|
| Predictable state transitions | Verbose action/state boilerplate |
| Reducers are pure functions — trivial to test | Learning curve for the pattern |
| Side effects are explicit and controlled | Overkill for simple screens |

> **Location:** [`Examples/TCA/`](Examples/TCA/)

---

## Project Structure

```
ios-architecture-patterns/
├── README.md
├── LICENSE
├── Examples/
│   ├── Shared/
│   │   └── TestingSupport/
│   │       └── SwiftDataTestCase.swift
│   │
│   ├── MV/
│   │   ├── NotesApp/
│   │   │   ├── NotesApp.swift
│   │   │   ├── Models/
│   │   │   └── Views/
│   │   └── NotesAppTests/
│   │
│   ├── MVVM/
│   │   ├── NotesApp/
│   │   │   ├── NotesApp.swift
│   │   │   ├── Models/
│   │   │   ├── ViewModels/
│   │   │   └── Views/
│   │   └── NotesAppTests/
│   │
│   ├── Clean/
│   │   ├── NotesApp/
│   │   │   ├── NotesApp.swift
│   │   │   ├── Domain/
│   │   │   │   ├── Entities/
│   │   │   │   ├── Protocols/
│   │   │   │   └── UseCases/
│   │   │   ├── Data/
│   │   │   │   ├── Models/
│   │   │   │   └── Repositories/
│   │   │   └── Presentation/
│   │   │       ├── ViewModels/
│   │   │       └── Views/
│   │   └── NotesAppTests/
│   │
│   └── TCA/
│       ├── NotesApp/
│       │   ├── NotesApp.swift
│       │   ├── Models/
│       │   ├── Core/
│       │   ├── Features/
│       │   └── Views/
│       └── NotesAppTests/
```

---

## Getting Started

### Requirements

- **Xcode 15.0+**
- **iOS 17.0+**
- **Swift 5.9+**

### Running an Example

1. Clone this repository:
   ```bash
   git clone https://github.com/your-username/ios-architecture-patterns.git
   ```
2. Open any example folder in Xcode
3. Create a new Xcode project (iOS App, SwiftUI, SwiftData)
4. Replace the generated source files with the example files
5. Build and run

> Each example is self-contained. You can copy any pattern's files directly into a fresh Xcode project.

---

## SwiftData Integration

All examples persist notes using **SwiftData** with the same underlying data model:

```swift
@Model
final class Note {
    var id: UUID
    var title: String
    var content: String
    var createdAt: Date
    var updatedAt: Date
}
```

Key SwiftData features demonstrated across the examples:

- `@Model` macro for schema definition
- `@Query` for reactive, sorted data fetching
- `ModelContainer` and `ModelContext` lifecycle
- In-memory containers for deterministic testing

---

## Testing Strategy

Each architecture includes XCTest coverage demonstrating pattern-specific testing strategies.

| Pattern | What's Tested | Strategy |
|:--------|:-------------|:---------|
| **MV** | Model CRUD operations | In-memory SwiftData container |
| **MVVM** | ViewModel business logic | In-memory SwiftData container |
| **Clean** | Use Cases and domain logic | Mock repository injection |
| **TCA** | Reducer state transitions | Pure function assertions |

### Shared XCTest Extension

The `SwiftDataTestCase` base class (in `Examples/Shared/`) provides reusable setup for any test that needs a SwiftData container:

```swift
class SwiftDataTestCase: XCTestCase {
    var container: ModelContainer!
    var context: ModelContext!

    override func setUp() {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try! ModelContainer(for: Note.self, configurations: config)
        context = ModelContext(container)
    }
}
```

---

## When to Use What

```
Small personal app?                    → MV
────────────────────────────────────────
Standard production app?               → MVVM
────────────────────────────────────────
Large app, multiple teams?             → Clean / VIPER
────────────────────────────────────────
Complex state, many side effects?      → TCA / Redux
```

---

## Contributing

Contributions are welcome! If you'd like to add another architecture pattern or improve an existing example:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/new-pattern`)
3. Commit your changes (`git commit -m 'Add new pattern example'`)
4. Push to the branch (`git push origin feature/new-pattern`)
5. Open a Pull Request

---

## License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

---

<div align="center">

**Built for the SwiftUI community**

[Back to Top](#ios-architecture-patterns)

</div>
