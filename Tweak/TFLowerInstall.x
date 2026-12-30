#import "TFLowerInstall.h"

%ctor {
	@autoreleasepool {
		if ([NSProcessInfo.processInfo.processName isEqualToString:@"installd"]) {
			TFLowerInstallInstalldInstallHooks();
		} else {
			TFLowerInstallTestFlightInstallHooks();
		}
	}
}
