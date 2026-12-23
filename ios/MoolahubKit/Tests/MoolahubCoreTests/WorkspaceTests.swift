import Testing

@testable import MoolahubCore

/// Workspace checks. They guard the package settings, not product behaviour.
@Suite struct WorkspaceTests {
    /// `#if swift(>=6.0)` is true only when the Swift 6 language mode is on. If someone lowers
    /// the mode in Package.swift, data races stop being compile errors and this test fails.
    @Test func packageIsCompiledInSwift6LanguageMode() {
        #if swift(>=6.0)
            let isSwift6Mode = true
        #else
            let isSwift6Mode = false
        #endif
        #expect(isSwift6Mode)
    }
}
