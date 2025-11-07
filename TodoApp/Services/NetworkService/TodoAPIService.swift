//
//  TodoAPIService.swift
//  TodoApp
//
//  Created by Ruben Nahatakyan on 08.11.25.
//

import Foundation

// MARK: - URLSession Protocol
protocol URLSessionProtocol {
    func dataTask(with url: URL, completionHandler: @escaping (Data?, URLResponse?, Error?) -> Void) -> URLSessionDataTaskProtocol
}

protocol URLSessionDataTaskProtocol {
    func resume()
}

extension URLSession: URLSessionProtocol {
    func dataTask(with url: URL, completionHandler: @escaping (Data?, URLResponse?, Error?) -> Void) -> URLSessionDataTaskProtocol {
        return dataTask(with: url, completionHandler: completionHandler) as URLSessionDataTask
    }
}

extension URLSessionDataTask: URLSessionDataTaskProtocol {}

final class NetworkService {
    // MARK: - Properties
    private let session: URLSessionProtocol
    private let baseURL: String

    // MARK: - Initialization
    init(session: URLSessionProtocol = URLSession.shared, baseURL: String = "https://dummyjson.com") {
        self.session = session
        self.baseURL = baseURL
    }

    // MARK: - Private Methods
    private func performRequest<T: Decodable>(
        endpoint: String,
        completion: @escaping (Result<T, Error>) -> Void
    ) {
        guard
            let url = URL(string: "\(baseURL)\(endpoint)")
        else {
            completion(.failure(AppError.networkError("Неверный URL")))
            return
        }

        let task = session.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(AppError.networkError(error.localizedDescription)))
                return
            }

            guard
                let httpResponse = response as? HTTPURLResponse
            else {
                completion(.failure(AppError.networkError("Неверный ответ сервера")))
                return
            }

            guard
                (200 ... 299).contains(httpResponse.statusCode)
            else {
                completion(.failure(AppError.networkError("HTTP статус: \(httpResponse.statusCode)")))
                return
            }

            guard
                let data
            else {
                completion(.failure(AppError.networkError("Нет данных")))
                return
            }

            do {
                let decoder = JSONDecoder()
                let result = try decoder.decode(T.self, from: data)
                completion(.success(result))
            } catch {
                completion(.failure(AppError.decodingError(error.localizedDescription)))
            }
        }

        task.resume()
    }
}

// MARK: - NetworkServiceProtocol
extension NetworkService: NetworkServiceProtocol {
    func fetchTodos(completion: @escaping (Result<[TodoEntity], Error>) -> Void) {
        performRequest(endpoint: "/todos") { (result: Result<TodoResponse, Error>) in
            switch result {
            case .success(let response):
                completion(.success(response.todos))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
