// This source file is part of the Swift.org open source project
//
// Copyright (c) 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors

import Foundation
import Testing
import EvolutionMetadataModel
@testable import EvolutionMetadataExtraction

@Suite
struct ImplementationValidationTests {
    @Test(arguments: [
        "https://github.com/swiftlang/swift/pull/1223",
        "See https://github.com/swiftlang/swift/pull/1223 for details",
        "First https://github.com/swiftlang/swift/pull/1223 and https://github.com/swiftlang/swift/pull/1224",
        "Implemented on main — https://github.com/swiftlang/swift/pull/1223",
        "www.github.com/swiftlang/swift/pull/1223",
    ])
    func bareURLs(_ value: String) {
        let proposal = extract(value)
        #expect(proposal.warnings?.filter { $0.code == 81 }.count == 1)
    }

    @Test(arguments: ["swiftlang/swift#1223", "See apple/swift#1223", "**swiftlang/swift#1223**"])
    func shorthands(_ value: String) {
        let proposal = extract(value)
        #expect(proposal.warnings?.filter { $0.code == 82 }.count == 1)
    }

    @Test(arguments: [
        "[swiftlang/swift#1223](https://github.com/swiftlang/swift/pull/1223)",
        "[https://github.com/swiftlang/swift/pull/1223](https://github.com/swiftlang/swift/pull/1223)",
        "<https://github.com/swiftlang/swift/pull/1223>",
        "[swiftlang/swift#1223][implementation]",
        "Available on `main` behind an experimental feature flag",
        "Example syntax: `swiftlang/swift#1223`",
        "Example syntax: `https://github.com/swiftlang/swift/pull/1223`",
        "Contact developer@example.com for details",
    ])
    func validNotesAndLinks(_ value: String) {
        let proposal = extract(value)
        #expect(proposal.warnings?.contains { $0.code == 81 || $0.code == 82 } != true)
    }

    @Test func mixedLinksAndNotes() {
        let proposal = extract("[PR](https://github.com/swiftlang/swift/pull/1223), https://github.com/swiftlang/swift/pull/1224 and swiftlang/swift#1225")
        #expect(proposal.warnings?.filter { $0.code == 81 || $0.code == 82 }.map(\.code) == [81, 82])
        #expect(proposal.implementation?.map(\.id) == ["1223"])
    }

    private func extract(_ implementation: String) -> Proposal {
        let spec = ProposalSpec(project: .swift, url: URL(fileURLWithPath: "/9999-test.md"), sha: "test", sortIndex: 0)
        return ProposalMetadataExtractor.extractProposalMetadata(from: """
            # Test

            * Proposal: [SE-9999](9999-test.md)
            * Implementation: \(implementation)

            [implementation]: https://github.com/swiftlang/swift/pull/1223
            """, proposalSpec: spec)
    }
}
