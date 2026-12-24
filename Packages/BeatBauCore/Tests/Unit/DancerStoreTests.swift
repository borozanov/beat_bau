import AvatarKit
import Testing
import WorldKit
@testable import BeatBauCore

@MainActor
struct DancerStoreTests {
    private let repository = DancerRepositoryDouble()
    private let places = PlaceAccessDouble()

    /// Every avatar owned and every place open, so these tests see the store as it was before
    /// locking (F18, F21); locking avatars is tested in `DancerStoreOwnershipTests`.
    private func makeStore() -> DancerStore {
        DancerStore(repository: repository, ownership: OwnershipDouble(), places: places)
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
        #expect(skins.map(\.id) == [.sunny, .berry, .ocean, .leaf, .grape, .pebble])
    }

    // MARK: - Avatars

    @Test func test_avatars_whenShipped_listsEveryAvatarStarterFirst() {
        // Arrange
        let store = makeStore()

        // Act
        let avatars = store.avatars

        // Assert
        #expect(avatars.map(\.id) == [.bau, .boy, .girl, .dog, .cat, .robot, .dino, .penguin, .gingerbread, .unicorn])
    }

    @Test func test_selection_whenOtherAvatarHasCurrentColour_keepsColour() {
        // Arrange
        repository.stored = DancerSelection(avatar: .bau, skin: .ocean)
        let store = makeStore()

        // Act
        let selection = store.selection(as: .girl)

        // Assert
        #expect(selection == DancerSelection(avatar: .girl, skin: .ocean))
    }

    @Test func test_setAvatar_whenAvatarIsKnown_savesDancerAsThatAvatar() {
        // Arrange
        let store = makeStore()

        // Act
        store.setAvatar(.boy)

        // Assert
        #expect(repository.saved == [DancerSelection(avatar: .boy, skin: .sunny)])
    }

    @Test func test_setAvatar_whenColourWasChosen_keepsColour() {
        // Arrange
        repository.stored = DancerSelection(avatar: .bau, skin: .berry)
        let store = makeStore()

        // Act
        store.setAvatar(.girl)

        // Assert
        #expect(store.dancer == DancerSelection(avatar: .girl, skin: .berry))
    }

    @Test func test_setAvatar_whenAvatarIsUnknown_doesNotSave() {
        // Arrange
        let store = makeStore()

        // Act
        store.setAvatar(AvatarID(rawValue: "notAnAvatar"))

        // Assert
        #expect(repository.saved.isEmpty)
    }

    @Test func test_setAvatar_whenAvatarIsAlreadyDancing_doesNotSave() {
        // Arrange
        let store = makeStore()

        // Act
        store.setAvatar(.bau)

        // Assert
        #expect(repository.saved.isEmpty)
    }

    @Test func test_setAvatar_whenSavingFails_stillSwitchesDancer() {
        // Arrange
        repository.saveError = StubError()
        let store = makeStore()

        // Act
        store.setAvatar(.girl)

        // Assert
        #expect(store.dancer.avatar == .girl)
    }

    @Test func test_init_whenChildAvatarWasSaved_restoresIt() {
        // Arrange
        repository.stored = DancerSelection(avatar: .boy, skin: .ocean)

        // Act
        let store = makeStore()

        // Assert
        #expect(store.dancer == DancerSelection(avatar: .boy, skin: .ocean))
    }

    // MARK: - Skins

    @Test func test_setSkin_whenSkinIsKnown_savesDancerInThatSkin() {
        // Arrange
        let store = makeStore()

        // Act
        store.setSkin(.ocean)

        // Assert
        #expect(repository.saved == [DancerSelection(avatar: .bau, skin: .ocean)])
    }

    @Test func test_setSkin_whenNewerSharedColour_savesDancerInThatSkin() {
        // Arrange
        repository.stored = DancerSelection(avatar: .dog, skin: .sunny)
        let store = makeStore()

        // Act
        store.setSkin(.pebble)

        // Assert
        #expect(repository.saved == [DancerSelection(avatar: .dog, skin: .pebble)])
    }

    @Test func test_setAvatar_whenNewerSharedColourWasChosen_keepsColour() {
        // Arrange
        repository.stored = DancerSelection(avatar: .boy, skin: .grape)
        let store = makeStore()

        // Act
        store.setAvatar(.girl)

        // Assert
        #expect(store.dancer == DancerSelection(avatar: .girl, skin: .grape))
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

    // MARK: - The place (F22)

    @Test func test_places_whenEveryPlaceIsOpen_listsTheStudioThenTheWorldsInOrder() {
        // Arrange
        let store = makeStore()

        // Act
        let places = store.places.map(\.id)

        // Assert
        #expect(places == [.studio, .jungle, .ice, .candy, .clouds])
    }

    /// A world the child hasn't reached isn't a place yet (F21).
    @Test func test_places_whenAWorldIsClosed_leaveItOut() {
        // Arrange
        places.open = [.studio, .jungle]
        let store = makeStore()

        // Act
        let ids = store.places.map(\.id)

        // Assert
        #expect(ids == [.studio, .jungle])
    }

    @Test func test_places_whenAWorldOpensLater_followAtOnce() {
        // Arrange
        places.open = [.studio, .jungle]
        let store = makeStore()

        // Act
        places.open.insert(.ice)

        // Assert
        #expect(store.places.map(\.id) == [.studio, .jungle, .ice])
    }

    @Test func test_setPlace_whenPlaceIsClosed_doesNotSave() {
        // Arrange
        places.open = [.studio, .jungle]
        let store = makeStore()

        // Act
        store.setPlace(.ice)

        // Assert
        #expect(repository.saved.isEmpty && store.dancer.place == .studio)
    }

    @Test func test_init_whenSavedPlaceIsClosed_showsTheStudio() {
        // Arrange
        repository.stored = DancerSelection(avatar: .dog, skin: .berry, place: .ice)
        places.open = [.studio, .jungle]

        // Act
        let store = makeStore()

        // Assert
        #expect(store.dancer == DancerSelection(avatar: .dog, skin: .berry, place: .studio))
    }

    @Test func test_setPlace_whenPlaceIsKnown_savesDancerThere() {
        // Arrange
        let store = makeStore()

        // Act
        store.setPlace(.jungle)

        // Assert
        #expect(repository.saved == [DancerSelection(avatar: .bau, skin: .sunny, place: .jungle)])
    }

    @Test func test_setPlace_whenPlaceIsUnknown_doesNotSave() {
        // Arrange
        let store = makeStore()

        // Act
        store.setPlace(WorldID(rawValue: "volcanoIsland"))

        // Assert
        #expect(repository.saved.isEmpty && store.dancer.place == .studio)
    }

    @Test func test_setPlace_whenAlreadyThere_doesNotSave() {
        // Arrange
        let store = makeStore()

        // Act
        store.setPlace(.studio)

        // Assert
        #expect(repository.saved.isEmpty)
    }

    @Test func test_setAvatar_whenPlaceWasChosen_keepsThePlace() {
        // Arrange
        let store = makeStore()
        store.setPlace(.jungle)

        // Act
        store.setAvatar(.dog)

        // Assert
        #expect(store.dancer.place == .jungle)
    }

    @Test func test_init_whenSavedInTheJungle_restoresThePlace() {
        // Arrange
        repository.stored = DancerSelection(avatar: .bau, skin: .sunny, place: .jungle)

        // Act
        let store = makeStore()

        // Assert
        #expect(store.dancer.place == .jungle)
    }
}
