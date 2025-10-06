//
//  EncryptionManager.swift
//  The Great Courses Demo
//
//  Created by Sumit Gosai on 06/10/25.
//

import Foundation
import CryptoKit

final class EncryptionManager {
    static let shared = EncryptionManager()
    private let keychain = KeychainManager()
    private init() {}
    func encrypt(_
                 data: String) -> String? {
        guard let data = data.data(using: .utf8) else { return nil }
        let key = SymmetricKey(size: .bits256)
        do {
            let sealedBox = try AES.GCM.seal(data, using: key)
            let keyData = key.withUnsafeBytes { Data($0) }
            keychain.set(keyData, forKey: "encryption_key")
            return sealedBox.combined?.base64EncodedString()
        } catch {
            print("Encryption failed: \(error)")
            return nil
        }
    }
    func decrypt(_
                 encryptedString: String) -> String? {
        guard let data = Data(base64Encoded: encryptedString),
              let keyData = keychain.get("encryption_key") else { return nil }
        let key = SymmetricKey(data: keyData)
        do {
            let sealedBox = try AES.GCM.SealedBox(combined: data)
            let decryptedData = try AES.GCM.open(sealedBox, using: key)
            return String(data: decryptedData, encoding: .utf8)
        } catch {
            print("Decryption failed: \(error)")
            return nil
        }
    }
}
