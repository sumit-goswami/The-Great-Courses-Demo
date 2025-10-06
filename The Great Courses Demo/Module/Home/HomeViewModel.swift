//
//  HomeViewModel.swift
//  The Great Courses Demo
//
//  Created by Sumit Gosai on 06/10/25.
//

import Foundation

protocol HomeViewModelDelegate: AnyObject {
    func coursesDidLoad()
    func coursesDidFailToLoad(with error: String)
    func loadingStateDidChange(_ isLoading: Bool)
}

protocol HomeNetworkManagerProtocol {
    func fetchHomeItems(completion: @escaping (Result<CourseResponse, Error>) -> Void)
}

protocol CoreDataManagerProtocol {
    func saveCourses(_ courses: [CourseItem])
    func fetchSavedCourses() -> [CourseItem]
}

extension NetworkManager: HomeNetworkManagerProtocol {}
extension CoreDataManager: CoreDataManagerProtocol {}

final class HomeViewModel {
    
    weak var delegate: HomeViewModelDelegate?
    private let networkManager: HomeNetworkManagerProtocol
    private let coreDataManager: CoreDataManagerProtocol
    
    private(set) var courses: [CourseItem] = []
    
    init(networkManager: HomeNetworkManagerProtocol = NetworkManager.shared,
         coreDataManager: CoreDataManagerProtocol = CoreDataManager.shared) {
        self.networkManager = networkManager
        self.coreDataManager = coreDataManager
    }
    
    func loadCourses() {
        // First try to load from CoreData
        let savedCourses = coreDataManager.fetchSavedCourses()
        if !savedCourses.isEmpty {
            courses = savedCourses
            delegate?.coursesDidLoad()
            return
        }
        
        // If no saved courses, fetch from network
        fetchCoursesFromNetwork()
    }
    
    func refreshCourses() {
        fetchCoursesFromNetwork()
    }
    
    private func fetchCoursesFromNetwork() {
        delegate?.loadingStateDidChange(true)
        
        networkManager.fetchHomeItems { [weak self] result in
            self?.delegate?.loadingStateDidChange(false)
            
            switch result {
            case .success(let response):
                self?.courses = response.products
                self?.coreDataManager.saveCourses(response.products)
                self?.delegate?.coursesDidLoad()
            case .failure(let error):
                self?.delegate?.coursesDidFailToLoad(with: error.localizedDescription)
            }
        }
    }
}
