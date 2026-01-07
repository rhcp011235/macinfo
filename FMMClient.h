/**
 * FMMClient.h
 * Find My Mac Client - Command line interface for FMM operations
 *
 * This class provides commands to interact with Apple's Find My Mac
 * infrastructure using private frameworks.
 */

#import "CLTool.h"

NS_ASSUME_NONNULL_BEGIN

@interface FMMClient : CLTool

@property (nonatomic, strong) dispatch_semaphore_t sem;

#pragma mark - Timeout Helpers

/**
 * Default timeout (5 seconds).
 */
- (dispatch_time_t)timeout;

/**
 * Timeout with custom seconds.
 */
- (dispatch_time_t)timeoutWithSeconds:(NSUInteger)seconds;

#pragma mark - Bridge Operations

/**
 * Test communication with the T2/bridge chip.
 */
- (void)testBridge;

/**
 * Get the bridge account information.
 */
- (void)getBridgeAccount;

/**
 * Check if device has a Secure Enclave Processor (SOC).
 */
- (void)hasSOC;

/**
 * Print bridge identifiers.
 */
- (void)printBridgeIdentifiers;

/**
 * Print secure boot status.
 */
- (void)printSecureBootStatus;

#pragma mark - FMM Account Operations

/**
 * Get the current FMM account (synchronous).
 */
- (void)getFMMAccount;

/**
 * Get the current FMM account (asynchronous).
 */
- (void)getFMMAccountAsync;

/**
 * Remove an FMM account by username (synchronous).
 */
- (void)removeFMMAccount:(NSArray *)args;

/**
 * Remove an FMM account by username (asynchronous).
 */
- (void)removeFMMAccountAsync:(NSArray *)args;

/**
 * Clear all FMM accounts.
 */
- (void)clearFMMAccounts;

/**
 * Check if device has an FMM account.
 */
- (void)hasFMMAccount;

/**
 * Disable FMM using a bad/dummy authentication token.
 */
- (void)disableFMMWithBadAuth;

#pragma mark - Activation Lock Operations

/**
 * Check if device is Activation Lock capable.
 */
- (void)isActivationLockCapable;

/**
 * Check if device is currently Activation Locked.
 */
- (void)isActivationLocked;

/**
 * Enable Activation Lock.
 */
- (void)enableActivationLock;

/**
 * Get Activation Lock info for unlock operation.
 */
- (void)getActivationLockInfoForUnlock:(NSArray *)args;

/**
 * Get Activation Lock info for validation.
 */
- (void)getActivationLockInfoForValidation:(NSArray *)args;

/**
 * Validate an Activation Lock token.
 */
- (void)validateActivationLock:(NSArray *)args;

/**
 * Remove Activation Lock via iCloud.
 */
- (void)removeActivationLockICloud:(NSArray *)args;

/**
 * Remove Activation Lock via Neem (Apple's internal system).
 */
- (void)removeActivationLockNeem:(NSArray *)args;

/**
 * Remove Activation Lock for managed devices (MDM).
 */
- (void)removeActivationLockManaged:(NSArray *)args;

#pragma mark - Device Operations

/**
 * Trigger device obliteration (erase all content and settings).
 */
- (void)triggerObliterate;

/**
 * Clear embedded system (T2 chip).
 */
- (void)clearEmbeddedSystem;

/**
 * Print NVRAM plist contents.
 */
- (void)printNvramPlist;

/**
 * Delete the FMM GUID from NVRAM.
 */
- (void)deleteFMMGuid;

/**
 * Print FMM preferences.
 */
- (void)printPrefs;

#pragma mark - Lost Mode Operations

/**
 * Check if device needs Lost Mode exit authentication.
 */
- (void)needsLostModeExitAuth;

/**
 * Attempt Lost Mode exit with bad token.
 */
- (void)lostModeExitAuthWithBadToken;

/**
 * Initiate Lost Mode exit authentication flow.
 */
- (void)initiateLostModeExitAuth;

/**
 * Drop the unlock token.
 */
- (void)dropUnlockToken;

#pragma mark - User Operations

/**
 * Get UUID for current user.
 */
- (void)uuidForCurrentUser;

/**
 * Simulate resume cards from a specific user.
 */
- (void)simulateResumeCardsFromUser:(NSArray *)args;

/**
 * Reset resume cards simulation.
 */
- (void)resetResumeCardsSimulation;

/**
 * Check if should resume cards for current user.
 */
- (void)shouldResumeCardsForCurrentUser;

#pragma mark - Credential Operations

/**
 * Check if should prompt for credentials during device activation.
 */
- (void)shouldPromptForCredentialsForDeviceActivation;

/**
 * Check if device has valid owner credentials.
 */
- (void)hasValidDeviceOwnerCredentials;

/**
 * Update device owner credentials.
 */
- (void)updateDeviceOwnerCredentials;

#pragma mark - Utility

/**
 * Generate dummy FMiP app signing data.
 */
- (void)dummyFMiPAppSigningData;

/**
 * Check if running as root user.
 */
- (BOOL)isRootUser;

/**
 * Convert paths to user-local paths.
 */
- (NSArray *)_userLocalPathsForPaths:(NSArray *)paths;

@end

NS_ASSUME_NONNULL_END
