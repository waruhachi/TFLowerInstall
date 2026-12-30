#import "TFLowerInstallSettings.h"

NSString *const TFLowerInstallEnabledKey = @"enabled";
NSString *const TFLowerInstallForceInstallKey = @"forceInstall";
NSString *const TFLowerInstallVersionKey = @"iOSVersion";

static const char *const TFLowerInstallSettingsChangedNotification = "moe.waru.tflowerinstall.settings.changed";

static NSURL *TFLowerInstallSettingsURL(void) {
	return [NSURL fileURLWithPath:jbroot(@"/Library/Application Support/TFLowerInstall/Settings.plist")];
}

static NSDictionary *TFLowerInstallReadSettings(void) {
	return [NSDictionary dictionaryWithContentsOfURL:TFLowerInstallSettingsURL() error:nil] ?: @{};
}

@implementation TFLowerInstallSettings

- (instancetype)initWithDictionary:(NSDictionary *)dictionary {
	self = [super init];
	if (!self) return nil;

	NSNumber *enabled = dictionary[TFLowerInstallEnabledKey];
	NSNumber *forceInstall = dictionary[TFLowerInstallForceInstallKey];
	NSString *version = dictionary[TFLowerInstallVersionKey];

	_enabled = [enabled isKindOfClass:NSNumber.class] && enabled.boolValue;
	_forceInstall = [forceInstall isKindOfClass:NSNumber.class] && forceInstall.boolValue;
	_version = [self.class isValidVersion:version] ? [version copy] : nil;

	return self;
}

+ (instancetype)currentSettings {
	static TFLowerInstallSettings *settings;
	static int token = NOTIFY_TOKEN_INVALID;

	@synchronized(self) {
		if (token == NOTIFY_TOKEN_INVALID) notify_register_check(TFLowerInstallSettingsChangedNotification, &token);

		// Without a working token, read the file every time.
		int changed = 1;
		if (token != NOTIFY_TOKEN_INVALID && notify_check(token, &changed) != NOTIFY_STATUS_OK) changed = 1;

		if (changed || !settings) settings = [[self alloc] initWithDictionary:TFLowerInstallReadSettings()];

		return settings;
	}
}

+ (id)valueForKey:(NSString *)key {
	return TFLowerInstallReadSettings()[key];
}

+ (BOOL)saveValue:(id)value forKey:(NSString *)key {
	NSMutableDictionary *settings = [TFLowerInstallReadSettings() mutableCopy];
	settings[key] = value;

	if (![settings writeToURL:TFLowerInstallSettingsURL() error:nil]) return NO;

	notify_post(TFLowerInstallSettingsChangedNotification);

	return YES;
}

+ (BOOL)isValidVersion:(NSString *)version {
	if (![version isKindOfClass:NSString.class]) return NO;

	return [version rangeOfString:@"^[0-9]+(\\.[0-9]+){0,2}$" options:NSRegularExpressionSearch].location != NSNotFound;
}

@end
