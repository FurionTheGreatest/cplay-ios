import CoreGraphics
@testable import Cplay
import Testing

@Suite("Window fit")
struct WindowFitTests {
    @Test func phonesAndNarrowWindowsKeepTheirSize() {
        #expect(WindowFit.scale(for: CGSize(width: 440, height: 956)) == 1)
        #expect(WindowFit.scale(for: CGSize(width: 320, height: 1032)) == 1)
    }

    @Test func largeTabletsScaleUpInBothOrientations() {
        let portrait = WindowFit.scale(for: CGSize(width: 1032, height: 1376))
        let landscape = WindowFit.scale(for: CGSize(width: 1376, height: 1032))
        #expect(portrait > 1.5)
        #expect(portrait == landscape)
    }

    @Test func scaleNeverPassesItsCeiling() {
        #expect(WindowFit.scale(for: CGSize(width: 4000, height: 4000)) == WindowFit.most)
    }
}
