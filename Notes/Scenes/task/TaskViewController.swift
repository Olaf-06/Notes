//
//  TaskViewController.swift
//  Notes
//
//  Created by Anton Loginov on 02.04.2026.
//

import UIKit

class TaskViewController : UIViewController {
        
    init(title: String) {
        super.init(nibName: nil, bundle: nil)
        self.title = title
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationItem.largeTitleDisplayMode = .always
    }
}
