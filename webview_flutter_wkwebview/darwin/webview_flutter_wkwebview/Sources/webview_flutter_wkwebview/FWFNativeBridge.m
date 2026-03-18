#import "./include/webview_flutter_wkwebview/FWFNativeBridge.h"

NSString *const kBSGetConfig = @"getConfig";
NSString *const kBSDestroy = @"destroy";
NSString *const kBSGameRecharge = @"gameRecharge";
NSString *const kBSSendGameAction = @"sendGameAction";
NSString *const kBSGameLoaded = @"gameLoaded";

@implementation FWFNativeBridge

- (instancetype)initWithEventChannel:(BSEventChannel *)eventChannel {
  self = [super init];
  if (self) {
    _eventChannel = eventChannel;
  }
  return self;
}

#pragma mark - WKScriptMessageHandler

- (void)userContentController:(nonnull WKUserContentController *)userContentController
      didReceiveScriptMessage:(nonnull WKScriptMessage *)message {
  NSLog(@"FWFNativeBridge received message: %@ body: %@", message.name, message.body);

  id body = message.body;
  NSString *jsonString = nil;

  if ([body isKindOfClass:[NSString class]]) {
    // Body is already a string, use as-is
    jsonString = (NSString *)body;
  } else if ([body isKindOfClass:[NSDictionary class]] || [body isKindOfClass:[NSArray class]]) {
    // Body is a dictionary or array, serialize to JSON
    NSError *error = nil;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:body
                                                      options:0
                                                        error:&error];
    if (error) {
      NSLog(@"FWFNativeBridge JSON serialization error: %@", error);
      return;
    }
    jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
  } else if ([body isKindOfClass:[NSNumber class]]) {
    // Body is a number, convert to string
    jsonString = [(NSNumber *)body stringValue];
  } else {
    // Fallback: use description
    jsonString = [body description];
  }

  if (jsonString != nil) {
    [self.eventChannel sendEvent:jsonString];
  }
}

#pragma mark - Handler Registration

- (void)registerHandlersOnContentController:(WKUserContentController *)controller {
  [controller addScriptMessageHandler:self name:kBSGetConfig];
  [controller addScriptMessageHandler:self name:kBSDestroy];
  [controller addScriptMessageHandler:self name:kBSGameRecharge];
  [controller addScriptMessageHandler:self name:kBSSendGameAction];
  [controller addScriptMessageHandler:self name:kBSGameLoaded];

  // Inject JavaScript wrapper functions so the game can call these as regular
  // functions: getConfig(msg), destroy(msg), etc. AND also as NativeBridge.getConfig(msg)
  // The game SDK may call them in different ways depending on its platform detection.
  NSString *wrapperScript = @""
    "// Create direct function wrappers for WKScriptMessageHandler bridge\n"
    "window.getConfig = function(msg) {\n"
    "  if (typeof msg === 'string') {\n"
    "    window.webkit.messageHandlers.getConfig.postMessage(msg);\n"
    "  } else {\n"
    "    window.webkit.messageHandlers.getConfig.postMessage(JSON.stringify(msg));\n"
    "  }\n"
    "};\n"
    "window.destroy = function(msg) {\n"
    "  if (typeof msg === 'string') {\n"
    "    window.webkit.messageHandlers.destroy.postMessage(msg);\n"
    "  } else {\n"
    "    window.webkit.messageHandlers.destroy.postMessage(JSON.stringify(msg));\n"
    "  }\n"
    "};\n"
    "window.gameRecharge = function(msg) {\n"
    "  if (typeof msg === 'string') {\n"
    "    window.webkit.messageHandlers.gameRecharge.postMessage(msg);\n"
    "  } else {\n"
    "    window.webkit.messageHandlers.gameRecharge.postMessage(JSON.stringify(msg));\n"
    "  }\n"
    "};\n"
    "window.sendGameAction = function(msg) {\n"
    "  if (typeof msg === 'string') {\n"
    "    window.webkit.messageHandlers.sendGameAction.postMessage(msg);\n"
    "  } else {\n"
    "    window.webkit.messageHandlers.sendGameAction.postMessage(JSON.stringify(msg));\n"
    "  }\n"
    "};\n"
    "window.gameLoaded = function(msg) {\n"
    "  if (typeof msg === 'string') {\n"
    "    window.webkit.messageHandlers.gameLoaded.postMessage(msg);\n"
    "  } else {\n"
    "    window.webkit.messageHandlers.gameLoaded.postMessage(JSON.stringify(msg));\n"
    "  }\n"
    "};\n"
    "// Also create NativeBridge object (matching Android interface name)\n"
    "window.NativeBridge = {\n"
    "  getConfig: window.getConfig,\n"
    "  destroy: window.destroy,\n"
    "  gameRecharge: window.gameRecharge,\n"
    "  sendGameAction: window.sendGameAction,\n"
    "  gameLoaded: window.gameLoaded\n"
    "};\n"
    "console.log('FWFNativeBridge: JS wrappers injected successfully');\n";

  WKUserScript *userScript = [[WKUserScript alloc]
      initWithSource:wrapperScript
       injectionTime:WKUserScriptInjectionTimeAtDocumentStart
    forMainFrameOnly:NO];
  [controller addUserScript:userScript];
}

- (void)removeHandlersFromContentController:(WKUserContentController *)controller {
  [controller removeScriptMessageHandlerForName:kBSGetConfig];
  [controller removeScriptMessageHandlerForName:kBSDestroy];
  [controller removeScriptMessageHandlerForName:kBSGameRecharge];
  [controller removeScriptMessageHandlerForName:kBSSendGameAction];
  [controller removeScriptMessageHandlerForName:kBSGameLoaded];
}

@end
