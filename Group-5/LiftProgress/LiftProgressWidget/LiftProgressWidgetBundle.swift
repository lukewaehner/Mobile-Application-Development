//
//  LiftProgressWidgetBundle.swift
//  LiftProgressWidget
//
//  Created by Luke Waehner on 5/28/25.
//

import WidgetKit
import SwiftUI

@main
struct LiftProgressWidgetBundle: WidgetBundle {
    var body: some Widget {
        LiftProgressWidget()
        LiftProgressWidgetControl()
        LiftProgressWidgetLiveActivity()
    }
}
