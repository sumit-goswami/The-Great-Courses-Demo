//
//  LoginViewModelTests.swift
//  The Great Courses DemoTests
//
//  Created by Sumit Gosai on 06/10/25.
//

import XCTest
@testable import The_Great_Courses_Demo

// MARK: - Mock Encryption Manager
class MockEncryptionManager: EncryptionManagerProtocol {
    var shouldFailEncryption = false
    var shouldFailDecryption = false
    var encryptionCallCount = 0
    var decryptionCallCount = 0
    
    // Simple mock encryption (just add prefix)
    func encrypt(_ data: String) -> String? {
        encryptionCallCount += 1
        guard !shouldFailEncryption else { return nil }
        return "encrypted_\(data)"
    }
    
    // Simple mock decryption (remove prefix)
    func decrypt(_ encryptedString: String) -> String? {
        decryptionCallCount += 1
        guard !shouldFailDecryption else { return nil }
        return encryptedString.replacingOccurrences(of: "encrypted_", with: "")
    }
    
    func reset() {
        shouldFailEncryption = false
        shouldFailDecryption = false
        encryptionCallCount = 0
        decryptionCallCount = 0
    }
}

// MARK: - Mock UserDefaults
class MockUserDefaults: UserDefaultsProtocol {
    private var storage: [String: Any] = [:]
    var setCallCount = 0
    var boolCallCount = 0
    var stringCallCount = 0
    
    func set(_ value: Any?, forKey defaultName: String) {
        setCallCount += 1
        storage[defaultName] = value
    }
    
    func bool(forKey defaultName: String) -> Bool {
        boolCallCount += 1
        return storage[defaultName] as? Bool ?? false
    }
    
    func string(forKey defaultName: String) -> String? {
        stringCallCount += 1
        return storage[defaultName] as? String
    }
    
    func reset() {
        storage.removeAll()
        setCallCount = 0
        boolCallCount = 0
        stringCallCount = 0
    }
    
    // Helper for testing
    func getValue(forKey key: String) -> Any? {
        return storage[key]
    }
}

// MARK: - Mock Delegate
class MockLoginDelegate: LoginViewModelDelegate {
    var loginDidSucceedCalled = false
    var loginDidFailCalled = false
    var errorMessage: String?
    
    func loginDidSucceed() {
        loginDidSucceedCalled = true
    }
    
    func loginDidFail(with error: String) {
        loginDidFailCalled = true
        errorMessage = error
    }
    
    func reset() {
        loginDidSucceedCalled = false
        loginDidFailCalled = false
        errorMessage = nil
    }
}

// MARK: - Test Cases
final class LoginViewModelTests: XCTestCase {
    
    var sut: LoginViewModel!
    var mockDelegate: MockLoginDelegate!
    var mockEncryptionManager: MockEncryptionManager!
    var mockUserDefaults: MockUserDefaults!
    
    override func setUp() {
        super.setUp()
        mockDelegate = MockLoginDelegate()
        mockEncryptionManager = MockEncryptionManager()
        mockUserDefaults = MockUserDefaults()
        sut = LoginViewModel(encryptionManager: mockEncryptionManager, userDefaults: mockUserDefaults)
        sut.delegate = mockDelegate
    }
    
    override func tearDown() {
        sut = nil
        mockDelegate = nil
        mockEncryptionManager = nil
        mockUserDefaults = nil
        super.tearDown()
    }
    
    // MARK: - Initialization Tests
    
    func testViewModelInitialization() {
        // Given & When
        let viewModel = LoginViewModel()
        
        // Then
        XCTAssertNil(viewModel.delegate, "Delegate should be nil on initialization")
    }
    
    func testDelegateAssignment() {
        // Given
        let viewModel = LoginViewModel()
        let delegate = MockLoginDelegate()
        
        // When
        viewModel.delegate = delegate
        
        // Then
        XCTAssertNotNil(viewModel.delegate, "Delegate should be set")
    }
    
    // MARK: - Login Success Tests
    
    func testLoginWithValidCredentialsWithoutRememberMe() {
        // Given
        let username = "testuser"
        let password = "testpass123"
        
        // When
        sut.login(username: username, password: password, rememberMe: false)
        
        // Then
        XCTAssertTrue(mockDelegate.loginDidSucceedCalled, "Login success callback should be called")
        XCTAssertFalse(mockDelegate.loginDidFailCalled, "Login failure callback should not be called")
        XCTAssertTrue(sut.isLoggedIn(), "User should be logged in")
        XCTAssertEqual(mockUserDefaults.getValue(forKey: "isLoggedIn") as? Bool, true, "isLoggedIn should be saved")
        XCTAssertEqual(mockEncryptionManager.encryptionCallCount, 0, "Should not encrypt when rememberMe is false")
    }
    
    func testLoginWithValidCredentialsWithRememberMe() {
        // Given
        let username = "testuser"
        let password = "testpass123"
        
        // When
        sut.login(username: username, password: password, rememberMe: true)
        
        // Then
        XCTAssertTrue(mockDelegate.loginDidSucceedCalled, "Login success callback should be called")
        XCTAssertFalse(mockDelegate.loginDidFailCalled, "Login failure callback should not be called")
        XCTAssertTrue(sut.isLoggedIn(), "User should be logged in")
        XCTAssertEqual(mockEncryptionManager.encryptionCallCount, 2, "Should encrypt username and password")
        XCTAssertEqual(mockUserDefaults.getValue(forKey: "saved_username") as? String, "encrypted_testuser")
        XCTAssertEqual(mockUserDefaults.getValue(forKey: "saved_password") as? String, "encrypted_testpass123")
        XCTAssertEqual(mockUserDefaults.getValue(forKey: "has_saved_credentials") as? Bool, true)
    }
    
    func testLoginSavesCredentialsEncrypted() {
        // Given
        let username = "john.doe@example.com"
        let password = "SecureP@ssw0rd!"
        
        // When
        sut.login(username: username, password: password, rememberMe: true)
        
        // Then
        let savedUsername = mockUserDefaults.getValue(forKey: "saved_username") as? String
        let savedPassword = mockUserDefaults.getValue(forKey: "saved_password") as? String
        
        XCTAssertNotNil(savedUsername, "Username should be saved")
        XCTAssertNotNil(savedPassword, "Password should be saved")
        XCTAssertTrue(savedUsername?.contains("encrypted_") ?? false, "Username should be encrypted")
        XCTAssertTrue(savedPassword?.contains("encrypted_") ?? false, "Password should be encrypted")
        XCTAssertNotEqual(savedUsername, username, "Saved username should not be plaintext")
        XCTAssertNotEqual(savedPassword, password, "Saved password should not be plaintext")
    }
    
    // MARK: - Login Failure Tests
    
    func testLoginWithEmptyUsername() {
        // Given
        let username = ""
        let password = "testpass123"
        
        // When
        sut.login(username: username, password: password, rememberMe: false)
        
        // Then
        XCTAssertFalse(mockDelegate.loginDidSucceedCalled, "Login success callback should not be called")
        XCTAssertTrue(mockDelegate.loginDidFailCalled, "Login failure callback should be called")
        XCTAssertEqual(mockDelegate.errorMessage, "Please enter both username and password")
        XCTAssertFalse(sut.isLoggedIn(), "User should not be logged in")
    }
    
    func testLoginWithEmptyPassword() {
        // Given
        let username = "testuser"
        let password = ""
        
        // When
        sut.login(username: username, password: password, rememberMe: false)
        
        // Then
        XCTAssertFalse(mockDelegate.loginDidSucceedCalled, "Login success callback should not be called")
        XCTAssertTrue(mockDelegate.loginDidFailCalled, "Login failure callback should be called")
        XCTAssertEqual(mockDelegate.errorMessage, "Please enter both username and password")
        XCTAssertFalse(sut.isLoggedIn(), "User should not be logged in")
    }
    
    func testLoginWithBothFieldsEmpty() {
        // Given
        let username = ""
        let password = ""
        
        // When
        sut.login(username: username, password: password, rememberMe: false)
        
        // Then
        XCTAssertFalse(mockDelegate.loginDidSucceedCalled, "Login success callback should not be called")
        XCTAssertTrue(mockDelegate.loginDidFailCalled, "Login failure callback should be called")
        XCTAssertEqual(mockDelegate.errorMessage, "Please enter both username and password")
        XCTAssertFalse(sut.isLoggedIn(), "User should not be logged in")
    }
    
    func testLoginWithWhitespaceUsername() {
        // Given
        let username = "   "
        let password = "testpass123"
        
        // When
        sut.login(username: username, password: password, rememberMe: false)
        
        // Then
        // Note: Current implementation treats whitespace as valid. This test documents current behavior.
        // If you want to trim whitespace, this test would need to change.
        XCTAssertTrue(mockDelegate.loginDidSucceedCalled, "Login should succeed with whitespace (current behavior)")
    }
    
    // MARK: - Logout Tests
    
    func testLogout() {
        // Given - Login first
        sut.login(username: "testuser", password: "testpass", rememberMe: false)
        XCTAssertTrue(sut.isLoggedIn(), "User should be logged in initially")
        
        // When
        sut.logout()
        
        // Then
        XCTAssertFalse(sut.isLoggedIn(), "User should be logged out")
        XCTAssertEqual(mockUserDefaults.getValue(forKey: "isLoggedIn") as? Bool, false)
    }
    
    func testLogoutWhenNotLoggedIn() {
        // Given - Not logged in
        XCTAssertFalse(sut.isLoggedIn(), "User should not be logged in initially")
        
        // When
        sut.logout()
        
        // Then
        XCTAssertFalse(sut.isLoggedIn(), "User should still not be logged in")
    }
    
    func testLogoutDoesNotClearSavedCredentials() {
        // Given - Login with remember me
        sut.login(username: "testuser", password: "testpass", rememberMe: true)
        let savedUsername = mockUserDefaults.getValue(forKey: "saved_username")
        let savedPassword = mockUserDefaults.getValue(forKey: "saved_password")
        
        // When
        sut.logout()
        
        // Then
        XCTAssertFalse(sut.isLoggedIn(), "User should be logged out")
        XCTAssertEqual(mockUserDefaults.getValue(forKey: "saved_username") as? String, savedUsername as? String, "Saved credentials should remain")
        XCTAssertEqual(mockUserDefaults.getValue(forKey: "saved_password") as? String, savedPassword as? String, "Saved credentials should remain")
    }
    
    // MARK: - Is Logged In Tests
    
    func testIsLoggedInInitially() {
        // Given & When
        let isLoggedIn = sut.isLoggedIn()
        
        // Then
        XCTAssertFalse(isLoggedIn, "User should not be logged in initially")
    }
    
    func testIsLoggedInAfterLogin() {
        // Given
        sut.login(username: "testuser", password: "testpass", rememberMe: false)
        
        // When
        let isLoggedIn = sut.isLoggedIn()
        
        // Then
        XCTAssertTrue(isLoggedIn, "User should be logged in after successful login")
    }
    
    func testIsLoggedInAfterLogout() {
        // Given
        sut.login(username: "testuser", password: "testpass", rememberMe: false)
        sut.logout()
        
        // When
        let isLoggedIn = sut.isLoggedIn()
        
        // Then
        XCTAssertFalse(isLoggedIn, "User should not be logged in after logout")
    }
    
    // MARK: - Get Saved Credentials Tests
    
    func testGetSavedCredentialsWhenNoneExist() {
        // Given - No saved credentials
        
        // When
        let (username, password) = sut.getSavedCredentials()
        
        // Then
        XCTAssertNil(username, "Username should be nil when no credentials saved")
        XCTAssertNil(password, "Password should be nil when no credentials saved")
    }
    
    func testGetSavedCredentialsAfterRememberMe() {
        // Given
        let originalUsername = "testuser"
        let originalPassword = "testpass123"
        sut.login(username: originalUsername, password: originalPassword, rememberMe: true)
        
        // When
        let (username, password) = sut.getSavedCredentials()
        
        // Then
        XCTAssertNotNil(username, "Username should be retrieved")
        XCTAssertNotNil(password, "Password should be retrieved")
        XCTAssertEqual(username, originalUsername, "Retrieved username should match original")
        XCTAssertEqual(password, originalPassword, "Retrieved password should match original")
        XCTAssertEqual(mockEncryptionManager.decryptionCallCount, 2, "Should decrypt both username and password")
    }
    
    func testGetSavedCredentialsWithDecryptionFailure() {
        // Given
        sut.login(username: "testuser", password: "testpass", rememberMe: true)
        mockEncryptionManager.shouldFailDecryption = true
        
        // When
        let (username, password) = sut.getSavedCredentials()
        
        // Then
        XCTAssertNil(username, "Username should be nil when decryption fails")
        XCTAssertNil(password, "Password should be nil when decryption fails")
    }
    
    func testGetSavedCredentialsWithoutRememberMeFlag() {
        // Given - Saved credentials exist but flag is false
        mockUserDefaults.set("encrypted_user", forKey: "saved_username")
        mockUserDefaults.set("encrypted_pass", forKey: "saved_password")
        mockUserDefaults.set(false, forKey: "has_saved_credentials")
        
        // When
        let (username, password) = sut.getSavedCredentials()
        
        // Then
        XCTAssertNil(username, "Username should be nil when flag is false")
        XCTAssertNil(password, "Password should be nil when flag is false")
    }
    
    // MARK: - Encryption Failure Tests
    
    func testLoginWithEncryptionFailure() {
        // Given
        mockEncryptionManager.shouldFailEncryption = true
        
        // When
        sut.login(username: "testuser", password: "testpass", rememberMe: true)
        
        // Then
        XCTAssertTrue(mockDelegate.loginDidSucceedCalled, "Login should still succeed")
        XCTAssertTrue(sut.isLoggedIn(), "User should be logged in")
        XCTAssertNil(mockUserDefaults.getValue(forKey: "saved_username"), "Username should not be saved when encryption fails")
        XCTAssertNil(mockUserDefaults.getValue(forKey: "saved_password"), "Password should not be saved when encryption fails")
        XCTAssertNil(mockUserDefaults.getValue(forKey: "has_saved_credentials"), "Credentials flag should not be set when encryption fails")
    }
    
    // MARK: - Multiple Login Tests
    
    func testMultipleLoginsOverwriteCredentials() {
        // Given
        sut.login(username: "user1", password: "pass1", rememberMe: true)
        mockDelegate.reset()
        
        // When
        sut.login(username: "user2", password: "pass2", rememberMe: true)
        
        // Then
        let (username, password) = sut.getSavedCredentials()
        XCTAssertEqual(username, "user2", "Should save most recent username")
        XCTAssertEqual(password, "pass2", "Should save most recent password")
    }
    
    func testLoginWithoutRememberMeDoesNotOverwriteSavedCredentials() {
        // Given
        sut.login(username: "user1", password: "pass1", rememberMe: true)
        let (savedUsername1, savedPassword1) = sut.getSavedCredentials()
        mockDelegate.reset()
        
        // When
        sut.login(username: "user2", password: "pass2", rememberMe: false)
        
        // Then
        let (savedUsername2, savedPassword2) = sut.getSavedCredentials()
        XCTAssertEqual(savedUsername2, savedUsername1, "Saved username should not change")
        XCTAssertEqual(savedPassword2, savedPassword1, "Saved password should not change")
    }
    
    // MARK: - Memory Management Tests
    
    func testWeakDelegateReference() {
        // Given
        var delegate: MockLoginDelegate? = MockLoginDelegate()
        let viewModel = LoginViewModel()
        viewModel.delegate = delegate
        
        // When
        delegate = nil
        
        // Then
        XCTAssertNil(viewModel.delegate, "Delegate should be nil after being deallocated")
    }
    
    // MARK: - UserDefaults Interaction Tests
    
    func testUserDefaultsInteractionCount() {
        // Given
        let initialSetCount = mockUserDefaults.setCallCount
        
        // When
        sut.login(username: "testuser", password: "testpass", rememberMe: false)
        
        // Then
        XCTAssertEqual(mockUserDefaults.setCallCount - initialSetCount, 1, "Should set isLoggedIn in UserDefaults")
    }
    
    func testUserDefaultsInteractionCountWithRememberMe() {
        // Given
        let initialSetCount = mockUserDefaults.setCallCount
        
        // When
        sut.login(username: "testuser", password: "testpass", rememberMe: true)
        
        // Then
        XCTAssertEqual(mockUserDefaults.setCallCount - initialSetCount, 4, "Should set 4 values: isLoggedIn, username, password, and flag")
    }
    
    // MARK: - Edge Cases Tests
    
    func testLoginWithSpecialCharactersInPassword() {
        // Given
        let username = "testuser"
        let password = "P@ssw0rd!#$%^&*()"
        
        // When
        sut.login(username: username, password: password, rememberMe: true)
        
        // Then
        XCTAssertTrue(mockDelegate.loginDidSucceedCalled, "Should handle special characters")
        let (savedUsername, savedPassword) = sut.getSavedCredentials()
        XCTAssertEqual(savedPassword, password, "Should correctly encrypt/decrypt special characters")
    }
    
    func testLoginWithUnicodeCharacters() {
        // Given
        let username = "用户名"
        let password = "пароль123"
        
        // When
        sut.login(username: username, password: password, rememberMe: true)
        
        // Then
        XCTAssertTrue(mockDelegate.loginDidSucceedCalled, "Should handle unicode characters")
        let (savedUsername, savedPassword) = sut.getSavedCredentials()
        XCTAssertEqual(savedUsername, username, "Should correctly handle unicode in username")
        XCTAssertEqual(savedPassword, password, "Should correctly handle unicode in password")
    }
    
    func testLoginWithVeryLongPassword() {
        // Given
        let username = "testuser"
        let password = String(repeating: "a", count: 1000)
        
        // When
        sut.login(username: username, password: password, rememberMe: true)
        
        // Then
        XCTAssertTrue(mockDelegate.loginDidSucceedCalled, "Should handle very long passwords")
        let (_, savedPassword) = sut.getSavedCredentials()
        XCTAssertEqual(savedPassword?.count, 1000, "Should correctly save long password")
    }
    
    // MARK: - State Consistency Tests
    
    func testLoginLogoutLoginCycle() {
        // Given & When
        sut.login(username: "user", password: "pass", rememberMe: false)
        XCTAssertTrue(sut.isLoggedIn(), "Should be logged in after first login")
        
        sut.logout()
        XCTAssertFalse(sut.isLoggedIn(), "Should be logged out after logout")
        
        mockDelegate.reset()
        sut.login(username: "user", password: "pass", rememberMe: false)
        
        // Then
        XCTAssertTrue(sut.isLoggedIn(), "Should be logged in after second login")
        XCTAssertTrue(mockDelegate.loginDidSucceedCalled, "Success callback should be called on second login")
    }
}

