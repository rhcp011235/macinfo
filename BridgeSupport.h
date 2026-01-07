/**
 * BridgeSupport.h
 * Support for T2 bridge chip communication
 *
 * Uses RemoteServiceDiscovery and RemoteXPC frameworks
 * to communicate with the T2 chip on Macs.
 */

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface BridgeSupport : NSObject

/**
 * Test communication with the T2 bridge chip.
 * Sets up callbacks for connect/disconnect events.
 */
- (void)testBridge;

@end

NS_ASSUME_NONNULL_END
