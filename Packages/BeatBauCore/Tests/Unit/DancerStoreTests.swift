import AvatarKit
import Testing
@testable import BeatBauCore

@MainActor
struct DancerStoreTests {
    private let repository = DancerRepositoryDouble()

    private func makeStore() -> DancerStore {
        DancerStore(repository: repository)
    }

    @Test func test_init_whenDancerWasSaved_restoresIt() {
        // Arrange
        repository.stored = DancerSelection(avatar: .bau, skin: .berry)

        // Act
        let store = makeStore()

        // Assert
        #expect(store.dancer == DancerSelection(avatar: .bau, skin: .berry))
    }

    @Test func test_init_whenNothingWasSaved_usesStarter() {
        // Arrange / Act
        let store = makeStore()

        // Assert
        #expect(store.dancer == .starter)
    }

    @Test func test_init_whenLoadingFails_usesStarter() {
        // Arrange
        repository.stored = DancerSelection(avatar: .bau, skin: .berry)
        repository.loadError = StubError()

        // Act
        let store = makeStore()

        // Assert
        #expect(store.dancer == .starter)
    }

    @Test func test_init_whenSavedSkinIsUnknown_usesAvatarsDefaultSkin() {
        // Arrange
        repository.stored = DancerSelection(avatar: .bau, skin: SkinID(rawValue: "plaid"))

        // Act
        let store = makeStore()

        // Assert
        #expect(store.dancer.skin == .sunny)
    }

    @Test func test_skins_whenStarterDancer_listsItsSkinsInPickerOrder() {
        // Arrange
        let store = makeStore()

        // Act
        let skins = store.skins

        // Assert
        #expect(skins.map(\.id) == [.sunny, .berry, .ocean])
    }

    @Test func test_setSkin_whenSkinIsKnown_savesDancerInThatSkin() {
        // Arrange
        let store = makeStore()

        // Act
        store.setSkin(.ocean)

        // Assert
        #expect(repository.saved == [DancerSelection(avatar: .bau, skin: .ocean)])
    }

    @Test func test_setSkin_whenSkinIsUnknown_doesNotSave() {
        // Arrange
        let store = makeStore()

        // Act
        store.setSkin(SkinID(rawValue: "plaid"))

        // Assert
        #expect(repository.saved.isEmpty)
    }

    @Test func test_setSkin_whenSkinIsAlreadyWorn_doesNotSave() {
        // Arrange
        let store = makeStore()

        // Act
        store.setSkin(.sunny)

        // Assert
        #expect(repository.saved.isEmpty)
    }

    @Test func test_setSkin_whenSavingFails_stillDressesDancer() {
        // Arrange
        repository.saveError = StubError()
        let store = makeStore()

        // Act
        store.setSkin(.berry)

        // Assert
        #expect(store.dancer.skin == .berry)
    }
}
