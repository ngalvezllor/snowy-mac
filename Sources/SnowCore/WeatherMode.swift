import Foundation

/// What falls and settles on the desktop: snow, autumn leaves, cherry blossom petals or rain.
/// Independent from `Snowfall`, which is only the intensity.
public enum WeatherMode: String, CaseIterable, Sendable, Codable {
    case snow = "snow"
    case leaves = "leaves"
    case blossom = "blossom"
    case rain = "rain"

    /// Value sent to the shaders through `FrameUniforms.mode` (0 = snow).
    /// Keep in sync with `Snow.metal`.
    public var shaderCode: Float {
        switch self {
        case .snow: 0
        case .leaves: 1
        case .blossom: 2
        case .rain: 3
        }
    }
}
