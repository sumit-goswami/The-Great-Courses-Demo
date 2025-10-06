//
//  HomeViewModelTests.swift
//  The Great Courses DemoTests
//
//  Created by Sumit Gosai on 06/10/25.
//

import XCTest
@testable import The_Great_Courses_Demo

// MARK: - Mock Network Manager
class MockHomeNetworkManager: HomeNetworkManagerProtocol {
    var shouldReturnError = false
    var mockCourseResponse: CourseResponse?
    var fetchHomeItemsCallCount = 0
    
    func fetchHomeItems(completion: @escaping (Result<CourseResponse, Error>) -> Void) {
        fetchHomeItemsCallCount += 1
        
        DispatchQueue.main.async {
            if self.shouldReturnError {
                let error = NSError(domain: "TestError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Mock network error"])
                completion(.failure(error))
            } else if let mockResponse = self.mockCourseResponse {
                completion(.success(mockResponse))
            } else {
                let error = NSError(domain: "TestError", code: -2, userInfo: [NSLocalizedDescriptionKey: "No mock data"])
                completion(.failure(error))
            }
        }
    }
}

// MARK: - Mock CoreData Manager
class MockCoreDataManager: CoreDataManagerProtocol {
    var savedCourses: [CourseItem] = []
    var fetchedCourses: [CourseItem] = []
    var saveCoursesCallCount = 0
    var fetchSavedCoursesCallCount = 0
    
    func saveCourses(_ courses: [CourseItem]) {
        saveCoursesCallCount += 1
        savedCourses = courses
    }
    
    func fetchSavedCourses() -> [CourseItem] {
        fetchSavedCoursesCallCount += 1
        return fetchedCourses
    }
    
    func reset() {
        savedCourses = []
        fetchedCourses = []
        saveCoursesCallCount = 0
        fetchSavedCoursesCallCount = 0
    }
}

// MARK: - Mock Delegate
class MockHomeDelegate: HomeViewModelDelegate {
    var coursesDidLoadCalled = false
    var coursesDidFailToLoadCalled = false
    var loadingStateDidChangeCalled = false
    var errorMessage: String?
    var loadingStates: [Bool] = []
    
    func coursesDidLoad() {
        coursesDidLoadCalled = true
    }
    
    func coursesDidFailToLoad(with error: String) {
        coursesDidFailToLoadCalled = true
        errorMessage = error
    }
    
    func loadingStateDidChange(_ isLoading: Bool) {
        loadingStateDidChangeCalled = true
        loadingStates.append(isLoading)
    }
    
    func reset() {
        coursesDidLoadCalled = false
        coursesDidFailToLoadCalled = false
        loadingStateDidChangeCalled = false
        errorMessage = nil
        loadingStates = []
    }
}

// MARK: - Test Cases
final class HomeViewModelTests: XCTestCase {
    
    var sut: HomeViewModel!
    var mockDelegate: MockHomeDelegate!
    var mockNetworkManager: MockHomeNetworkManager!
    var mockCoreDataManager: MockCoreDataManager!
    
    override func setUp() {
        super.setUp()
        mockDelegate = MockHomeDelegate()
        mockNetworkManager = MockHomeNetworkManager()
        mockCoreDataManager = MockCoreDataManager()
        sut = HomeViewModel(networkManager: mockNetworkManager, coreDataManager: mockCoreDataManager)
        sut.delegate = mockDelegate
    }
    
    override func tearDown() {
        sut = nil
        mockDelegate = nil
        mockNetworkManager = nil
        mockCoreDataManager = nil
        super.tearDown()
    }
    
    // MARK: - Initialization Tests
    
    func testViewModelInitialization() {
        // Given & When
        let viewModel = HomeViewModel()
        
        // Then
        XCTAssertTrue(viewModel.courses.isEmpty, "Courses should be empty on initialization")
        XCTAssertNil(viewModel.delegate, "Delegate should be nil on initialization")
    }
    
    func testDelegateAssignment() {
        // Given
        let viewModel = HomeViewModel()
        let delegate = MockHomeDelegate()
        
        // When
        viewModel.delegate = delegate
        
        // Then
        XCTAssertNotNil(viewModel.delegate, "Delegate should be set")
    }
    
    // MARK: - Load Courses from Cache Tests
    
    func testLoadCoursesFromCacheSuccess() {
        // Given
        let cachedCourses = createMockCourses(count: 3)
        mockCoreDataManager.fetchedCourses = cachedCourses
        
        // When
        sut.loadCourses()
        
        // Then
        XCTAssertEqual(mockCoreDataManager.fetchSavedCoursesCallCount, 1, "Should attempt to fetch from cache")
        XCTAssertEqual(mockNetworkManager.fetchHomeItemsCallCount, 0, "Should not call network when cache has data")
        XCTAssertTrue(mockDelegate.coursesDidLoadCalled, "Should notify delegate of successful load")
        XCTAssertFalse(mockDelegate.coursesDidFailToLoadCalled, "Should not call failure callback")
        XCTAssertEqual(sut.courses.count, 3, "Should have 3 courses")
        XCTAssertFalse(mockDelegate.loadingStateDidChangeCalled, "Should not show loading state when loading from cache")
    }
    
    func testLoadCoursesFromCacheEmpty() {
        // Given
        mockCoreDataManager.fetchedCourses = []
        let mockCourses = createMockCourses(count: 2)
        mockNetworkManager.mockCourseResponse = CourseResponse(products: mockCourses)
        
        let expectation = self.expectation(description: "Network fetch completed")
        
        // When
        sut.loadCourses()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 1.0) { _ in
            XCTAssertEqual(self.mockCoreDataManager.fetchSavedCoursesCallCount, 1, "Should attempt to fetch from cache")
            XCTAssertEqual(self.mockNetworkManager.fetchHomeItemsCallCount, 1, "Should call network when cache is empty")
            XCTAssertTrue(self.mockDelegate.coursesDidLoadCalled, "Should notify delegate of successful load")
        }
    }
    
    // MARK: - Load Courses from Network Tests
    
    func testLoadCoursesFromNetworkSuccess() {
        // Given
        mockCoreDataManager.fetchedCourses = [] // Empty cache
        let mockCourses = createMockCourses(count: 5)
        mockNetworkManager.mockCourseResponse = CourseResponse(products: mockCourses)
        
        let expectation = self.expectation(description: "Courses loaded from network")
        
        // When
        sut.loadCourses()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 1.0) { _ in
            XCTAssertTrue(self.mockDelegate.coursesDidLoadCalled, "Delegate should be notified of successful load")
            XCTAssertFalse(self.mockDelegate.coursesDidFailToLoadCalled, "Failure callback should not be called")
            XCTAssertEqual(self.sut.courses.count, 5, "Should have 5 courses")
        }
    }
    
    func testLoadCoursesFromNetworkUpdatesLoadingState() {
        // Given
        mockCoreDataManager.fetchedCourses = []
        let mockCourses = createMockCourses(count: 2)
        mockNetworkManager.mockCourseResponse = CourseResponse(products: mockCourses)
        
        let expectation = self.expectation(description: "Loading state updated")
        
        // When
        sut.loadCourses()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 1.0) { _ in
            XCTAssertTrue(self.mockDelegate.loadingStateDidChangeCalled, "Loading state should change")
            XCTAssertEqual(self.mockDelegate.loadingStates.count, 2, "Loading state should be called twice")
            XCTAssertTrue(self.mockDelegate.loadingStates.first ?? false, "First loading state should be true")
            XCTAssertFalse(self.mockDelegate.loadingStates.last ?? true, "Last loading state should be false")
        }
    }
    
    func testLoadCoursesVerifiesCourseProperties() {
        // Given
        mockCoreDataManager.fetchedCourses = []
        let course = CourseItem(
            productId: 123,
            productName: "Test Course",
            productShortDescription: "Test Description",
            courseId: 456
        )
        mockNetworkManager.mockCourseResponse = CourseResponse(products: [course])
        
        let expectation = self.expectation(description: "Course properties verified")
        
        // When
        sut.loadCourses()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 1.0) { _ in
            XCTAssertEqual(self.sut.courses.count, 1)
            let loadedCourse = self.sut.courses.first
            XCTAssertEqual(loadedCourse?.productId, 123)
            XCTAssertEqual(loadedCourse?.productName, "Test Course")
            XCTAssertEqual(loadedCourse?.productShortDescription, "Test Description")
            XCTAssertEqual(loadedCourse?.courseId, 456)
        }
    }
    
    // MARK: - Load Courses Failure Tests
    
    func testLoadCoursesFromNetworkFailure() {
        // Given
        mockCoreDataManager.fetchedCourses = []
        mockNetworkManager.shouldReturnError = true
        
        let expectation = self.expectation(description: "Courses failed to load")
        
        // When
        sut.loadCourses()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 1.0) { _ in
            XCTAssertTrue(self.mockDelegate.coursesDidFailToLoadCalled, "Delegate should be notified of failure")
            XCTAssertFalse(self.mockDelegate.coursesDidLoadCalled, "Success callback should not be called")
            XCTAssertNotNil(self.mockDelegate.errorMessage, "Error message should be set")
            XCTAssertEqual(self.mockDelegate.errorMessage, "Mock network error")
            XCTAssertTrue(self.sut.courses.isEmpty, "Courses should remain empty on failure")
            XCTAssertEqual(self.mockCoreDataManager.saveCoursesCallCount, 0, "Should not save to cache on failure")
        }
    }
    
    func testLoadCoursesFailureUpdatesLoadingState() {
        // Given
        mockCoreDataManager.fetchedCourses = []
        mockNetworkManager.shouldReturnError = true
        
        let expectation = self.expectation(description: "Loading state updated on failure")
        
        // When
        sut.loadCourses()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 1.0) { _ in
            XCTAssertTrue(self.mockDelegate.loadingStateDidChangeCalled, "Loading state should change")
            XCTAssertEqual(self.mockDelegate.loadingStates.count, 2, "Loading state should be called twice")
            XCTAssertTrue(self.mockDelegate.loadingStates.first ?? false, "First loading state should be true")
            XCTAssertFalse(self.mockDelegate.loadingStates.last ?? true, "Last loading state should be false")
        }
    }
    
    // MARK: - Refresh Courses Tests
    
    func testRefreshCoursesIgnoresCache() {
        // Given
        let cachedCourses = createMockCourses(count: 2)
        mockCoreDataManager.fetchedCourses = cachedCourses
        
        let newCourses = createMockCourses(count: 4, startId: 100)
        mockNetworkManager.mockCourseResponse = CourseResponse(products: newCourses)
        
        let expectation = self.expectation(description: "Courses refreshed")
        
        // When
        sut.refreshCourses()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 1.0) { _ in
            XCTAssertEqual(self.mockCoreDataManager.fetchSavedCoursesCallCount, 0, "Should not fetch from cache on refresh")
            XCTAssertEqual(self.mockNetworkManager.fetchHomeItemsCallCount, 1, "Should call network on refresh")
            XCTAssertEqual(self.sut.courses.count, 4, "Should have refreshed courses")
        }
    }
    
    func testRefreshCoursesUpdatesCache() {
        // Given
        let newCourses = createMockCourses(count: 3)
        mockNetworkManager.mockCourseResponse = CourseResponse(products: newCourses)
        
        let expectation = self.expectation(description: "Cache updated after refresh")
        
        // When
        sut.refreshCourses()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 1.0) { _ in
            XCTAssertEqual(self.mockCoreDataManager.saveCoursesCallCount, 1, "Should save to cache after refresh")
        }
    }
    
    // MARK: - Multiple Operations Tests
    
    func testMultipleLoadCalls() {
        // Given
        let cachedCourses = createMockCourses(count: 2)
        mockCoreDataManager.fetchedCourses = cachedCourses
        
        // When
        sut.loadCourses()
        mockDelegate.reset()
        sut.loadCourses()
        
        // Then
        XCTAssertEqual(mockCoreDataManager.fetchSavedCoursesCallCount, 2, "Should fetch from cache each time")
        XCTAssertEqual(mockNetworkManager.fetchHomeItemsCallCount, 0, "Should not call network when cache has data")
    }
    
    func testLoadThenRefresh() {
        // Given
        let cachedCourses = createMockCourses(count: 2)
        mockCoreDataManager.fetchedCourses = cachedCourses
        
        let newCourses = createMockCourses(count: 5, startId: 200)
        mockNetworkManager.mockCourseResponse = CourseResponse(products: newCourses)
        
        let expectation = self.expectation(description: "Load then refresh completed")
        
        // When
        sut.loadCourses() // Load from cache
        XCTAssertEqual(sut.courses.count, 2, "Should load from cache first")
        
        mockDelegate.reset()
        sut.refreshCourses() // Refresh from network
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 1.0) { _ in
            XCTAssertEqual(self.sut.courses.count, 5, "Should have refreshed courses")
        }
    }
    
    func testMultipleRefreshCalls() {
        // Given
        let courses1 = createMockCourses(count: 2)
        let courses2 = createMockCourses(count: 3, startId: 100)
        
        mockNetworkManager.mockCourseResponse = CourseResponse(products: courses1)
        
        let expectation1 = self.expectation(description: "First refresh completed")
        
        // When - First refresh
        sut.refreshCourses()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation1.fulfill()
        }
        
        waitForExpectations(timeout: 1.0) { _ in
            XCTAssertEqual(self.sut.courses.count, 2)
            
            // Update mock data
            self.mockNetworkManager.mockCourseResponse = CourseResponse(products: courses2)
            self.mockDelegate.reset()
            
            let expectation2 = self.expectation(description: "Second refresh completed")
            
            // When - Second refresh
            self.sut.refreshCourses()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                expectation2.fulfill()
            }
            
            self.wait(for: [expectation2], timeout: 1.0)
            
            // Then
            XCTAssertEqual(self.sut.courses.count, 3, "Should have updated courses")
            XCTAssertEqual(self.mockNetworkManager.fetchHomeItemsCallCount, 2, "Should have called network twice")
        }
    }
    
    // MARK: - Empty Data Tests
    
    func testLoadCoursesWithEmptyNetworkResponse() {
        // Given
        mockCoreDataManager.fetchedCourses = []
        mockNetworkManager.mockCourseResponse = CourseResponse(products: [])
        
        let expectation = self.expectation(description: "Empty response handled")
        
        // When
        sut.loadCourses()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 1.0) { _ in
            XCTAssertTrue(self.mockDelegate.coursesDidLoadCalled, "Should still call success callback")
            XCTAssertTrue(self.sut.courses.isEmpty, "Courses should be empty")
            XCTAssertEqual(self.mockCoreDataManager.saveCoursesCallCount, 1, "Should still save (empty array) to cache")
        }
    }
    
    // MARK: - Memory Management Tests
    
    func testWeakDelegateReference() {
        // Given
        var delegate: MockHomeDelegate? = MockHomeDelegate()
        let viewModel = HomeViewModel()
        viewModel.delegate = delegate
        
        // When
        delegate = nil
        
        // Then
        XCTAssertNil(viewModel.delegate, "Delegate should be nil after being deallocated")
    }
    
    // MARK: - Cache Interaction Tests
    
    func testCacheIsCheckedBeforeNetwork() {
        // Given
        let cachedCourses = createMockCourses(count: 3)
        mockCoreDataManager.fetchedCourses = cachedCourses
        
        // When
        sut.loadCourses()
        
        // Then
        XCTAssertEqual(mockCoreDataManager.fetchSavedCoursesCallCount, 1, "Should check cache first")
        XCTAssertEqual(mockNetworkManager.fetchHomeItemsCallCount, 0, "Should not call network if cache has data")
    }
    
    func testNetworkDataIsSavedToCache() {
        // Given
        mockCoreDataManager.fetchedCourses = []
        let networkCourses = createMockCourses(count: 4)
        mockNetworkManager.mockCourseResponse = CourseResponse(products: networkCourses)
        
        let expectation = self.expectation(description: "Network data saved")
        
        // When
        sut.loadCourses()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 1.0) { _ in
            XCTAssertEqual(self.mockCoreDataManager.saveCoursesCallCount, 1, "Should save to cache")
        }
    }
    
    // MARK: - Helper Methods
    
    private func createMockCourses(count: Int, startId: Int = 1) -> [CourseItem] {
        return (0..<count).map { index in
            CourseItem(
                productId: startId + index,
                productName: "Course \(startId + index)",
                productShortDescription: "Description for course \(startId + index)",
                courseId: (startId + index) * 10
            )
        }
    }
}

