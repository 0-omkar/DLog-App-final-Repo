//
//  AppTips.swift
//  DLogXapp
//
//  Created for D-Log App Exploration via TipKit.
//

import SwiftUI
import TipKit

@available(iOS 17.0, *)
struct ScheduleTaskTypeTip: Tip {
    var title: Text {
        Text("Instant vs. Session Tasks")
    }

    var message: Text? {
        Text(
            "Instant tasks are quick single-tap check-ins. Session tasks run live timers that "
            + "project directly onto your Dynamic Island & Lock Screen."
        )
    }

    var image: Image? {
        Image(systemName: "timer")
    }
}

@available(iOS 17.0, *)
struct GridExplorationTip: Tip {
    var title: Text {
        Text("Explore Your Life Grid")
    }

    var message: Text? {
        Text(
            "Each dot represents a day of discipline. Tap any past day to review its photo, "
            + "reflection notes, and checklist history."
        )
    }

    var image: Image? {
        Image(systemName: "circle.grid.3x3.fill")
    }
}

@available(iOS 17.0, *)
struct IdentityPhotoTip: Tip {
    var title: Text {
        Text("The Mirror is Your Measure")
    }

    var message: Text? {
        Text("Take a daily selfie to visually record your physical transformation and consistency over your challenge.")
    }

    var image: Image? {
        Image(systemName: "camera.viewfinder")
    }
}
