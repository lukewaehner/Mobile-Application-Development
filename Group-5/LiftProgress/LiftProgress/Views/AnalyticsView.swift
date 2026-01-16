import SwiftUI
import Charts
import CoreData

struct AnalyticsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \WorkoutSession.date, ascending: false)],
        predicate: NSPredicate(format: "isCompleted == YES"),
        animation: .default
    ) private var workoutSessions: FetchedResults<WorkoutSession>
    
    @AppStorage("useMetric") private var useMetric: Bool = false
    @State private var timeFilter: TimeFilter = .month
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 20) {
                    // Time Filter Picker
                    timeFilterPicker
                    
                    // Summary Cards Grid
                    summaryCardsGrid
                    
                    // Volume Chart
                    volumeChartCard
                    
                    // Duration Chart
                    durationChartCard
                    
                    // Workout Frequency Chart
                    workoutFrequencyCard
                }
                .padding()
            }
            .navigationTitle("Analytics")
            .onAppear {
                debugWorkoutSessions()
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.bar.xaxis")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 80, height: 80)
                .foregroundColor(.gray)
            
            Text("No Workout Data")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Complete workouts to see your analytics")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Spacer()
        }
        .padding(.top, 100)
        .frame(maxWidth: .infinity)
    }
    
    private var timeFilterPicker: some View {
        Picker("Time Range", selection: $timeFilter) {
            Text("7 Days").tag(TimeFilter.week)
            Text("30 Days").tag(TimeFilter.month)
            Text("3 Months").tag(TimeFilter.threeMonths)
            Text("6 Months").tag(TimeFilter.sixMonths)
            Text("1 Year").tag(TimeFilter.year)
        }
        .pickerStyle(SegmentedPickerStyle())
    }
    
    private var workoutSummaryCard: some View {
        VStack(spacing: 16) {
            Text("Workout Summary")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 12) {
                summaryMetric(
                    value: "\(workoutsThisWeek)",
                    label: "This Week",
                    icon: "calendar.badge.clock",
                    color: .green
                )
                
                Divider()
                    .frame(height: 40)
                
                summaryMetric(
                    value: averageWorkoutDuration,
                    label: "Avg Duration",
                    icon: "clock",
                    color: .orange
                )
                
                Divider()
                    .frame(height: 40)
                
                summaryMetric(
                    value: "\(totalSets)",
                    label: "Total Sets",
                    icon: "repeat",
                    color: .blue
                )
            }
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    private var workoutFrequencyCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Workout Frequency")
                .font(.headline)
            
            HStack(spacing: 6) {
                ForEach(0..<7) { index in
                    let weekday = getWeekdayName(for: index)
                    let count = getWorkoutCountForWeekday(index)
                    
                    VStack(spacing: 8) {
                        Text("\(count)")
                            .font(.callout)
                            .fontWeight(.semibold)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.blue.opacity(0.3))
                            .frame(height: CGFloat(count) * 8 + 10)
                        
                        Text(weekday)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Chart Cards
    
    private var volumeChartCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Volume - Last 7 Days")
                .font(.headline)
                .foregroundColor(.primary)
            
            let volumeData = getVolumeData()
            
            if volumeData.isEmpty {
                Text("No workout data available for the last 7 days")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 40)
            } else {
                Chart(volumeData, id: \.date) { data in
                    AreaMark(
                        x: .value("Date", data.date, unit: .day),
                        y: .value("Volume", data.volume)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue.opacity(0.6), .blue.opacity(0.1)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
                .frame(height: 200)
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { value in
                        AxisGridLine()
                        AxisTick()
                        AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                    }
                }
                .chartYAxis {
                    AxisMarks { value in
                        AxisGridLine()
                        AxisTick()
                        AxisValueLabel()
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var durationChartCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Workout Duration - Last 7 Days")
                .font(.headline)
            
            if let weeklyData = getWeeklyDurationData() {
                Chart {
                    ForEach(weeklyData, id: \.day) { dayData in
                        ForEach(Array(dayData.workouts.enumerated()), id: \.offset) { index, workout in
                            BarMark(
                                x: .value("Day", "\(dayData.dayName)_\(index)"),
                                y: .value("Duration", workout.minutes)
                            )
                            .foregroundStyle(getBarColor(for: index))
                            .cornerRadius(2)
                        }
                    }
                }
                .frame(height: 220)
                .chartPlotStyle { plotArea in
                    plotArea
                        .background(Color.clear)
                        .border(Color.clear)
                }
                .chartXAxis {
                    AxisMarks { value in
                        if let stringValue = value.as(String.self) {
                            let dayName = stringValue.components(separatedBy: "_").first ?? ""
                            let index = Int(stringValue.components(separatedBy: "_").last ?? "0") ?? 0
                            
                            if index == 0 {
                                AxisValueLabel(dayName)
                                    .foregroundStyle(.secondary)
                            } else {
                                AxisValueLabel("")
                            }
                        }
                    }
                }
                .chartYAxis {
                    AxisMarks(values: .automatic) { value in
                        if let minutes = value.as(Double.self) {
                            AxisValueLabel("\(Int(minutes)) min")
                                .foregroundStyle(.secondary)
                        }
                        AxisGridLine()
                            .foregroundStyle(.secondary.opacity(0.3))
                        AxisTick()
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
            } else {
                Text("No workouts in the last 7 days")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            }
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    private func getBarColor(for index: Int) -> Color {
        switch index {
        case 0:
            return Color.orange
        case 1:
            return Color.orange.opacity(0.7)
        case 2:
            return Color.orange.opacity(0.5)
        default:
            return Color.orange
        }
    }
    
    private func metricCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                    .frame(width: 24, height: 24)
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
    
    private func summaryMetric(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.headline)
            
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Summary Cards
    
    private var summaryCardsGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            // Total Volume Card
            metricCard(
                title: "Total Volume",
                value: formatVolume(calculateTotalVolume()),
                icon: "scalemass",
                color: .blue
            )
            
            // Workout Count Card
            metricCard(
                title: "Workouts",
                value: "\(filteredSessions.count)",
                icon: "figure.strengthtraining.traditional",
                color: .green
            )
            
            // Average Duration Card
            metricCard(
                title: "Avg Duration",
                value: averageWorkoutDuration,
                icon: "clock",
                color: .orange
            )
            
            // Total Sets Card
            metricCard(
                title: "Total Sets",
                value: "\(totalSets)",
                icon: "repeat",
                color: .purple
            )
            
            // Best Volume Day Card
            metricCard(
                title: "Best Volume Day",
                value: formatVolume(bestVolumeDay),
                icon: "trophy",
                color: .yellow
            )
            
            // Consistency Card
            metricCard(
                title: "Consistency",
                value: "\(workoutConsistencyPercentage)%",
                icon: "calendar.badge.checkmark",
                color: .mint
            )
            
            // Average Sets per Workout
            metricCard(
                title: "Avg Sets/Workout",
                value: String(format: "%.1f", averageSetsPerWorkout),
                icon: "list.number",
                color: .indigo
            )
            
            // Most Active Day
            metricCard(
                title: "Most Active Day",
                value: mostActiveDay,
                icon: "calendar.day.timeline.leading",
                color: .red
            )
        }
    }
    
    // MARK: - Data processing
    
    private var filteredSessions: [WorkoutSession] {
        let startDate = timeFilter.startDate
        return workoutSessions.filter { session in
            guard let date = session.date else { return false }
            return date >= startDate && date <= Date()
        }
    }
    
    private var workoutsThisWeek: Int {
        let calendar = Calendar.current
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date()))!
        
        return workoutSessions.filter { session in
            guard let date = session.date else { return false }
            return date >= startOfWeek && date <= Date()
        }.count
    }
    
    private var totalSets: Int {
        filteredSessions.reduce(0) { $0 + $1.setCount }
    }
    
    private var averageWorkoutDuration: String {
        let totalSessions = filteredSessions.count
        guard totalSessions > 0 else { return "0 min" }
        
        let totalMinutes = filteredSessions.reduce(0.0) { $0 + $1.duration / 60 }
        let average = totalMinutes / Double(totalSessions)
        
        return "\(Int(average)) min"
    }
    
    private var bestVolumeDay: Double {
        guard !filteredSessions.isEmpty else { return 0 }
        
        let calendar = Calendar.current
        let groupedByDay = Dictionary(grouping: filteredSessions) { session in
            calendar.startOfDay(for: session.date ?? Date())
        }
        
        let dailyVolumes = groupedByDay.map { (_, sessions) in
            sessions.reduce(0.0) { $0 + $1.totalVolume }
        }
        
        return dailyVolumes.max() ?? 0
    }
    
    private var workoutConsistencyPercentage: Int {
        let calendar = Calendar.current
        let startDate = timeFilter.startDate
        let endDate = Date()
        
        let totalDays = calendar.dateComponents([.day], from: startDate, to: endDate).day ?? 0
        guard totalDays > 0 else { return 0 }
        
        let workoutDays = Set<Date>(filteredSessions.compactMap { session in
            guard let date = session.date else { return nil }
            return calendar.startOfDay(for: date)
        }).count
        
        return Int((Double(workoutDays) / Double(totalDays)) * 100)
    }
    
    private var averageSetsPerWorkout: Double {
        let totalSessions = filteredSessions.count
        guard totalSessions > 0 else { return 0 }
        
        let totalSets = filteredSessions.reduce(0) { $0 + $1.setCount }
        return Double(totalSets) / Double(totalSessions)
    }
    
    private var mostActiveDay: String {
        let calendar = Calendar.current
        let weekdayGroups = Dictionary(grouping: filteredSessions) { session in
            calendar.component(.weekday, from: session.date ?? Date())
        }
        
        let weekdayCounts = weekdayGroups.map { (weekday, sessions) in
            (weekday, sessions.count)
        }.sorted { $0.1 > $1.1 }
        
        guard let mostActiveWeekday = weekdayCounts.first?.0 else { return "No data" }
        
        let weekdays = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
        return weekdays[mostActiveWeekday - 1]
    }
    
    private func calculateTotalVolume() -> Double {
        filteredSessions.reduce(0) { $0 + $1.totalVolume }
    }
    
    private func formatVolume(_ volume: Double) -> String {
        let unit = useMetric ? "kg" : "lbs"
        if volume > 1000 {
            return String(format: "%.1fk %@", volume / 1000, unit)
        } else {
            return String(format: "%.0f %@", volume, unit)
        }
    }
    
    private func getVolumeData() -> [VolumeData] {
        debugAllWorkoutSessions()
        
        let calendar = Calendar.current
        let endDate = Date()
        let startDate = calendar.date(byAdding: .day, value: -6, to: endDate)!
        
        let request: NSFetchRequest<WorkoutSession> = WorkoutSession.fetchRequest()
        request.predicate = NSPredicate(format: "date >= %@ AND date <= %@ AND isCompleted == true", startDate as NSDate, endDate as NSDate)
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: true)]
        
        do {
            let sessions = try viewContext.fetch(request)
            
            // Recalculate volume for sessions that might have zero volume
            recalculateVolumeForSessions(sessions)
            
            DebugManager.shared.execute({
                DebugManager.shared.logAnalytics("Filtered sessions: \(sessions.count)")
                for session in sessions {
                    DebugManager.shared.logAnalytics("Session ID: \(session.objectID), Date: \(session.date ?? Date()), Volume: \(session.totalVolume)")
                }
            }, category: .analytics)
            
            let groupedSessions = Dictionary(grouping: sessions) { session in
                calendar.startOfDay(for: session.date ?? Date())
            }
            
            let volumeData = groupedSessions.map { (date, sessions) in
                let totalVolume = sessions.reduce(0) { $0 + $1.totalVolume }
                return VolumeData(date: date, volume: totalVolume)
            }.sorted { $0.date < $1.date }
            
            DebugManager.shared.execute({
                DebugManager.shared.logAnalytics("Volume data points: \(volumeData.count)")
                for point in volumeData {
                    DebugManager.shared.logAnalytics("Date: \(point.date), Volume: \(point.volume)")
                }
            }, category: .analytics)
            
            return volumeData
        } catch {
            DebugManager.shared.logAnalytics("Error fetching volume data: \(error)")
            return []
        }
    }
    
    private func recalculateVolumeForSessions(_ sessions: [WorkoutSession]) {
        var hasChanges = false
        
        for session in sessions {
            let calculatedVolume = session.exerciseSets?.allObjects.compactMap { $0 as? ExerciseSet }.reduce(0) { total, set in
                return total + (set.weight * Double(set.reps))
            } ?? 0
            
            if session.totalVolume != calculatedVolume {
                DebugManager.shared.execute({
                    DebugManager.shared.logAnalytics("Recalculating volume for session \(session.objectID): \(session.totalVolume) -> \(calculatedVolume)")
                }, category: .analytics)
                session.totalVolume = calculatedVolume
                hasChanges = true
            }
        }
        
        if hasChanges {
            do {
                try viewContext.save()
                DebugManager.shared.logAnalytics("Saved recalculated volumes")
            } catch {
                DebugManager.shared.logAnalytics("Error saving recalculated volumes: \(error)")
            }
        }
    }
    
    private func debugAllWorkoutSessions() {
        DebugManager.shared.logAnalytics("=== DEBUG: All Workout Sessions ===")
        DebugManager.shared.logAnalytics("Total sessions in database: \(workoutSessions.count)")
        
        for (index, session) in workoutSessions.enumerated() {
            let sets = session.exerciseSetsArray
            let calculatedVolume = sets.reduce(0.0) { $0 + ($1.weight * Double($1.reps)) }
            
            DebugManager.shared.logAnalytics("Session \(index + 1):")
            DebugManager.shared.logAnalytics("  ID: \(session.wrappedId)")
            DebugManager.shared.logAnalytics("  Date: \(session.date?.description ?? "nil")")
            DebugManager.shared.logAnalytics("  Completed: \(session.isCompleted)")
            DebugManager.shared.logAnalytics("  Stored Volume: \(session.totalVolume)")
            DebugManager.shared.logAnalytics("  Calculated Volume: \(calculatedVolume)")
            DebugManager.shared.logAnalytics("  Sets Count: \(sets.count)")
            DebugManager.shared.logAnalytics("  Split: \(session.workoutSplit?.wrappedName ?? "nil")")
            
            if !sets.isEmpty {
                DebugManager.shared.logAnalytics("  Sets details:")
                for (setIndex, set) in sets.enumerated() {
                    DebugManager.shared.logAnalytics("    Set \(setIndex + 1): \(set.weight)kg x \(set.reps) reps = \(set.weight * Double(set.reps)) volume")
                }
            }
            DebugManager.shared.logAnalytics("  ---")
        }
        DebugManager.shared.logAnalytics("=== END DEBUG ===")
    }
    
    private func getDurationData() -> [DurationData]? {
        guard !filteredSessions.isEmpty else { return nil }
        
        // Map sessions to duration data
        let durationData = filteredSessions.compactMap { session -> DurationData? in
            guard let date = session.date else { return nil }
            return DurationData(date: date, minutes: session.duration / 60)
        }.sorted { $0.date < $1.date }
        
        return durationData
    }
    
    private func getWorkoutCountForWeekday(_ weekday: Int) -> Int {
        let calendar = Calendar.current
        let adjustedWeekday = (weekday + 1) % 7 + 1 // Convert 0-6 to 1-7 (Sunday=1, Saturday=7)
        
        return workoutSessions.filter { session in
            guard let date = session.date else { return false }
            let sessionWeekday = calendar.component(.weekday, from: date)
            return sessionWeekday == adjustedWeekday
        }.count
    }
    
    private func getWeekdayName(for index: Int) -> String {
        let weekdays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        return weekdays[index]
    }
    
    private func getWeeklyDurationData() -> [WeeklyDurationData]? {
        let calendar = Calendar.current
        let today = Date()
        var weeklyData: [WeeklyDurationData] = []
        
        // Create 7 days starting from 6 days ago to today
        for daysBack in (0...6).reversed() {
            guard let dayDate = calendar.date(byAdding: .day, value: -daysBack, to: today) else { continue }
            let startOfDay = calendar.startOfDay(for: dayDate)
            let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
            
            // Get workouts for this specific day
            let dayWorkouts = workoutSessions.filter { session in
                guard let sessionDate = session.date else { return false }
                return sessionDate >= startOfDay && sessionDate < endOfDay
            }
            .sorted { $0.date! < $1.date! }
            .prefix(3) // Max 3 workouts per day
            .map { session in
                DurationData(date: session.date!, minutes: session.duration / 60)
            }
            
            let dayName = getDayName(for: dayDate, daysBack: daysBack)
            let day = daysBack
            
            weeklyData.append(WeeklyDurationData(
                day: day,
                dayName: dayName,
                workouts: Array(dayWorkouts)
            ))
        }
        
        return weeklyData.isEmpty ? nil : weeklyData
    }
    
    private func getDayName(for date: Date, daysBack: Int) -> String {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: date)
        let weekdays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        
        if daysBack == 0 {
            return "Today"
        } else if daysBack == 1 {
            return "Yesterday"
        } else {
            return weekdays[weekday - 1]
        }
    }
    
    private func debugWorkoutSessions() {
        DebugManager.shared.logAnalytics("=== DEBUGGING WORKOUT SESSIONS ===")
        
        let allSessions = Array(workoutSessions)
        DebugManager.shared.logAnalytics("Total workout sessions: \(allSessions.count)")
        
        for (index, session) in allSessions.enumerated() {
            DebugManager.shared.logAnalytics("Session \(index + 1):")
            DebugManager.shared.logAnalytics("  ID: \(session.wrappedId)")
            DebugManager.shared.logAnalytics("  Date: \(session.wrappedDate)")
            DebugManager.shared.logAnalytics("  Completed: \(session.isCompleted)")
            DebugManager.shared.logAnalytics("  Stored Volume: \(session.totalVolume)")
            DebugManager.shared.logAnalytics("  Duration: \(session.duration)")
            DebugManager.shared.logAnalytics("  Sets Count: \(session.setCount)")
            
            let calculatedVolume = session.exerciseSetsArray.reduce(0.0) { total, set in
                total + (set.weight * Double(set.reps))
            }
            DebugManager.shared.logAnalytics("  Calculated Volume: \(calculatedVolume)")
            
            DebugManager.shared.logAnalytics("  Sets:")
            for set in session.exerciseSetsArray {
                DebugManager.shared.logAnalytics("    - \(set.weight)kg x \(set.reps) reps = \(set.volume) volume")
            }
            DebugManager.shared.logAnalytics("")
        }
        
        // Check volume data specifically
        let volumeData = getVolumeData()
        DebugManager.shared.logAnalytics("Volume data points: \(volumeData.count)")
        for point in volumeData {
            DebugManager.shared.logAnalytics("  \(point.date): \(point.volume) volume")
        }
        
        DebugManager.shared.logAnalytics("=== END DEBUG ===")
    }
}

struct VolumeData: Identifiable {
    var id = UUID()
    var date: Date
    var volume: Double
}

struct DurationData: Identifiable {
    var id = UUID()
    var date: Date
    var minutes: Double
}

struct WeeklyDurationData: Identifiable {
    var id = UUID()
    var day: Int
    var dayName: String
    var workouts: [DurationData]
}

enum TimeFilter {
    case week
    case month
    case threeMonths
    case sixMonths
    case year
    
    var startDate: Date {
        let calendar = Calendar.current
        let today = Date()
        
        switch self {
        case .week:
            return calendar.date(byAdding: .day, value: -7, to: today)!
        case .month:
            return calendar.date(byAdding: .day, value: -30, to: today)!
        case .threeMonths:
            return calendar.date(byAdding: .month, value: -3, to: today)!
        case .sixMonths:
            return calendar.date(byAdding: .month, value: -6, to: today)!
        case .year:
            return calendar.date(byAdding: .year, value: -1, to: today)!
        }
    }
}

#Preview {
    AnalyticsView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
} 