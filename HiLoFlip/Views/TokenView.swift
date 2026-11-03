//
//  TokenView.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 9/6/26.
//

import SwiftUI

struct TokenView: View {
    let side: TokenSide
    var diameter: CGFloat = 150

    var body: some View {
        ZStack {
            Circle()
                .fill(.black)
            Circle()
                .inset(by: diameter * 0.067)
                .strokeBorder(.white, lineWidth: 2)
            label
        }
        .frame(width: diameter, height: diameter)
    }

    private var label: some View {
        Text(side.label)
            .font(.system(size: diameter * 0.23, weight: .bold))
            .foregroundStyle(.white)
    }
}

#Preview {
    TokenView(side: .hi)
}
