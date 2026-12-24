//
//  Item.swift
//  Segue
//
//  Created by Stacey A on 12/23/26.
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
