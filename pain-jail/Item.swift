//
//  Item.swift
//  pain-jail
//
//  Created by 王泽平 on 2026/3/11.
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
