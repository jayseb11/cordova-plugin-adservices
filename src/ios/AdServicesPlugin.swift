import Foundation
import AdServices

@objc(AdServicesPlugin) class AdServicesPlugin: CDVPlugin {

    /// Get the raw AdServices attribution token
    /// The caller can send this token to their backend for server-to-server attribution with Apple's API
    /// - Parameter command: Cordova command
    @objc(getAttributionToken:)
    func getAttributionToken(command: CDVInvokedUrlCommand) {
        if #available(iOS 14.3, *) {
            do {
                let token = try AAAttribution.attributionToken()
                print("AdServices: Successfully retrieved attribution token")
                let result = CDVPluginResult(status: CDVCommandStatus_OK, messageAs: token)
                self.commandDelegate.send(result, callbackId: command.callbackId)
            } catch {
                print("AdServices: Error getting attribution token: \(error.localizedDescription)")
                let result = CDVPluginResult(status: CDVCommandStatus_ERROR, messageAs: error.localizedDescription)
                self.commandDelegate.send(result, callbackId: command.callbackId)
            }
        } else {
            print("AdServices: Not available on iOS < 14.3")
            let result = CDVPluginResult(status: CDVCommandStatus_ERROR, messageAs: "AdServices requires iOS 14.3 or later")
            self.commandDelegate.send(result, callbackId: command.callbackId)
        }
    }

    /// Request full attribution data from Apple's AdServices API
    /// Gets the token and POSTs it to Apple's attribution endpoint, returning the parsed JSON response
    /// - Parameter command: Cordova command
    @objc(requestAttributionData:)
    func requestAttributionData(command: CDVInvokedUrlCommand) {
        if #available(iOS 14.3, *) {
            let token: String
            do {
                token = try AAAttribution.attributionToken()
                print("AdServices: Retrieved token for attribution request")
            } catch {
                print("AdServices: Error getting attribution token: \(error.localizedDescription)")
                let result = CDVPluginResult(status: CDVCommandStatus_ERROR, messageAs: error.localizedDescription)
                self.commandDelegate.send(result, callbackId: command.callbackId)
                return
            }

            guard let url = URL(string: "https://api-adservices.apple.com/api/v1/") else {
                let result = CDVPluginResult(status: CDVCommandStatus_ERROR, messageAs: "Invalid Apple AdServices API URL")
                self.commandDelegate.send(result, callbackId: command.callbackId)
                return
            }

            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("text/plain", forHTTPHeaderField: "Content-Type")
            request.httpBody = token.data(using: .utf8)

            URLSession.shared.dataTask(with: request) { data, response, error in
                if let error = error {
                    print("AdServices: Network error: \(error.localizedDescription)")
                    let result = CDVPluginResult(status: CDVCommandStatus_ERROR, messageAs: error.localizedDescription)
                    self.commandDelegate.send(result, callbackId: command.callbackId)
                    return
                }

                guard let httpResponse = response as? HTTPURLResponse else {
                    let result = CDVPluginResult(status: CDVCommandStatus_ERROR, messageAs: "Invalid response from Apple AdServices API")
                    self.commandDelegate.send(result, callbackId: command.callbackId)
                    return
                }

                guard httpResponse.statusCode == 200 else {
                    print("AdServices: API returned status \(httpResponse.statusCode)")
                    let result = CDVPluginResult(status: CDVCommandStatus_ERROR, messageAs: "Apple AdServices API returned status \(httpResponse.statusCode)")
                    self.commandDelegate.send(result, callbackId: command.callbackId)
                    return
                }

                guard let data = data else {
                    let result = CDVPluginResult(status: CDVCommandStatus_ERROR, messageAs: "No data received from Apple AdServices API")
                    self.commandDelegate.send(result, callbackId: command.callbackId)
                    return
                }

                do {
                    let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]
                    print("AdServices: Successfully received attribution data")
                    let result = CDVPluginResult(status: CDVCommandStatus_OK, messageAs: json)
                    self.commandDelegate.send(result, callbackId: command.callbackId)
                } catch {
                    print("AdServices: Error parsing attribution response: \(error.localizedDescription)")
                    let result = CDVPluginResult(status: CDVCommandStatus_ERROR, messageAs: "Failed to parse attribution response: \(error.localizedDescription)")
                    self.commandDelegate.send(result, callbackId: command.callbackId)
                }
            }.resume()
        } else {
            print("AdServices: Not available on iOS < 14.3")
            let result = CDVPluginResult(status: CDVCommandStatus_ERROR, messageAs: "AdServices requires iOS 14.3 or later")
            self.commandDelegate.send(result, callbackId: command.callbackId)
        }
    }
}
