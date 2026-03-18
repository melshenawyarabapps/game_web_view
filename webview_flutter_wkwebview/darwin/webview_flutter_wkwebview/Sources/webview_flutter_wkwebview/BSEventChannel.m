#import "./include/webview_flutter_wkwebview/BSEventChannel.h"

static NSString *const kChannelName = @"baishunChannel";
static FlutterEventSink _bsSink = nil;
static FlutterEventChannel *_channel = nil;

@implementation BSEventChannel

+ (FlutterEventChannel *)channel {
  return _channel;
}

+ (void)setChannel:(FlutterEventChannel *)channel {
  _channel = channel;
}

+ (BSEventChannel *)registerWithRegistrar:(NSObject<FlutterPluginRegistrar> *)registrar {
  FlutterEventChannel *eventChannel =
      [FlutterEventChannel eventChannelWithName:kChannelName
                                binaryMessenger:[registrar messenger]];
  BSEventChannel *instance = [[BSEventChannel alloc] init];
  [eventChannel setStreamHandler:instance];
  BSEventChannel.channel = eventChannel;
  return instance;
}

#pragma mark - FlutterStreamHandler

- (FlutterError *_Nullable)onListenWithArguments:(id _Nullable)arguments
                                       eventSink:(nonnull FlutterEventSink)events {
  _bsSink = events;
  return nil;
}

- (FlutterError *_Nullable)onCancelWithArguments:(id _Nullable)arguments {
  _bsSink = nil;
  return nil;
}

- (void)sendEvent:(id)event {
  if (_bsSink != nil) {
    _bsSink(event);
  }
}

@end
