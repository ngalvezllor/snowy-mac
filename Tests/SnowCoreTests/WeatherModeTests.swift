import XCTest
@testable import SnowCore

final class WeatherModeTests: XCTestCase {
    func testShaderCodesMatchMetal() {
        XCTAssertEqual(WeatherMode.allCases.map(\.shaderCode), [0, 1, 2, 3])
    }

    func testDefaultModeIsSnow() {
        let simulation = SnowSimulation(size: SIMD2(1000, 800))
        XCTAssertEqual(simulation.mode, .snow)
    }

    func testAllCasesAndRawValues() {
        XCTAssertEqual(WeatherMode.allCases, [.snow, .leaves, .blossom, .rain])
        for mode in WeatherMode.allCases {
            XCTAssertEqual(WeatherMode(rawValue: mode.rawValue), mode)
        }
        XCTAssertEqual(WeatherMode.snow.rawValue, "snow")
        XCTAssertEqual(WeatherMode.leaves.rawValue, "leaves")
        XCTAssertEqual(WeatherMode.blossom.rawValue, "blossom")
        XCTAssertEqual(WeatherMode.rain.rawValue, "rain")
    }

    func testModeIsIndependentOfSnowfall() {
        let simulation = SnowSimulation(size: SIMD2(1000, 800))
        simulation.snowfall = .flurry
        XCTAssertEqual(simulation.mode, .snow)
        simulation.mode = .rain
        XCTAssertEqual(simulation.snowfall, .flurry)
    }

    func testSettingModeDoesNotChangeBehaviour() {
        func run(mode: WeatherMode) -> ([Float], [Float], Int) {
            let simulation = SnowSimulation(size: SIMD2(1000, 800),
                                            budget: SimulationBudget(flakes: 24), seed: 42)
            simulation.mode = mode
            let surface = Surface(id: 1, x: 100, y: 200, width: 400)
            simulation.updateSurfaces([surface])
            for i in simulation.drifts[0].heights.indices { simulation.drifts[0].heights[i] = 8 }
            for _ in 0..<20 {
                simulation.step(dt: 1 / 30, cursor: nil)
            }
            let heights = simulation.drifts[0].heights
            let positions = simulation.flakes.flatMap { [$0.position.x, $0.position.y] }
            return (heights, positions, simulation.mesh.count)
        }

        let snow = run(mode: .snow)
        for mode in WeatherMode.allCases {
            let other = run(mode: mode)
            XCTAssertEqual(other.0, snow.0, "mode \(mode) changed drift heights")
            XCTAssertEqual(other.1, snow.1, "mode \(mode) changed flakes")
            XCTAssertEqual(other.2, snow.2, "mode \(mode) changed the mesh")
        }
    }
}
