#import <WebKit/WebKit.h>

#if TARGET_OS_OSX
#import <FlutterMacOS/FlutterMacOS.h>
#else
#import <Flutter/Flutter.h>
#endif

#import "BSEventChannel.h"

NS_ASSUME_NONNULL_BEGIN

/// Names of the game bridge script message handlers.
extern NSString *const kBSGetConfig;
extern NSString *const kBSDestroy;
extern NSString *const kBSGameRecharge;
extern NSString *const kBSSendGameAction;
extern NSString *const kBSGameLoaded;

/// Native bridge that handles game SDK JavaScript messages on iOS.
///
/// Conforms to WKScriptMessageHandler to receive messages from the game's
/// JavaScript via `window.webkit.messageHandlers.<name>.postMessage(...)`,
/// serializes the message body to JSON, and forwards it through BSEventChannel
/// to Flutter.
@interface FWFNativeBridge : NSObject <WKScriptMessageHandler>

@property(nonatomic, strong) BSEventChannel *eventChannel;

- (instancetype)initWithEventChannel:(BSEventChannel *)eventChannel;

/// Registers all game bridge script message handlers on the given
/// WKUserContentController.
- (void)registerHandlersOnContentController:(WKUserContentController *)controller;

/// Removes all game bridge script message handlers from the given
/// WKUserContentController.
- (void)removeHandlersFromContentController:(WKUserContentController *)controller;

@end

NS_ASSUME_NONNULL_END
