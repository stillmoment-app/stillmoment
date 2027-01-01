//
//  GuidedMeditationsListViewModel+Recommendations.swift
//  Still Moment
//
//  Application Layer - Curated sources for "I'm looking for meditations"
//

import Foundation

extension GuidedMeditationsListViewModel {
    /// The curated sources of all languages, grouped in display order.
    ///
    /// The user's own language comes first (English when it has no sources), then English,
    /// then all other languages alphabetically by their name in the user's language.
    ///
    /// - Parameter languageCode: Active language code (`"de"`, `"en"`, …).
    func recommendedSources(languageCode: String) -> [MeditationSourceGroup] {
        let catalog = self.meditationSourceRepository.catalog()
        let displayLanguageCode = catalog.resolvedLanguageCode(for: languageCode)
        return catalog.groups(ownLanguageCode: languageCode) { code in
            Self.languageName(for: code, in: displayLanguageCode)
        }
    }

    /// Name of a source language, e.g. "Englisch" for a German user.
    ///
    /// Named in the language of the first (own) group, so a French device that shows the
    /// English list reads "German", not "allemand".
    func sourceLanguageName(for languageCode: String, userLanguageCode: String) -> String {
        let displayLanguageCode = self.meditationSourceRepository.catalog().resolvedLanguageCode(for: userLanguageCode)
        return Self.languageName(for: languageCode, in: displayLanguageCode)
    }

    /// System name of a language in another language, first letter upper-cased
    /// (`"en"` in `"de"` → "Englisch"). Falls back to the code if the system has no name.
    private static func languageName(for languageCode: String, in displayLanguageCode: String) -> String {
        let name = Locale(identifier: displayLanguageCode).localizedString(forLanguageCode: languageCode)
            ?? languageCode
        return name.prefix(1).uppercased() + name.dropFirst()
    }
}
