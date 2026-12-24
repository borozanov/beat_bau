import BeatBauCore
import Foundation

/// The VoiceOver words that name a world's champion (F21): Rex the dino, the penguin, the
/// gingerbread man (F25) or the unicorn (F16). German builds each one's possessive in its own way
/// ("Rex' Tanz", "Tanz des Pinguins"), so every champion has strings of its own instead of one string
/// with the name put in.
struct ChampionLabels {
    /// The champion itself, on the battle stage.
    let name: LocalizedStringResource
    /// The row of the champion's cards in a battle.
    let dance: LocalizedStringResource
    /// The button that shows the champion's phrase, first or again.
    let watch: LocalizedStringResource
    /// The panel after the champion is beaten: it joins the crew.
    let won: LocalizedStringResource
    /// The champion's world: its island on the overworld (F23), and the way to its map from another
    /// world's map.
    let world: LocalizedStringResource
    /// The stones on the champion's map: the Copy stop, the Groove stop and the finale.
    let copy: LocalizedStringResource
    let groove: LocalizedStringResource
    let finale: LocalizedStringResource
    /// A dancer still to be won, in the picker: whom to beat for it.
    let winFrom: LocalizedStringResource

    init(rival: RivalID) {
        switch rival {
        case .penguin:
            name = LocalizedStringResource("champion.penguin.name")
            dance = LocalizedStringResource("champion.penguin.dance")
            watch = LocalizedStringResource("champion.penguin.watch")
            won = LocalizedStringResource("champion.penguin.won")
            world = LocalizedStringResource("champion.penguin.world")
            copy = LocalizedStringResource("champion.penguin.copy")
            groove = LocalizedStringResource("champion.penguin.groove")
            finale = LocalizedStringResource("champion.penguin.finale")
            winFrom = LocalizedStringResource("champion.penguin.winFrom")
        case .gingerbread:
            name = LocalizedStringResource("champion.gingerbread.name")
            dance = LocalizedStringResource("champion.gingerbread.dance")
            watch = LocalizedStringResource("champion.gingerbread.watch")
            won = LocalizedStringResource("champion.gingerbread.won")
            world = LocalizedStringResource("champion.gingerbread.world")
            copy = LocalizedStringResource("champion.gingerbread.copy")
            groove = LocalizedStringResource("champion.gingerbread.groove")
            finale = LocalizedStringResource("champion.gingerbread.finale")
            winFrom = LocalizedStringResource("champion.gingerbread.winFrom")
        case .unicorn:
            name = LocalizedStringResource("champion.unicorn.name")
            dance = LocalizedStringResource("champion.unicorn.dance")
            watch = LocalizedStringResource("champion.unicorn.watch")
            won = LocalizedStringResource("champion.unicorn.won")
            world = LocalizedStringResource("champion.unicorn.world")
            copy = LocalizedStringResource("champion.unicorn.copy")
            groove = LocalizedStringResource("champion.unicorn.groove")
            finale = LocalizedStringResource("champion.unicorn.finale")
            winFrom = LocalizedStringResource("champion.unicorn.winFrom")
        default:
            // Rex, the first champion.
            name = LocalizedStringResource("champion.dino.name")
            dance = LocalizedStringResource("champion.dino.dance")
            watch = LocalizedStringResource("champion.dino.watch")
            won = LocalizedStringResource("champion.dino.won")
            world = LocalizedStringResource("champion.dino.world")
            copy = LocalizedStringResource("champion.dino.copy")
            groove = LocalizedStringResource("champion.dino.groove")
            finale = LocalizedStringResource("champion.dino.finale")
            winFrom = LocalizedStringResource("champion.dino.winFrom")
        }
    }
}
