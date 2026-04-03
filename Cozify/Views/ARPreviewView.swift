import SwiftUI
import ARKit
import RealityKit

struct ARPreviewView: View {
    let item: CozyItem
    @Environment(\.dismiss) private var dismiss
    @State private var placedItem = false

    var body: some View {
        ZStack {
            if ARWorldTrackingConfiguration.isSupported {
                ARViewContainer(item: item, placedItem: $placedItem)
                    .ignoresSafeArea()

                overlay
            } else {
                unsupportedFallback
            }
        }
    }

    // MARK: - Overlay

    private var overlay: some View {
        VStack {
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 38, height: 38)
                        .background(Circle().fill(Color.black.opacity(0.45)))
                }

                Spacer()

                Text("See it in your room")
                    .font(CozyTheme.serifFont(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.4), radius: 4)

                Spacer()
                Color.clear.frame(width: 38, height: 38)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            Spacer()

            itemInfoCard
        }
    }

    private var itemInfoCard: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(item.category.color.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: item.category.icon)
                    .font(.system(size: 18))
                    .foregroundColor(item.category.color)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(item.name)
                    .font(CozyTheme.serifFont(size: 15, weight: .semibold))
                    .foregroundColor(CozyTheme.espresso)
                Text(placedItem ? "Placed! Tap again to move" : "Tap a surface to place")
                    .font(CozyTheme.bodyFont(size: 12))
                    .foregroundColor(CozyTheme.warmStone)
            }

            Spacer()

            Text(item.estimatedPrice)
                .font(CozyTheme.bodyFont(size: 14, weight: .semibold))
                .foregroundColor(CozyTheme.amberHearth)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(CozyTheme.honeyGold.opacity(0.2), lineWidth: 1)
                )
        )
        .padding(.horizontal, 20)
        .padding(.bottom, 30)
    }

    // MARK: - Unsupported Fallback

    private var unsupportedFallback: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "arkit")
                .font(.system(size: 56))
                .foregroundColor(CozyTheme.warmStone.opacity(0.5))

            Text("AR Not Available")
                .font(CozyTheme.serifFont(size: 24, weight: .bold))
                .foregroundColor(CozyTheme.espresso)

            Text("Your device doesn't support AR previews.\nTry on a device with ARKit support.")
                .font(CozyTheme.bodyFont(size: 15))
                .foregroundColor(CozyTheme.walnutBrown.opacity(0.7))
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Spacer()

            Button { dismiss() } label: {
                Text("Dismiss")
                    .font(CozyTheme.serifFont(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(CozyTheme.amberGradient)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity)
        .background(CozyTheme.backgroundGradient.ignoresSafeArea())
    }
}

// MARK: - AR View Container

struct ARViewContainer: UIViewRepresentable {
    let item: CozyItem
    @Binding var placedItem: Bool

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)

        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal, .vertical]
        config.environmentTexturing = .automatic
        arView.session.run(config)

        let coachingOverlay = ARCoachingOverlayView()
        coachingOverlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        coachingOverlay.session = arView.session
        coachingOverlay.goal = .horizontalPlane
        arView.addSubview(coachingOverlay)

        let tapGesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        arView.addGestureRecognizer(tapGesture)

        return arView
    }

    func updateUIView(_ uiView: ARView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(item: item, placedItem: $placedItem)
    }

    class Coordinator: NSObject {
        let item: CozyItem
        @Binding var placedItem: Bool

        init(item: CozyItem, placedItem: Binding<Bool>) {
            self.item = item
            self._placedItem = placedItem
        }

        @objc func handleTap(_ recognizer: UITapGestureRecognizer) {
            guard let arView = recognizer.view as? ARView else { return }
            let location = recognizer.location(in: arView)

            let results = arView.raycast(from: location, allowing: .estimatedPlane, alignment: .any)
            guard let firstResult = results.first else { return }

            let anchor = AnchorEntity(world: firstResult.worldTransform)
            let boxSize: Float = 0.3
            let mesh = MeshResource.generateBox(size: boxSize, cornerRadius: 0.01)
            let material = SimpleMaterial(
                color: UIColor(CozyTheme.amberHearth).withAlphaComponent(0.7),
                isMetallic: false
            )
            let boxEntity = ModelEntity(mesh: mesh, materials: [material])
            boxEntity.position.y = boxSize / 2

            let textMesh = MeshResource.generateText(
                item.name,
                extrusionDepth: 0.005,
                font: .systemFont(ofSize: 0.04, weight: .semibold),
                containerFrame: .zero,
                alignment: .center,
                lineBreakMode: .byTruncatingTail
            )
            let textMaterial = SimpleMaterial(color: .white, isMetallic: false)
            let textEntity = ModelEntity(mesh: textMesh, materials: [textMaterial])

            let textBounds = textEntity.visualBounds(relativeTo: nil)
            let textWidth = textBounds.extents.x
            textEntity.position = SIMD3<Float>(
                -textWidth / 2,
                boxSize + 0.02,
                0
            )

            anchor.addChild(boxEntity)
            anchor.addChild(textEntity)
            arView.scene.addAnchor(anchor)

            DispatchQueue.main.async {
                self.placedItem = true
            }
        }
    }
}
