import Foundation

// MARK: - Part 1: Protocol and Struct Definition

/// Protocol that defines display and grade update requirements
protocol StudentInfoProtocol {
    //Define the protocol here
    var displayInfo: String { get }
    mutating func updateGrade(subject: String, grade: Double)
}

/// Student struct conforming to Displayable protocol
struct Student: StudentInfoProtocol{
    //Add the properties
    let name:String
    let studentID:Int
    var grades = [String:Double]()
    var year:Int
    var letterGrades: [String:String] {
        var result = [String:String]()
        
        for (key, value) in grades {
            switch value {
            case 90...100:
                result[key] = "A"
            case 80..<90:
                result[key] = "B"
            case 70..<80:
                result[key] = "C"
            case 60..<70:
                result[key] = "D"
            default:
                result[key] = "F"
            }
        }
        return result
    }
    
    /// Computed property that returns formatted student information
    var displayInfo: String {
        /* Write the logic to compute the property, the formatted string should look like:
         
         Student: Alice Johnson (ID: 1001, Year: 2)
         Subjects: Math: 95.0, Science: 88.0, English: 92.0
         Average: 91.67

         */
        let average = String(format: "%.2f", calculateAverage())
        
        var info =
            """
            Student: \(name) (ID: \(studentID), Year: \(year))
            Subjects: \(formatClasses())
            Average: \(average)
            """
        return info
    }
    
    var shorthandInfo: String {
        let formatGrade = String(format: "%.2f", calculateAverage())
        return "\(name) - Average: \(formatGrade)"
    }
    
    /// Updates or adds a grade for a specific subject
    mutating func updateGrade(subject: String, grade: Double) {
        self.grades[subject] = grade
    }
    
    func formatClasses() -> String {
        var returnString: String = ""
        for (subject, grade) in grades {
            let formatGrade = String(format: "%.1f", grade)
            returnString += "\(subject): \(formatGrade), "
        }
        return returnString
    }
    
    func calculateAverage() -> Double {
        var total: Double = 0
        var count: Int = 0
        if grades.isEmpty {
            return 0
        }
        for (_, grade) in grades {
            total += grade
            count += 1
        }
        return total / Double(count)
    }
}

// MARK: - Part 2: Student Management Class

class StudentManager {
    var students: [Student]
    
    /// Initialize with an array of students
    init(students: [Student] = []) {
        self.students = students
    }
    
    /// Add a new student to the array
    func addStudent(_ student: Student) {
        self.students.append(student)
        print("Added student: \(student.name)")
    }
    
    /// Display all students
    func displayAllStudents() {
        print("\n=== All Students ===")
        for student in students {
            print(student.displayInfo)
            print("")
        }
    }
    
    /// Find students by year
    func findStudentsByYear(_ year: Int) -> [Student] {
        students.filter { $0.year == year }
    }
    
    func findStudentByName(_ name: String) -> Student? {
        students.first { $0.name == name }
    }
    
    /// Sort students alphabetically by name using a closure
    func sortStudentsByName() -> [Student] {
        return students.sorted(by: { (s1: Student, s2: Student) -> Bool in s1.name < s2.name})
    }
    
    /// Sort students by average grade (highest to lowest) using a closure
    func sortStudentsByAverage() -> [Student] {
        return students.sorted(by: { (s1: Student, s2: Student) -> Bool in s1.calculateAverage() > s2.calculateAverage()})
    }
    
    /// Get top N performing students
    func getTopPerformers(count: Int) -> [Student] {
        if count >= students.count {
            return sortStudentsByAverage()
        }
        return Array(sortStudentsByAverage()[..<count])
    }
    
    /// Get all students (for external access)
    func getAllStudents() -> [Student] {
        return students
    }
    
    // MARK: - Write Bonus Methods if needed
    func listStudentsByYear() -> [Int: [Student]] {
        Dictionary(grouping: students, by: { $0.year })
    }
    
    func printAllShorthands(_ students: [Student]?) {
        guard let students = students, !students.isEmpty else {
            print("No students in this year\n")
            return
        }
        for s in students {
            print(s.shorthandInfo)
        }
        print("")
    }
    
    func findStudentByID(_ id: Int) -> Student? {
        students.first { $0.studentID == id }
    }
    
    func upgradeGrade(forStudentId id: Int, subject: String, grade: Double) {
        guard let idx = students.firstIndex(where: { $0.studentID == id}) else { return }
        students[idx].updateGrade(subject: subject, grade: grade)
    }
}

// MARK: - Part 3: Implementation and Testing

/// Function to create sample students
func createSampleStudents() -> [Student] {
    var students: [Student] = []
    students = [
        Student(
            name: "Alice Johnson",
            studentID: 1001,
            grades: ["Math": 95.0, "Science": 88.0, "English": 92.0],
            year: 2
        ), Student(
            name: "Bob Smith",
            studentID: 1002,
            grades: ["Math": 78.0, "Science": 85.0, "English": 80.0],
            year: 1
        ), Student(
            name: "Charlie Brown",
            studentID: 1003,
            grades: ["Math": 92.0, "Science": 96.0, "English": 89.0, "History": 94.0],
            year: 3
        ), Student(
            name: "Diana Prince",
            studentID: 1004,
            grades: ["Math": 87.0, "Science": 91.0, "English": 95.0],
            year: 2
        ), Student(
            name: "Edward Wilson",
            studentID: 1005,
            grades: ["Math": 76.0, "Science": 82.0, "English": 78.0, "History": 80.0],
            year: 4
        )
        
    ]
    return students
}

/// Main execution function
func runStudentManagementSystem() {
    print("🎓 Student Management System Demo")
    print("================================")
    
    // Create sample data
    let sampleStudents = createSampleStudents()
    let manager = StudentManager(students: sampleStudents)
    
    // Display all students
    manager.displayAllStudents()
    
    //MARK: Add a new student example
    print("=== Adding New Student ===")
    var newStudent = Student(
        name: "Frank Miller",
        studentID: 1006,
        grades: ["Math": 90.0, "Science": 93.0, "English": 88.0],
        year: 1
    )
    manager.addStudent(newStudent)
    
    //MARK: Find students by year example
    print("\n=== Students in Year 2 ===")
    let year2Students = manager.findStudentsByYear(2)
    for student in year2Students {
        print(student.displayInfo)
        print("")
    }
    
    //MARK: Show students sorted by name
    print("=== Students Sorted by Name ===")
    let studentsSortedName = manager.sortStudentsByName()
    for student in studentsSortedName {
        print(student.shorthandInfo)
    }
    print("")
    
    //MARK: Show students sorted by average grade
    print("\n=== Students Sorted by Average Grade ===")
    let studentsSortedAverage = manager.sortStudentsByAverage()
    for student in studentsSortedAverage {
        print(student.shorthandInfo)
    }
    print("")
    
    //MARK: Display top 3 performers
    print("\n=== Top 3 Performers ===")
    for s in manager.getTopPerformers(count: 3) {
        print(s.shorthandInfo)
    }
    print("")
    
    //MARK: Updating Grade Example
    print("=== Updating Grade Example ===")
    print("Before update:")
    var targetStudent = manager.findStudentByName("Alice Johnson")
    if var unwrappedStudent = targetStudent {
        if var studentRef = manager.findStudentByID(unwrappedStudent.studentID) {
            print(studentRef.displayInfo)
            print("\nAfter adding Physics grade:")
            unwrappedStudent.updateGrade(subject: "Physics", grade: 97.0)
            print(unwrappedStudent.displayInfo)
        } else {
            ("No Matching Student ID ")
        }
    } else {
        print("No Matching Student Name for Retrieval")
    }
    
    // Print letter grades
    print("")
    print("=== Letter Grade Conversion ===")
    if var unwrappedStudent = targetStudent {
        print("For Student: \(unwrappedStudent.name)")
        print(unwrappedStudent.letterGrades)
    }
    
    let studentsByYear = manager.listStudentsByYear()
    print("")
    print("=== Student List By Year ===")
    print("First Years:")
    manager.printAllShorthands(studentsByYear[1])
    print("Second Years:")
    manager.printAllShorthands(studentsByYear[2])
    print("Third Years:")
    manager.printAllShorthands(studentsByYear[3])
    print("Fourth Years:")
    manager.printAllShorthands(studentsByYear[4])
    
}

//MARK: Run the demonstration
runStudentManagementSystem()
