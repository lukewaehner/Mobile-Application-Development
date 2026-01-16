import UIKit

//MARK: Question 5, Four Passengers and a Driver

/*
 A typical car can hold four passengers and one driver, allowing five people to travel around. Given n number of people, return how many cars are needed to seat everyone comfortably.

 carsNeeded(5) ➞ 1

 carsNeeded(11) ➞ 3

 carsNeeded(0) ➞ 0
 
 Borrowed from: edabit.com
 */

//Calling the function
// let numberOfCars = carsNeeded(...)
// print(numberOfCars)

/// <#Description#>Returns the number of cars needed to support an inputted number of riders
/// - Parameter riders: <#riders description#> the amount of people to fit in cars
/// - Returns: <#description#> the number of cars required
func carsNeeded(_ riders:Int) -> Int {
    // Using integer division, we can consider all non-full cars quickly.
    // + 4 is required to consider this factor
    // Ex: 10 -> cleanly returns 2, since 14/5 = 2.8, but expressed as an integer we get 2.
    // Ex: 11-> returns 2, but adding 4, we are computing on 15, which cleanly returns 3.
    // Ex: 12 -> returns 2, but computing on 16, we get integer to cut off the remaining decimla to get 3.
    return (riders + 4) / 5
}

for i in 0...20 {
    // Validate
    print("\(i) passengers: \(carsNeeded(i)) cars")
}
