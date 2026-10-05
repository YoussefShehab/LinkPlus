import Flutter
import UIKit

public class LinkPlus {
  static public let shared = LinkPlusPlugin()
  private init() {}
}

public final class LinkPlusPlugin: NSObject, FlutterPlugin, FlutterSceneLifeCycleDelegate {
  private var methodChannel: FlutterMethodChannel?

  private var initialLink: String?
  private var latestLink: String?

  public static func register(with registrar: FlutterPluginRegistrar) {
    let methodChannel = FlutterMethodChannel(name: "deeplink_channel", binaryMessenger: registrar.messenger())

    let instance = LinkPlus.shared
    instance.methodChannel = methodChannel

    registrar.addMethodCallDelegate(instance, channel: methodChannel)
    // Apps on the AppDelegate lifecycle.
    registrar.addApplicationDelegate(instance)
    // Apps on the UIScene lifecycle, where AppDelegate link callbacks are not called.
    registrar.addSceneDelegate(instance)
  }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "onInitialLink":
            result(initialLink)

        case "getLinkInfo":
            guard let args = call.arguments as? [String: Any],
                  let linkId = args["linkId"] as? String else {
                result(FlutterError(code: "INVALID_ARGUMENT", message: "Missing linkId", details: nil))
                return
            }

            fetchLinkInfo(linkId: linkId, result: result)

        default:
            result(FlutterMethodNotImplemented)
        }
    }


  public func application(
    _ application: UIApplication,
    continue userActivity: NSUserActivity,
    restorationHandler: @escaping ([Any]) -> Void
  ) -> Bool {
    if let url = userActivity.webpageURL {
      handleLink(url: url)
    }
    return true
  }

  // Universal link that launched the app.
  public func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions?
  ) -> Bool {
    for activity in connectionOptions?.userActivities ?? []
    where activity.activityType == NSUserActivityTypeBrowsingWeb {
      if let url = activity.webpageURL {
        handleLink(url: url)
      }
    }
    // Returning true would hide the launch options from other plugins.
    return false
  }

  // Universal link opened while the app is running.
  public func scene(_ scene: UIScene, continue userActivity: NSUserActivity) -> Bool {
    guard let url = userActivity.webpageURL else { return false }
    handleLink(url: url)
    return true
  }

  private func handleLink(url: URL) {
    let link = url.absoluteString
    latestLink = link

    if initialLink == nil {
      initialLink = link
    }

    methodChannel?.invokeMethod("onLinkReceived", arguments: link)
  }
    
    private func fetchLinkInfo(linkId: String, result: @escaping FlutterResult) {
        let urlString = "https://app.link-plus.link/link_info/\(linkId)"
        guard let url = URL(string: urlString) else {
            result(FlutterError(code: "INVALID_URL", message: "Invalid URL", details: nil))
            return
        }

        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                result(FlutterError(code: "HTTP_ERROR", message: error.localizedDescription, details: nil))
                return
            }

            guard let data = data,
                  let responseString = String(data: data, encoding: .utf8) else {
                result(FlutterError(code: "DATA_ERROR", message: "Invalid response", details: nil))
                return
            }

            result(responseString)
        }

        task.resume()
    }

}
