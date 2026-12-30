#import "../TFLowerInstall.h"

static BOOL TFLowerInstallEnabled(void) {
	return [TFLowerInstallSettings currentSettings].enabled;
}

%group TFLowerInstallBuildState

%hook TFAppBuild

// 0 means compatible. tf_isBuildInstallable and tf_isAppCompatible both read this.
- (unsigned long long)compatibilityState {
	return TFLowerInstallEnabled() ? 0 : %orig;
}

%end

%end

%group TFLowerInstallBuildFlags

%hook TFAppBuild

- (BOOL)compatible {
	return TFLowerInstallEnabled() ? YES : %orig;
}

- (BOOL)platformCompatible {
	return TFLowerInstallEnabled() ? YES : %orig;
}

- (BOOL)minOSCompatible {
	return TFLowerInstallEnabled() ? YES : %orig;
}

- (BOOL)hardwareCompatible {
	return TFLowerInstallEnabled() ? YES : %orig;
}

%end

%end

%group TFLowerInstallApp

%hook TFApp

- (BOOL)previouslyTested {
	return TFLowerInstallEnabled() ? NO : %orig;
}

%end

%end

%group TFLowerInstallAppContext

%hook OASAppContext

- (BOOL)containsCompatibleBuild {
	return TFLowerInstallEnabled() ? YES : %orig;
}

%end

%end

%group TFLowerInstallWatch

%hookf(BOOL, tf_doesBuildRequireCompatibleWatch, TFAppBuild *build) {
	return TFLowerInstallEnabled() ? NO : %orig;
}

%end

void TFLowerInstallTestFlightInstallHooks(void) {
	Class buildClass = %c(TFAppBuild);
	if (!buildClass) return;

	if ([buildClass instancesRespondToSelector:@selector(compatibilityState)]) %init(TFLowerInstallBuildState);

	if ([buildClass instancesRespondToSelector:@selector(compatible)] &&
		[buildClass instancesRespondToSelector:@selector(platformCompatible)] &&
		[buildClass instancesRespondToSelector:@selector(minOSCompatible)] &&
		[buildClass instancesRespondToSelector:@selector(hardwareCompatible)]) {
		%init(TFLowerInstallBuildFlags);
	}

	if ([%c(TFApp) instancesRespondToSelector:@selector(previouslyTested)]) %init(TFLowerInstallApp);
	if ([%c(OASAppContext) instancesRespondToSelector:@selector(containsCompatibleBuild)]) %init(TFLowerInstallAppContext);

	MSImageRef services = MSGetImageByName(class_getImageName(buildClass));
	void *requiresWatch = services ? MSFindSymbol(services, "_tf_doesBuildRequireCompatibleWatch") : NULL;
	if (requiresWatch) %init(TFLowerInstallWatch, tf_doesBuildRequireCompatibleWatch = requiresWatch);
}
