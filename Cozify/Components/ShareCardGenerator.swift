import UIKit

enum ShareCardGenerator {
    private static let cream = UIColor(red: 1, green: 248 / 255, blue: 239 / 255, alpha: 1)
    private static let espresso = UIColor(red: 42 / 255, green: 28 / 255, blue: 18 / 255, alpha: 1)
    private static let amber = UIColor(red: 213 / 255, green: 154 / 255, blue: 75 / 255, alpha: 1)
    private static let walnut = UIColor(red: 139 / 255, green: 91 / 255, blue: 46 / 255, alpha: 1)
    private static let warmStone = UIColor(red: 179 / 255, green: 166 / 255, blue: 154 / 255, alpha: 1)
    private static let honey = UIColor(red: 240 / 255, green: 207 / 255, blue: 154 / 255, alpha: 1)

    /// Side-by-side before/after share image with brand frame, optional shopping list, and footer.
    static func generateShareCard(
        beforeImage: UIImage,
        afterImage: UIImage?,
        roomType: String,
        items: [CozyItem]
    ) -> UIImage {
        let after = afterImage ?? beforeImage

        let contentWidth: CGFloat = 1080
        let padding: CGFloat = 32
        let frameInset: CGFloat = 12
        let labelRowHeight: CGFloat = 36
        let imagePaneHeight: CGFloat = 420
        let gapBetweenPanes: CGFloat = 16
        let listTopSpacing: CGFloat = 28
        let listLineHeight: CGFloat = 34
        let listHeaderHeight: CGFloat = 40
        let shoppingListHeight: CGFloat = items.isEmpty
            ? 0
            : listTopSpacing + listHeaderHeight + CGFloat(items.count) * listLineHeight + 8
        let footerTaglineHeight: CGFloat = 52
        let outerBottomPadding: CGFloat = 28

        let titleHeight: CGFloat = roomType.isEmpty ? 0 : 48
        let innerTop: CGFloat = padding + frameInset
        var cursorY = innerTop + titleHeight

        let innerContentHeight = titleHeight + labelRowHeight + imagePaneHeight + shoppingListHeight
            + footerTaglineHeight + outerBottomPadding
        let totalHeight = innerContentHeight + padding * 2 + frameInset * 2

        let renderer = UIGraphicsImageRenderer(size: CGSize(width: contentWidth, height: totalHeight))

        return renderer.image { _ in
            let fullRect = CGRect(origin: .zero, size: CGSize(width: contentWidth, height: totalHeight))
            cream.setFill()
            UIRectFill(fullRect)

            let frameRect = fullRect.insetBy(dx: frameInset, dy: frameInset)
            let framePath = UIBezierPath(roundedRect: frameRect, cornerRadius: 24)
            honey.withAlphaComponent(0.45).setStroke()
            framePath.lineWidth = 4
            framePath.stroke()

            amber.withAlphaComponent(0.9).setStroke()
            let innerFrame = frameRect.insetBy(dx: 6, dy: 6)
            let innerPath = UIBezierPath(roundedRect: innerFrame, cornerRadius: 20)
            innerPath.lineWidth = 1.5
            innerPath.stroke()

            cursorY = innerTop + titleHeight

            if !roomType.isEmpty {
                let title = "Your Cozy \(roomType)" as NSString
                let titleFont = UIFont(name: "Georgia-Bold", size: 30) ?? .boldSystemFont(ofSize: 30)
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: titleFont,
                    .foregroundColor: espresso
                ]
                let titleSize = title.size(withAttributes: attrs)
                title.draw(
                    at: CGPoint(x: (contentWidth - titleSize.width) / 2, y: innerTop + 4),
                    withAttributes: attrs
                )
            }

            let labelFont = UIFont(name: "Georgia-Bold", size: 22) ?? .boldSystemFont(ofSize: 22)
            let labelAttrs: [NSAttributedString.Key: Any] = [
                .font: labelFont,
                .foregroundColor: espresso
            ]

            let usableWidth = contentWidth - padding * 2 - frameInset * 2
            let paneWidth = (usableWidth - gapBetweenPanes) / 2
            let imagesLeft = padding + frameInset

            let beforeText = "Before" as NSString
            let afterText = "After" as NSString
            let beforeSize = beforeText.size(withAttributes: labelAttrs)
            let afterSize = afterText.size(withAttributes: labelAttrs)
            beforeText.draw(
                in: CGRect(
                    x: imagesLeft + (paneWidth - beforeSize.width) / 2,
                    y: cursorY,
                    width: beforeSize.width,
                    height: labelRowHeight
                ),
                withAttributes: labelAttrs
            )
            afterText.draw(
                in: CGRect(
                    x: imagesLeft + paneWidth + gapBetweenPanes + (paneWidth - afterSize.width) / 2,
                    y: cursorY,
                    width: afterSize.width,
                    height: labelRowHeight
                ),
                withAttributes: labelAttrs
            )

            cursorY += labelRowHeight

            let corner: CGFloat = 14
            let beforeRect = CGRect(x: imagesLeft, y: cursorY, width: paneWidth, height: imagePaneHeight)
            let afterRect = CGRect(
                x: imagesLeft + paneWidth + gapBetweenPanes,
                y: cursorY,
                width: paneWidth,
                height: imagePaneHeight
            )

            drawImage(beforeImage, in: beforeRect, cornerRadius: corner)
            drawImage(after, in: afterRect, cornerRadius: corner)

            walnut.withAlphaComponent(0.35).setStroke()
            UIBezierPath(roundedRect: beforeRect.insetBy(dx: -2, dy: -2), cornerRadius: corner + 2).stroke()
            UIBezierPath(roundedRect: afterRect.insetBy(dx: -2, dy: -2), cornerRadius: corner + 2).stroke()

            cursorY += imagePaneHeight + listTopSpacing

            if !items.isEmpty {
                let listHeader = "Shopping list" as NSString
                let listHeaderFont = UIFont(name: "Georgia-Bold", size: 24) ?? .boldSystemFont(ofSize: 24)
                listHeader.draw(
                    at: CGPoint(x: imagesLeft, y: cursorY),
                    withAttributes: [
                        .font: listHeaderFont,
                        .foregroundColor: espresso
                    ]
                )
                cursorY += listHeaderHeight

                let bodyFont = roundedFont(size: 20, weight: .regular)
                for item in items {
                    let line = "• \(item.name)  \(item.estimatedPrice)" as NSString
                    line.draw(
                        at: CGPoint(x: imagesLeft, y: cursorY),
                        withAttributes: [
                            .font: bodyFont,
                            .foregroundColor: walnut
                        ]
                    )
                    cursorY += listLineHeight
                }
            }

            let glowLine = CGRect(
                x: imagesLeft,
                y: totalHeight - footerTaglineHeight - 6,
                width: usableWidth,
                height: 3
            )
            let glowPath = UIBezierPath(roundedRect: glowLine, cornerRadius: 1.5)
            amber.withAlphaComponent(0.35).setFill()
            glowPath.fill()

            let tagline = "Cozified by Cozify" as NSString
            let tagFont = UIFont(name: "Georgia", size: 26) ?? .systemFont(ofSize: 26)
            let tagAttrs: [NSAttributedString.Key: Any] = [
                .font: tagFont,
                .foregroundColor: warmStone
            ]
            let tagSize = tagline.size(withAttributes: tagAttrs)
            tagline.draw(
                at: CGPoint(x: (contentWidth - tagSize.width) / 2, y: totalHeight - footerTaglineHeight + 8),
                withAttributes: tagAttrs
            )
        }
    }

    private static func drawImage(_ image: UIImage, in rect: CGRect, cornerRadius: CGFloat) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        ctx.saveGState()
        let path = UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius)
        path.addClip()

        let size = image.size
        guard size.width > 0, size.height > 0 else {
            espresso.withAlphaComponent(0.08).setFill()
            ctx.fill(rect)
            ctx.restoreGState()
            return
        }

        let scale = max(rect.width / size.width, rect.height / size.height)
        let drawW = size.width * scale
        let drawH = size.height * scale
        let drawRect = CGRect(
            x: rect.midX - drawW / 2,
            y: rect.midY - drawH / 2,
            width: drawW,
            height: drawH
        )
        image.draw(in: drawRect)

        ctx.restoreGState()
    }

    /// Vertical 1080×1920 story card with side-by-side before/after, brand frame, and watermark.
    static func generateInstagramStoryCard(
        beforeImage: UIImage,
        afterImage: UIImage?,
        roomType: String
    ) -> UIImage {
        let after = afterImage ?? beforeImage
        let width: CGFloat = 1080
        let height: CGFloat = 1920
        let padding: CGFloat = 40
        let imagePaneHeight: CGFloat = 620
        let gapBetweenPanes: CGFloat = 16

        let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height))

        return renderer.image { _ in
            let fullRect = CGRect(origin: .zero, size: CGSize(width: width, height: height))
            cream.setFill()
            UIRectFill(fullRect)

            let framePath = UIBezierPath(roundedRect: fullRect.insetBy(dx: 16, dy: 16), cornerRadius: 32)
            honey.withAlphaComponent(0.4).setStroke()
            framePath.lineWidth = 4
            framePath.stroke()

            let innerFrame = fullRect.insetBy(dx: 22, dy: 22)
            let innerPath = UIBezierPath(roundedRect: innerFrame, cornerRadius: 28)
            amber.withAlphaComponent(0.8).setStroke()
            innerPath.lineWidth = 1.5
            innerPath.stroke()

            // Title
            var cursorY: CGFloat = 80
            let titleFont = UIFont(name: "Georgia-Bold", size: 42) ?? .boldSystemFont(ofSize: 42)
            let title = (roomType.isEmpty ? "My Cozy Space" : "Your Cozy \(roomType)") as NSString
            let titleAttrs: [NSAttributedString.Key: Any] = [.font: titleFont, .foregroundColor: espresso]
            let titleSize = title.size(withAttributes: titleAttrs)
            title.draw(
                at: CGPoint(x: (width - titleSize.width) / 2, y: cursorY),
                withAttributes: titleAttrs
            )
            cursorY += titleSize.height + 28

            // "Before" / "After" labels
            let labelFont = UIFont(name: "Georgia-Bold", size: 26) ?? .boldSystemFont(ofSize: 26)
            let labelAttrs: [NSAttributedString.Key: Any] = [.font: labelFont, .foregroundColor: espresso]

            let usable = width - padding * 2
            let paneW = (usable - gapBetweenPanes) / 2
            let leftX = padding

            let beforeLabel = "Before" as NSString
            let afterLabel = "After" as NSString
            let bSize = beforeLabel.size(withAttributes: labelAttrs)
            let aSize = afterLabel.size(withAttributes: labelAttrs)
            beforeLabel.draw(at: CGPoint(x: leftX + (paneW - bSize.width) / 2, y: cursorY), withAttributes: labelAttrs)
            afterLabel.draw(at: CGPoint(x: leftX + paneW + gapBetweenPanes + (paneW - aSize.width) / 2, y: cursorY), withAttributes: labelAttrs)
            cursorY += bSize.height + 12

            // Image panes
            let corner: CGFloat = 18
            let beforeRect = CGRect(x: leftX, y: cursorY, width: paneW, height: imagePaneHeight)
            let afterRect = CGRect(x: leftX + paneW + gapBetweenPanes, y: cursorY, width: paneW, height: imagePaneHeight)

            drawImage(beforeImage, in: beforeRect, cornerRadius: corner)
            drawImage(after, in: afterRect, cornerRadius: corner)

            walnut.withAlphaComponent(0.3).setStroke()
            UIBezierPath(roundedRect: beforeRect.insetBy(dx: -2, dy: -2), cornerRadius: corner + 2).stroke()
            UIBezierPath(roundedRect: afterRect.insetBy(dx: -2, dy: -2), cornerRadius: corner + 2).stroke()

            cursorY += imagePaneHeight + 50

            // Warm divider
            let divider = CGRect(x: padding, y: cursorY, width: usable, height: 3)
            amber.withAlphaComponent(0.35).setFill()
            UIBezierPath(roundedRect: divider, cornerRadius: 1.5).fill()
            cursorY += 30

            // QR placeholder area
            let qrSize: CGFloat = 120
            let qrRect = CGRect(x: width - padding - qrSize, y: cursorY, width: qrSize, height: qrSize)
            warmStone.withAlphaComponent(0.15).setFill()
            UIBezierPath(roundedRect: qrRect, cornerRadius: 14).fill()
            warmStone.withAlphaComponent(0.3).setStroke()
            UIBezierPath(roundedRect: qrRect.insetBy(dx: 1, dy: 1), cornerRadius: 13).stroke()

            let qrLabel = "QR" as NSString
            let qrFont = roundedFont(size: 16, weight: .semibold)
            let qrAttrs: [NSAttributedString.Key: Any] = [.font: qrFont, .foregroundColor: warmStone]
            let qrLabelSize = qrLabel.size(withAttributes: qrAttrs)
            qrLabel.draw(
                at: CGPoint(x: qrRect.midX - qrLabelSize.width / 2, y: qrRect.midY - qrLabelSize.height / 2),
                withAttributes: qrAttrs
            )

            // Watermark text beside QR
            let watermark = "Cozified by\nCozify" as NSString
            let watermarkFont = UIFont(name: "Georgia-Bold", size: 36) ?? .boldSystemFont(ofSize: 36)
            let watermarkAttrs: [NSAttributedString.Key: Any] = [
                .font: watermarkFont,
                .foregroundColor: espresso
            ]
            let watermarkRect = CGRect(x: padding, y: cursorY + 10, width: width - padding * 2 - qrSize - 20, height: 100)
            watermark.draw(in: watermarkRect, withAttributes: watermarkAttrs)

            // Bottom tagline
            let bottomTag = "make any space feel like home" as NSString
            let tagFont = UIFont(name: "Georgia", size: 22) ?? .systemFont(ofSize: 22)
            let tagAttrs: [NSAttributedString.Key: Any] = [.font: tagFont, .foregroundColor: warmStone]
            let tagSize = bottomTag.size(withAttributes: tagAttrs)
            bottomTag.draw(
                at: CGPoint(x: (width - tagSize.width) / 2, y: height - 80),
                withAttributes: tagAttrs
            )
        }
    }

    private static func roundedFont(size: CGFloat, weight: UIFont.Weight) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        guard let descriptor = base.fontDescriptor.withDesign(.rounded) else {
            return base
        }
        return UIFont(descriptor: descriptor, size: size)
    }
}
