//
//  LiftProgressWidgetLiveActivity.swift
//  LiftProgressWidget
//
//  Created by Luke Waehner on 5/28/25.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct LiftProgressWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var emoji: String
    }

    var name: String
}

struct LiftProgressWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: LiftProgressWidgetAttributes.self) { context in
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension LiftProgressWidgetAttributes {
    fileprivate static var preview: LiftProgressWidgetAttributes {
        LiftProgressWidgetAttributes(name: "World")
    }
}

extension LiftProgressWidgetAttributes.ContentState {
    fileprivate static var smiley: LiftProgressWidgetAttributes.ContentState {
        LiftProgressWidgetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: LiftProgressWidgetAttributes.ContentState {
         LiftProgressWidgetAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: LiftProgressWidgetAttributes.preview) {
   LiftProgressWidgetLiveActivity()
} contentStates: {
    LiftProgressWidgetAttributes.ContentState.smiley
    LiftProgressWidgetAttributes.ContentState.starEyes
}
