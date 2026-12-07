import Foundation
import CoreGraphics
import SpriteKit
import UIKit

extension UIColor {
    convenience init(hex: String) {
        var raw = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if raw.hasPrefix("#") { raw.removeFirst() }
        var value: UInt64 = 0
        Scanner(string: raw).scanHexInt64(&value)
        let r = CGFloat((value >> 16) & 0xFF) / 255
        let g = CGFloat((value >> 8) & 0xFF) / 255
        let b = CGFloat(value & 0xFF) / 255
        self.init(red: r, green: g, blue: b, alpha: 1)
    }
}

extension CGVector {
    var length: CGFloat {
        sqrt(dx * dx + dy * dy)
    }

    func scaled(_ factor: CGFloat) -> CGVector {
        CGVector(dx: dx * factor, dy: dy * factor)
    }

    func normalized() -> CGVector {
        let len = length
        guard len > 0.0001 else { return CGVector(dx: 0, dy: 1) }
        return CGVector(dx: dx / len, dy: dy / len)
    }
}

extension CGPoint {
    func offset(dx: CGFloat, dy: CGFloat) -> CGPoint {
        CGPoint(x: x + dx, y: y + dy)
    }
}

enum SpriteFactory {
    /// 纯代码生成径向渐变光斑纹理，供 glow / emitter 使用，零图片依赖。
    static func glowTexture(diameter: CGFloat = 48, color: UIColor = .white) -> SKTexture {
        let size = CGSize(width: diameter, height: diameter)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            let center = CGPoint(x: diameter / 2, y: diameter / 2)
            let colors = [color.cgColor, color.withAlphaComponent(0).cgColor] as CFArray
            guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                            colors: colors,
                                            locations: [0, 1]) else { return }
            context.cgContext.drawRadialGradient(gradient,
                                                 startCenter: center,
                                                 startRadius: 0,
                                                 endCenter: center,
                                                 endRadius: diameter / 2,
                                                 options: [])
        }
        return SKTexture(image: image)
    }

    /// 部分设备/系统语言下 PostScript 字体名不可用，SKLabelNode 会回退到不可预期的字体。
    /// 这里先向 iOS 核实字体是否存在，不存在就换成系统字体的真实 PostScript 名。
    static func safeFontName(_ preferred: String, size: CGFloat) -> String {
        if UIFont(name: preferred, size: size) != nil { return preferred }
        return UIFont.systemFont(ofSize: size, weight: .semibold).fontName
    }

    static func label(_ text: String,
                      size: CGFloat,
                      color: UIColor,
                      font: String = "Menlo-Bold") -> SKLabelNode {
        let node = SKLabelNode(fontNamed: safeFontName(font, size: size))
        node.text = text
        node.fontSize = size
        node.fontColor = color
        node.horizontalAlignmentMode = .center
        node.verticalAlignmentMode = .center
        return node
    }

    static func neonLine(from start: CGPoint,
                         to end: CGPoint,
                         color: UIColor,
                         width: CGFloat = 2,
                         glow: CGFloat = 0.65) -> SKShapeNode {
        let path = CGMutablePath()
        path.move(to: start)
        path.addLine(to: end)
        let line = SKShapeNode(path: path)
        line.strokeColor = color
        line.lineWidth = width
        line.glowWidth = glow
        line.blendMode = .add
        return line
    }

    static func edgeBody(from start: CGPoint, to end: CGPoint) -> SKPhysicsBody {
        let path = CGMutablePath()
        path.move(to: start)
        path.addLine(to: end)
        let body = SKPhysicsBody(edgeChainFrom: path)
        body.categoryBitMask = PhysicsCategory.wall
        body.collisionBitMask = PhysicsCategory.ball
        body.contactTestBitMask = PhysicsCategory.ball
        body.friction = 0
        body.restitution = 0.62
        return body
    }

    static func panel(rect: CGRect, color: UIColor, fillAlpha: CGFloat = 0.12) -> SKShapeNode {
        let node = SKShapeNode(rect: rect, cornerRadius: 8)
        node.strokeColor = color
        node.fillColor = color.withAlphaComponent(fillAlpha)
        node.lineWidth = 2
        node.glowWidth = 4
        return node
    }
}
