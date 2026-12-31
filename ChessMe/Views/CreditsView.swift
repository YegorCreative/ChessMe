import SwiftUI

struct CreditsView: View {
    var body: some View {
        ZStack {
            TableAtmosphere()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Credits & Acknowledgements")
                            .font(.largeTitle.weight(.semibold))
                            .chessPrimaryText()
                        Text("Artwork, licenses, and open-source notices.")
                            .font(.title3)
                            .chessSupportingText()
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        HomeSectionLabel(title: "Original ChessMe Piece Sets")

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Painted Ceramic, Low-Poly, Sculptural, Carved Filigree, and Toy Friends")
                                .font(.headline)
                                .chessPrimaryText()
                            Text("Original artwork created for ChessMe. All rights reserved by YegorCreative.")
                                .font(.subheadline)
                                .chessSupportingText()
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .chessGlassCard(cornerRadius: 18)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        HomeSectionLabel(title: "Classic Staunton Pieces")

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Colin M.L. Burnett — 3-Clause BSD License")
                                .font(.headline)
                                .chessPrimaryText()

                            Text("""
Copyright (c) Colin M.L. Burnett

Redistribution and use in source and binary forms, with or without modification, are permitted provided that the following conditions are met:

1. Redistributions of source code must retain the above copyright notice, this list of conditions and the following disclaimer.
2. Redistributions in binary form must reproduce the above copyright notice, this list of conditions and the following disclaimer in the documentation and/or other materials provided with the distribution.
3. Neither the name of the author nor the names of its contributors may be used to endorse or promote products derived from this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES ARE DISCLAIMED.
""")
                                .font(.footnote)
                                .chessSupportingText()
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .chessGlassCard(cornerRadius: 18)
                    }
                }
                .padding(24)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .chessNavigationStyle()
    }
}

#Preview {
    NavigationStack {
        CreditsView()
    }
}
