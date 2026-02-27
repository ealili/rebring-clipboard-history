#!/usr/bin/env swift
import AppKit

guard CommandLine.arguments.count == 3 else {
    print("Usage: set_dmg_icon <file_path> <icon_path>")
    exit(1)
}

let filePath = CommandLine.arguments[1]
let iconPath = CommandLine.arguments[2]

guard let icon = NSImage(contentsOfFile: iconPath) else {
    print("Error: Could not load icon from \(iconPath)")
    exit(1)
}

if NSWorkspace.shared.setIcon(icon, forFile: filePath) {
    print("Icon set on \(filePath)")
} else {
    print("Warning: Could not set icon on \(filePath)")
}
