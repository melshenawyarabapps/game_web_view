#import <Foundation/Foundation.h>

#if TARGET_OS_OSX
#import <FlutterMacOS/FlutterMacOS.h>
#else
#import <Flutter/Flutter.h>
#endif

NS_ASSUME_NONNULL_BEGIN

@interface BSEventChannel : NSObject <FlutterStreamHandler>

+ (BSEventChannel *)registerWithRegistrar:(NSObject<FlutterPluginRegistrar> *)registrar;
- (void)sendEvent:(id)event;

@property(class, nonatomic, strong, nullable) FlutterEventChannel *channel;

@end

NS_ASSUME_NONNULL_END
