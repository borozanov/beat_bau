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
