import Foundation

/// What falls and settles on the desktop: snow, autumn leaves, cherry blossom petals or rain.
/// Independent from `Snowfall`, which is only the intensity.
public enum WeatherMode: String, CaseIterable, Sendable, Codable {
    case snow = "snow"
    case leaves = "leaves"
    case blossom = "blossom"
    case rain = "rain"
}
