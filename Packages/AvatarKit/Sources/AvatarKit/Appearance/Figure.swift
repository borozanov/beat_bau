import SwiftUI

/// What an avatar looks like, apart from the colours a skin changes. Every figure is drawn on
/// the same humanoid skeleton, so every avatar dances every move; only the drawing differs.
///
/// A new look on that skeleton is a new case here plus its drawing in `Rendering/`.
/// See docs/ARCHITECTURE.md §4.5.
enum Figure: Hashable, Sendable {
    /// Bau, the starter: a round body in the skin's main colour, arms and legs in its second colour.
    case bau
    /// A child with skin, hair and clothes. The skin's colours are the clothes.
    case child(ChildLook)
    /// The dog, standing up to dance. The skin's colours are its T-shirt and neckerchief.
    case dog(DogLook)
    /// The cat, standing up to dance. The skin's colours are its dress and the bow on its head.
    case cat(CatLook)
    /// The robot. The skin's colours are its body and its lights (a heart on its chest and the
    /// bulb on its antenna).
    case robot(RobotLook)
    /// The dino, standing up to dance. The skin's colours are the dino itself (main) and its
    /// fins, bumps and tail plates (second).
    case dino(DinoLook)
    /// The penguin (F15). It stays black and white; the skin's colours are its knitted bobble hat
    /// and scarf (main) and the hat's brim, the bobble and the scarf's stripes (second).
    case penguin(PenguinLook)
    /// The gingerbread man (F25). The biscuit and its icing stay; the skin's colours are his bow tie
    /// and buttons (main) and the bow's knot (second).
    case gingerbread(GingerbreadLook)
}

/// What makes one child figure: hair and clothes, plus the colours a skin doesn't change.
struct ChildLook: Hashable, Sendable {
    enum Hair: Hashable, Sendable {
        /// Short hair with a fringe; the ears show.
        case short
        /// A centre parting and two pigtails, tied in the skin's second colour.
        case pigtails
    }

    enum Clothes: Hashable, Sendable {
        /// A T-shirt in the skin's main colour and shorts in its second colour.
        case shirtAndShorts
        /// A dress in the skin's main colour with a sash in its second colour.
        case dress
    }

    let hair: Hair
    let clothes: Clothes
    let skinTone: Color
    let hairColor: Color
    let shoes: Color
}

/// What makes the dog: its fur, which a skin doesn't change.
struct DogLook: Hashable, Sendable {
    let fur: Color
    /// The floppy ears and the patch round one eye.
    let markings: Color
    /// The muzzle, the paws and the tip of the tail.
    let muzzle: Color
}

/// What makes the cat: its black and white fur, which a skin doesn't change.
struct CatLook: Hashable, Sendable {
    /// Most of the fur: head, ears, arms, legs and tail.
    let fur: Color
    /// The muzzle, the blaze between the eyes, the paws and the tip of the tail.
    let white: Color
    /// The nose and the inside of the ears.
    let nose: Color
}

/// What makes the dino: the colours a skin doesn't change. Its scales are the skin's colours.
struct DinoLook: Hashable, Sendable {
    /// The belly and the little toes.
    let belly: Color
    /// The rosy cheeks either side of its grin.
    let cheeks: Color
}

/// What makes the penguin: the colours a skin doesn't change. Its hat and scarf are the skin's colours.
struct PenguinLook: Hashable, Sendable {
    /// The head, the back, the flippers and the legs: a dark slate blue rather than black, so the
    /// face and the flippers' edge still show.
    let coat: Color
    /// The thin darker edge round the flippers, so they show where they cross the body.
    let outline: Color
    /// The belly and the heart-shaped face.
    let belly: Color
    /// The beak and the webbed feet.
    let beak: Color
    /// The rosy cheeks either side of the beak.
    let cheeks: Color
}

/// What makes the gingerbread man: the colours a skin doesn't change. His bow tie and buttons are
/// the skin's colours.
struct GingerbreadLook: Hashable, Sendable {
    /// The golden middle of him.
    let biscuit: Color
    /// The rings between the edge and the middle, from the outside in: toasted, and lighter with
    /// every ring.
    let crust: [Color]
    /// The thin dark edge round him, which also shows an arm where it crosses the body.
    let edge: Color
    /// The dark specks on the biscuit.
    let spice: Color
    /// The light specks on the biscuit.
    let crumb: Color
    /// The wavy lines at his wrists and ankles and across his forehead, and his smile.
    let icing: Color
    /// The rosy cheeks either side of his smile.
    let cheeks: Color
}

/// What makes the robot: its metal and its screen face, which a skin doesn't change.
struct RobotLook: Hashable, Sendable {
    /// The head, arms and legs, and the panel round the heart on its chest.
    let metal: Color
    /// The darker parts: the bolts at its shoulders, elbows and knees, its hands, feet, hips,
    /// neck, antenna and the discs on the sides of its head.
    let bolts: Color
    /// The screen across its face.
    let screen: Color
    /// Its eyes and smile, glowing on the screen.
    let glow: Color
}
