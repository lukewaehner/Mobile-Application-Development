import Foundation

class DebugManager {
    static let shared = DebugManager()
    
    // MARK: - Debug Flags
    // Set these to false for production builds
    private let isDebugEnabled = true
    private let isVolumeDebugEnabled = true
    private let isWorkoutDebugEnabled = true
    private let isCoreDataDebugEnabled = true
    private let isAnalyticsDebugEnabled = true
    
    private init() {}
    
    // MARK: - General Debug Logging
    func log(_ message: String, category: DebugCategory = .general) {
        guard isDebugEnabled && isCategoryEnabled(category) else { return }
        
        let timestamp = DateFormatter.debugTimestamp.string(from: Date())
        let prefix = category.prefix
        print("[\(timestamp)] \(prefix) \(message)")
    }
    
    // MARK: - Conditional Debug Execution
    func execute(_ block: () -> Void, category: DebugCategory = .general) {
        guard isDebugEnabled && isCategoryEnabled(category) else { return }
        block()
    }
    
    // MARK: - Performance Timing
    func time<T>(_ operation: String, category: DebugCategory = .general, block: () -> T) -> T {
        guard isDebugEnabled && isCategoryEnabled(category) else {
            return block()
        }
        
        let startTime = CFAbsoluteTimeGetCurrent()
        let result = block()
        let timeElapsed = CFAbsoluteTimeGetCurrent() - startTime
        
        log("\(operation) took \(String(format: "%.3f", timeElapsed))s", category: category)
        return result
    }
    
    // MARK: - Private Helpers
    private func isCategoryEnabled(_ category: DebugCategory) -> Bool {
        switch category {
        case .general:
            return true
        case .volume:
            return isVolumeDebugEnabled
        case .workout:
            return isWorkoutDebugEnabled
        case .coreData:
            return isCoreDataDebugEnabled
        case .analytics:
            return isAnalyticsDebugEnabled
        }
    }
}

// MARK: - Debug Categories
enum DebugCategory {
    case general
    case volume
    case workout
    case coreData
    case analytics
    
    var prefix: String {
        switch self {
        case .general:
            return "🔧"
        case .volume:
            return "📊"
        case .workout:
            return "💪"
        case .coreData:
            return "💾"
        case .analytics:
            return "📈"
        }
    }
}

// MARK: - DateFormatter Extension
private extension DateFormatter {
    static let debugTimestamp: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss.SSS"
        return formatter
    }()
}

// MARK: - Convenience Extensions
extension DebugManager {
    // Volume-specific logging
    func logVolume(_ message: String) {
        log(message, category: .volume)
    }
    
    // Workout-specific logging
    func logWorkout(_ message: String) {
        log(message, category: .workout)
    }
    
    // Core Data-specific logging
    func logCoreData(_ message: String) {
        log(message, category: .coreData)
    }
    
    // Analytics-specific logging
    func logAnalytics(_ message: String) {
        log(message, category: .analytics)
    }
} 
