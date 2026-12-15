# ============================================================
#  WUIYNLCHEAT — Free Fire VN HUD (越狱, 独立 App)
#  逆向自 DOLONG 5.1 (com.dolong.ffvn / FFVN-MON)
#  构建: THEOS=/opt/theos make package FINALPACKAGE=1
# ============================================================
TARGET := iphone:clang:latest:15.0
ARCHS  := arm64
DEBUG  := 0
FINALPACKAGE := 1

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = WUIYNLCHEAT

WUIYNLCHEAT_FILES := \
	App/main.mm \
	App/HUDMainApplication.mm \
	App/HUDMainWindow.mm \
	App/HUDViewController.mm \
	UI/ModMenuController.mm \
	UI/ToggleRow.mm \
	Core/Settings.mm \
	Core/KernelBridge.mm \
	Core/ProcessManager.mm \
	Core/ModuleScanner.mm \
	Core/RemoteInjector.mm \
	ESP/ESPRenderer.mm

WUIYNLCHEAT_FRAMEWORKS := UIKit Foundation CoreFoundation CoreGraphics QuartzCore \
	Security IOKit SystemConfiguration
WUIYNLCHEAT_PRIVATE_FRAMEWORKS := BackBoardServices SpringBoardServices GraphicsServices

WUIYNLCHEAT_CFLAGS := -fobjc-arc -O2 \
	-I$(THEOS_PROJECT_DIR)/Core -I$(THEOS_PROJECT_DIR)/ESP -I$(THEOS_PROJECT_DIR)/UI

# 四段位置无关代码由 scripts/build_remote.sh 预先生成，链接期塞进 __TEXT
REMOTE_DIR := $(THEOS_PROJECT_DIR)/build/remote
WUIYNLCHEAT_LDFLAGS := \
	-Wl,-sectcreate,__TEXT,__autofire,$(REMOTE_DIR)/autofire.bin \
	-Wl,-sectcreate,__TEXT,__ghost,$(REMOTE_DIR)/ghost.bin \
	-Wl,-sectcreate,__TEXT,__playermodes,$(REMOTE_DIR)/playermodes.bin \
	-Wl,-sectcreate,__TEXT,__silent,$(REMOTE_DIR)/silent.bin

WUIYNLCHEAT_CODESIGN_FLAGS := -S$(THEOS_PROJECT_DIR)/Resources/entitlements.plist
WUIYNLCHEAT_INSTALL_PATH := /Applications
WUIYNLCHEAT_INFOPLIST := $(THEOS_PROJECT_DIR)/App/Info.plist

before-all::
	@$(THEOS_PROJECT_DIR)/scripts/build_remote.sh

after-install::
	install.exec "killall -9 WUIYNLCHEAT 2>/dev/null || true"

include $(THEOS_MAKE_PATH)/application.mk

package::
	@$(THEOS_PROJECT_DIR)/scripts/make_tipa.sh
