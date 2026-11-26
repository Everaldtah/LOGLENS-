import Foundation

/// Plain-English helpers so jargon is always explained the same way.
public enum PlainEnglish {
    private static let glossary: [String: String] = [
        "MFA": "the code or approval on your phone",
        "OAuth": "permission for an app to access your account",
        "IP address": "the internet address a connection came from",
        "Global admin": "an account that can change everything in Microsoft 365",
        "Ransomware": "software that locks your files and demands payment"
    ]

    /// Explanation for a term, or nil if we have none.
    public static func explain(_ term: String) -> String? { glossary[term] }

    /// "MFA (the code or approval on your phone)" or the term unchanged.
    public static func withExplanation(_ term: String) -> String {
        guard let meaning = explain(term) else { return term }
        return "\(term) (\(meaning))"
    }

    public static func confidenceSentence(_ confidence: Confidence, reason: String) -> String {
        "\(confidence.label) confidence: \(reason)"
    }

    public static func stepProgress(done: Int, total: Int) -> String {
        if total == 0 { return "No steps needed" }
        if done == total { return "All steps done" }
        return "\(done) of \(total) steps done"
    }
}
