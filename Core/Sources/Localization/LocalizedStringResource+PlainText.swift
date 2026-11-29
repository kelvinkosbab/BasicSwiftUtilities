//
//  LocalizedStringResource+PlainText.swift
//
//  Copyright © Kozinga. All rights reserved.
//

public import Foundation

// MARK: - LocalizedStringResource + PlainText

public extension LocalizedStringResource {

    /// The localized value with its Markdown parsed out, as a plain `String`.
    ///
    /// Catalog strings may contain inline Markdown. `Text` renders that as
    /// styling, which is right in most places but not everywhere: SwiftUI's
    /// `.help(_:)` asserts "Only unstyled text can be used with help(_:)" when
    /// handed styled `Text`, and `String(localized:)` keeps the literal
    /// Markdown characters. This parses the Markdown and keeps only the
    /// characters, so the result reads like the rendered text without styling.
    ///
    /// ```swift
    /// .help(Strings.Guidance.serviceDomainHint.plainText)
    /// ```
    var plainText: String {
        String(AttributedString(localized: self).characters)
    }
}
