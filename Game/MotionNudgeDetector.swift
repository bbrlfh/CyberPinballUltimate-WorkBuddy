import Foundation
import CoreMotion

/// 把真实晃台（横向加速度突变）转换成与屏幕轻触 nudge 相同的方向信号。
/// 阈值 0.42g 是为了过滤走路时的低频晃动；0.35s 冷却防止一次挥手算成三次。
final class MotionNudgeDetector {
    private let motion = CMMotionManager()
    private var previousX: Double = 0
    private var lastFire: Date = .distantPast
    private let threshold = 0.42
    private let cooldown: TimeInterval = 0.35

    var onNudge: ((Double) -> Void)?

    var isAvailable: Bool { motion.isAccelerometerAvailable }

    func start() {
        guard motion.isAccelerometerAvailable, !motion.isAccelerometerActive else { return }
        motion.accelerometerUpdateInterval = 1.0 / 60.0
        motion.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
            guard let self, let data else { return }
            let x = data.acceleration.x
            let delta = x - self.previousX
            self.previousX = x
            let now = Date()
            guard abs(delta) > self.threshold,
                  now.timeIntervalSince(self.lastFire) > self.cooldown else { return }
            self.lastFire = now
            self.onNudge?(delta > 0 ? 1 : -1)
        }
    }

    func stop() {
        if motion.isAccelerometerActive { motion.stopAccelerometerUpdates() }
    }
}
