ARCHS = armv7 arm64
TARGET = iphone:clang:9.3:5.0
include $(THEOS)/makefiles/common.mk

TWEAK_NAME = TroMouse
TroMouse_FILES = Tweak.x
TroMouse_FRAMEWORKS = UIKit CoreFoundation

include $(THEOS_MAKE_PATH)/tweak.mk
