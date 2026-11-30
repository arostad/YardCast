import Foundation

public protocol HTTPClienting: Sendable {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

public struct URLSessionHTTPClient: HTTPClienting {
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        try await session.data(for: request)
    }
}

public enum TempestRESTClient: Sendable {
    public static let stationsBase = "https://swd.weatherflow.com/swd/rest/stations"
    public static let observationsBase = "https://swd.weatherflow.com/swd/rest/observations/station"

    public static func stationsRequest(token: String) -> URLRequest {
        var components = URLComponents(string: stationsBase)!
        components.queryItems = [URLQueryItem(name: "token", value: token)]
        var request = URLRequest(url: components.url!)
        request.httpMethod = "GET"
        return request
    }

    public static func latestStationObservationRequest(stationID: Int, token: String) -> URLRequest {
        var components = URLComponents(string: "\(observationsBase)/\(stationID)")!
        components.queryItems = [URLQueryItem(name: "token", value: token)]
        var request = URLRequest(url: components.url!)
        request.httpMethod = "GET"
        return request
    }

    public static func fetchStations(token: String, client: any HTTPClienting) async throws -> TempestStationsResponse {
        let (data, response) = try await client.data(for: stationsRequest(token: token))
        guard let http = response as? HTTPURLResponse, (200 ..< 300).contains(http.statusCode) else {
            throw TempestParseError.missingField("stations_http")
        }
        return try TempestStationsParser.parse(data: data)
    }

    public static func fetchLatestObservation(stationID: Int, token: String, client: any HTTPClienting) async throws -> APIObsSTObservation {
        let (data, response) = try await client.data(for: latestStationObservationRequest(stationID: stationID, token: token))
        guard let http = response as? HTTPURLResponse, (200 ..< 300).contains(http.statusCode) else {
            throw TempestParseError.missingField("observation_http")
        }
        return try TempestAPIParser.parseObsST(data: data)
    }
}