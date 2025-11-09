//
//  SaveLocallyViewController.swift
//  Runner
//
//  Created by sang on 17/7/24.
//

import UIKit



class SaveLocallyViewController: UIViewController ,UIScrollViewDelegate,UITextFieldDelegate{
    
    
    let scrollView: UIScrollView = {
            let scrollView = UIScrollView()
            scrollView.translatesAutoresizingMaskIntoConstraints = false
            return scrollView
        }()
    weak var delegate: DataDelegate?
    let toolbar = UIToolbar()
    let languageFile = LanguageFile()
    let contractView = UIView()
    var languageCode:String?
    let usernameTextField = UITextField()
    override func viewDidLoad() {
        super.viewDidLoad()
        ui();
        self.usernameTextField.delegate = self
        
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            // This method is called when the user taps the return key
        self.usernameTextField.resignFirstResponder() // Dismiss the keyboard
            return true
        }
   

}
