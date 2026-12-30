TWEAK_NAME = TFLowerInstall

$(TWEAK_NAME)_FILES = $(TWEAK_NAME).x $(wildcard TFLowerInstallHooks/*.x) $(wildcard ../Shared/*.m)
$(TWEAK_NAME)_CFLAGS = -fobjc-arc

ifeq ($(THEOS_PACKAGE_SCHEME),)
$(TWEAK_NAME)_CFLAGS += -fno-ptrauth-objc-class-ro
endif

include $(THEOS)/makefiles/common.mk
include $(THEOS_MAKE_PATH)/tweak.mk
