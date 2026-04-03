import SwiftUI

struct StylePickerView: View {
    @EnvironmentObject var appState: AppState
    let image: UIImage

    @State private var selectedStyle: CozyStyle? = CozyStyle.allStyles.first
    @State private var intensityIndex: Double = 1
    @State private var appearAnimation = false
    @State private var budgetEnabled = false
    @State private var budgetText = ""
    @State private var selectedMood: CozyMood?

    private var intensity: CozyIntensity {
        CozyIntensity(fromIndex: Int(intensityIndex))
    }

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        VStack(spacing: 0) {
            navigationBar

            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    header
                    photoPreview
                    styleGrid
                    moodSection
                    intensitySection
                    budgetSection
                    transformButton
                }
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.7)) {
                appearAnimation = true
            }
        }
    }

    // MARK: - Navigation Bar

    private var navigationBar: some View {
        HStack {
            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    appState.currentScreen = .capture
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                    Text("Back")
                        .font(CozyTheme.bodyFont(size: 16, weight: .medium))
                }
                .foregroundColor(CozyTheme.espresso)
            }
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 8) {
            Text("Choose Your Vibe")
                .font(CozyTheme.serifFont(size: 28, weight: .bold))
                .foregroundColor(CozyTheme.espresso)
            Text("pick a style that speaks to you")
                .font(CozyTheme.serifFont(size: 16))
                .foregroundColor(CozyTheme.walnutBrown.opacity(0.7))
                .italic()
        }
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 15)
    }

    // MARK: - Photo Preview

    private var photoPreview: some View {
        Image(uiImage: image)
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(height: 160)
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(CozyTheme.honeyGold.opacity(0.35), lineWidth: 2)
            )
            .overlay(
                ZStack {
                    LinearGradient(
                        colors: [.clear, CozyTheme.espresso.opacity(0.3)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                    VStack {
                        Spacer()
                        HStack {
                            Text("Your Space")
                                .font(CozyTheme.serifFont(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                                .shadow(color: .black.opacity(0.3), radius: 4)
                            Spacer()
                        }
                        .padding(14)
                    }
                }
            )
            .shadow(color: CozyTheme.walnutBrown.opacity(0.12), radius: 16, x: 0, y: 8)
            .padding(.horizontal, 24)
            .opacity(appearAnimation ? 1 : 0)
            .offset(y: appearAnimation ? 0 : 10)
    }

    // MARK: - Style Grid

    private var styleGrid: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Style")
                .font(CozyTheme.serifFont(size: 20, weight: .bold))
                .foregroundColor(CozyTheme.espresso)
                .padding(.horizontal, 24)

            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(CozyStyle.allStyles) { style in
                    styleCard(style)
                }
            }
            .padding(.horizontal, 24)
        }
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 15)
    }

    private func styleCard(_ style: CozyStyle) -> some View {
        let isSelected = selectedStyle?.id == style.id

        return Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                selectedStyle = style
            }
        } label: {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(
                            isSelected
                                ? CozyTheme.amberHearth.opacity(0.18)
                                : CozyTheme.honeyGold.opacity(0.08)
                        )
                        .frame(width: 48, height: 48)

                    Image(systemName: style.icon)
                        .font(.system(size: 22))
                        .foregroundColor(isSelected ? CozyTheme.amberHearth : CozyTheme.walnutBrown.opacity(0.6))
                }

                VStack(spacing: 3) {
                    Text(style.name)
                        .font(CozyTheme.serifFont(size: 15, weight: .semibold))
                        .foregroundColor(isSelected ? CozyTheme.espresso : CozyTheme.walnutBrown)

                    Text(style.subtitle)
                        .font(CozyTheme.bodyFont(size: 12))
                        .foregroundColor(isSelected ? CozyTheme.walnutBrown : CozyTheme.warmStone)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(isSelected ? Color.white.opacity(0.85) : Color.white.opacity(0.5))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                isSelected ? CozyTheme.amberHearth.opacity(0.5) : Color.clear,
                                lineWidth: 2
                            )
                    )
                    .shadow(
                        color: isSelected
                            ? CozyTheme.amberHearth.opacity(0.15)
                            : CozyTheme.walnutBrown.opacity(0.04),
                        radius: isSelected ? 12 : 6,
                        x: 0,
                        y: isSelected ? 6 : 3
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }

    // MARK: - Mood Section

    private var moodSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Mood")
                    .font(CozyTheme.serifFont(size: 20, weight: .bold))
                    .foregroundColor(CozyTheme.espresso)
                Spacer()
                if selectedMood != nil {
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            selectedMood = nil
                        }
                    } label: {
                        Text("Clear")
                            .font(CozyTheme.bodyFont(size: 13, weight: .medium))
                            .foregroundColor(CozyTheme.warmStone)
                    }
                }
            }
            .padding(.horizontal, 24)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(CozyMood.allCases) { mood in
                        moodChip(mood)
                    }
                }
                .padding(.horizontal, 24)
            }
        }
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 15)
    }

    private func moodChip(_ mood: CozyMood) -> some View {
        let isSelected = selectedMood == mood

        return Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                selectedMood = isSelected ? nil : mood
            }
        } label: {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isSelected ? mood.color.opacity(0.2) : CozyTheme.honeyGold.opacity(0.08))
                        .frame(width: 48, height: 48)
                    Image(systemName: mood.icon)
                        .font(.system(size: 20))
                        .foregroundColor(isSelected ? mood.color : CozyTheme.walnutBrown.opacity(0.5))
                }

                Text(mood.rawValue)
                    .font(CozyTheme.bodyFont(size: 13, weight: .semibold))
                    .foregroundColor(isSelected ? CozyTheme.espresso : CozyTheme.warmStone)
            }
            .frame(width: 80)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(isSelected ? Color.white.opacity(0.85) : Color.white.opacity(0.5))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(isSelected ? mood.color.opacity(0.4) : Color.clear, lineWidth: 2)
                    )
                    .shadow(
                        color: isSelected ? mood.color.opacity(0.15) : Color.clear,
                        radius: 8, x: 0, y: 4
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }

    // MARK: - Intensity Section

    private var intensitySection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("How Cozy?")
                    .font(CozyTheme.serifFont(size: 20, weight: .bold))
                    .foregroundColor(CozyTheme.espresso)
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: intensity.icon)
                        .font(.system(size: 14))
                    Text(intensity.label)
                        .font(CozyTheme.bodyFont(size: 14, weight: .semibold))
                }
                .foregroundColor(CozyTheme.amberHearth)
            }

            VStack(spacing: 12) {
                // Custom slider track
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(CozyTheme.softClay.opacity(0.25))
                            .frame(height: 8)

                        Capsule()
                            .fill(CozyTheme.amberGradient)
                            .frame(width: sliderFillWidth(totalWidth: geo.size.width), height: 8)
                            .shadow(color: CozyTheme.amberHearth.opacity(0.3), radius: 4)
                    }
                    .frame(height: 8)
                    .frame(maxHeight: .infinity, alignment: .center)
                }
                .frame(height: 32)
                .overlay(
                    Slider(value: $intensityIndex, in: 0...2, step: 1)
                        .tint(.clear)
                        .accentColor(.clear)
                )

                HStack {
                    ForEach(CozyIntensity.allCases) { level in
                        VStack(spacing: 4) {
                            Text(level.label)
                                .font(CozyTheme.bodyFont(size: 12, weight: intensity == level ? .semibold : .regular))
                                .foregroundColor(intensity == level ? CozyTheme.espresso : CozyTheme.warmStone)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.65))
                    .shadow(color: CozyTheme.walnutBrown.opacity(0.04), radius: 10, x: 0, y: 4)
            )
        }
        .padding(.horizontal, 24)
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 15)
    }

    private func sliderFillWidth(totalWidth: CGFloat) -> CGFloat {
        let fraction = intensityIndex / 2.0
        let padding: CGFloat = 16
        return padding + (totalWidth - padding) * fraction
    }

    // MARK: - Budget

    private var budgetSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Budget")
                    .font(CozyTheme.serifFont(size: 20, weight: .bold))
                    .foregroundColor(CozyTheme.espresso)
                Spacer()
                Toggle("", isOn: $budgetEnabled)
                    .tint(CozyTheme.amberHearth)
                    .labelsHidden()
            }

            if budgetEnabled {
                HStack(spacing: 8) {
                    Text("$")
                        .font(CozyTheme.serifFont(size: 22, weight: .bold))
                        .foregroundColor(CozyTheme.amberHearth)

                    TextField("200", text: $budgetText)
                        .keyboardType(.numberPad)
                        .font(CozyTheme.bodyFont(size: 18, weight: .medium))
                        .foregroundColor(CozyTheme.espresso)

                    Spacer()

                    Text("total budget")
                        .font(CozyTheme.bodyFont(size: 13))
                        .foregroundColor(CozyTheme.warmStone)
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.white.opacity(0.7))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(CozyTheme.honeyGold.opacity(0.25), lineWidth: 1)
                        )
                )
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.horizontal, 24)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: budgetEnabled)
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 15)
    }

    // MARK: - Transform Button

    private var transformButton: some View {
        VStack(spacing: 8) {
            CozyButton(title: "Transform", icon: "wand.and.stars") {
                appState.selectedStyle = selectedStyle
                appState.selectedIntensity = intensity
                appState.budgetAmount = budgetEnabled ? Double(budgetText) : nil
                appState.selectedMood = selectedMood
                withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                    appState.currentScreen = .transforming(image)
                }
            }

            if let style = selectedStyle {
                HStack(spacing: 6) {
                    Text("\(style.name) · \(intensity.label)")
                    if let mood = selectedMood {
                        Text("· \(mood.rawValue)")
                    }
                }
                .font(CozyTheme.bodyFont(size: 13))
                .foregroundColor(CozyTheme.warmStone)
            }
        }
        .padding(.horizontal, 24)
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 10)
    }
}
