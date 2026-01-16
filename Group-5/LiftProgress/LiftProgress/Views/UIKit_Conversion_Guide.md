# UIKit Conversion Guide: Home Page vs History Page

## HOME PAGE (`HomeView` → `HomeViewController`)

### Components:

1. **User Profile Header**

   - "Hello, [userName]!" greeting
   - User weight (kg/lbs)
   - Calories consumed/goal (e.g., "850/2000 cal")
   - Profile button (person.circle.fill icon) → opens Settings

2. **Today Section Card**

   - "Today, [weekday]" title
   - Date display
   - Workout button (dumbbell icon) → starts new workout or resumes active workout

3. **Active Workout Banner** (conditional - only shows if workout is active)

   - "Active Workout" label
   - Workout split name
   - Elapsed time
   - "Tap to resume" text
   - Progress bar showing completion percentage

4. **Empty State View** (if no workout splits exist)

   - Dumbbell icon
   - "No Workout Splits" title
   - "Create your first workout split to get started." description
   - "Create Workout Split" button

5. **Recent Workouts Section** (shows up to 5 most recent completed workouts)
   - Section header: "Recent Workouts"
   - Uses `RecentWorkoutCard` component (simpler version):
     - Workout split name
     - Date
     - Edit button (pencil icon)
     - Duration (clock icon)
     - Sets count • Exercise count
     - "Completed" badge with checkmark
   - Dividers between cards

### Key Characteristics:

- **Limited to 5 most recent workouts** (`.prefix(5)`)
- **Simpler card design** - just basic info
- **Quick overview** - meant for quick access to recent activity
- **Scrollable** - uses ScrollView

---

## HISTORY PAGE (`WorkoutHistoryView` → `WorkoutHistoryViewController`)

### Components:

1. **Search Bar**

   - Search functionality to filter workouts by:
     - Workout split name
     - Notes

2. **Workout List** (shows ALL completed workouts)

   - Uses `WorkoutHistoryCard` component (more detailed):
     - Header:
       - Workout split name
       - Date
       - Edit button (pencil icon)
     - Stats Pills (4 stats displayed):
       - Duration (clock icon)
       - Sets count (repeat icon)
       - Exercise count (dumbbell icon)
       - Total Volume (scalemass icon) - in kg
     - Notes (if any) displayed below stats

3. **Empty State View** (if no workouts exist)
   - Clock arrow circlepath icon
   - "No Workout History" title
   - "Complete your first workout to see it here" description

### Key Characteristics:

- **Shows ALL completed workouts** (not limited)
- **More detailed cards** - includes volume and stat pills
- **Search functionality** - can filter workouts
- **List-based** - uses List/UITableView
- **Comprehensive view** - meant for browsing full history

---

## Component Differences

### `RecentWorkoutCard` (Home Page)

- Simpler design
- Shows: name, date, duration, sets/exercises count, completed badge
- Horizontal layout with basic info
- Edit button on the right

### `WorkoutHistoryCard` (History Page)

- More detailed design
- Shows: name, date, duration, sets, exercises, **volume**, notes
- Stats displayed as pills in a grid
- More information density
- Edit button on the right

---

## Summary

**Home Page = Quick Dashboard**

- User info
- Quick start workout button
- Active workout status
- Recent 5 workouts (summary)

**History Page = Full Archive**

- All completed workouts
- Search functionality
- Detailed stats (including volume)
- Complete workout history
