/**
 * BridgeSupport.m
 * Support for T2 bridge chip communication
 *
 * Uses private frameworks:
 * - RemoteServiceDiscovery
 * - RemoteXPC
 */

#import "BridgeSupport.h"

// External declarations for RemoteServiceDiscovery/RemoteXPC
typedef void *remote_device_t;
typedef void *xpc_remote_connection_t;

extern remote_device_t remote_device_copy_unique_of_type(const char *type, void *options);
extern int remote_device_get_state(remote_device_t device);
extern void remote_device_set_connected_callback(remote_device_t device, void *queue, void (^callback)(remote_device_t));
extern void remote_device_set_disconnected_callback(remote_device_t device, void *queue, void (^callback)(remote_device_t));
extern void *remote_device_copy_property(remote_device_t device, const char *property);
extern void *remote_device_copy_service(remote_device_t device, const char *service);

extern xpc_remote_connection_t xpc_remote_connection_create_with_remote_service(remote_device_t device, const char *service, void *queue);
extern void xpc_remote_connection_set_event_handler(xpc_remote_connection_t conn, void (^handler)(void *event));
extern void xpc_remote_connection_activate(xpc_remote_connection_t conn);
extern void xpc_remote_connection_cancel(xpc_remote_connection_t conn);
extern void *xpc_remote_connection_send_message_with_reply_sync(xpc_remote_connection_t conn, void *message);

@implementation BridgeSupport {
    remote_device_t _bridgeDevice;
    xpc_remote_connection_t _remoteConnection;
    dispatch_queue_t _bridgeQueue;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _bridgeQueue = dispatch_queue_create("com.apple.fmm.bridge", DISPATCH_QUEUE_SERIAL);
    }
    return self;
}

- (void)testBridge {
    // Get the bridge device (T2 chip)
    // Type is "bridge" for T2 Macs
    _bridgeDevice = remote_device_copy_unique_of_type("bridge", NULL);

    if (!_bridgeDevice) {
        NSLog(@"No bridge device found (not a T2 Mac?)");
        return;
    }

    // Check device state
    int state = remote_device_get_state(_bridgeDevice);
    NSLog(@"Bridge device state: %d", state);

    // Set up callbacks for connect/disconnect
    __weak typeof(self) weakSelf = self;

    remote_device_set_connected_callback(_bridgeDevice, (__bridge void *)_bridgeQueue,
        ^(remote_device_t device) {
            NSLog(@"Bridge device connected");
            [weakSelf onBridgeConnected:device];
        });

    remote_device_set_disconnected_callback(_bridgeDevice, (__bridge void *)_bridgeQueue,
        ^(remote_device_t device) {
            NSLog(@"Bridge device disconnected");
            [weakSelf onBridgeDisconnected:device];
        });

    // If already connected, trigger the callback manually
    if (state == 2) { // Connected state
        [self onBridgeConnected:_bridgeDevice];
    }
}

- (void)onBridgeConnected:(remote_device_t)device {
    NSLog(@"Setting up remote XPC connection to bridge...");

    // Create XPC connection to FMM service on bridge
    _remoteConnection = xpc_remote_connection_create_with_remote_service(
        device,
        "com.apple.icloud.findmydeviced",
        (__bridge void *)_bridgeQueue
    );

    if (!_remoteConnection) {
        NSLog(@"Failed to create remote connection");
        return;
    }

    // Set event handler
    xpc_remote_connection_set_event_handler(_remoteConnection, ^(void *event) {
        NSLog(@"Received event from bridge: %p", event);
    });

    // Activate the connection
    xpc_remote_connection_activate(_remoteConnection);

    NSLog(@"Bridge connection activated");
}

- (void)onBridgeDisconnected:(remote_device_t)device {
    NSLog(@"Bridge disconnected, cleaning up...");

    if (_remoteConnection) {
        xpc_remote_connection_cancel(_remoteConnection);
        _remoteConnection = NULL;
    }
}

- (void)dealloc {
    if (_remoteConnection) {
        xpc_remote_connection_cancel(_remoteConnection);
    }
}

@end
