import AvatarKit
import Testing
@testable import BeatBauCore

/// The dancer picker with locked avatars (F18): the dino is the child's only after beating Rex.
@MainActor
struct DancerStoreOwnershipTests {
    private let repository = DancerRepositoryDouble()
    private let ownership = OwnershipDouble(owned: [.bau, .boy, .girl, .dog, .cat, .robot])

    private func makeStore() -> DancerStore {
        DancerStore(repository: repository, ownership: ownership, places: PlaceAccessDouble())
    }

    // MARK: - Picking

    @Test func test_setAvatar_whenAvatarIsLocked_keepsTheDancer() {
        // Arrange
        let store = makeStore()

        // Act
        store.setAvatar(.dino)

        // Assert
        #expect(store.dancer == .starter)
    }

    @Test func test_setAvatar_whenAvatarIsLocked_doesNotSave() {
        // Arrange
        let store = makeStore()

        // Act
        store.setAvatar(.dino)

        // Assert
        #expect(repository.saved.isEmpty)
    }

    @Test func test_setAvatar_whenAvatarWasEarned_switchesToIt() {
        // Arrange
        let store = makeStore()
        ownership.owned.insert(.dino)

        // Act
        store.setAvatar(.dino)

        // Assert
        #expect(store.dancer.avatar == .dino)
    }

    @Test func test_isOwned_whenAvatarIsLocked_isFalse() {
        // Arrange
        let store = makeStore()

        // Act
        let isOwned = store.isOwned(.dino)

        // Assert
        #expect(!isOwned)
    }

    @Test func test_isOwned_whenStarter_isTrue() {
        // Arrange
        let store = makeStore()

        // Act
        let isOwned = store.isOwned(.cat)

        // Assert
        #expect(isOwned)
    }

    @Test func test_avatars_whenAvatarIsLocked_stillListsIt() {
        // Arrange: the picker shows a locked avatar calmly, so it can offer its battle.
        let store = makeStore()

        // Act
        let avatars = store.avatars

        // Assert
        #expect(avatars.map(\.id).contains(.dino))
    }

    // MARK: - Launch

    @Test func test_init_whenSavedAvatarIsLocked_usesStarter() {
        // Arrange: picked before the dino was locked, or the win was lost.
        repository.stored = DancerSelection(avatar: .dino, skin: .leaf)

        // Act
        let store = makeStore()

        // Assert
        #expect(store.dancer == .starter)
    }

    @Test func test_init_whenSavedAvatarIsLocked_doesNotSave() {
        // Arrange: like an unknown avatar, the file changes only with the next pick.
        repository.stored = DancerSelection(avatar: .dino, skin: .leaf)

        // Act
        _ = makeStore()

        // Assert
        #expect(repository.saved.isEmpty)
    }

    @Test func test_init_whenSavedAvatarWasEarned_restoresIt() {
        // Arrange
        repository.stored = DancerSelection(avatar: .dino, skin: .leaf)
        ownership.owned.insert(.dino)

        // Act
        let store = makeStore()

        // Assert
        #expect(store.dancer == DancerSelection(avatar: .dino, skin: .leaf))
    }
}
