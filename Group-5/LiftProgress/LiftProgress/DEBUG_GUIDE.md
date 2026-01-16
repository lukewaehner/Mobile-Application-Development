# LiftProgress Data Saving Debug Guide

## Overview

This guide helps you debug and fix the data saving issues in your LiftProgress app. The main problems identified are:

1. Sets not being properly saved to Core Data
2. Exercise counts reading as zero
3. Progress not updating correctly

## Changes Made

### 1. Enhanced WorkoutSessionManager (`WorkoutSessionManager.swift`)

- **Fixed context handling**: Now uses the session's managed object context instead of a potentially different viewContext
- **Added comprehensive logging**: Debug output shows exactly what's happening during save operations
- **Improved error handling**: Better error messages and validation
- **Fixed relationship management**: Properly removes old sets before adding new ones

### 2. Fixed LogExerciseView (`LogExerciseView.swift`)

- **Fixed stepper logic**: Now directly modifies Core Data objects instead of creating new instances
- **Added debug logging**: Tracks set creation, loading, and saving operations
- **Improved data flow**: Better handling of existing sets vs new sets

### 3. Added Core Data Accessor Methods (`WorkoutSession+CoreDataProperties.swift`)

- **Added missing methods**: `addToExerciseSets` and `removeFromExerciseSets` methods for proper relationship management

### 4. Created Comprehensive Test Suite (`WorkoutSessionManagerTests.swift`)

- **Unit tests**: Test all major functionality including workout start, set saving, and data persistence
- **Integration tests**: Test the complete workflow from start to finish
- **Data integrity tests**: Verify counts, volumes, and relationships are correct

### 5. Added Debug Tools

- **DebugView**: Interactive debugging interface accessible via the Debug tab
- **TestRunner**: Automated test execution with detailed output
- **Debug logging**: Console output throughout the app for tracking data flow

## How to Debug

### Step 1: Use the Debug Tab

1. Open the app and go to the "Debug" tab (ladybug icon)
2. Click "Run Data Saving Test" to perform a complete test cycle
3. Review the output to see where the process might be failing
4. Use "Print Core Data Stats" to see current database state

### Step 2: Check Console Output

When using the app normally, watch the Xcode console for debug messages:

- `🔍 Loading existing sets` - Shows when sets are loaded
- `💾 Saving X sets` - Shows when save operation starts
- `✅ Added set X` - Confirms each set is added to the session
- `✅ Context saved successfully` - Confirms Core Data persistence

### Step 3: Run Unit Tests

1. Open the test navigator in Xcode (⌘+6)
2. Run `WorkoutSessionManagerTests` to verify core functionality
3. Check for any failing tests that indicate specific issues

## Common Issues and Solutions

### Issue 1: Sets Not Saving

**Symptoms**: Set count shows 0, no data persists
**Debug**: Look for "❌ No active session found" or "❌ No managed object context found"
**Solution**: Ensure workout is properly started before adding sets

### Issue 2: Context Mismatch

**Symptoms**: Data appears to save but doesn't persist
**Debug**: Check if different contexts are being used
**Solution**: The fix ensures all operations use the same context

### Issue 3: Relationship Issues

**Symptoms**: Sets exist but aren't associated with sessions
**Debug**: Check "Session set count" vs "Exercise sets array count"
**Solution**: The enhanced `saveExerciseSets` method properly manages relationships

### Issue 4: Stepper Modifications Not Persisting

**Symptoms**: Weight/rep changes don't save
**Debug**: Look for set modification logs
**Solution**: Fixed steppers now directly modify Core Data objects

## Testing Workflow

### Manual Testing

1. Start a workout from the Home tab
2. Go to an exercise and add sets
3. Modify weights and reps using steppers
4. Save the exercise
5. Check the Debug tab to verify data was saved
6. End the workout and verify completion

### Automated Testing

1. Go to Debug tab
2. Click "Run Data Saving Test"
3. Review the detailed output
4. Look for any ❌ error indicators
5. Use "Clear All Test Data" to clean up

## Debug Output Interpretation

### Successful Save Operation

```
💾 Saving 2 sets for Test Exercise
   Set 1: 100.0kg x 10 reps
   Set 2: 105.0kg x 8 reps
🗑️ Removing 0 existing sets
✅ Added set 1: 100.0kg x 10 reps
✅ Added set 2: 105.0kg x 8 reps
✅ Context saved successfully
✅ Exercise marked as completed
📊 Session now has 2 total sets and 1 exercises
```

### Failed Save Operation

```
💾 Saving 2 sets for Test Exercise
❌ No active session found
```

or

```
💾 Saving 2 sets for Test Exercise
❌ Error saving exercise sets: [Core Data Error]
```

## Cleanup

Once the issues are resolved:

1. Remove the Debug tab from `ContentView.swift`
2. Remove or comment out debug print statements
3. Delete the test files if not needed for future debugging
4. Remove the `DEBUG_GUIDE.md` file

## Key Files Modified

- `WorkoutSessionManager.swift` - Core data management fixes
- `LogExerciseView.swift` - UI and data flow fixes
- `WorkoutSession+CoreDataProperties.swift` - Added missing Core Data methods
- `WorkoutSessionManagerTests.swift` - Comprehensive test suite
- `DebugView.swift` - Interactive debugging tools
- `ContentView.swift` - Added debug tab (temporary)

## Next Steps

1. Run the app and test the Debug tab functionality
2. Try a normal workout flow and check console output
3. Report any remaining issues with the debug output
4. Once confirmed working, remove debug code and test files
