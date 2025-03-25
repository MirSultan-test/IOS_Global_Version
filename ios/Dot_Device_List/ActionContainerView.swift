//
//  ActionContainerView.swift
//  Runner
//
//  Created by Tht on 9/5/24.
//

import Foundation
import UIKit

class ActionContainerView: UIView {
    var action: Selector?
    weak var target: AnyObject?

    init(frame: CGRect, target: AnyObject, action: Selector) {
        self.target = target
        self.action = action
        super.init(frame: frame)
        self.backgroundColor = UIColor.red
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        print("KKKKKKaaaaaaa")
        super.touchesEnded(touches, with: event)
        if let action = action {
            _ = target?.perform(action)
        }
    }
}
