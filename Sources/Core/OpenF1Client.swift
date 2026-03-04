import Foundation

protocol OpenF1Fetching {
    @MainActor
    func fetchSessions(now: Date) async throws -> [OpenF1Session]
}

enum OpenF1ClientError: LocalizedError {
    case invalidURL
    case invalidResponse
    case badStatusCode(Int)
    case decoding(Error)
    case transport(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid OpenF1 request URL"
        case .invalidResponse:
            return "Invalid response from OpenF1"
        case let .badStatusCode(code):
            return "OpenF1 returned status \(code)"
        case .decoding:
            return "Unable to parse OpenF1 session data"
        case let .transport(error):
            if let urlError = error as? URLError, urlError.code == .timedOut {
                return "Request timed out"
            }
            return "Network error: \(error.localizedDescription)"
        }
    }
}

final class OpenF1Client: OpenF1Fetching {
    private let session: URLSession
    private let baseURL: URL

    init(
        session: URLSession = .shared,
        baseURL: URL = URL(string: "https://api.openf1.org/v1/sessions")!
    ) {
        self.session = session
        self.baseURL = baseURL
    }

    @MainActor
    func fetchSessions(now: Date) async throws -> [OpenF1Session] {
        let upperBound = now.addingTimeInterval(365 * 24 * 60 * 60)

        guard
            let nowValue = encodeFilterValue(OpenF1DateParser.string(from: now)),
            let upperBoundValue = encodeFilterValue(OpenF1DateParser.string(from: upperBound))
        else {
            throw OpenF1ClientError.invalidURL
        }

        // OpenF1 filtering expects operators in query keys (e.g. date_end>=...).
        let urlString = "\(baseURL.absoluteString)?date_end>=\(nowValue)&date_start<=\(upperBoundValue)"
        guard let url = URL(string: urlString) else {
            throw OpenF1ClientError.invalidURL
        }

        var request = URLRequest(url: url)
        request.timeoutInterval = 30
        request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData

        do {
            let (data, response) = try await session.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw OpenF1ClientError.invalidResponse
            }
            guard (200 ... 299).contains(httpResponse.statusCode) else {
                throw OpenF1ClientError.badStatusCode(httpResponse.statusCode)
            }

            do {
                let decoded = try JSONDecoder().decode([OpenF1Session].self, from: data)
                return decoded.sorted(by: { $0.dateStart < $1.dateStart })
            } catch {
                throw OpenF1ClientError.decoding(error)
            }
        } catch let error as OpenF1ClientError {
            throw error
        } catch {
            throw OpenF1ClientError.transport(error)
        }
    }

    private func encodeFilterValue(_ value: String) -> String? {
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "+&=")
        return value.addingPercentEncoding(withAllowedCharacters: allowed)
    }
}
