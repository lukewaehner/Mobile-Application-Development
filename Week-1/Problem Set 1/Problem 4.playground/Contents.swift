import UIKit

//MARK: Question 4, Remove the First and Last Characters

/*
 Create a function that removes the first and last characters from a string.
 
 removeFirstLast("hello") ➞ "ell"

 removeFirstLast("maybe") ➞ "ayb"

 removeFirstLast("benefit") ➞ "enefi"

 removeFirstLast("a") ➞ "a"
 
 Borrowed from: edabit.com
 
 HINT: remove(at: index)
 */

//Calling the function
// let removedFirstAndLast = removeFirstLast(...)
// print(removedFirstAndLast)

/// <#Description#>removes the first and last character of a string, unless it is 2 or less characters
/// - Parameter str: <#str description#>the input string
/// - Returns: <#description#>the string without first and last characters
func removeFirstAndLast(_ str: String) -> String {
    // base case no 3 chars
    if str.count <= 2 {
        return str
    }
    var s = str
    s.remove(at: s.startIndex)
    s.remove(at: s.index(before: s.endIndex))
    return s
}

print(removeFirstAndLast("hello"))
print(removeFirstAndLast("maybe"))
print(removeFirstAndLast("benefit"))
print(removeFirstAndLast("a"))
print(removeFirstAndLast("car"))
print(removeFirstAndLast("hi"))
