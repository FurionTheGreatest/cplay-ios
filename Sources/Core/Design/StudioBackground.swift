import SwiftUI

struct StudioBackground: View {
    var body: some View {
        LinearGradient(colors: [Palette.back, Palette.back, Palette.table], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}

#Preview {
    StudioBackground()
}
