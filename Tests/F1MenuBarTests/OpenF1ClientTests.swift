import Foundation
import Testing
@testable import F1MenuBar

private enum MockURLProtocolStorage {
    nonisolated(unsafe) static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data))?
    nonisolated(unsafe) static var error: Error?
}

private final class MockURLProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        if let error = MockURLProtocolStorage.error {
            client?.urlProtocol(self, didFailWithError: error)
            return
        }

        guard let handler = MockURLProtocolStorage.requestHandler else {
            fatalError("Request handler is not set")
        }

        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

@Suite(.serialized)
struct OpenF1ClientTests {
    private func makeClient() -> OpenF1Client {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: config)

        return OpenF1Client(session: session, baseURL: URL(string: "https://api.openf1.org/v1/sessions")!)
    }

    @Test
    func decodesSuccessfulResponse() async throws {
        defer {
            MockURLProtocolStorage.requestHandler = nil
            MockURLProtocolStorage.error = nil
        }
        MockURLProtocolStorage.error = nil
        MockURLProtocolStorage.requestHandler = { request in
            let absolute = request.url?.absoluteString ?? ""
            #expect(absolute.contains("date_end%3E="))
            #expect(absolute.contains("date_start%3C="))

            let body = """
            [
              {
                "session_key": 2,
                "meeting_key": 11,
                "session_name": "Race",
                "date_start": "2026-04-01T07:00:00+00:00",
                "date_end": "2026-04-01T09:00:00+00:00",
                "country_name": "Japan",
                "location": "Suzuka"
              },
              {
                "session_key": 1,
                "meeting_key": 11,
                "session_name": "Qualifying",
                "date_start": "2026-03-31T07:00:00+00:00",
                "date_end": "2026-03-31T08:00:00+00:00",
                "country_name": "Japan",
                "location": "Suzuka"
              }
            ]
            """.data(using: .utf8)!

            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, body)
        }

        let client = makeClient()
        let sessions = try await client.fetchSessions(now: Date())

        #expect(sessions.count == 2)
        #expect(sessions.first?.sessionKey == 1)
    }

    @Test
    func returnsBadStatusError() async {
        defer {
            MockURLProtocolStorage.requestHandler = nil
            MockURLProtocolStorage.error = nil
        }
        MockURLProtocolStorage.error = nil
        MockURLProtocolStorage.requestHandler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 503, httpVersion: nil, headerFields: nil)!
            return (response, Data())
        }

        let client = makeClient()

        do {
            _ = try await client.fetchSessions(now: Date())
            Issue.record("Expected status code failure")
        } catch let error as OpenF1ClientError {
            switch error {
            case let .badStatusCode(code):
                #expect(code == 503)
            default:
                Issue.record("Expected .badStatusCode")
            }
        } catch {
            Issue.record("Unexpected error type: \(error)")
        }
    }

    @Test
    func returnsDecodingErrorForMalformedPayload() async {
        defer {
            MockURLProtocolStorage.requestHandler = nil
            MockURLProtocolStorage.error = nil
        }
        MockURLProtocolStorage.error = nil
        MockURLProtocolStorage.requestHandler = { request in
            let malformed = Data("[{\"session_key\":1}]".utf8)
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, malformed)
        }

        let client = makeClient()

        do {
            _ = try await client.fetchSessions(now: Date())
            Issue.record("Expected decoding failure")
        } catch let error as OpenF1ClientError {
            switch error {
            case .decoding:
                #expect(Bool(true))
            default:
                Issue.record("Expected .decoding")
            }
        } catch {
            Issue.record("Unexpected error type: \(error)")
        }
    }

    @Test
    func returnsTimeoutTransportError() async {
        defer {
            MockURLProtocolStorage.requestHandler = nil
            MockURLProtocolStorage.error = nil
        }
        MockURLProtocolStorage.requestHandler = nil
        MockURLProtocolStorage.error = URLError(.timedOut)

        let client = makeClient()

        do {
            _ = try await client.fetchSessions(now: Date())
            Issue.record("Expected transport failure")
        } catch let error as OpenF1ClientError {
            switch error {
            case let .transport(inner as URLError):
                #expect(inner.code == .timedOut)
            default:
                Issue.record("Expected .transport timedOut")
            }
        } catch {
            Issue.record("Unexpected error type: \(error)")
        }
    }
}
