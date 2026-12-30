#import <Foundation/Foundation.h>
#import <notify.h>
#import <roothide.h>

FOUNDATION_EXPORT NSString *const TFLowerInstallEnabledKey;
FOUNDATION_EXPORT NSString *const TFLowerInstallForceInstallKey;
FOUNDATION_EXPORT NSString *const TFLowerInstallVersionKey;

// Settings writes these as mobile. TestFlight is sandboxed and installd runs as
// its own user, so they share one readable file instead of a preferences domain.
@interface TFLowerInstallSettings : NSObject

@property (nonatomic, readonly) BOOL enabled;
@property (nonatomic, readonly) BOOL forceInstall;
@property (nonatomic, copy, readonly) NSString *version;

// Rereads the file after a change, so running processes don't need a restart.
+ (instancetype)currentSettings;

+ (id)valueForKey:(NSString *)key;
+ (BOOL)saveValue:(id)value forKey:(NSString *)key;
+ (BOOL)isValidVersion:(NSString *)version;

@end
