//
//  CurveShape.swift
//  retail-assistant
//
//  Created by Yujian Song on 8/3/25.
//

import SwiftUI

/// A custom shape that draws a rectangle with a single quadratic curve along its bottom edge.
/// This is useful for creating card-like views with a stylized bottom border.
struct CurveShape: Shape {
    
    /// Controls whether the curve bows upwards (concave) or downwards (convex).
    /// `false` creates a downward curve, `true` creates an upward curve.
    var isUpward: Bool = false
    
    /// The intensity or height of the curve. A larger value creates a more pronounced curve.
    var intensity: CGFloat = 40
    
    func path(in rect: CGRect) -> Path {
        var path = Path()

        // Start at the top-left corner
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        
        // Draw the top edge
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        
        // Draw the right edge
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        
        // Draw the curved bottom edge
        // A quadratic curve is defined by an end point and a single "control" point.
        // The control point pulls the curve towards it.
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY), // The end point (bottom-left corner)
            control: CGPoint(
                x: rect.midX, // The control point is horizontally centered
                y: rect.maxY + (isUpward ? -intensity : intensity) // Its vertical position is adjusted by the intensity
            )
        )
        
        // Close the path to complete the shape
        path.closeSubpath()
        
        return path
    }
}

// MARK: - Preview

#if DEBUG
struct CurveShape_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 0) {
            // Example of a downward curve (like a banner)
            ZStack {
                CurveShape(isUpward: false, intensity: 50)
                    .fill(Color.blue.gradient)
                    .shadow(radius: 10)
                Text("Downward Curve")
                    .font(.title)
                    .foregroundColor(.white)
            }
            .frame(height: 200)

            // Example of an upward curve (like a wave)
            ZStack {
                CurveShape(isUpward: true, intensity: 30)
                    .fill(Color.green.gradient)
                    .shadow(radius: 10)
                Text("Upward Curve")
                    .font(.title)
                    .foregroundColor(.white)
            }
            .frame(height: 200)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
    }
}
#endif
