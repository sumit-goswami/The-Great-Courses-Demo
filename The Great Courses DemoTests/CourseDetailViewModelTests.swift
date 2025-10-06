//
//  CourseDetailViewModelTests.swift
//  The Great Courses DemoTests
//
//  Created by Sumit Gosai on 06/10/25.
//

import XCTest
@testable import The_Great_Courses_Demo

// MARK: - Mock Network Manager
class MockNetworkManager: NetworkManagerProtocol {
    var shouldReturnError = false
    var mockCourseDetail: CourseDetail?
    var fetchCourseDetailsCallCount = 0
    
    func fetchCourseDetails(completion: @escaping (Result<CourseDetail, Error>) -> Void) {
        fetchCourseDetailsCallCount += 1
        
        DispatchQueue.main.async {
            if self.shouldReturnError {
                let error = NSError(domain: "TestError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Mock error"])
                completion(.failure(error))
            } else if let mockDetail = self.mockCourseDetail {
                completion(.success(mockDetail))
            } else {
                let error = NSError(domain: "TestError", code: -2, userInfo: [NSLocalizedDescriptionKey: "No mock data"])
                completion(.failure(error))
            }
        }
    }
}

// MARK: - Mock Delegate
class MockCourseDetailDelegate: CourseDetailViewModelDelegate {
    var courseDetailDidLoadCalled = false
    var courseDetailDidFailToLoadCalled = false
    var loadingStateDidChangeCalled = false
    var errorMessage: String?
    var loadingStates: [Bool] = []
    
    func courseDetailDidLoad() {
        courseDetailDidLoadCalled = true
    }
    
    func courseDetailDidFailToLoad(with error: String) {
        courseDetailDidFailToLoadCalled = true
        errorMessage = error
    }
    
    func loadingStateDidChange(_ isLoading: Bool) {
        loadingStateDidChangeCalled = true
        loadingStates.append(isLoading)
    }
    
    func reset() {
        courseDetailDidLoadCalled = false
        courseDetailDidFailToLoadCalled = false
        loadingStateDidChangeCalled = false
        errorMessage = nil
        loadingStates = []
    }
}

// MARK: - Test Cases
final class CourseDetailViewModelTests: XCTestCase {
    
    var sut: CourseDetailViewModel!
    var mockDelegate: MockCourseDetailDelegate!
    var mockNetworkManager: MockNetworkManager!
    
    override func setUp() {
        super.setUp()
        sut = CourseDetailViewModel()
        mockDelegate = MockCourseDetailDelegate()
        mockNetworkManager = MockNetworkManager()
        sut.delegate = mockDelegate
    }
    
    override func tearDown() {
        sut = nil
        mockDelegate = nil
        mockNetworkManager = nil
        super.tearDown()
    }
    
    // MARK: - Initialization Tests
    
    func testViewModelInitialization() {
        // Given & When
        let viewModel = CourseDetailViewModel()
        
        // Then
        XCTAssertNil(viewModel.courseDetail, "CourseDetail should be nil on initialization")
        XCTAssertNil(viewModel.delegate, "Delegate should be nil on initialization")
    }
    
    func testDelegateAssignment() {
        // Given
        let viewModel = CourseDetailViewModel()
        let delegate = MockCourseDetailDelegate()
        
        // When
        viewModel.delegate = delegate
        
        // Then
        XCTAssertNotNil(viewModel.delegate, "Delegate should be set")
    }
    
    // MARK: - Load Course Details Success Tests
    
    func testLoadCourseDetailsSuccess() {
        // Given
        let mockLectures = [
            createMockLecture(number: 1, name: "Lecture 1"),
            createMockLecture(number: 2, name: "Lecture 2")
        ]
        let mockCourseDetail = CourseDetail(
            title: "Test Course",
            description: "Test Description",
            lectures: mockLectures,
            course_id: 123
        )
        mockNetworkManager.mockCourseDetail = mockCourseDetail
        
        let expectation = self.expectation(description: "Course details loaded")
        
        // When
        let testViewModel = CourseDetailViewModel(networkManager: mockNetworkManager)
        testViewModel.delegate = mockDelegate
        testViewModel.loadCourseDetails()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 1.0) { _ in
            XCTAssertTrue(self.mockDelegate.courseDetailDidLoadCalled, "Delegate should be notified of successful load")
            XCTAssertFalse(self.mockDelegate.courseDetailDidFailToLoadCalled, "Failure callback should not be called")
            XCTAssertNotNil(testViewModel.courseDetail, "CourseDetail should be set")
            XCTAssertEqual(testViewModel.courseDetail?.title, "Test Course")
            XCTAssertEqual(testViewModel.courseDetail?.description, "Test Description")
            XCTAssertEqual(testViewModel.courseDetail?.lectures.count, 2)
            XCTAssertEqual(testViewModel.courseDetail?.course_id, 123)
        }
    }
    
    func testLoadCourseDetailsUpdatesLoadingState() {
        // Given
        let mockCourseDetail = CourseDetail(
            title: "Test Course",
            description: "Test Description",
            lectures: [],
            course_id: 123
        )
        mockNetworkManager.mockCourseDetail = mockCourseDetail
        
        let expectation = self.expectation(description: "Loading state updated")
        
        // When
        let testViewModel = CourseDetailViewModel(networkManager: mockNetworkManager)
        testViewModel.delegate = mockDelegate
        testViewModel.loadCourseDetails()
        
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
    
    // MARK: - Load Course Details Failure Tests
    
    func testLoadCourseDetailsFailure() {
        // Given
        mockNetworkManager.shouldReturnError = true
        
        let expectation = self.expectation(description: "Course details failed to load")
        
        // When
        let testViewModel = CourseDetailViewModel(networkManager: mockNetworkManager)
        testViewModel.delegate = mockDelegate
        testViewModel.loadCourseDetails()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 1.0) { _ in
            XCTAssertTrue(self.mockDelegate.courseDetailDidFailToLoadCalled, "Delegate should be notified of failure")
            XCTAssertFalse(self.mockDelegate.courseDetailDidLoadCalled, "Success callback should not be called")
            XCTAssertNotNil(self.mockDelegate.errorMessage, "Error message should be set")
            XCTAssertEqual(self.mockDelegate.errorMessage, "Mock error")
            XCTAssertNil(testViewModel.courseDetail, "CourseDetail should remain nil on failure")
        }
    }
    
    func testLoadCourseDetailsFailureUpdatesLoadingState() {
        // Given
        mockNetworkManager.shouldReturnError = true
        
        let expectation = self.expectation(description: "Loading state updated on failure")
        
        // When
        let testViewModel = CourseDetailViewModel(networkManager: mockNetworkManager)
        testViewModel.delegate = mockDelegate
        testViewModel.loadCourseDetails()
        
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
    
    // MARK: - Multiple Load Tests
    
    func testMultipleLoadCalls() {
        // Given
        let mockCourseDetail = CourseDetail(
            title: "Test Course",
            description: "Test Description",
            lectures: [],
            course_id: 123
        )
        mockNetworkManager.mockCourseDetail = mockCourseDetail
        
        let expectation = self.expectation(description: "Multiple loads completed")
        
        // When
        let testViewModel = CourseDetailViewModel(networkManager: mockNetworkManager)
        testViewModel.delegate = mockDelegate
        testViewModel.loadCourseDetails()
        testViewModel.loadCourseDetails()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            expectation.fulfill()
        }
        
        // Then
        waitForExpectations(timeout: 1.0) { _ in
            XCTAssertEqual(self.mockNetworkManager.fetchCourseDetailsCallCount, 2, "Network call should be made twice")
        }
    }
    
    // MARK: - Weak Delegate Reference Test
    
    func testWeakDelegateReference() {
        // Given
        var delegate: MockCourseDetailDelegate? = MockCourseDetailDelegate()
        let viewModel = CourseDetailViewModel()
        viewModel.delegate = delegate
        
        // When
        delegate = nil
        
        // Then
        XCTAssertNil(viewModel.delegate, "Delegate should be nil after being deallocated")
    }
    
    // MARK: - Course Detail Data Persistence Test
    
    func testCourseDetailPersistsAcrossMultipleLoads() {
        // Given
        let firstCourseDetail = CourseDetail(
            title: "First Course",
            description: "First Description",
            lectures: [],
            course_id: 1
        )
        let secondCourseDetail = CourseDetail(
            title: "Second Course",
            description: "Second Description",
            lectures: [],
            course_id: 2
        )
        
        mockNetworkManager.mockCourseDetail = firstCourseDetail
        
        let firstExpectation = self.expectation(description: "First load completed")
        
        // When - First load
        let testViewModel = CourseDetailViewModel(networkManager: mockNetworkManager)
        testViewModel.delegate = mockDelegate
        testViewModel.loadCourseDetails()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            firstExpectation.fulfill()
        }
        
        waitForExpectations(timeout: 1.0) { _ in
            XCTAssertEqual(testViewModel.courseDetail?.course_id, 1, "First course should be loaded")
            
            // Update mock data
            self.mockNetworkManager.mockCourseDetail = secondCourseDetail
            self.mockDelegate.reset()
            
            let secondExpectation = self.expectation(description: "Second load completed")
            
            // When - Second load
            testViewModel.loadCourseDetails()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                secondExpectation.fulfill()
            }
            
            self.wait(for: [secondExpectation], timeout: 1.0)
            
            // Then
            XCTAssertEqual(testViewModel.courseDetail?.course_id, 2, "Second course should replace first course")
        }
    }
    
    // MARK: - Helper Methods
    
    private func createMockLecture(number: Int, name: String) -> Lecture {
        return Lecture(
            lectureNumber: number,
            lectureSku: "\(1000 + number)",
            lectureMagentoId: 2000 + number,
            lectureName: name,
            lectureDescription: "Description for \(name)",
            lectureImageFilename: "image\(number).jpg",
            lectureVideoFilename: "video\(number).mp4",
            lectureSoundtrackFilename: "soundtrack\(number).mp3",
            lectureVideoDownloadFilename: "download\(number).mp4",
            lectureBifFilename: "bif\(number).bif",
            timeInMinutes: "30",
            timeInSeconds: "1800",
            contentClassification: "Course",
            contentRestriction: "All",
            contentBrand: "The Great Courses",
            contentBrandImage: "brand.png",
            contentPartner: "",
            contentPartnerImage: "",
            lecturePosterImage: "poster\(number).jpg",
            lectureAllowFreeStreaming: true,
            lectureLimitedAccess: 0,
            lectureCompletePercentage: 0.0,
            lecturePoints: 10
        )
    }
}

