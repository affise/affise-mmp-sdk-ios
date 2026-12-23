import Foundation

internal class ScheduledTimer {
    
    private var timer: Timer?
    private let onTimer: () -> Void
    
    init(interval: TimeInterval, repeats: Bool, onTimer: @escaping () -> Void) {
        self.onTimer = onTimer
        
        self.timer = self.makeTimer(interval: interval, repeats: repeats)
        
        DispatchQueue.main.async { [weak self] in
            guard let timer = self?.timer else { return }
            RunLoop.main.add(timer, forMode: .common)
        }
    }
    
    func stop() {
        if timer == nil { return }
        //Stop timer
        timer?.invalidate()
        timer = nil
    }

    @objc
    private func onTimerExecute() {
        onTimer()
    }

    private func makeTimer(interval: TimeInterval, repeats: Bool) -> Timer {
        return Timer(
            timeInterval: interval,
            repeats: repeats
        ) { [weak self] _ in
            self?.onTimerExecute()
        }
    }
}
