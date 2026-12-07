import Foundation

// 轻量音效占位：保留接口，避免外部调用出错
final class SynthSoundManager {
    static let shared = SynthSoundManager()
    private init() {}
    private var enabled = true

    func setEnabled(_ value: Bool) { enabled = value }

    func play(_ sound: Sound) {
        guard enabled else { return }
        // 音效由系统轻微反馈替代，保证无签名环境下稳定运行
    }

    enum Sound {
        case click, launch, hit, win, coin
    }
}
