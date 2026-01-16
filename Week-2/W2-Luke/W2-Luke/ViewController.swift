//
//  ViewController.swift
//  W2-Luke
//
//  Created by Luke Waehner on 9/16/25.
//

import UIKit

class ViewController: UIViewController {
    // MARK: Part 1
    // input outlets
    @IBOutlet weak var firstInput: UITextField!
    @IBOutlet weak var secondInput: UITextField!

    // MARK: Part 1
    // Button outlets
    @IBOutlet weak var addButton: UIButton!
    @IBOutlet weak var subButton: UIButton!
    @IBOutlet weak var multButton: UIButton!
    @IBOutlet weak var divButton: UIButton!
    // MARK: Part 2
    @IBOutlet weak var clearButton: UIButton!
    @IBOutlet weak var computeAgainButton: UIButton!

    // MARK: Part 1
    // result outlet
    @IBOutlet weak var resultField: UILabel!
    // MARK: Part 2
    // history field
    @IBOutlet weak var historyField: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.

        // MARK: Part 1
        // keyboard setup (forces numbers)
        firstInput.keyboardType = .numberPad
        secondInput.keyboardType = .numberPad

        // target setups
        addButton.addTarget(
            self,
            action: #selector(getResult(_:)),
            for: .touchUpInside
        )
        subButton.addTarget(
            self,
            action: #selector(getResult(_:)),
            for: .touchUpInside
        )
        multButton.addTarget(
            self,
            action: #selector(getResult(_:)),
            for: .touchUpInside
        )
        divButton.addTarget(
            self,
            action: #selector(getResult(_:)),
            for: .touchUpInside
        )
        // MARK: Part 2
        clearButton.addTarget(
            self,
            action: #selector(clearInputs),
            for: .touchUpInside
        )
        computeAgainButton.addTarget(
            self,
            action: #selector(computeAgain),
            for: .touchUpInside
        )
    }

    // ========= Main Funcs ======

    // MARK: Part 1
    // Get values from both input fields and perform the selected operation
    @objc func getResult(_ sender: UIButton) {
        // Use a guard here to early exit out on bubble up erroring
        guard
            let (a, b) = readInputs()
        else { return }

        // Calculate, then display result
        if let result = calculateResult(for: sender, a: a, b: b) {
            // Display result on result field
            displayResults(result)
            // Set the history
            // MARK: This line corresponds to Part 2
            setHistory(a: a, b: b, op: returnButtonChar(sender), res: result)
        } else {
            resultField.text = ""
        }

    }

    // MARK: Part 2
    @objc func clearInputs() {
        if firstInput.text == "" && secondInput.text == "" {
            showAlert(title: "Error", message: "There is no text to clear")
            return
        }
        changeFields(fNum: "", sNum: "", res: "Result")
    }

    // MARK: Part 2
    // Clears second number, Sets first number to result, clears result
    @objc func computeAgain() {
        if historyField.text == "History: None" {
            showAlert(title: "Error", message: "No prior result")
            return
        }
        if let oldResult = getResultFromHistory() {
            changeFields(fNum: oldResult, sNum: "", res: "Result")
        }
    }

    // ======= Helper Funcs ======

    // MARK: Part 1
    // Returns a tuple of the inputs after validating existance
    func readInputs() -> (Double, Double)? {
        guard let aText = firstInput.text, let bText = secondInput.text,
            let a = Double(aText), let b = Double(bText)
        else {
            showAlert(title: "Error", message: "The numbers cannot be empty!")
            return nil
        }
        return (a, b)
    }

    // MARK: Part 1
    // runs the calculation, returns the result (errors out on div by 0)
    func calculateResult(for sender: UIButton, a: Double, b: Double) -> Double?
    {
        switch sender {
        case addButton:
            return a + b
        case subButton:
            return a - b
        case multButton:
            return a * b
        case divButton:
            if b == 0 {
                showAlert(title: "Error", message: "Cannot divide by zero")
                return nil
            }
            return a / b
        default:
            return nil
        }
    }

    // MARK: Part 1
    func displayResults(_ result: Double) {
        resultField.text = String(result)
    }

    // MARK: Part 1
    // show simple errors
    func showAlert(title: String, message: String) {
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(title: "OK", style: .default, handler: nil)
        )

        self.present(alert, animated: true, completion: nil)
    }

    // MARK: Part 1
    // Changes text on objects on screen
    func changeFields(fNum: String, sNum: String, res: String) {
        firstInput.text = fNum
        secondInput.text = sNum
        resultField.text = res
    }

    // MARK: Part 1
    func returnButtonChar(_ sender: UIButton) -> Character {
        switch sender {
        case addButton:
            return "+"
        case subButton:
            return "-"
        case multButton:
            return "*"
        case divButton:
            return "/"
        default:
            return " "
        }
    }

    // MARK: Part 2
    func setHistory(a: Double, b: Double, op: Character, res: Double) {
        let entry: String = "\(a) \(op) \(b) = \(res)"
        historyField.text = ("History: \(entry)")

    }

    // MARK: Part 2
    func getResultFromHistory() -> String? {
        if let historyText = historyField.text {
            let resultText = String(historyText.suffix(3))
            return resultText
        } else {
            return nil
        }

    }
}
