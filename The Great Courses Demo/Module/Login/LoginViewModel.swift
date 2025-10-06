//
//  LoginViewModel.swift
//  The Great Courses Demo
//
//  Created by Sumit Gosai on 06/10/25.
//

import Foundation

protocol LoginViewModelDelegate: AnyObject {
    func loginDidSucceed()
    func loginDidFail(with error: String)
}

protocol EncryptionManagerProtocol {
    func encrypt(_ data: String) -> String?
    func decrypt(_ encryptedString: String) -> String?
}

protocol UserDefaultsProtocol {
    func set(_ value: Any?, forKey defaultName: String)
    func bool(forKey defaultName: String) -> Bool
    func string(forKey defaultName: String) -> String?
}

extension EncryptionManager: EncryptionManagerProtocol {}
extension UserDefaults: UserDefaultsProtocol {}

final class LoginViewModel {
    
    weak var delegate: LoginViewModelDelegate?
    private let encryptionManager: EncryptionManagerProtocol
    private let userDefaults: UserDefaultsProtocol
    
    init(encryptionManager: EncryptionManagerProtocol = EncryptionManager.shared,
         userDefaults: UserDefaultsProtocol = UserDefaults.standard) {
        self.encryptionManager = encryptionManager
        self.userDefaults = userDefaults
    }
    
    func login(username: String, password: String, rememberMe: Bool) {
        guard !username.isEmpty, !password.isEmpty else {
            delegate?.loginDidFail(with: "Please enter both username and password")
            return
        }
        
        if rememberMe {
            saveCredentials(username: username, password: password)
            userDefaults.set(true, forKey: "isLoggedIn")
        }
        delegate?.loginDidSucceed()
    }
    
    func logout() {
        userDefaults.set(false, forKey: "isLoggedIn")
    }
    
    func isLoggedIn() -> Bool {
        return userDefaults.bool(forKey: "isLoggedIn")
    }
    
    func getSavedCredentials() -> (username: String?, password: String?) {
        guard userDefaults.bool(forKey: "has_saved_credentials"),
              let encryptedUsername = userDefaults.string(forKey: "saved_username"),
              let encryptedPassword = userDefaults.string(forKey: "saved_password") else {
            return (nil, nil)
        }
        
        let decryptedUsername = encryptionManager.decrypt(encryptedUsername)
        let decryptedPassword = encryptionManager.decrypt(encryptedPassword)
        
        return (decryptedUsername, decryptedPassword)
    }
    
    private func saveCredentials(username: String, password: String) {
        if let encryptedUsername = encryptionManager.encrypt(username),
           let encryptedPassword = encryptionManager.encrypt(password) {
            userDefaults.set(encryptedUsername, forKey: "saved_username")
            userDefaults.set(encryptedPassword, forKey: "saved_password")
            userDefaults.set(true, forKey: "has_saved_credentials")
        }
    }
}
