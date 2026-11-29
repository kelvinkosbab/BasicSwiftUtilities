//
//  LocalizedStringResourcePlainTextTests.swift
//
//  Copyright © Kozinga. All rights reserved.
//

import Core
import Foundation
import Testing

// MARK: - LocalizedStringResourcePlainTextTests

/// Keys here have no catalog entry, so each key resolves to itself.
@Suite("LocalizedStringResource.plainText")
struct LocalizedStringResourcePlainTextTests {

    @Test("Drops inline Markdown so .help(_:) gets unstyled text")
    func stripsMarkdown() {
        let resource = LocalizedStringResource("Use `local.` for **home** networks.")
        #expect(resource.plainText == "Use local. for home networks.")
    }

    @Test("Leaves text without Markdown unchanged")
    func keepsPlainStrings() {
        let resource = LocalizedStringResource("Pick any unused port from 1024-65535.")
        #expect(resource.plainText == "Pick any unused port from 1024-65535.")
    }
}
