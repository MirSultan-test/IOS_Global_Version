//
//  CustomView.swift
//  Runner
//
//  Created by Tht on 9/5/24.
//

import Foundation
import UIKit

class CustomView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    private func setupView() {
        backgroundColor = .blue
        self.frame.size = CGSize(width: 50, height: 50)
    }
    override var frame: CGRect {
        didSet {
            let newWidth: CGFloat = 50
            let newHeight: CGFloat = 50
            self.frame.size = CGSize(width: newWidth, height: newHeight)
        }
    }
}
