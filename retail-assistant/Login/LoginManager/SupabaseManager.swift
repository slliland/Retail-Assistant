//
//  SupabaseManager.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/3/25.
//

import Foundation
import Supabase

// This creates a single, shared instance of the Supabase client.
let supabase = SupabaseClient(
  supabaseURL: URL(string: "https://nxhpobdifdxeulbdyhyi.supabase.co")!,
  supabaseKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im54aHBvYmRpZmR4ZXVsYmR5aHlpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTQyNjM0OTksImV4cCI6MjA2OTgzOTQ5OX0.H6LVZdi1mKTD_DXlAbxSTuDyxdcUrgE83sTS27AOwLo"
)
