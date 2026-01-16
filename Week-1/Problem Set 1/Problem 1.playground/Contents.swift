import UIKit

//MARK: Question 1, Concatenating Two Integers

/* Create a function to concatenate two integer arrays.
 concatenate([1, 3, 5], [2, 6, 8]) ➞ [1, 3, 5, 2, 6, 8]

 concatenate([7, 8], [10, 9, 1, 1, 2]) ➞ [7, 8, 10, 9, 1, 1, 2]

 concatenate([4, 5, 1], [3, 3, 3, 3, 3]) ➞ [4, 5, 1, 3, 3, 3, 3, 3]
 
 Do not forget to return the resulting array.
 
 Borrowed from: edabit.com
 */

//Calling the function
// let concatenatedArray = concatenate(array1:[...], array2:[...])
// print(concatenatedArray)


/// <#Description#> Concatenates two integer arrays together
/// - Parameters:
///   - array1: <#array1 description#> the first array to concatenate
///   - array2: <#array2 description#> the second array to concatenate
/// - Returns: <#description#> the combined array
func concatenate(array1: [Int], array2: [Int]) -> [Int] {
    return array1 + array2
}

let arr1 = [1, 2, 3]
let arr2 = [4, 5, 6]

print(concatenate(array1: arr1, array2: arr2))



