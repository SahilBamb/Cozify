import SwiftUI

struct GalleryEntry: Identifiable {
    let id: String
    let imageURL: URL?
    let localImage: UIImage?
    let roomType: String
    let styleName: String
    let authorName: String
    let date: Date
    var favoriteCount: Int
    var isFavorited: Bool
}
