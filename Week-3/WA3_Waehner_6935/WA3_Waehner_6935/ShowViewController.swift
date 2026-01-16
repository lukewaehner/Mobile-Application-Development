//
//  ShowViewController.swift
//  WA3_Waehner_6935
//
//  Created by Luke Waehner on 9/28/25.
//

import UIKit

class ShowViewController: UIViewController {
    let secondScreen = ShowView()

    override func loadView() {
        view = secondScreen
    }

    var receivedProfile: ViewController.Profile = ViewController.Profile()

    override func viewDidLoad() {
        super.viewDidLoad()

        setElements(receivedProfile)
        // Do any additional setup after loading the view.
    }

    func setElements(_ profile: ViewController.Profile) {
        // Unwrap
        guard let name = profile.name, let email = profile.email,
            let phoneNumber = profile.phoneNumber,
            let phoneType = profile.phoneType, let address = profile.address,
            let stateCity = profile.stateCity, let zipCode = profile.zipCode
        else {
            return
        }

        secondScreen.nameLabel.text! += name
        secondScreen.emailLabel.text! += email
        secondScreen.phoneLabel.text! += phoneNumber
        secondScreen.addressLabel.text! += address
        secondScreen.cityLabel.text! += stateCity
        secondScreen.zipLabel.text! += zipCode
        secondScreen.phoneTypeImage.image = UIImage(
            named: phoneType.lowercased()
        )
    }
    /*
    // MARK: - Navigation
    
    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
