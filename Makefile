# Makefile for macinfo
#
# Note: This requires private Apple frameworks that are not publicly available.
# Building will fail without access to:
# - BiometricKit.framework
# - FMCore.framework
# - FMCoreLite.framework
# - FindMyDevice.framework
# - FindMyMac.framework
# - NearField.framework
# - RemoteServiceDiscovery.framework
# - RemoteXPC.framework

CC = clang
OBJC_FLAGS = -fobjc-arc -fmodules

# Frameworks
FRAMEWORKS = -framework Foundation \
             -framework IOKit \
             -framework LocalAuthentication \
             -framework CoreFoundation

# Private frameworks (requires SDK access)
PRIVATE_FRAMEWORKS = -F/System/Library/PrivateFrameworks \
                     -framework BiometricKit \
                     -framework FMCore \
                     -framework FMCoreLite \
                     -framework FindMyDevice \
                     -framework FindMyMac \
                     -framework NearField \
                     -framework RemoteServiceDiscovery \
                     -framework RemoteXPC

# Source files
SOURCES = main.m \
          CLTool.m \
          FMMClient.m \
          EmbeddedOSSupport.m \
          BridgeSupport.m

# Output
TARGET = macinfo

# Architectures
ARCHS = -arch x86_64 -arch arm64e

.PHONY: all clean

all: $(TARGET)

$(TARGET): $(SOURCES)
	$(CC) $(OBJC_FLAGS) $(ARCHS) $(FRAMEWORKS) $(PRIVATE_FRAMEWORKS) -o $@ $^

# Build without private frameworks (will have missing symbols)
stub: $(SOURCES)
	$(CC) $(OBJC_FLAGS) $(ARCHS) $(FRAMEWORKS) -o $(TARGET)_stub $^ 2>/dev/null || true

clean:
	rm -f $(TARGET) $(TARGET)_stub
