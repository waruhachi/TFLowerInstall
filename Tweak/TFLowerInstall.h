#import <Foundation/Foundation.h>
#import <objc/runtime.h>

#import "../Shared/TFLowerInstallSettings.h"

@interface MIBundle : NSObject
@property (nonatomic, readonly) BOOL isWatchApp;
@end

@interface TFAppBuild : NSObject
@end

@interface TFApp : NSObject
@end

@interface OASAppContext : NSObject
@end

FOUNDATION_EXPORT void TFLowerInstallInstalldInstallHooks(void);
FOUNDATION_EXPORT void TFLowerInstallTestFlightInstallHooks(void);
