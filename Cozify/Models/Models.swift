import SwiftUI
import SwiftData

// MARK: - Cozy Style

struct CozyStyle: Identifiable, Equatable {
    let id: String
    let name: String
    let subtitle: String
    let icon: String
    let systemPromptSnippet: String
    let imagePromptSnippet: String

    static let allStyles: [CozyStyle] = [
        CozyStyle(
            id: "hygge",
            name: "Hygge",
            subtitle: "Nordic warmth",
            icon: "flame.fill",
            systemPromptSnippet: "Focus on the Danish concept of hygge — warm blankets, lit candles, soft ambient lighting, wool textures, and a feeling of sheltered contentment.",
            imagePromptSnippet: "Add warm candlelight, chunky knit throw blankets, sheepskin rugs, and soft amber-toned lighting for a Nordic hygge atmosphere."
        ),
        CozyStyle(
            id: "wabi-sabi",
            name: "Wabi-Sabi",
            subtitle: "Japanese tranquility",
            icon: "leaf.fill",
            systemPromptSnippet: "Embrace wabi-sabi — beauty in imperfection. Suggest handmade ceramics, natural linen, raw wood, dried botanicals, and muted earth tones.",
            imagePromptSnippet: "Add handmade pottery, natural linen textiles, raw wood accents, dried pampas grass, and a quiet, earthy Japanese-inspired palette."
        ),
        CozyStyle(
            id: "boho",
            name: "Boho",
            subtitle: "Textured maximalism",
            icon: "sparkles",
            systemPromptSnippet: "Go bohemian — layered textiles, macramé, lush plants, eclectic patterns, rattan, and a warm maximalist aesthetic.",
            imagePromptSnippet: "Add macramé wall hangings, layered Moroccan rugs, trailing pothos plants, rattan furniture, and rich jewel-toned textiles for a boho vibe."
        ),
        CozyStyle(
            id: "rustic-cabin",
            name: "Rustic Cabin",
            subtitle: "Mountain retreat",
            icon: "house.lodge.fill",
            systemPromptSnippet: "Think mountain cabin — reclaimed wood, plaid wool blankets, stone accents, antler décor, and the warmth of a crackling fireplace.",
            imagePromptSnippet: "Add plaid throw blankets, stacked firewood, warm lantern lighting, exposed wood beams, and stone accents for a rustic cabin retreat."
        ),
        CozyStyle(
            id: "modern-warm",
            name: "Modern Warm",
            subtitle: "Clean comfort",
            icon: "square.grid.2x2",
            systemPromptSnippet: "Modern warm minimalism — clean lines paired with warm neutrals, bouclé fabrics, soft curves, and intentional comfort without clutter.",
            imagePromptSnippet: "Add bouclé accent chairs, warm-toned marble, soft diffused lighting, cream linen curtains, and minimal warm-neutral décor for modern comfort."
        ),
        CozyStyle(
            id: "romantic",
            name: "Romantic",
            subtitle: "Soft candlelight",
            icon: "heart.fill",
            systemPromptSnippet: "Romantic coziness — soft blush tones, draped fabrics, fairy lights, fresh florals, velvet textures, and candlelit ambiance.",
            imagePromptSnippet: "Add fairy string lights, blush velvet cushions, draped sheer curtains, fresh peonies, and soft candlelight for a romantic atmosphere."
        ),
        CozyStyle(
            id: "winter-wonderland",
            name: "Winter Wonderland",
            subtitle: "Cozy winter vibes",
            icon: "snowflake",
            systemPromptSnippet: "Create a cozy winter wonderland — heavy textiles, faux fur throws, warm ambient lighting, hot cocoa station elements, frosted accents, and layered wool blankets.",
            imagePromptSnippet: "Add thick faux fur throws, heavy wool blankets, warm firelight, a hot cocoa tray, frosted pinecones, and soft winter-white textiles for a winter wonderland feel."
        ),
        CozyStyle(
            id: "summer-patio",
            name: "Summer Patio",
            subtitle: "Breezy warm days",
            icon: "sun.max.fill",
            systemPromptSnippet: "Evoke breezy summer living — lighter fabrics, linen curtains, outdoor-inspired elements, fresh greenery, citrus accents, and airy open textures.",
            imagePromptSnippet: "Add light linen throws, fresh potted herbs, woven baskets, citrus accents, airy white curtains, and lush greenery for a summer patio atmosphere."
        ),
        CozyStyle(
            id: "holiday-season",
            name: "Holiday Season",
            subtitle: "Festive warmth",
            icon: "gift.fill",
            systemPromptSnippet: "Bring festive holiday warmth — twinkling lights, garlands, seasonal wreaths, warm metallics, cinnamon and pine accents, and joyful decor.",
            imagePromptSnippet: "Add twinkling string lights, evergreen garlands, a seasonal wreath, warm gold metallics, pinecone arrangements, and festive ribbon accents for holiday warmth."
        )
    ]

    static func == (lhs: CozyStyle, rhs: CozyStyle) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Cozy Mood

enum CozyMood: String, CaseIterable, Identifiable {
    case relaxing = "Relaxing"
    case romantic = "Romantic"
    case productive = "Productive"
    case festive = "Festive"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .relaxing: return "cloud.moon.fill"
        case .romantic: return "heart.fill"
        case .productive: return "bolt.fill"
        case .festive: return "party.popper.fill"
        }
    }

    var color: Color {
        switch self {
        case .relaxing: return CozyTheme.sageGreen
        case .romantic: return CozyTheme.dustyRose
        case .productive: return CozyTheme.amberHearth
        case .festive: return CozyTheme.mulledBerry
        }
    }

    var promptSnippet: String {
        switch self {
        case .relaxing:
            return "Emphasize relaxation — soft lighting, plush seating, calming colors, and minimal visual clutter."
        case .romantic:
            return "Set a romantic mood — dim warm lighting, candles, soft drapery, roses or florals, and intimate seating."
        case .productive:
            return "Optimize for focus and productivity — good task lighting, organized workspace, minimal distractions, and energizing accents."
        case .festive:
            return "Create a festive atmosphere — string lights, bold colors, playful decor, and celebratory accents."
        }
    }
}

// MARK: - Cozy Intensity

enum CozyIntensity: String, CaseIterable, Identifiable {
    case subtle
    case cozy
    case maximum

    var id: String { rawValue }

    var label: String {
        switch self {
        case .subtle: return "Subtle"
        case .cozy: return "Cozy"
        case .maximum: return "Maximum"
        }
    }

    var itemCountRange: String {
        switch self {
        case .subtle: return "3-4"
        case .cozy: return "5-8"
        case .maximum: return "8-12"
        }
    }

    var temperature: Double {
        switch self {
        case .subtle: return 0.5
        case .cozy: return 0.7
        case .maximum: return 0.9
        }
    }

    var icon: String {
        switch self {
        case .subtle: return "flame"
        case .cozy: return "flame.fill"
        case .maximum: return "flame.circle.fill"
        }
    }

    var index: Int {
        switch self {
        case .subtle: return 0
        case .cozy: return 1
        case .maximum: return 2
        }
    }

    init(fromIndex index: Int) {
        switch index {
        case 0: self = .subtle
        case 2: self = .maximum
        default: self = .cozy
        }
    }
}

// MARK: - Cozy Item

struct CozyItem: Identifiable, Codable {
    let id: UUID
    let name: String
    let category: ItemCategory
    let description: String
    let estimatedPrice: String
    let amazonSearchURL: String

    var amazonURL: URL? {
        URL(string: amazonSearchURL)
    }

    init(id: UUID = UUID(), name: String, category: ItemCategory, description: String, estimatedPrice: String, amazonSearchURL: String) {
        self.id = id
        self.name = name
        self.category = category
        self.description = description
        self.estimatedPrice = estimatedPrice
        self.amazonSearchURL = amazonSearchURL
    }
}

enum ItemCategory: String, Codable, CaseIterable {
    case lighting = "Lighting"
    case textiles = "Textiles"
    case furniture = "Furniture"
    case decor = "Decor"
    case plants = "Plants"
    case rugs = "Rugs"
    case candles = "Candles"
    case art = "Art"

    var icon: String {
        switch self {
        case .lighting: return "lamp.desk"
        case .textiles: return "bed.double"
        case .furniture: return "sofa"
        case .decor: return "sparkles"
        case .plants: return "leaf"
        case .rugs: return "rectangle.split.3x3"
        case .candles: return "flame"
        case .art: return "photo.artframe"
        }
    }

    var color: Color {
        switch self {
        case .lighting: return CozyTheme.amberHearth
        case .textiles: return CozyTheme.firesideClay
        case .furniture: return CozyTheme.walnutBrown
        case .decor: return CozyTheme.honeyGold
        case .plants: return CozyTheme.mossGreen
        case .rugs: return CozyTheme.toastedAlmond
        case .candles: return CozyTheme.burntAmber
        case .art: return CozyTheme.dustyRose
        }
    }
}

struct TransformationResult: Identifiable {
    let id: UUID
    let originalImage: UIImage
    let transformedImage: UIImage?
    let items: [CozyItem]
    let date: Date
    let roomType: String
    var cachedAnalysisDescription: String?

    init(id: UUID = UUID(), originalImage: UIImage, transformedImage: UIImage? = nil, items: [CozyItem] = [], date: Date = Date(), roomType: String = "Living Room", cachedAnalysisDescription: String? = nil) {
        self.id = id
        self.originalImage = originalImage
        self.transformedImage = transformedImage
        self.items = items
        self.date = date
        self.roomType = roomType
        self.cachedAnalysisDescription = cachedAnalysisDescription
    }
}

enum AppScreen {
    case home
    case capture
    case stylePicker(UIImage)
    case transforming(UIImage)
    case results(TransformationResult)
}

@MainActor
class AppState: ObservableObject {
    @Published var currentScreen: AppScreen = .home
    @Published var transformationHistory: [TransformationResult] = []
    @Published var selectedStyle: CozyStyle?
    @Published var selectedIntensity: CozyIntensity = .cozy
    @Published var capturedImages: [UIImage] = []
    @Published var budgetAmount: Double?
    @Published var selectedMood: CozyMood?

    private var modelContext: ModelContext?

    func configure(with modelContext: ModelContext) {
        self.modelContext = modelContext
        loadHistory()
    }

    func loadHistory() {
        guard let context = modelContext else { return }
        let descriptor = FetchDescriptor<TransformationRecord>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        if let records = try? context.fetch(descriptor) {
            transformationHistory = records.compactMap { $0.toResult() }
        }
    }

    func addResult(_ result: TransformationResult) {
        transformationHistory.insert(result, at: 0)
        guard let context = modelContext else { return }
        let record = TransformationRecord.from(result)
        context.insert(record)
        try? context.save()
    }

    func deleteResult(_ result: TransformationResult) {
        transformationHistory.removeAll { $0.id == result.id }
        guard let context = modelContext else { return }
        let targetID = result.id
        let descriptor = FetchDescriptor<TransformationRecord>(
            predicate: #Predicate { $0.id == targetID }
        )
        if let records = try? context.fetch(descriptor) {
            for record in records {
                context.delete(record)
            }
            try? context.save()
        }
    }
}
