import SwiftUI

struct BeforeAfterView: View {
    let beforeImage: UIImage
    let afterImage: UIImage
    @State private var sliderPosition: CGFloat = 0.5
    @State private var isDragging = false

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let dividerX = width * sliderPosition

            ZStack {
                // After (cozy) image — full width underneath
                Image(uiImage: afterImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: width, height: geometry.size.height)
                    .clipped()

                // Before image — masked to left side
                Image(uiImage: beforeImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: width, height: geometry.size.height)
                    .clipped()
                    .mask(
                        HStack(spacing: 0) {
                            Rectangle().frame(width: dividerX)
                            Spacer()
                        }
                    )

                // Labels
                VStack {
                    HStack {
                        Text("Before")
                            .font(CozyTheme.serifFont(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(Color.black.opacity(0.45)))
                            .padding(14)
                            .opacity(sliderPosition > 0.15 ? 1 : 0)

                        Spacer()

                        Text("After")
                            .font(CozyTheme.serifFont(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule().fill(CozyTheme.amberHearth.opacity(0.8))
                            )
                            .padding(14)
                            .opacity(sliderPosition < 0.85 ? 1 : 0)
                    }
                    Spacer()
                }

                // Divider line + handle
                ZStack {
                    Rectangle()
                        .fill(Color.white)
                        .frame(width: 2.5)
                        .shadow(color: CozyTheme.amberHearth.opacity(0.3), radius: 4)

                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 38, height: 38)
                            .shadow(color: CozyTheme.walnutBrown.opacity(0.2), radius: 8)

                        HStack(spacing: 3) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 10, weight: .bold))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 10, weight: .bold))
                        }
                        .foregroundColor(CozyTheme.amberHearth)
                    }
                    .scaleEffect(isDragging ? 1.15 : 1.0)
                }
                .position(x: dividerX, y: geometry.size.height / 2)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            isDragging = true
                            sliderPosition = max(0.05, min(0.95, value.location.x / width))
                        }
                        .onEnded { _ in
                            isDragging = false
                        }
                )
            }
            .clipShape(RoundedRectangle(cornerRadius: 22))
            .overlay(
                RoundedRectangle(cornerRadius: 22)
                    .stroke(CozyTheme.honeyGold.opacity(0.25), lineWidth: 1.5)
            )
        }
        .animation(.spring(response: 0.25, dampingFraction: 0.8), value: isDragging)
    }
}
