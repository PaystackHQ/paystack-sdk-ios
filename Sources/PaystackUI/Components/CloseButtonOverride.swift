import SwiftUI

struct CloseButtonOverride: Equatable {
    let id: UUID
    let action: () -> Void

    static func == (lhs: CloseButtonOverride, rhs: CloseButtonOverride) -> Bool {
        lhs.id == rhs.id
    }
}

struct CloseButtonOverrideKey: PreferenceKey {
    static var defaultValue: CloseButtonOverride?

    static func reduce(value: inout CloseButtonOverride?,
                       nextValue: () -> CloseButtonOverride?) {
        value = value ?? nextValue()
    }
}

extension View {

    func closeButtonOverride(_ override: CloseButtonOverride?) -> some View {
        preference(key: CloseButtonOverrideKey.self, value: override)
    }
}
