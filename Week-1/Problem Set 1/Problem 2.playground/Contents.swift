import UIKit

//MARK: Question 2, Sort and Array by String length

/* Create a function that takes an array of strings and return an array, sorted from shortest to longest.
 
 sortByLength(["Google", "Apple", "Microsoft"])
 ➞ ["Apple", "Google", "Microsoft"]

 sortByLength(["Leonardo", "Michelangelo", "Raphael", "Donatello"])
 ➞ ["Raphael", "Leonardo", "Donatello", "Michelangelo"]

 sortByLength(["Turing", "Einstein", "Jung"])
 ➞ ["Jung", "Turing", "Einstein"]
 
 Borrowed from: edabit.com
 */


//Calling the function
// let sortedArray = sortByLength(...)
// print(sortedArray)

/// <#Description#>Sorts a string array, from shortest to longest
/// - Parameter arr: <#arr description#>the input array, of type string
/// - Returns: <#description#> a sorted string by element count
func sortByLength(_ arr: [String]) -> [String] { // _ denoting no type labeling in function call necessary
    // sort function: https://developer.apple.com/documentation/swift/array/sorted(by:)
    // O(n log(n)) time complexity
    // by indicates the predicate:
    // check the length (str.count) of the first element ($0) compared to the second element ($1)
    return arr.sorted(by: { $0.count < $1.count })
}

print(sortByLength(["Google", "Apple", "Microsoft"]))
print(sortByLength(["Leonardo", "Michelangelo", "Raphael", "Donatello"]))
print(sortByLength(["Turing", "Einstein", "Jung"]))
