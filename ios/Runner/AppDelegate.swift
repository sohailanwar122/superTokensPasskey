import Flutter
import UIKit
import AuthenticationServices

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let CHANNEL = "com.example.demo_app/passkey"
  
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    
    let controller = window?.rootViewController as! FlutterViewController
    let passkeyChannel = FlutterMethodChannel(name: CHANNEL, binaryMessenger: controller.binaryMessenger)
    
    passkeyChannel.setMethodCallHandler { [weak self] (call, result) in
      guard let self = self else { return }
      
      NSLog("[iOS Passkey] Received method call: \(call.method)")
      
      switch call.method {
      case "createCredential":
        if let args = call.arguments as? [String: Any],
           let requestJson = args["requestJson"] as? String {
          self.createCredential(requestJson: requestJson, result: result)
        } else {
          result(FlutterError(code: "INVALID_ARGUMENT", message: "requestJson is required", details: nil))
        }
        
      case "getCredential":
        if let args = call.arguments as? [String: Any],
           let requestJson = args["requestJson"] as? String {
          self.getCredential(requestJson: requestJson, result: result)
        } else {
          result(FlutterError(code: "INVALID_ARGUMENT", message: "requestJson is required", details: nil))
        }
        
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  
  // MARK: - Create Passkey Credential (Registration)
  private func createCredential(requestJson: String, result: @escaping FlutterResult) {
    guard #available(iOS 16.0, *) else {
      result(FlutterError(code: "UNSUPPORTED", message: "iOS 16.0 or higher is required for passkeys", details: nil))
      return
    }
    
    guard let requestData = requestJson.data(using: .utf8),
          let requestDict = try? JSONSerialization.jsonObject(with: requestData) as? [String: Any] else {
      result(FlutterError(code: "INVALID_JSON", message: "Failed to parse request JSON", details: nil))
      return
    }
    
    do {
      // Extract parameters from request
      guard let challenge = requestDict["challenge"] as? String,
            let challengeData = Data(base64Encoded: challenge.base64URLToBase64()),
            let rpDict = requestDict["rp"] as? [String: Any],
            let rpId = rpDict["id"] as? String,
            let rpName = rpDict["name"] as? String,
            let userDict = requestDict["user"] as? [String: Any],
            let userId = userDict["id"] as? String,
            let userIdData = Data(base64Encoded: userId.base64URLToBase64()),
            let userName = userDict["name"] as? String,
            let userDisplayName = userDict["displayName"] as? String else {
        result(FlutterError(code: "INVALID_REQUEST", message: "Missing required fields in request", details: nil))
        return
      }
      
      // Create the registration request
      NSLog("[iOS Passkey] Creating registration request for RP ID: \(rpId)")
      let platformProvider = ASAuthorizationPlatformPublicKeyCredentialProvider(relyingPartyIdentifier: rpId)
      
      let registrationRequest = platformProvider.createCredentialRegistrationRequest(
        challenge: challengeData,
        name: userName,
        userID: userIdData
      )
      
      registrationRequest.displayName = userDisplayName
      
      // Configure authentication controller
      let authController = ASAuthorizationController(authorizationRequests: [registrationRequest])
      let delegate = PasskeyRegistrationDelegate(result: result)
      authController.delegate = delegate
      authController.presentationContextProvider = delegate
      
      // Store delegate to prevent deallocation
      objc_setAssociatedObject(authController, "delegate", delegate, .OBJC_ASSOCIATION_RETAIN)
      
      // Perform the request
      authController.performRequests()
      
      print("[iOS Passkey] Registration request initiated")
      
    } catch {
      result(FlutterError(code: "CREATE_ERROR", message: "Failed to create credential: \(error.localizedDescription)", details: nil))
    }
  }
  
  // MARK: - Get Passkey Credential (Authentication)
  private func getCredential(requestJson: String, result: @escaping FlutterResult) {
    guard #available(iOS 16.0, *) else {
      result(FlutterError(code: "UNSUPPORTED", message: "iOS 16.0 or higher is required for passkeys", details: nil))
      return
    }
    
    guard let requestData = requestJson.data(using: .utf8),
          let requestDict = try? JSONSerialization.jsonObject(with: requestData) as? [String: Any] else {
      result(FlutterError(code: "INVALID_JSON", message: "Failed to parse request JSON", details: nil))
      return
    }
    
    do {
      // Extract parameters
      guard let challenge = requestDict["challenge"] as? String,
            let challengeData = Data(base64Encoded: challenge.base64URLToBase64()),
            let rpId = requestDict["rpId"] as? String else {
        result(FlutterError(code: "INVALID_REQUEST", message: "Missing required fields in request", details: nil))
        return
      }
      
      // Create the assertion request
      let platformProvider = ASAuthorizationPlatformPublicKeyCredentialProvider(relyingPartyIdentifier: rpId)
      
      let assertionRequest = platformProvider.createCredentialAssertionRequest(challenge: challengeData)
      
      // Configure authentication controller
      let authController = ASAuthorizationController(authorizationRequests: [assertionRequest])
      let delegate = PasskeyAuthenticationDelegate(result: result)
      authController.delegate = delegate
      authController.presentationContextProvider = delegate
      
      // Store delegate to prevent deallocation
      objc_setAssociatedObject(authController, "delegate", delegate, .OBJC_ASSOCIATION_RETAIN)
      
      // Perform the request
      authController.performRequests()
      
      print("[iOS Passkey] Authentication request initiated")
      
    } catch {
      result(FlutterError(code: "GET_ERROR", message: "Failed to get credential: \(error.localizedDescription)", details: nil))
    }
  }
}

// MARK: - Registration Delegate
@available(iOS 16.0, *)
class PasskeyRegistrationDelegate: NSObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
  private let result: FlutterResult
  
  init(result: @escaping FlutterResult) {
    self.result = result
  }
  
  func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
    return UIApplication.shared.windows.first { $0.isKeyWindow }!
  }
  
  func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
    guard let credential = authorization.credential as? ASAuthorizationPlatformPublicKeyCredentialRegistration else {
      result(FlutterError(code: "INVALID_CREDENTIAL", message: "Unexpected credential type", details: nil))
      return
    }
    
    // Build response JSON
    let response: [String: Any] = [
      "id": credential.credentialID.base64EncodedString().base64ToBase64URL(),
      "rawId": credential.credentialID.base64EncodedString().base64ToBase64URL(),
      "type": "public-key",
      "response": [
        "clientDataJSON": credential.rawClientDataJSON.base64EncodedString().base64ToBase64URL(),
        "attestationObject": credential.rawAttestationObject?.base64EncodedString().base64ToBase64URL() ?? "",
        "transports": ["internal"]
      ]
    ]
    
    if let jsonData = try? JSONSerialization.data(withJSONObject: response),
       let jsonString = String(data: jsonData, encoding: .utf8) {
      print("[iOS Passkey] Registration successful: \(jsonString)")
      result(jsonString)
    } else {
      result(FlutterError(code: "SERIALIZATION_ERROR", message: "Failed to serialize response", details: nil))
    }
  }
  
  func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
    NSLog("[iOS Passkey] Registration failed with error: \(error.localizedDescription)")
    if let authError = error as? ASAuthorizationError {
      NSLog("[iOS Passkey] ASAuthorizationError code: \(authError.code.rawValue)")
    }
    
    if let authError = error as? ASAuthorizationError {
      switch authError.code {
      case .canceled:
        result(FlutterError(code: "CANCELED", message: "User canceled the operation", details: nil))
      case .failed:
        result(FlutterError(code: "FAILED", message: "Registration failed", details: nil))
      case .notHandled:
        result(FlutterError(code: "NOT_HANDLED", message: "Request not handled", details: nil))
      default:
        result(FlutterError(code: "UNKNOWN_ERROR", message: error.localizedDescription, details: nil))
      }
    } else {
      result(FlutterError(code: "UNKNOWN_ERROR", message: error.localizedDescription, details: nil))
    }
  }
}

// MARK: - Authentication Delegate
@available(iOS 16.0, *)
class PasskeyAuthenticationDelegate: NSObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
  private let result: FlutterResult
  
  init(result: @escaping FlutterResult) {
    self.result = result
  }
  
  func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
    return UIApplication.shared.windows.first { $0.isKeyWindow }!
  }
  
  func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
    guard let credential = authorization.credential as? ASAuthorizationPlatformPublicKeyCredentialAssertion else {
      result(FlutterError(code: "INVALID_CREDENTIAL", message: "Unexpected credential type", details: nil))
      return
    }
    
    // Build response JSON
    let response: [String: Any] = [
      "id": credential.credentialID.base64EncodedString().base64ToBase64URL(),
      "rawId": credential.credentialID.base64EncodedString().base64ToBase64URL(),
      "type": "public-key",
      "response": [
        "clientDataJSON": credential.rawClientDataJSON.base64EncodedString().base64ToBase64URL(),
        "authenticatorData": credential.rawAuthenticatorData.base64EncodedString().base64ToBase64URL(),
        "signature": credential.signature.base64EncodedString().base64ToBase64URL(),
        "userHandle": credential.userID.base64EncodedString().base64ToBase64URL()
      ]
    ]
    
    if let jsonData = try? JSONSerialization.data(withJSONObject: response),
       let jsonString = String(data: jsonData, encoding: .utf8) {
      print("[iOS Passkey] Authentication successful: \(jsonString)")
      result(jsonString)
    } else {
      result(FlutterError(code: "SERIALIZATION_ERROR", message: "Failed to serialize response", details: nil))
    }
  }
  
  func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
    print("[iOS Passkey] Authentication failed: \(error.localizedDescription)")
    
    if let authError = error as? ASAuthorizationError {
      switch authError.code {
      case .canceled:
        result(FlutterError(code: "CANCELED", message: "User canceled the operation", details: nil))
      case .failed:
        result(FlutterError(code: "FAILED", message: "Authentication failed", details: nil))
      case .notHandled:
        result(FlutterError(code: "NOT_HANDLED", message: "Request not handled", details: nil))
      default:
        result(FlutterError(code: "UNKNOWN_ERROR", message: error.localizedDescription, details: nil))
      }
    } else {
      result(FlutterError(code: "UNKNOWN_ERROR", message: error.localizedDescription, details: nil))
    }
  }
}

// MARK: - Helper Extensions
extension String {
  func base64URLToBase64() -> String {
    var base64 = self
      .replacingOccurrences(of: "-", with: "+")
      .replacingOccurrences(of: "_", with: "/")
    
    // Add padding if needed
    let remainder = base64.count % 4
    if remainder > 0 {
      base64 += String(repeating: "=", count: 4 - remainder)
    }
    
    return base64
  }
  
  func base64ToBase64URL() -> String {
    return self
      .replacingOccurrences(of: "+", with: "-")
      .replacingOccurrences(of: "/", with: "_")
      .replacingOccurrences(of: "=", with: "")
  }
}
