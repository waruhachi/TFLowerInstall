#import "TFLowerInstallRootListController.h"

static NSString *const TFLowerInstallInstallGroupID = @"installGroup";

@implementation TFLowerInstallRootListController {
	NSArray<PSSpecifier *> *_installSpecifiers;
}

- (NSArray *)specifiers {
	if (_specifiers) return _specifiers;

	NSMutableArray *specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
	NSUInteger start = [specifiers indexOfObjectPassingTest:^BOOL(PSSpecifier *specifier, NSUInteger index, BOOL *stop) {
		return [specifier.identifier isEqualToString:TFLowerInstallInstallGroupID];
	}];

	if (start != NSNotFound) {
		NSRange range = NSMakeRange(start, specifiers.count - start);
		_installSpecifiers = [specifiers subarrayWithRange:range];
		if (![self isTweakEnabled]) [specifiers removeObjectsInRange:range];
	}

	_specifiers = specifiers;

	return _specifiers;
}

- (void)viewWillDisappear:(BOOL)animated {
	// The version row only saves once it stops editing.
	[self.view endEditing:YES];

	[super viewWillDisappear:animated];
}

- (id)readPreferenceValue:(PSSpecifier *)specifier {
	return [TFLowerInstallSettings valueForKey:[specifier propertyForKey:@"key"]] ?: [specifier propertyForKey:@"default"];
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
	NSString *key = [specifier propertyForKey:@"key"];

	if ([key isEqualToString:TFLowerInstallVersionKey]) {
		value = [value stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet] ?: @"";

		if ([value length] && ![TFLowerInstallSettings isValidVersion:value]) {
			[self showAlertWithTitle:@"Invalid iOS Version" message:@"Enter a version like 18.0, or leave it blank."];
			[self reloadSpecifier:specifier];
			return;
		}
	}

	if (![TFLowerInstallSettings saveValue:value forKey:key]) {
		[self showAlertWithTitle:@"Couldn't Save Settings" message:@"Reinstall TFLowerInstall and try again."];
		[self reloadSpecifier:specifier];
		return;
	}

	if ([key isEqualToString:TFLowerInstallEnabledKey]) [self updateInstallSpecifiers];
}

- (BOOL)isTweakEnabled {
	return [[TFLowerInstallSettings valueForKey:TFLowerInstallEnabledKey] boolValue];
}

- (void)updateInstallSpecifiers {
	BOOL enabled = [self isTweakEnabled];
	BOOL visible = [self specifierForID:TFLowerInstallInstallGroupID] != nil;
	if (enabled == visible) return;

	if (enabled) {
		[self insertContiguousSpecifiers:_installSpecifiers afterSpecifierID:TFLowerInstallEnabledKey animated:YES];
	} else {
		[self removeContiguousSpecifiers:_installSpecifiers animated:YES];
	}
}

- (void)showAlertWithTitle:(NSString *)title message:(NSString *)message {
	UIAlertController *alert = [UIAlertController alertControllerWithTitle:[self localizedString:title] message:[self localizedString:message] preferredStyle:UIAlertControllerStyleAlert];
	[alert addAction:[UIAlertAction actionWithTitle:[self localizedString:@"OK"] style:UIAlertActionStyleDefault handler:nil]];

	[self presentViewController:alert animated:YES completion:nil];
}

- (NSString *)localizedString:(NSString *)string {
	return [[NSBundle bundleForClass:self.class] localizedStringForKey:string value:nil table:@"Root"];
}

@end
