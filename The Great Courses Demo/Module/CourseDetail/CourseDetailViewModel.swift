//
//  CourseDetailViewModel.swift
//  The Great Courses Demo
//
//  Created by Sumit Gosai on 06/10/25.
//

import Foundation

protocol CourseDetailViewModelDelegate: AnyObject {
    func courseDetailDidLoad()
    func courseDetailDidFailToLoad(with error: String)
    func loadingStateDidChange(_ isLoading: Bool)
}

protocol NetworkManagerProtocol {
    func fetchCourseDetails(completion: @escaping (Result<CourseDetail, Error>) -> Void)
}

extension NetworkManager: NetworkManagerProtocol {}

final class CourseDetailViewModel {
    
    weak var delegate: CourseDetailViewModelDelegate?
    private let networkManager: NetworkManagerProtocol
    
    private(set) var courseDetail: CourseDetail?
    
    init(networkManager: NetworkManagerProtocol = NetworkManager.shared) {
        self.networkManager = networkManager
    }
    
    func loadCourseDetails() {
        delegate?.loadingStateDidChange(true)
        
        networkManager.fetchCourseDetails { [weak self] result in
            self?.delegate?.loadingStateDidChange(false)
            
            switch result {
            case .success(let detail):
                self?.courseDetail = detail
                self?.delegate?.courseDetailDidLoad()
            case .failure(let error):
                self?.delegate?.courseDetailDidFailToLoad(with: error.localizedDescription)
            }
        }
    }
}

