import Foundation

nonisolated final class MockURLProtocol: URLProtocol, @unchecked Sendable {
    static let mockHost = "mock.simpleenergy.local"
    static let mockBaseURL = URL(string: "https://\(mockHost)")!

    private var loadingTask: Task<Void, Never>?

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.host == mockHost
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        let request = self.request

        loadingTask = Task { [weak self] in
            guard let self else { return }

            // Simulate realistic REST API latency so loading states remain observable.
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }

            guard let url = request.url else {
                self.client?.urlProtocol(self, didFailWithError: URLError(.badURL))
                return
            }

            let method = request.httpMethod?.uppercased() ?? "GET"
            let pathComponents = url.pathComponents.filter { $0 != "/" }

            do {
                let (statusCode, data): (Int, Data) = try await self.resolveResponse(
                    method: method,
                    pathComponents: pathComponents
                )

                guard !Task.isCancelled else { return }

                let headers = ["Content-Type": "application/json"]
                guard let response = HTTPURLResponse(
                    url: url,
                    statusCode: statusCode,
                    httpVersion: "HTTP/1.1",
                    headerFields: headers
                ) else {
                    self.client?.urlProtocol(self, didFailWithError: URLError(.cannotParseResponse))
                    return
                }

                self.client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
                self.client?.urlProtocol(self, didLoad: data)
                self.client?.urlProtocolDidFinishLoading(self)
            } catch {
                guard !Task.isCancelled else { return }
                self.client?.urlProtocol(self, didFailWithError: error)
            }
        }
    }

    override func stopLoading() {
        loadingTask?.cancel()
        loadingTask = nil
    }

    private func resolveResponse(method: String, pathComponents: [String]) async throws -> (Int, Data) {
        guard method == HTTPMethod.get.rawValue else {
            return (405, Data(#"{"error":"Method not allowed"}"#.utf8))
        }

        if pathComponents == ["vehicles"] {
            let data = try await MockVehicleStore.shared.allVehiclesData()
            return (200, data)
        } else if pathComponents.count == 2, pathComponents[0] == "vehicles" {
            guard let id = Int(pathComponents[1]),
                  let data = try await MockVehicleStore.shared.refreshedVehicleData(id: id) else {
                return (404, Data(#"{"error":"Vehicle not found"}"#.utf8))
            }
            return (200, data)
        } else {
            return (404, Data(#"{"error":"Endpoint not found"}"#.utf8))
        }
    }
}
