//
//  NetworkServiceTests.swift
//  TodoAppTests
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

@testable import TodoApp
import XCTest

class MockURLSession: URLSessionProtocol, @unchecked Sendable {
    var data: Data?
    var response: URLResponse?
    var error: Error?

    func dataTask(with url: URL, completionHandler: @escaping (Data?, URLResponse?, Error?) -> Void) -> URLSessionDataTaskProtocol {
        return MockURLSessionDataTask {
            completionHandler(self.data, self.response, self.error)
        }
    }
}

class MockURLSessionDataTask: URLSessionDataTaskProtocol {
    private let closure: () -> Void

    init(closure: @escaping () -> Void) {
        self.closure = closure
    }

    func resume() {
        closure()
    }
}

// MARK: - NetworkServiceTests
final class NetworkServiceTests: XCTestCase {
    var networkService: NetworkService!
    var mockSession: MockURLSession!

    override func setUp() {
        super.setUp()
        mockSession = MockURLSession()
        networkService = NetworkService(session: mockSession)
    }

    override func tearDown() {
        networkService = nil
        mockSession = nil
        super.tearDown()
    }

    // MARK: - Tests
    func testFetchTodos_Success_ReturnsTodos() {
        let json = """
        {
            "todos": [
                {"id": 1, "todo": "Test Task", "completed": false, "userId": 1}
            ],
            "total": 1,
            "skip": 0,
            "limit": 30
        }
        """

        mockSession.data = json.data(using: .utf8)
        mockSession.response = HTTPURLResponse(
            url: URL(string: "https://dummyjson.com/todos")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )

        let expectation = XCTestExpectation(description: "Fetch todos")

        networkService.fetchTodos { result in
            switch result {
            case .success(let todos):
                XCTAssertEqual(todos.count, 1, "Should return 1 todo")
                XCTAssertEqual(todos.first?.id, 1, "Todo ID should be 1")
                XCTAssertEqual(todos.first?.todo, "Test Task", "Todo title should match")
                expectation.fulfill()
            case .failure(let error):
                XCTFail("Expected success but got error: \(error)")
            }
        }

        wait(for: [expectation], timeout: 5.0)
    }

    func testFetchTodos_NetworkError_ReturnsError() {
        mockSession.error = NSError(domain: "TestError", code: -1, userInfo: nil)

        let expectation = XCTestExpectation(description: "Fetch todos with error")

        networkService.fetchTodos { result in
            // Then
            switch result {
            case .success:
                XCTFail("Expected error but got success")
            case .failure(let error):
                XCTAssertNotNil(error, "Error should not be nil")
                expectation.fulfill()
            }
        }

        wait(for: [expectation], timeout: 5.0)
    }

    func testFetchTodos_InvalidStatusCode_ReturnsError() {
        let json = """
        {
            "todos": [],
            "total": 0,
            "skip": 0,
            "limit": 30
        }
        """

        mockSession.data = json.data(using: .utf8)
        mockSession.response = HTTPURLResponse(
            url: URL(string: "https://dummyjson.com/todos")!,
            statusCode: 404,
            httpVersion: nil,
            headerFields: nil
        )

        let expectation = XCTestExpectation(description: "Fetch todos with invalid status")

        networkService.fetchTodos { result in
            switch result {
            case .success:
                XCTFail("Expected error but got success")
            case .failure(let error):
                XCTAssertNotNil(error, "Error should not be nil")
                expectation.fulfill()
            }
        }

        wait(for: [expectation], timeout: 5.0)
    }

    func testFetchTodos_InvalidJSON_ReturnsError() {
        let invalidJSON = "Invalid JSON"

        mockSession.data = invalidJSON.data(using: .utf8)
        mockSession.response = HTTPURLResponse(
            url: URL(string: "https://dummyjson.com/todos")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )

        let expectation = XCTestExpectation(description: "Fetch todos with invalid JSON")

        networkService.fetchTodos { result in
            switch result {
            case .success:
                XCTFail("Expected error but got success")
            case .failure(let error):
                if case AppError.decodingError = error {
                    XCTAssertTrue(true, "Should return decoding error")
                } else {
                    XCTFail("Expected decoding error")
                }
                expectation.fulfill()
            }
        }

        wait(for: [expectation], timeout: 5.0)
    }
}
