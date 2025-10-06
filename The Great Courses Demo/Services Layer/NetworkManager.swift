//
//  NetworkManager.swift
//  The Great Courses Demo
//
//  Created by Sumit Gosai on 06/10/25.
//

import Foundation

class NetworkManager {
    
    let noDataError = NSError(domain: "NetworkService", code: -1, userInfo: [NSLocalizedDescriptionKey: "No Data"])
    
    static let shared = NetworkManager()
    private init() {}
    
    func fetchHomeItems(completion: @escaping (Result<CourseResponse, Error>) -> Void) {
        guard let url = URL(string: "https://tgc-stg-m2-apps.s3.amazonaws.com/ioschallenge/homeitems/index.json") else {
            completion(.failure(URLError(.badURL)))
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(self.noDataError))
                return
            }
            
            do {
                let courseResponse = try JSONDecoder().decode(CourseResponse.self, from: data)
                DispatchQueue.main.async {
                    completion(.success(courseResponse))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }.resume()
    }
    
    func fetchCourseDetails(completion: @escaping (Result<CourseDetail, Error>) -> Void) {
        guard let url = URL(string: "https://tgc-stg-m2-apps.s3.amazonaws.com/ioschallenge/details/index.json") else {
            completion(.failure(URLError(.badURL)))
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(self.noDataError))
                return
            }
            
            do {
                let courseDetail = try JSONDecoder().decode(CourseDetail.self, from: data)
                DispatchQueue.main.async {
                    completion(.success(courseDetail))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }.resume()
    }
}
