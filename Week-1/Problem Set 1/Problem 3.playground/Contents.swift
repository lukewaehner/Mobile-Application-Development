import UIKit

//MARK: Question 3, Find the Largest Numbers in a Group of Arrays

/*
 Create a function that takes an array of arrays with numbers. Return a new (single) array with the largest numbers of each.

 findLargest([[4, 2, 7, 1], [20, 70, 40, 90], [1, 2, 0]]) ➞ [7, 90, 2]

 findLargest([[-34, -54, -74], [-32, -2, -65], [-54, 7, -43]]) ➞ [-34, -2, 7]

 findLargest([[0.4321, 0.7634, 0.652], [1.324, 9.32, 2.5423, 6.4314], [9, 3, 6, 3], [1, 2, 3, 4]]) ➞ [0.7634, 9.32, 9, 4]
 
 It is OK, if your returning array is [Double]
 
 Borrowed from: edabit.com
 */

//Calling the function
// let arrayOfLargests = findLargest(...)
// print(arrayOfLargests)

/*
 Replace each segment in place with the largest ele, reduce space cmplx
 Loop outside arr, call on a helper
 helper 1: loop the indexes and compare to a temp val (fine with small inputs in this case?)
 return arr wehn outside loop. Same length,  but replaced inner arrays with alrgest val
 
 OR
 
 map along each array to grab the maximum value?
 Maybe a max function exists (probably)
 or just build the helper for more experience.
 https://developer.apple.com/documentation/swift/sequence/map(_:)
 */

/// <#Description#>Overwrites each subarray with its largest value
/// - Parameter arr: <#arr description#>the array to use
/// - Returns: <#description#>a single array wit hthe largest elemnt from each sub array in place
func findLargest(_ arr: [[Double]]) -> [Double] {
    // make a double array to append to
    var returnArr = [Double]()
    // loop from 0 -> count -1
    for i in 0..<arr.count {
        // call the helper, and append the return value
        returnArr.append(findLargestInside(arr[i]))
    }
    // return after completion
    return returnArr
}

/// <#Description#>finds the largest element of an array
/// - Parameter arr: <#arr description#>the array to check
/// - Returns: <#description#>a double representing the largest element in the array
func findLargestInside(_ arr : [Double]) -> Double {
    // check array has values
    if arr.isEmpty {
        print("Subarray cannot be empty")
        // exit fail if not
        exit(1)
    }
    // start the largest as the first element
    
    var largest : Double = arr[0]
    if arr.count == 1 {
        return largest
    }
    // loop from 1 -> end
    for i in 1..<arr.count {
        if arr[i] > largest {
            largest = arr[i]
        }
    }
    return largest
}


print(findLargest([[4, 2, 7, 1], [20, 70, 40, 90], [1, 2, 0]])) // 7, 90, 2
print(findLargest([[-34, -54, -74], [-32, -2, -65], [-54, 7, -43]])) // [-34, -2, 7]
print(findLargest([[0.4321, 0.7634, 0.652], [1.324, 9.32, 2.5423, 6.4314], [9, 3, 6, 3], [1, 2, 3, 4]])) // [0.7634, 9.32, 9, 4]
