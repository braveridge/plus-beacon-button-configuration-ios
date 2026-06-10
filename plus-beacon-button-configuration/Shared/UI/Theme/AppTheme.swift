import SwiftUI

enum AppTheme {
    static let background = Color(.systemGroupedBackground)
    static let surface = Color(.secondarySystemBackground)
    static let accent = Color(red: 0.14, green: 0.42, blue: 0.34)
    static let nfcAccent = Color(red: 0.16, green: 0.46, blue: 0.40)
    static let iBeaconAccent = Color(red: 0.12, green: 0.38, blue: 0.66)
    static let pincodeAccent = Color(red: 0.78, green: 0.62, blue: 0.20)
    static let dfuAccent = Color(red: 0.40, green: 0.33, blue: 0.58)
    static let infoAccent = Color(red: 0.42, green: 0.43, blue: 0.50)
    static let textPrimary = Color(uiColor: UIColor.systemIndigo)
    static let textSecondary = Color.secondary
    static let success = Color(red: 0.15, green: 0.45, blue: 0.28)
    static let danger = Color.red
    static let cover = Color.black.opacity(0.3)
    
    static let headerBack = Color.white.opacity(0.8)
    static let headerTextPrimary = Color.black
    static let headerTextSecondary: Color = Color.black.opacity(0.6)
    
    
}
