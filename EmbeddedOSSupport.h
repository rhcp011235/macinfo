/**
 * EmbeddedOSSupport.h
 * Support for embedded OS operations (T2 chip, biometrics)
 */

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface EmbeddedOSSupport : NSObject

/**
 * Clear the embedded system (T2 chip state).
 */
- (void)clearEmbeddedSystem;

/**
 * Disable biometric authentication (Touch ID/Face ID).
 * Uses BiometricKit private framework.
 */
- (nullable NSError *)disableBiometricID;

/**
 * Get the current biometric lock state.
 * @return NSNumber with boolean value indicating lock state
 */
- (nullable NSNumber *)bioLockState;

@end

NS_ASSUME_NONNULL_END
