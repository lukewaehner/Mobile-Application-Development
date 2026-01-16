import SwiftUI
import UserNotifications

struct Supplement: Identifiable, Codable {
    let id = UUID()
    var name: String
    var amount: String
    var timeSlots: [TimeSlot]
    var takenToday: [TimeSlot: Bool] = [:]
    
    enum TimeSlot: String, CaseIterable, Codable {
        case morning = "Morning"
        case afternoon = "Afternoon" 
        case evening = "Evening"
        
        var time: String {
            switch self {
            case .morning: return "9:00 AM"
            case .afternoon: return "2:00 PM"
            case .evening: return "8:00 PM"
            }
        }
        
        var hour: Int {
            switch self {
            case .morning: return 9
            case .afternoon: return 14
            case .evening: return 20
            }
        }
        
        var icon: String {
            switch self {
            case .morning: return "sunrise"
            case .afternoon: return "sun.max"
            case .evening: return "moon"
            }
        }
    }
}

struct NutrientsView: View {
    @State private var dailyCalories: Double = 0
    @State private var calorieGoal: Double = 2000
    @State private var showingAddFood = false
    @State private var showingAddSupplement = false
    @State private var supplements: [Supplement] = []
    @State private var selectedTab = 0 // 0 for Calories, 1 for Supplements
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Tab selector
                Picker("View", selection: $selectedTab) {
                    Text("Calories").tag(0)
                    Text("Supplements").tag(1)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                .padding(.top, 8)
                
                if selectedTab == 0 {
                    caloriesView
                } else {
                    supplementsView
                }
            }
            .navigationTitle("Nutrients")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if selectedTab == 0 {
                        Button(action: {
                            resetCalories()
                        }) {
                            Text("Reset")
                                .foregroundColor(.red)
                        }
                    } else {
                        Button(action: {
                            showingAddSupplement = true
                        }) {
                            Image(systemName: "plus")
                        }
                    }
                }
            }
            .sheet(isPresented: $showingAddSupplement) {
                AddSupplementView { supplement in
                    supplements.append(supplement)
                    saveSupplements()
                    scheduleNotifications()
                }
            }
            .onAppear {
                loadSupplements()
                requestNotificationPermission()
                scheduleNotifications()
            }
        }
    }
    
    private var caloriesView: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Daily Calorie Summary Card
                VStack(spacing: 12) {
                    HStack {
                        Text("Today's Calories")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Text("\(Int(dailyCalories))/\(Int(calorieGoal))")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                    }
                    
                    // Progress Bar
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .frame(width: geometry.size.width, height: 8)
                                .opacity(0.3)
                                .foregroundColor(.gray)
                                .cornerRadius(4)
                            
                            Rectangle()
                                .frame(width: min(CGFloat(dailyCalories / calorieGoal) * geometry.size.width, geometry.size.width), height: 8)
                                .foregroundColor(.blue)
                                .cornerRadius(4)
                                .animation(.linear, value: dailyCalories)
                        }
                    }
                    .frame(height: 8)
                    
                    HStack {
                        Text("Remaining: \(Int(max(0, calorieGoal - dailyCalories))) cal")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text("\(Int((dailyCalories / calorieGoal) * 100))%")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(Color(UIColor.secondarySystemBackground))
                .cornerRadius(12)
                .padding(.horizontal)
                
                // Quick Add Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Quick Add")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        QuickAddButton(title: "Breakfast", icon: "sunrise", calories: 400) {
                            addCalories(400)
                        }
                        
                        QuickAddButton(title: "Lunch", icon: "sun.max", calories: 600) {
                            addCalories(600)
                        }
                        
                        QuickAddButton(title: "Dinner", icon: "moon", calories: 700) {
                            addCalories(700)
                        }
                        
                        QuickAddButton(title: "Snack", icon: "leaf", calories: 200) {
                            addCalories(200)
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Coming Soon Section
                VStack(spacing: 16) {
                    Image(systemName: "fork.knife")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    
                    Text("Nutrition Tracking")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Full nutrition tracking features coming soon! Track calories, macros, and meal planning.")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Button(action: {
                        showingAddFood = true
                    }) {
                        Text("Add Food (Coming Soon)")
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                    .disabled(true)
                    .opacity(0.6)
                }
                .padding()
                
                Spacer()
            }
            .padding(.vertical)
        }
    }
    
    private var supplementsView: some View {
        ScrollView {
            VStack(spacing: 16) {
                if supplements.isEmpty {
                    emptySupplementsView
                } else {
                    supplementsList
                }
            }
            .padding(.vertical)
        }
    }
    
    private var emptySupplementsView: some View {
        VStack(spacing: 20) {
            Image(systemName: "pills")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Supplements")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Add supplements to track your daily intake and get reminders")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: {
                showingAddSupplement = true
            }) {
                Text("Add Supplement")
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
        }
        .padding()
    }
    
    private var supplementsList: some View {
        LazyVStack(spacing: 12) {
            ForEach(supplements.indices, id: \.self) { index in
                SupplementCard(
                    supplement: $supplements[index],
                    onDelete: {
                        supplements.remove(at: index)
                        saveSupplements()
                        scheduleNotifications()
                    },
                    onToggleTaken: { timeSlot in
                        if supplements[index].takenToday[timeSlot] == nil {
                            supplements[index].takenToday[timeSlot] = false
                        }
                        supplements[index].takenToday[timeSlot]?.toggle()
                        saveSupplements()
                        scheduleNotifications()
                    }
                )
            }
        }
        .padding(.horizontal)
    }
    
    private func addCalories(_ amount: Double) {
        withAnimation {
            dailyCalories += amount
        }
    }
    
    private func resetCalories() {
        withAnimation {
            dailyCalories = 0
        }
    }
    
    private func loadSupplements() {
        if let data = UserDefaults.standard.data(forKey: "supplements"),
           let decoded = try? JSONDecoder().decode([Supplement].self, from: data) {
            supplements = decoded
            
            // Reset taken status for new day
            let calendar = Calendar.current
            let today = Date()
            for index in supplements.indices {
                // Check if we need to reset for a new day
                if let lastReset = UserDefaults.standard.object(forKey: "lastSupplementReset") as? Date,
                   !calendar.isDate(lastReset, inSameDayAs: today) {
                    supplements[index].takenToday = [:]
                    for timeSlot in supplements[index].timeSlots {
                        supplements[index].takenToday[timeSlot] = false
                    }
                }
            }
            
            // Mark today as reset
            UserDefaults.standard.set(today, forKey: "lastSupplementReset")
            saveSupplements()
        }
    }
    
    private func saveSupplements() {
        if let encoded = try? JSONEncoder().encode(supplements) {
            UserDefaults.standard.set(encoded, forKey: "supplements")
        }
    }
    
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("Notification permission granted")
            } else {
                print("Notification permission denied")
            }
        }
    }
    
    private func scheduleNotifications() {
        // Remove all existing supplement notifications
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        
        let calendar = Calendar.current
        let today = Date()
        
        for supplement in supplements {
            for timeSlot in supplement.timeSlots {
                // Only schedule if not taken today
                if supplement.takenToday[timeSlot] != true {
                    var dateComponents = calendar.dateComponents([.year, .month, .day], from: today)
                    dateComponents.hour = timeSlot.hour
                    dateComponents.minute = 0
                    
                    let content = UNMutableNotificationContent()
                    
                    // Count untaken supplements for this time slot
                    let untakenCount = supplements.filter { supp in
                        supp.timeSlots.contains(timeSlot) && supp.takenToday[timeSlot] != true
                    }.count
                    
                    let timeString = timeSlot.rawValue.lowercased()
                    content.title = "Supplement Reminder"
                    content.body = "You have \(untakenCount) supplement\(untakenCount == 1 ? "" : "s") to take this \(timeString). Please log them."
                    content.sound = .default
                    
                    let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
                    let request = UNNotificationRequest(
                        identifier: "\(supplement.id.uuidString)-\(timeSlot.rawValue)",
                        content: content,
                        trigger: trigger
                    )
                    
                    UNUserNotificationCenter.current().add(request) { error in
                        if let error = error {
                            print("Error scheduling notification: \(error)")
                        }
                    }
                }
            }
        }
    }
}

struct QuickAddButton: View {
    let title: String
    let icon: String
    let calories: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.blue)
                
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text("\(calories) cal")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(UIColor.secondarySystemBackground))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct AddSupplementView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var name = ""
    @State private var amount = ""
    @State private var selectedTimeSlots: Set<Supplement.TimeSlot> = []
    
    let onAdd: (Supplement) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Supplement Details")) {
                    TextField("Name (e.g., Creatine)", text: $name)
                    TextField("Amount (e.g., 10g)", text: $amount)
                }
                
                Section(header: Text("When to take")) {
                    ForEach(Supplement.TimeSlot.allCases, id: \.self) { timeSlot in
                        HStack {
                            Button(action: {
                                if selectedTimeSlots.contains(timeSlot) {
                                    selectedTimeSlots.remove(timeSlot)
                                } else {
                                    selectedTimeSlots.insert(timeSlot)
                                }
                            }) {
                                HStack {
                                    Image(systemName: selectedTimeSlots.contains(timeSlot) ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(selectedTimeSlots.contains(timeSlot) ? .blue : .gray)
                                    
                                    VStack(alignment: .leading) {
                                        Text(timeSlot.rawValue)
                                            .foregroundColor(.primary)
                                        Text(timeSlot.time)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                }
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
            }
            .navigationTitle("Add Supplement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        var supplement = Supplement(
                            name: name,
                            amount: amount,
                            timeSlots: Array(selectedTimeSlots)
                        )
                        
                        // Initialize takenToday for all selected time slots
                        for timeSlot in selectedTimeSlots {
                            supplement.takenToday[timeSlot] = false
                        }
                        
                        onAdd(supplement)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .disabled(name.isEmpty || amount.isEmpty || selectedTimeSlots.isEmpty)
                }
            }
        }
    }
}

struct SupplementCard: View {
    @Binding var supplement: Supplement
    let onDelete: () -> Void
    let onToggleTaken: (Supplement.TimeSlot) -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Left side - Name and amount
            VStack(alignment: .leading, spacing: 2) {
                Text(supplement.name)
                    .font(.headline)
                
                Text(supplement.amount)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Middle - Time slot buttons
            HStack(spacing: 8) {
                ForEach(supplement.timeSlots, id: \.self) { timeSlot in
                    Button(action: {
                        onToggleTaken(timeSlot)
                    }) {
                        ZStack {
                            // Background circle
                            Circle()
                                .fill(supplement.takenToday[timeSlot] == true ? Color.green.opacity(0.2) : Color.gray.opacity(0.1))
                                .frame(width: 35, height: 35)
                            
                            // Border circle
                            Circle()
                                .stroke(supplement.takenToday[timeSlot] == true ? Color.green : Color.gray, lineWidth: 2)
                                .frame(width: 35, height: 35)
                            
                            // Icon in center
                            Image(systemName: timeSlot.icon)
                                .font(.caption)
                                .foregroundColor(supplement.takenToday[timeSlot] == true ? .green : .primary)
                            
                            // Checkmark overlay when taken
                            if supplement.takenToday[timeSlot] == true {
                                Image(systemName: "checkmark")
                                    .font(.caption2)
                                    .foregroundColor(.green)
                                    .background(
                                        Circle()
                                            .fill(Color.white)
                                            .frame(width: 12, height: 12)
                                    )
                                    .offset(x: 12, y: -12)
                            }
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            
            // Right side - Delete button
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
                    .font(.title3)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(12)
    }
}

#Preview {
    NutrientsView()
} 