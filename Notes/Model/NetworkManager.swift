//
//  Network.swift
//  Notes
//
//  Created by Anton Loginov on 31.03.2026.
//

import os
import UIKit

protocol NetworkManagerProtocol {
    func getTopHeadlines(completion: @escaping (Result<Todos, ModelError>) -> Void)
}

class NetworkManager : NetworkManagerProtocol {
    private let url = "https://dummyjson.com"
    private let path = "/todos"
    
    func getTopHeadlines(completion: @escaping (Result<Todos, ModelError>) -> Void) {
                
        let urlComponents = URLComponents(string: "\(url)\(path)")
        
        guard let url = urlComponents?.url else {
            Logger().error("Can't create URL")
            completion(.failure(.failingDownloadingNote))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        URLSession.shared.dataTask(with: request) { (data, _, _) in
            
            guard let data = data else {
                Logger().error("Can't get data")
                completion(.failure(.failingDownloadingNote))
                return
            }
            
            DispatchQueue.main.async {
                
                guard let todos = try? JSONDecoder().decode(Todos.self, from: data) else {
                    Logger().error("Can't decode data")
                    completion(.failure(.failingDownloadingNote))
                    return
                }
                
                completion(.success(todos))
            }
        }.resume()
        
    }
}
