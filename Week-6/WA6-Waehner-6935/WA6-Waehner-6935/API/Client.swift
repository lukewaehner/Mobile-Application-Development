//
//  Client.swift
//  WA6-Waehner-6935
//
//  Created by Luke Waehner on 10/20/25.
//

import Alamofire
import Foundation

// Errors to handle
enum APIError: Error {
    case invalidURL
    case httpStatus(Int, String)
}

// Pull APIConfig information
struct API {
    static let base = APIConfigs.baseURL
}

/// Sends a request to an API server, handles status codes, throws appropriate erros
/// - Parameters:
///   - path: the endpoint to connect to
///   - method: what method is being used
///   - params: paramaters to be sent along
///   - encoding: encoding type
/// - Throws: An APIError
/// - Returns: The body of a successful request
func request(
    _ path: String,
    method: HTTPMethod = .get,
    params: Parameters? = nil,
    encoding: ParameterEncoding = URLEncoding.default,
) async throws -> String {
    // unpack combined URL, else something fell through
    guard let url = URL(string: API.base + path) else {
        throw APIError.invalidURL
    }

    // Await the return of the response from Alamo
    // Pass along necessary data
    let response = await AF.request(
        url,
        method: method,
        parameters: params,
        encoding: encoding
    )
    .serializingString()
    .response

    // Grab the status code from the response
    let status = response.response?.statusCode ?? -1
    // Match the result from Result<Value, AFError>
    switch response.result {
    case .success(let body):
        // case match sucess
        if (200...299).contains(status) { return body }
        throw APIError.httpStatus(status, "")

    case .failure(let err):
        // failture
        throw err
    }
}
