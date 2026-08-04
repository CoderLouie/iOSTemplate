//
//  Permission.swift
//  UIKitProject
//
//  Created by ${USER_NAME} on TODAYS_DATE.
//

import UIKit
import Photos
 
public enum Permission {
    /// 统一权限授权状态。
    public enum AuthorizationStatus {
        /// 已授权。
        case authorized
        /// 用户拒绝。
        case denied
        /// 系统限制。
        case restricted
        /// 当前设备不支持。
        case notSupport
         
    }
    /// 权限请求完成回调，第二个参数表示是否首次请求。
    public typealias CompletionHandler = (_ status: AuthorizationStatus, _ isFirst: Bool) -> Void
    
    // MARK: - Photo
    /// 返回当前系统相册权限状态。
    public static var photoStatus: AuthorizationStatus {
        guard UIImagePickerController.isSourceTypeAvailable(.photoLibrary) else {
            return .notSupport
        }
        let status = PHPhotoLibrary.authorizationStatus()
        switch status {
        case .restricted: return .restricted
        case .denied: return .denied
        case .notDetermined:
            fatalError("misuse API, you should use requestPhoto method")
        default: return .authorized
        }
    }
    /// 请求系统相册权限并在主线程返回结果。
    public static func requestPhoto(addOnly: Bool = true, completion: @escaping CompletionHandler) {
        assert(for: .photoUsage)
        _requestPhoto(addOnly: addOnly) { status, isFirst in
            DispatchQueue.main.async {
                completion(status, isFirst)
            }
        }
    }

    /// 执行底层系统相册权限检查与请求。
    private static func _requestPhoto(addOnly: Bool = true, completion: @escaping CompletionHandler) {
        assert(for: .photoUsage)
        guard UIImagePickerController.isSourceTypeAvailable(.photoLibrary) else {
            completion(.notSupport, false)
            return
        }
        
        let status: PHAuthorizationStatus
        if #available(iOS 14, *) {
            status = PHPhotoLibrary.authorizationStatus(for: addOnly ? .addOnly : .readWrite)
        } else {
            status = PHPhotoLibrary.authorizationStatus()
        }
        switch status {
        case .restricted:
            completion(.restricted, false)
        case .denied:
            completion(.denied, false)
        case .notDetermined:
            let closure = { (newStatus: PHAuthorizationStatus) in
                var tmpStatus: AuthorizationStatus = .authorized
                if newStatus == .restricted {
                    tmpStatus = .restricted
                } else if newStatus == .denied {
                    tmpStatus = .denied
                }
                completion(tmpStatus, true)
            }
            
            if #available(iOS 14, *) {
                PHPhotoLibrary.requestAuthorization(for: addOnly ? .addOnly : .readWrite, handler: closure)
            } else {
                PHPhotoLibrary.requestAuthorization(closure)
            }
        default:
            completion(.authorized, false)
        }
    }
    
    // MARK: - Camera
    /// 返回当前相机权限状态。
    public static var cameraStatus: AuthorizationStatus {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            return .notSupport
        }
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .restricted: return .restricted
        case .denied: return .denied
        case .notDetermined:
            fatalError("misuse API, you should use requestCamera method")
        default: return .authorized
        }
    }
    /// 请求相机权限并在主线程返回结果。
    public static func requestCamera(completion: @escaping CompletionHandler) {
        assert(for: .camera)
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            completion(.notSupport, false)
            return
        }
        
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .restricted:
            completion(.restricted, false)
        case .denied:
            completion(.denied, false)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                let tmpStatus: AuthorizationStatus = granted ? .authorized : .denied
                DispatchQueue.main.async {
                    completion(tmpStatus, true)
                }
            }
        default:
            completion(.authorized, false)
        }
    }
    
    // MARK: - ......
    
    /// 校验 Info.plist 是否包含权限用途说明。
    private static func assert(for kind: PermissionKind) {
        let key = kind.bundleKey
        precondition(Bundle.main.object(forInfoDictionaryKey: key) != nil, "\(key) not found in Info.plist")
    }
    /// 需要校验用途说明的权限类型。
    private enum PermissionKind {
        case camera
        case photoUsage
        case addPhotoToLibrary
        case locationWhenInUse
        case locationAlways
        
        /// 对应的 Info.plist 用途说明键。
        var bundleKey: String {
            switch self {
            case .camera:
                return "NSCameraUsageDescription"
            case .photoUsage:
                return "NSPhotoLibraryUsageDescription"
            case .addPhotoToLibrary:
                return "NSPhotoLibraryAddUsageDescription"
            case .locationAlways:
                return "NSLocationAlwaysAndWhenInUseUsageDescription"
            case .locationWhenInUse:
                return "NSLocationWhenInUseUsageDescription"
            }
        }
    }
}
