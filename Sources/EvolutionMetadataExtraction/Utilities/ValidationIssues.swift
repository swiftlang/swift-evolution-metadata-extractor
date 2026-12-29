// This source file is part of the Swift.org open source project
//
// Copyright (c) 2024 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors

import Foundation
import EvolutionMetadataModel

// VALIDATION ENHANCEMENTS: After validation enhancements, consider moving the full list of known issues to EvolutionMetadataModel as an extension to Proposal.Issue. Possibly then add ValidationIssue as a typealias.

extension Proposal.Issue {

    // MARK: - Document-Level Errors
    // VALIDATION ENHANCEMENTS: Consider making a stronger 'unable to fetch or read proposal' statement
    static let proposalContainsNoContent = Proposal.Issue(
        kind: .error,
        code: 1,
        message: "Proposal contains no content."
    )

    static let emptyMarkdownFile = Proposal.Issue(
        kind: .error,
        code: 2,
        message: "Proposal Markdown file is empty."
    )

    static let missingMetadataFields = Proposal.Issue(
        kind: .error,
        code: 3,
        message: "Missing list of metadata fields."
    )

    // MARK: - Heading Errors

    // MARK: - Title
    // TODO: title missing = 10
    // TODO: title wrong heading level = 11
    
    // MARK: - Summary of changes
    // TODO: summary missing = 20
    // TODO: summary wrong heading level = 21
    // TODO: summary too long = 22
    // TODO: summary multiple paragraphs = 23

    // MARK: - Header Field Errors

    // MARK: - Proposal
    static let missingProposalField = Proposal.Issue(
        kind: .error,
        code: 30,
        message: "Missing proposal field."
    )

    static let missingProposalIDLink = Proposal.Issue(
        kind: .error,
        code: 31,
        message: "Missing proposal ID link [SE-NNNN](NNNN-filename.md)."
    )

    static let proposalIDWrongDigitCount = Proposal.Issue(
        kind: .error,
        code: 32,
        message: "Proposal ID must include four decimal digits."
    )

    static let proposalIDHasExtraMarkup = Proposal.Issue(
        kind: .warning,
        code: 33,
        message: "Proposal ID contains extra markup; expected a link with plaintext contents."
    )

    static let invalidProposalIDLink = Proposal.Issue(
        kind: .error,
        code: 34,
        message: "Proposal ID link must be a relative link [SE-NNNN](NNNN-filename.md)."
    )

    static let reservedProposalID = Proposal.Issue(
        kind: .error,
        code: 35,
        message: "Missing valid proposal ID; SE-0000 is reserved."
    )

    static func incorrectProposalLinkFilename(id: String, filename: String) -> Proposal.Issue {
        Proposal.Issue(
            kind: .error,
            code: 36,
            message: "Proposal link does not match proposal file name.",
            suggestion: """
                Change the Proposal header field to:
                    * Proposal: [\(id)](\(filename))
                """
        )
    }

    // MARK: - Author
    static let missingAuthors = Proposal.Issue(
        kind: .error,
        code: 40,
        message: "Missing author(s)."
    )

    static let authorsHaveExtraMarkup = Proposal.Issue(
        kind: .error,
        code: 41,
        message: "Author name contains extra markup; expected a link with plaintext contents."
    )

    static let authorMissingProfileLink = Proposal.Issue(
        kind: .error,
        code: 42,
        message: "Author missing link."
    )

    static let invalidAuthorLink = Proposal.Issue(
        kind: .warning,
        code: 43,
        message: "Author's link doesn't refer to a GitHub profile. Link removed."
    )

    // MARK: - Review Manager
    static let missingReviewManagers = Proposal.Issue(
        kind: .error,
        code: 50,
        message: "Missing review manager(s)."
    )

    // Currently unused.
    // Consider changing to reviewManagersHaveExtraMarkup to mirror author error
    static let multipleReviewManagers = Proposal.Issue(
        kind: .warning,
        code: 51,
        message: "Multiple review managers listed without profile links."
    )

    static let reviewManagerMissingProfileLink = Proposal.Issue(
        kind: .error,
        code: 52,
        message: "Review manager missing profile link."
    )

    static let invalidReviewManagerLink = Proposal.Issue(
        kind: .warning,
        code: 53,
        message: "Review manager's link doesn't refer to a GitHub profile. Link removed."
    )

    // MARK: - Status
    static let missingStatus = Proposal.Issue(
        kind: .error,
        code: 60,
        message: "Status field missing."
    )

    static let invalidStatus = Proposal.Issue(
        kind: .error,
        code: 61,
        message: "Invalid proposal status."
    )

    static let missingOrInvalidImplementedVersion = Proposal.Issue(
        kind: .error,
        code: 62,
        message: "Missing or invalid Swift version number for an implemented proposal."
    )

    static let missingOrInvalidReviewDates = Proposal.Issue(
        kind: .error,
        code: 63,
        message: "Missing or invalid dates for a review period.",
        suggestion: """
            Review date ranges:
                - Include the year
                - Use full month names
                - Separate dates by a hyphen or three periods
                - Can include leading zero for single digit days
                - For dates in the same year, only a trailing year is required
                - For dates in the same month, only a leading month is required

            Correctly Formatted Examples:
                March 3-15, 2026
                July 01 - July 09, 2026
                September 29...October 13, 2024
                December 12, 2025...January 09, 2026
            """
    )

    private static func malformedImplementationVersionSuggestion(source: String, diagnostics: DiagnosticMessageSet) -> String {
        """
        The string '\(source)' is not formatted correctly.
        The version string should be of the form 'Swift X.X' or 'Swift Next'
        """
        +
        (diagnostics.isEmpty ? "\n" : "\n\nAdditional Notes:\n" + diagnostics.reduce(into: "", { $0 += "- \($1.rawValue)\n" }))
        +
        """
        
        Correctly Formatted Examples:
            Swift 6.0
            Swift 5.10
            Swift 5.6.3
            Swift 4.3
            Swift Next
        """
    }

    static let malformedImplementationVersionCode = 64
    static func malformedImplementationVersion(source: String, diagnostics: DiagnosticMessageSet) -> Proposal.Issue {
        Proposal.Issue(
            kind: .error,
            code: malformedImplementationVersionCode,
            message: "Malformed implemented version string",
            suggestion: malformedImplementationVersionSuggestion(source: source, diagnostics: diagnostics)
        )
    }
    // TODO: Invalid review dates (split from missing) = 65

    static let invalidReviewPeriodDateRange = Proposal.Issue(
        kind: .error,
        code: 66,
        message: "The start date of the review period is after the end date.",
        suggestion: """
            This error is most common when a date range spans two years.
            If that is the case, specify a start year to resolve the issue. 
            
            Example:
                December 12, 2025...January 9, 2026
            """
    )

    static let singleDayReviewPeriod = Proposal.Issue(
        kind: .error,
        code: 67,
        message: "The review period start and end dates are the same day."
    )

    // MARK: - Bugs
    // TODO: malformed bug = 70

    // MARK: - Implementation
    static let invalidImplementationLink = Proposal.Issue(
        kind: .warning,
        code: 80,
        message: "Implementation links to a non-Swift repository."
    )

    static let bareImplementationURL = Proposal.Issue(
        kind: .warning,
        code: 81,
        message: "Implementation contains a bare URL.",
        suggestion: "Use a Markdown link, for example [PR](https://github.com/swiftlang/swift/pull/1223)."
    )

    static let implementationGitHubShorthand = Proposal.Issue(
        kind: .warning,
        code: 82,
        message: "Implementation contains a GitHub shorthand reference.",
        suggestion: "Use a Markdown link, for example [swiftlang/swift#1223](https://github.com/swiftlang/swift/pull/1223)."
    )

    // MARK: - Upcoming Feature Flag
    static let upcomingFeatureFlagExtractionFailure = Proposal.Issue(
        kind: .error,
        code: 90,
        message: "Failed to extract upcoming feature flag."
    )

    static let malformedUpcomingFeatureFlag = Proposal.Issue(
        kind: .error,
        code: 91,
        message: "Upcoming feature flag should not contain whitespace."
    )

    // MARK: - Previous Proposal
    static let previousProposalIDsExtractionFailure = Proposal.Issue(
        kind: .error,
        code: 100,
        message: "Failed to extract previous proposal IDs."
    )

    // MARK: - Review
    static let missingReviewField = Proposal.Issue(
        kind: .error,
        code: 110,
        message: "Missing Review field."
    )

    static let discussionExtractionFailure = Proposal.Issue(
        kind: .error,
        code: 111,
        message: "Failed to extract discussions from Review field."
    )

    static let invalidDiscussionLink = Proposal.Issue(
        kind: .warning,
        code: 112,
        message: "Discussion link doesn't refer to a Swift forum thread. Discussion removed."
    )
}

// MARK: - Diagnostic Messages

// Sometimes there can be multiple diagnosable reasons for a particular issue
// Rather than create a separate issue and issue code for each,
// a diagnostic messages helps providen an appropriate suggestion
// to help correct the issue.
//
// For example, a malformed version string of the Implemented status.
//
// These are modeled as an enum rather than string variables so the reporting
// of diagnostic messages being reported can be tested without relying on the
// value of the strings.
//
typealias DiagnosticMessageSet = Set<Proposal.Issue.DiagnosticMessage>
extension Proposal.Issue {
    enum DiagnosticMessage: String, Hashable, Sendable {
        case extraText = "Extra text found in version string"
        case swiftMiscapitalized = "The string 'swift' must be capitalized"
        case swiftMissing = "Version must include 'Swift'"
        case nextMiscapitalized = "The string 'next' should be capitalized"
        case minorVersionMissing = "Version must include minor version"
        case majorVersionTooLarge = "Major version must be a single digit"
    }
}
