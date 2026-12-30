#import "../TFLowerInstall.h"

static NSString *TFLowerInstallOSVersion(MIBundle *bundle, NSString *minimumVersion, NSString *osVersion) {
	TFLowerInstallSettings *settings = [TFLowerInstallSettings currentSettings];
	if (!settings.enabled || !settings.forceInstall || !osVersion) return osVersion;

	// A watch app's minimum is a watchOS version.
	if (bundle.isWatchApp) return osVersion;

	NSString *version = settings.version ?: minimumVersion;
	if (!version) return osVersion;

	return [version compare:osVersion options:NSNumericSearch] == NSOrderedDescending ? version : osVersion;
}

%group TFLowerInstallInstalld

%hook MIBundle

- (BOOL)_isMinimumOSVersion:(NSString *)minimumVersion applicableToOSVersion:(NSString *)osVersion requiredOS:(unsigned long long)requiredOS error:(NSError **)error {
	return %orig(minimumVersion, TFLowerInstallOSVersion(self, minimumVersion, osVersion), requiredOS, error);
}

%end

%end

// iOS 14 has no requiredOS argument.
%group TFLowerInstallInstalldLegacy

%hook MIBundle

- (BOOL)isMinimumOSVersion:(NSString *)minimumVersion applicableToOSVersion:(NSString *)osVersion error:(NSError **)error {
	return %orig(minimumVersion, TFLowerInstallOSVersion(self, minimumVersion, osVersion), error);
}

%end

%end

void TFLowerInstallInstalldInstallHooks(void) {
	Class bundleClass = %c(MIBundle);

	if ([bundleClass instancesRespondToSelector:@selector(_isMinimumOSVersion:applicableToOSVersion:requiredOS:error:)]) {
		%init(TFLowerInstallInstalld);
	} else if ([bundleClass instancesRespondToSelector:@selector(isMinimumOSVersion:applicableToOSVersion:error:)]) {
		%init(TFLowerInstallInstalldLegacy);
	}
}
