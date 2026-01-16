import SwiftUI
import Charts

struct ProgressView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Exercise.name, ascending: true)],
        animation: .default)
    private var exercises: FetchedResults<Exercise>
    
    @State private var selectedExercise: Exercise?
    @State private var dateRange: DateRange = .month
    @State private var selectedWorkout: WorkoutSession?
    @State private var showingEditView = false
    @State private var refreshTrigger = UUID()
    @State private var showingExerciseLibrary = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Exercise Library Banner
                Button(action: {
                    showingExerciseLibrary = true
                }) {
                    HStack {
                        Image(systemName: "figure.strengthtraining.traditional")
                            .font(.title2)
                            .foregroundColor(.blue)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Exercise Library")
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            Text("Browse exercises and workout splits")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(UIColor.secondarySystemBackground))
                    .cornerRadius(12)
                    .padding(.horizontal)
                    .padding(.top, 8)
                }
                .buttonStyle(PlainButtonStyle())
                
                // Main content
                if exercises.isEmpty {
                    emptyStateView
                } else {
                    if let selectedExercise = selectedExercise {
                        exerciseProgressView(for: selectedExercise)
                    } else {
                        exerciseSelectionView
                    }
                }
            }
            .navigationTitle("Progress")
        }
        .sheet(isPresented: $showingEditView) {
            if let workout = selectedWorkout {
                EditCompletedWorkoutView(workoutSession: workout)
            }
        }
        .sheet(isPresented: $showingExerciseLibrary) {
            ExerciseLibraryView()
        }
        .onReceive(NotificationCenter.default.publisher(for: .workoutDataChanged)) { _ in
            refreshTrigger = UUID()
            print("🔄 Refreshing progress view after workout data change")
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 100, height: 100)
                .foregroundColor(.gray)
            
            Text("No Exercise Data")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Add exercises and log workouts to start tracking your progress")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: {
                showingExerciseLibrary = true
            }) {
                Text("Browse Exercise Library")
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            
            Spacer()
        }
        .padding()
    }
    
    private var exerciseSelectionView: some View {
        List {
            Section(header: Text("Select an exercise to view progress")) {
                ForEach(exercises) { exercise in
                    Button(action: {
                        selectedExercise = exercise
                    }) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(exercise.wrappedName)
                                    .font(.headline)
                                
                                Text(exercise.wrappedCategory)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            if exercise.personalRecordWeight > 0 {
                                Text("PR: \(String(format: "%.1f", exercise.personalRecordWeight))")
                                    .font(.subheadline)
                                    .foregroundColor(.green)
                            }
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding(.top, 8)
    }
    
    private func exerciseProgressView(for exercise: Exercise) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                // Header with back button
                HStack {
                    Button(action: {
                        selectedExercise = nil
                    }) {
                        HStack {
                            Image(systemName: "chevron.left")
                            Text("Back")
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Spacer()
                }
                .padding(.horizontal)
                
                // Exercise name and PR
                VStack(spacing: 4) {
                    Text(exercise.wrappedName)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text(exercise.wrappedCategory)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    if exercise.personalRecordWeight > 0 {
                        Text("Personal Record: \(String(format: "%.1f", exercise.personalRecordWeight))")
                            .font(.headline)
                            .foregroundColor(.green)
                            .padding(.top, 4)
                    }
                }
                .padding()
                
                // Date range selector
                Picker("Time Range", selection: $dateRange) {
                    Text("30 Days").tag(DateRange.month)
                    Text("3 Months").tag(DateRange.threeMonths)
                    Text("6 Months").tag(DateRange.sixMonths)
                    Text("1 Year").tag(DateRange.year)
                    Text("All Time").tag(DateRange.allTime)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                
                // Progress chart
                VStack(alignment: .leading) {
                    Text("Weight Progression")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    if let progressData = getProgressData(for: exercise, in: dateRange) {
                        if progressData.isEmpty {
                            Text("No data available for selected period")
                                .foregroundColor(.secondary)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding()
                        } else {
                            Chart(progressData) { item in
                                LineMark(
                                    x: .value("Date", item.date),
                                    y: .value("Weight", item.weight)
                                )
                                .foregroundStyle(Color.blue)
                                
                                PointMark(
                                    x: .value("Date", item.date),
                                    y: .value("Weight", item.weight)
                                )
                                .foregroundStyle(Color.blue)
                            }
                            .frame(height: 250)
                            .chartPlotStyle { plotArea in
                                plotArea
                                    .background(Color.clear)
                                    .border(Color.clear)
                            }
                            .chartYScale(domain: getChartYScale(for: progressData))
                            .chartXAxis {
                                AxisMarks(values: .automatic) { _ in
                                    AxisValueLabel(format: .dateTime.month().day())
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .chartYAxis {
                                AxisMarks(values: .automatic) { value in
                                    AxisValueLabel()
                                        .foregroundStyle(.secondary)
                                    AxisGridLine()
                                        .foregroundStyle(.secondary.opacity(0.3))
                                    AxisTick()
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                        }
                    } else {
                        Text("Log workouts to see progress")
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    }
                }
                .background(Color(UIColor.secondarySystemBackground))
                .cornerRadius(12)
                .padding(.horizontal)
                
                // Volume chart
                VStack(alignment: .leading) {
                    Text("Volume Progression")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    if let volumeData = getVolumeData(for: exercise, in: dateRange) {
                        if volumeData.isEmpty {
                            Text("No data available for selected period")
                                .foregroundColor(.secondary)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding()
                        } else {
                            Chart(volumeData) { item in
                                BarMark(
                                    x: .value("Date", item.date),
                                    y: .value("Volume", item.volume)
                                )
                                .foregroundStyle(Color.green.opacity(0.7))
                            }
                            .frame(height: 250)
                            .chartPlotStyle { plotArea in
                                plotArea
                                    .background(Color.clear)
                                    .border(Color.clear)
                            }
                            .chartXAxis {
                                AxisMarks(values: .automatic) { _ in
                                    AxisValueLabel(format: .dateTime.month().day())
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .chartYAxis {
                                AxisMarks(values: .automatic) { value in
                                    AxisValueLabel()
                                        .foregroundStyle(.secondary)
                                    AxisGridLine()
                                        .foregroundStyle(.secondary.opacity(0.3))
                                    AxisTick()
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                        }
                    } else {
                        Text("Log workouts to see volume data")
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    }
                }
                .background(Color(UIColor.secondarySystemBackground))
                .cornerRadius(12)
                .padding(.horizontal)
                
                // Recent workouts
                VStack(alignment: .leading, spacing: 8) {
                    Text("Recent Workouts")
                        .font(.headline)
                    
                    if let recentWorkouts = getRecentWorkouts(for: exercise) {
                        ForEach(recentWorkouts, id: \.self) { workout in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(workout.date?.formatted(date: .abbreviated, time: .omitted) ?? "Unknown Date")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    
                                    Spacer()
                                    
                                    if workout.isCompleted {
                                        Button(action: {
                                            selectedWorkout = workout
                                            showingEditView = true
                                        }) {
                                            Image(systemName: "pencil")
                                                .foregroundColor(.blue)
                                                .font(.caption)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                    
                                    if let split = workout.workoutSplit {
                                        Text(split.wrappedName)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                
                                if let sets = getSetsForWorkout(workout, exercise: exercise) {
                                    ForEach(sets, id: \.wrappedId) { set in
                                        HStack {
                                            Text("Set \(set.setOrder)")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                            
                                            Spacer()
                                            
                                            Text("\(String(format: "%.1f", set.weight)) × \(set.reps)")
                                                .font(.caption)
                                                .fontWeight(.medium)
                                        }
                                    }
                                }
                            }
                            .padding()
                            .background(Color(UIColor.tertiarySystemBackground))
                            .cornerRadius(8)
                        }
                    } else {
                        Text("No recent workouts")
                            .foregroundColor(.secondary)
                            .padding()
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
    }
    
    // MARK: - Data Processing Functions
    
    private func getProgressData(for exercise: Exercise, in dateRange: DateRange) -> [ProgressDataPoint]? {
        let allSets = exercise.exerciseSetsArray
        guard !allSets.isEmpty else { return nil }
        
        // Get dates within range
        let today = Date()
        let startDate = dateRange.startDate
        
        // Filter sets within date range
        let filteredSets = allSets.filter { set in
            guard let setDate = set.date else { return false }
            return setDate >= startDate && setDate <= today
        }
        
        guard !filteredSets.isEmpty else { return [] }
        
        // Group sets by date
        let groupedSets = Dictionary(grouping: filteredSets) { set in
            set.date!.startOfDay
        }
        
        // Create data points (taking max weight per day)
        let dataPoints = groupedSets.map { (date, sets) -> ProgressDataPoint in
            let maxWeight = sets.max { $0.weight < $1.weight }?.weight ?? 0
            return ProgressDataPoint(date: date, weight: maxWeight)
        }
        
        // Sort by date
        return dataPoints.sorted { $0.date < $1.date }
    }
    
    private func getVolumeData(for exercise: Exercise, in dateRange: DateRange) -> [VolumeDataPoint]? {
        let allSets = exercise.exerciseSetsArray
        guard !allSets.isEmpty else { return nil }
        
        // Get dates within range
        let today = Date()
        let startDate = dateRange.startDate
        
        // Filter sets within date range
        let filteredSets = allSets.filter { set in
            guard let setDate = set.date else { return false }
            return setDate >= startDate && setDate <= today
        }
        
        guard !filteredSets.isEmpty else { return [] }
        
        // Group sets by date
        let groupedSets = Dictionary(grouping: filteredSets) { set in
            set.date!.startOfDay
        }
        
        // Create data points (calculating total volume per day)
        let dataPoints = groupedSets.map { (date, sets) -> VolumeDataPoint in
            let totalVolume = sets.reduce(0) { $0 + $1.weight * Double($1.reps) }
            return VolumeDataPoint(date: date, volume: totalVolume)
        }
        
        // Sort by date
        return dataPoints.sorted { $0.date < $1.date }
    }
    
    private func getChartYScale(for data: [ProgressDataPoint]) -> ClosedRange<Double> {
        let minWeight = data.min { $0.weight < $1.weight }?.weight ?? 0
        let maxWeight = data.max { $0.weight < $1.weight }?.weight ?? 100
        
        // Add 10% padding to top and bottom
        let padding = (maxWeight - minWeight) * 0.1
        let minYScale = max(0, minWeight - padding)
        let maxYScale = maxWeight + padding
        
        return minYScale...maxYScale
    }
    
    private func getRecentWorkouts(for exercise: Exercise) -> [WorkoutSession]? {
        // Get all workout sessions that contain this exercise
        let allSets = exercise.exerciseSetsArray
        let workoutSessions = allSets.compactMap { $0.workoutSession }
        
        // Get unique sessions
        var uniqueSessions = [WorkoutSession]()
        var sessionIds = Set<UUID>()
        
        for session in workoutSessions {
            if let id = session.id, !sessionIds.contains(id) {
                sessionIds.insert(id)
                uniqueSessions.append(session)
            }
        }
        
        // Sort by date (most recent first)
        uniqueSessions.sort { 
            ($0.date ?? Date.distantPast) > ($1.date ?? Date.distantPast)
        }
        
        // Return top 5 or fewer
        return uniqueSessions.count > 0 ? Array(uniqueSessions.prefix(5)) : nil
    }
    
    private func getSetsForWorkout(_ workout: WorkoutSession, exercise: Exercise) -> [ExerciseSet]? {
        let sets = workout.exerciseSetsArray.filter { $0.exercise == exercise }
        return sets.sorted { $0.setOrder < $1.setOrder }
    }
}

struct ProgressDataPoint: Identifiable {
    var id = UUID()
    var date: Date
    var weight: Double
}

struct VolumeDataPoint: Identifiable {
    var id = UUID()
    var date: Date
    var volume: Double
}

enum DateRange {
    case month
    case threeMonths
    case sixMonths
    case year
    case allTime
    
    var startDate: Date {
        let calendar = Calendar.current
        let today = Date()
        
        switch self {
        case .month:
            return calendar.date(byAdding: .day, value: -30, to: today)!
        case .threeMonths:
            return calendar.date(byAdding: .month, value: -3, to: today)!
        case .sixMonths:
            return calendar.date(byAdding: .month, value: -6, to: today)!
        case .year:
            return calendar.date(byAdding: .year, value: -1, to: today)!
        case .allTime:
            return Date.distantPast
        }
    }
}

#Preview {
    ProgressView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
} 