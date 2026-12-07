//
//  Item.swift
//  PoseUp
//
//  Created by twixx  on 07/12/26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
