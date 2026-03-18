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
}

- (void)removeHandlersFromContentController:(WKUserContentController *)controller {
  [controller removeScriptMessageHandlerForName:kBSGetConfig];
  [controller removeScriptMessageHandlerForName:kBSDestroy];
  [controller removeScriptMessageHandlerForName:kBSGameRecharge];
  [controller removeScriptMessageHandlerForName:kBSSendGameAction];
  [controller removeScriptMessageHandlerForName:kBSGameLoaded];
}

@end
