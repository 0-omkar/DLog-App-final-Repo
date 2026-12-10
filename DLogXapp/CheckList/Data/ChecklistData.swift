//
//  ChecklistData.swift
//  phoniexV1.0
//
//  Created by SDC-USER on 20/02/26.
//

import Foundation

struct ChecklistData {

    /// Returns initial starter tasks for a fresh install (empty by default).
    static func todayTasks() -> [ChecklistTask] {
        []
    }
}
