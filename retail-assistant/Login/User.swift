//
//  User.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/3/25.
//

import SwiftData

@Model
final class User {
  @Attribute(.unique) var username: String
  var passwordHash: String    // never store plaintext!
  
  init(username: String, passwordHash: String) {
    self.username = username
    self.passwordHash = passwordHash
  }
}
