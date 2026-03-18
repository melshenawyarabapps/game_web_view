// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

#import <WebKit/WebKit.h>

#if TARGET_OS_OSX
#import <FlutterMacOS/FlutterMacOS.h>
#else
#import <Flutter/Flutter.h>
#endif

@class BSEventChannel;
@class FWFNativeBridge;

NS_ASSUME_NONNULL_BEGIN

@interface FLTWebViewFlutterPlugin : NSObject <FlutterPlugin>
+ (BSEventChannel *)bsEventChannel;
+ (FWFNativeBridge *)nativeBridge;
@end

NS_ASSUME_NONNULL_END
