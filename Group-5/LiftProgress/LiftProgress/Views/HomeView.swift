import SwiftUI
import CoreData

struct HomeView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject private var workoutManager = WorkoutSessionManager.shared
    @State private var showingNewWorkout = false
    @State private var showingWorkoutSheet = false
    @State private var showingBanner = false
    @State private var bannerMessage = ""
    
    // User profile data
    @AppStorage("userName") private var userName: String = "User"
    @AppStorage("userWeight") private var userWeight: Double = 70
    @AppStorage("useMetric") private var useMetric: Bool = true
    @AppStorage("dailyCalorieGoal") private var dailyCalorieGoal: Int = 2000
    @State private var caloriesConsumed: Int = 850 // Placeholder value
    
    @FetchRequest(
        entity: WorkoutSplit.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \WorkoutSplit.name, ascending: true)]
    ) private var workoutSplits: FetchedResults<WorkoutSplit>
    
    @FetchRequest(
        entity: WorkoutSession.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \WorkoutSession.date, ascending: false)],
        predicate: NSPredicate(format: "isCompleted == true")
    ) private var recentSessions: FetchedResults<WorkoutSession>
    
    @State private var showingNewWorkoutSheet = false
    @State private var showingSelectExisting = false
    @State private var selectedSplit: WorkoutSplit?
    @State private var showingActiveWorkout = false
    @State private var hasCheckedForIncompleteWorkouts = false
    @State private var refreshTrigger = UUID() // Force UI refresh
    @State private var showingSettings = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // User Profile Header (scrollable)
                    HStack {
                        Spacer()
                        
                        HStack(spacing: 12) {
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("Hello, \(userName)!")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                
                                Text("\(String(format: "%.1f", userWeight)) \(useMetric ? "kg" : "lbs")")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Text("\(caloriesConsumed)/\(dailyCalorieGoal) cal")
                                    .font(.caption)
                                    .foregroundColor(.orange)
                            }
                            
                            Button(action: {
                                showingSettings = true
                            }) {
                                Image(systemName: "person.circle.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    // Workout section with date
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Today, \(weekdayString())")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text(Date(), style: .date)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            if workoutManager.hasActiveWorkout {
                                showingActiveWorkout = true
                            } else {
                                showingNewWorkoutSheet = true
                            }
                        }) {
                            Image(systemName: workoutManager.hasActiveWorkout ? "play.fill" : "dumbbell.fill")
                                .font(.title2)
                                .padding(12)
                                .background(workoutManager.hasActiveWorkout ? Color.green : Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(20)
                        }
                    }
                    .padding()
                    .background(Color(UIColor.systemBackground))
                    .cornerRadius(12)
                    .padding(.horizontal)
                    
                    // Active workout banner
                    if workoutManager.hasActiveWorkout {
                        activeWorkoutBanner
                    }
                    
                    if workoutSplits.isEmpty {
                        emptyStateView
                    }
                    
                    // Recent workouts section (show regardless of splits)
                    if !recentSessions.isEmpty {
                        Section(header: 
                            HStack {
                                Text("Recent Workouts")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                Spacer()
                            }
                            .padding()
                            .background(Color(UIColor.systemBackground))
                        ) {
                            VStack(spacing: 16) {
                                ForEach(Array(recentSessions.prefix(5).enumerated()), id: \.element.id) { index, session in
                                    RecentWorkoutCard(session: session)
                                    
                                    if index < recentSessions.prefix(5).count - 1 {
                                        Divider()
                                            .padding(.horizontal, 20)
                                            .padding(.vertical, 8)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .navigationTitle("")
            .sheet(isPresented: $showingNewWorkoutSheet) {
                NewWorkoutView(isPresented: $showingNewWorkoutSheet)
            }
            .fullScreenCover(item: $selectedSplit) { split in
                HomeWorkoutStartView(workoutSplit: split, isResuming: false)
            }
            .fullScreenCover(isPresented: $showingActiveWorkout) {
                if let activeSession = workoutManager.activeSession,
                   let split = activeSession.workoutSplit {
                    HomeWorkoutStartView(workoutSplit: split, isResuming: true)
                }
            }
            .sheet(isPresented: $showingSelectExisting) {
                HomeWorkoutSelectionView(isPresented: $showingSelectExisting)
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .background(Color(UIColor.systemGroupedBackground))
            .edgesIgnoringSafeArea(.bottom)
            .onAppear {
                // Check for incomplete workouts when the view appears
                if !hasCheckedForIncompleteWorkouts {
                    workoutManager.checkForIncompleteWorkouts(context: viewContext)
                    hasCheckedForIncompleteWorkouts = true
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .workoutDataChanged)) { _ in
                // Force UI refresh when workout data changes
                refreshTrigger = UUID()
                
                // Refresh Core Data objects
                viewContext.refreshAllObjects()
                
                print("🔄 Refreshing home view after workout data change")
            }
        }
        // Enable natural iOS swipe-to-dismiss behavior
        .interactiveDismissDisabled(false)
    }
    
    private var activeWorkoutBanner: some View {
        Button(action: {
            showingActiveWorkout = true
        }) {
            VStack(spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Active Workout")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        if let split = workoutManager.activeSession?.workoutSplit {
                            Text(split.wrappedName)
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(workoutManager.formatElapsedTime())
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text("Tap to resume")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                
                if let split = workoutManager.activeSession?.workoutSplit {
                    let progress = Double(workoutManager.completedExercises.count) / Double(max(1, split.exercisesArray.count))
                    
                    // Custom progress bar using Rectangle
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.white.opacity(0.3))
                                .frame(height: 4)
                            
                            Rectangle()
                                .fill(Color.white)
                                .frame(width: geometry.size.width * progress, height: 4)
                        }
                    }
                    .frame(height: 4)
                }
            }
            .padding()
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color.green, Color.green.opacity(0.8)]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(12)
            .padding(.horizontal)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "dumbbell")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 100, height: 100)
                .foregroundColor(.gray)
            
            Text("No Workout Splits")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Create your first workout split to get started.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Create Workout Split") {
                showingNewWorkoutSheet = true
            }
            .buttonStyle(.bordered)
            .tint(.blue)
            .controlSize(.large)
            .padding(.top)
            
            Spacer()
        }
        .padding()
        .frame(height: 400)
    }
    
    private func weekdayString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: Date())
    }
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter
    }()
}

struct WorkoutSplitCard: View {
    let split: WorkoutSplit
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(split.wrappedName)
                        .font(.headline)
                    
                    Spacer()
                    
                    Image(systemName: "play.fill")
                        .foregroundColor(.blue)
                }
                
                if !split.wrappedNotes.isEmpty {
                    Text(split.wrappedNotes)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("\(split.exercisesArray.count) exercises")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    if let lastWorkout = split.lastWorkoutDate {
                        Text("Last: \(lastWorkout, formatter: dateFormatter)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(UIColor.secondarySystemBackground))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter
    }()
}

struct RecentWorkoutCard: View {
    let session: WorkoutSession
    @State private var showingEditView = false
    @State private var refreshTrigger = UUID()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(session.workoutSplit?.wrappedName ?? "Unknown Split")
                    .font(.headline)
                
                Spacer()
                
                if session.isCompleted {
                    Button(action: {
                        showingEditView = true
                    }) {
                        Image(systemName: "pencil")
                            .foregroundColor(.blue)
                            .font(.caption)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
                Text(session.date ?? Date(), style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                if session.duration > 0 {
                    Label(formatDuration(session.duration), systemImage: "clock")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Text("\(session.setCount) sets • \(session.exerciseCount) exercises")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if session.isCompleted {
                    Label("Completed", systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(.green)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(UIColor.secondarySystemBackground))
        )
        .sheet(isPresented: $showingEditView) {
            EditCompletedWorkoutView(workoutSession: session)
        }
        .id(refreshTrigger) // Force view refresh
        .onReceive(NotificationCenter.default.publisher(for: .workoutDataChanged)) { _ in
            refreshTrigger = UUID()
            print("🔄 Refreshing workout card for: \(session.workoutSplit?.wrappedName ?? "Unknown")")
        }
    }
    
    private func formatDuration(_ seconds: Double) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

struct NewWorkoutView: View {
    @Binding var isPresented: Bool
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject private var workoutManager = WorkoutSessionManager.shared
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \WorkoutSplit.order, ascending: true)],
        animation: .default)
    private var workoutSplits: FetchedResults<WorkoutSplit>
    
    @State private var showingCreateSplit = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Quick Start")
                    .font(.title2)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                
                if workoutSplits.isEmpty {
                    Text("No workout splits available")
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 24)
                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(workoutSplits) { split in
                                Button(action: {
                                    // Start workout using the session manager
                                    workoutManager.startWorkout(with: split, context: viewContext)
                                    
                                    // Just dismiss back to home page - don't auto-open workout
                                    isPresented = false
                                }) {
                                    HStack {
                                        Text(split.wrappedName)
                                            .font(.headline)
                                        
                                        Spacer()
                                        
                                        Image(systemName: "play.fill")
                                            .foregroundColor(.blue)
                                    }
                                    .padding()
                                    .background(Color(UIColor.secondarySystemBackground))
                                    .cornerRadius(10)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                }
                
                Divider()
                    .padding(.vertical, 8)
                
                Text("Other Options")
                    .font(.title2)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                
                Button(action: {
                    showingCreateSplit = true
                }) {
                    HStack {
                        Image(systemName: "plus")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 24, height: 24)
                        
                        Text("Create New Split")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .foregroundColor(.blue)
                    .cornerRadius(10)
                }
                .padding(.horizontal, 24)
                
                Spacer()
                
                Button("Cancel") {
                    isPresented = false
                }
                .padding()
            }
            .padding(.top, 20)
            .navigationTitle("New Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
            }
        }
        .sheet(isPresented: $showingCreateSplit) {
            CreateWorkoutSplitView(isPresented: $showingCreateSplit)
        }
    }
}

// This will be implemented later, just creating a stub for now
struct HomeWorkoutSelectionView: View {
    @Binding var isPresented: Bool
    @Environment(\.managedObjectContext) private var viewContext
    
    var body: some View {
        NavigationView {
            WorkoutSelectionView(isPresented: $isPresented)
                .environment(\.managedObjectContext, viewContext)
                .navigationTitle("Select Workout")
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") {
                            isPresented = false
                        }
                    }
                }
        }
    }
}

struct HomeWorkoutStartView: View {
    let workoutSplit: WorkoutSplit
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject private var workoutManager = WorkoutSessionManager.shared
    @State private var showingEndWorkoutAlert = false
    @State private var showingDiscardAlert = false
    @State private var isReady = false
    let isResuming: Bool
    
    init(workoutSplit: WorkoutSplit, isResuming: Bool = false) {
        self.workoutSplit = workoutSplit
        self.isResuming = isResuming
    }
    
    var body: some View {
        NavigationView {
            // The actual workout view
            WorkoutStartView(workoutSplit: workoutSplit, isResuming: isResuming)
                .environment(\.managedObjectContext, viewContext)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button {
                            // Just pause the workout and dismiss (go back)
                            workoutManager.pauseWorkout()
                            presentationMode.wrappedValue.dismiss()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 16, weight: .medium))
                                Text("Back")
                            }
                            .foregroundColor(.blue)
                        }
                    }
                    
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button {
                            showingEndWorkoutAlert = true
                        } label: {
                            Text("End Workout")
                                .foregroundColor(.red)
                        }
                    }
                }
                .alert("End Workout", isPresented: $showingEndWorkoutAlert) {
                    Button("Cancel", role: .cancel) { }
                    Button("Complete Workout") {
                        workoutManager.endWorkout()
                        presentationMode.wrappedValue.dismiss()
                    }
                    Button("Discard Workout", role: .destructive) {
                        showingDiscardAlert = true
                    }
                } message: {
                    Text("Would you like to complete this workout or discard it?")
                }
                .alert("Discard Workout", isPresented: $showingDiscardAlert) {
                    Button("Cancel", role: .cancel) { }
                    Button("Discard", role: .destructive) {
                        workoutManager.discardWorkout()
                        presentationMode.wrappedValue.dismiss()
                    }
                } message: {
                    Text("Are you sure you want to discard this workout? All progress will be lost.")
                }
                .onAppear {
                    // Mark as ready after a short delay to allow the view to fully appear
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        isReady = true
                    }
                }
        }
        .interactiveDismissDisabled(false) // Allow swipe-to-dismiss
        .gesture(
            DragGesture()
                .onEnded { value in
                    // Only respond to swipes from the top edge (starting position < 50)
                    // and significant downward movement
                    if value.startLocation.y < 50 && 
                       value.translation.height > 100 && 
                       abs(value.translation.width) < 100 {
                        // Pause workout and dismiss
                        workoutManager.pauseWorkout()
                        presentationMode.wrappedValue.dismiss()
                    }
                }
        )
    }
}

#Preview {
    HomeView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
} 