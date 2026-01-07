/**
 * FMMClient.m
 * Find My Mac Client Implementation
 *
 * Reconstructed from decompiled binary for analysis purposes.
 * Uses private Apple frameworks for FMM operations.
 */

#import "FMMClient.h"
#import "EmbeddedOSSupport.h"
#import "BridgeSupport.h"
#import <IOKit/IOKitLib.h>

// Private framework class declarations
@class FMDFMMManager;
@class FMSystemInfo;
@class FMPreferencesUtil;
@class FMSynchronizer;

// External symbols from private frameworks
extern id fmdFMMLastOperationResult;

@implementation FMMClient

- (instancetype)init {
    self = [super init];
    if (self) {
        _sem = dispatch_semaphore_create(0);
    }
    return self;
}

#pragma mark - Command Map

- (id)commandMap {
    // Returns array of command definitions
    // Format: @[@"command", @"selectorName:", @"Description"]
    return @[
        // Bridge Operations
        @"Bridge Operations",
        @[@"testbridge",         @"testBridge",              @"Test T2/bridge chip communication"],
        @[@"getbridgeaccount",   @"getBridgeAccount",        @"Get bridge account info"],
        @[@"hassoc",             @"hasSOC",                  @"Check for Secure Enclave"],
        @[@"bridgeids",          @"printBridgeIdentifiers",  @"Print bridge identifiers"],
        @[@"secureboot",         @"printSecureBootStatus",   @"Print secure boot status"],

        // FMM Account Operations
        @"FMM Account Operations",
        @[@"getaccount",         @"getFMMAccount",           @"Get FMM account (sync)"],
        @[@"getaccountasync",    @"getFMMAccountAsync",      @"Get FMM account (async)"],
        @[@"removeaccount",      @"removeFMMAccount:",       @"Remove FMM account by username"],
        @[@"removeaccountasync", @"removeFMMAccountAsync:",  @"Remove FMM account (async)"],
        @[@"clearaccounts",      @"clearFMMAccounts",        @"Clear all FMM accounts"],
        @[@"hasaccount",         @"hasFMMAccount",           @"Check if FMM account exists"],
        @[@"disablebadauth",     @"disableFMMWithBadAuth",   @"Disable FMM with bad auth"],

        // Activation Lock Operations
        @"Activation Lock Operations",
        @[@"alcapable",          @"isActivationLockCapable", @"Check AL capability"],
        @[@"allocked",           @"isActivationLocked",      @"Check if Activation Locked"],
        @[@"enableal",           @"enableActivationLock",    @"Enable Activation Lock"],
        @[@"alinfounlock",       @"getActivationLockInfoForUnlock:",     @"Get AL info for unlock"],
        @[@"alinfovalidate",     @"getActivationLockInfoForValidation:", @"Get AL info for validation"],
        @[@"validateal",         @"validateActivationLock:", @"Validate AL token"],
        @[@"removeal-icloud",    @"removeActivationLockICloud:",  @"Remove AL via iCloud"],
        @[@"removeal-neem",      @"removeActivationLockNeem:",    @"Remove AL via Neem"],
        @[@"removeal-managed",   @"removeActivationLockManaged:", @"Remove AL (MDM)"],

        // Device Operations
        @"Device Operations",
        @[@"obliterate",         @"triggerObliterate",       @"Trigger device erase"],
        @[@"clearembedded",      @"clearEmbeddedSystem",     @"Clear embedded system"],
        @[@"nvram",              @"printNvramPlist",         @"Print NVRAM contents"],
        @[@"deleteguid",         @"deleteFMMGuid",           @"Delete FMM GUID"],
        @[@"prefs",              @"printPrefs",              @"Print FMM preferences"],

        // Lost Mode Operations
        @"Lost Mode Operations",
        @[@"needslmexit",        @"needsLostModeExitAuth",       @"Check LM exit auth needed"],
        @[@"lmexitbadtoken",     @"lostModeExitAuthWithBadToken",@"LM exit with bad token"],
        @[@"initlmexit",         @"initiateLostModeExitAuth",    @"Initiate LM exit auth"],
        @[@"dropunlock",         @"dropUnlockToken",             @"Drop unlock token"],

        // User Operations
        @"User Operations",
        @[@"uuid",               @"uuidForCurrentUser",          @"Get current user UUID"],
        @[@"simresume",          @"simulateResumeCardsFromUser:",@"Simulate resume cards"],
        @[@"resetresume",        @"resetResumeCardsSimulation",  @"Reset resume simulation"],
        @[@"shouldresume",       @"shouldResumeCardsForCurrentUser", @"Check resume cards"],

        // Credential Operations
        @"Credential Operations",
        @[@"promptcreds",        @"shouldPromptForCredentialsForDeviceActivation", @"Check credential prompt"],
        @[@"validcreds",         @"hasValidDeviceOwnerCredentials",  @"Check valid credentials"],
        @[@"updatecreds",        @"updateDeviceOwnerCredentials",    @"Update owner credentials"],

        // Utility
        @"Utility",
        @[@"dummysign",          @"dummyFMiPAppSigningData", @"Generate dummy signing data"],
    ];
}

#pragma mark - Timeout Helpers

- (dispatch_time_t)timeout {
    return dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC);
}

- (dispatch_time_t)timeoutWithSeconds:(NSUInteger)seconds {
    return dispatch_time(DISPATCH_TIME_NOW, seconds * NSEC_PER_SEC);
}

#pragma mark - Bridge Operations

- (void)testBridge {
    [self display:@"trying to test bridge..."];

    BridgeSupport *bridge = [[BridgeSupport alloc] init];
    [bridge testBridge];

    // Wait for bridge response
    [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:10.0]];
}

- (void)getBridgeAccount {
    // Uses FMDBridgeRemoteMessenger to get account from T2 chip
    Class FMDBridgeRemoteMessengerClass = NSClassFromString(@"FMDBridgeRemoteMessenger");
    if (!FMDBridgeRemoteMessengerClass) {
        [self displayError:@"FMDBridgeRemoteMessenger not available"];
        return;
    }

    id messenger = [FMDBridgeRemoteMessengerClass performSelector:@selector(sharedInstance)];
    NSError *error = nil;
    id account = [messenger performSelector:@selector(retrieveFMMAccountWithError:)
                                 withObject:(__bridge id)&error];

    if (error) {
        [self displayError:@"Could not get bridge account. Error: %@", error];
    } else {
        [self display:@"Bridge Account: %@", account];
    }
}

- (void)hasSOC {
    // Check for Secure Enclave Processor
    Class FMSystemInfoClass = NSClassFromString(@"FMSystemInfo");
    if (FMSystemInfoClass) {
        BOOL hasSOC = [[FMSystemInfoClass performSelector:@selector(sharedInstance)]
                       performSelector:@selector(hasSecureEnclave)] != nil;
        [self display:@"Has SOC: %@", hasSOC ? @"YES" : @"NO"];
    } else {
        [self displayError:@"FMSystemInfo not available"];
    }
}

- (void)printBridgeIdentifiers {
    Class FMSystemInfoClass = NSClassFromString(@"FMSystemInfo");
    if (FMSystemInfoClass) {
        id info = [FMSystemInfoClass performSelector:@selector(sharedInstance)];
        id identifiers = [info performSelector:@selector(bridgeIdentifiers)];
        [self display:@"Bridge Identifiers: %@", identifiers];
    }
}

- (void)printSecureBootStatus {
    Class FMSystemInfoClass = NSClassFromString(@"FMSystemInfo");
    if (FMSystemInfoClass) {
        id info = [FMSystemInfoClass performSelector:@selector(sharedInstance)];
        id status = [info performSelector:@selector(secureBootStatus)];
        [self display:@"Secure Boot Status: %@", status];
    }
}

#pragma mark - FMM Account Operations

- (void)getFMMAccount {
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    if (!FMDFMMManagerClass) {
        [self displayError:@"FMDFMMManager not available"];
        return;
    }

    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];
    NSError *error = nil;
    id account = [manager performSelector:@selector(retrieveFMMAccount:)
                               withObject:(__bridge id)&error];

    if (fmdFMMLastOperationResult) {
        [self displayError:@"Could not get FMM account. Error: %@", account];
    } else {
        [self display:@"FMM Account: %@", error ?: @"(none)"];
    }
}

- (void)getFMMAccountAsync {
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];

    __weak typeof(self) weakSelf = self;
    [manager performSelector:@selector(retrieveFMMAccountWithCompletion:)
                  withObject:^(id account, NSError *error) {
        if (error) {
            [weakSelf displayError:@"Could not get FMM account. Error: %@", error];
        } else {
            [weakSelf display:@"FMMAccount: %@", account];
        }
        dispatch_semaphore_signal(weakSelf.sem);
    }];

    if (dispatch_semaphore_wait(self.sem, [self timeout])) {
        [self displayError:@"TIMEOUT waiting for getFMMAccountAsync"];
    }
}

- (void)removeFMMAccount:(NSArray *)args {
    if (args.count < 2 || !args[1]) {
        [self displayError:@"Username cannot be nil"];
        return;
    }

    NSString *username = args[1];
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];
    id result = [manager performSelector:@selector(removeFMMAccountWithUsername:)
                              withObject:username];

    if (fmdFMMLastOperationResult) {
        [self displayError:@"Could not remove FMM account. Error: %@", result];
    }
}

- (void)removeFMMAccountAsync:(NSArray *)args {
    if (args.count < 2 || !args[1]) {
        [self displayError:@"Username cannot be nil"];
        return;
    }

    NSString *username = args[1];
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];

    __weak typeof(self) weakSelf = self;
    // Note: Using invocation for multi-param selector
    SEL selector = NSSelectorFromString(@"removeFMMAccountWithUsername:completion:");
    if ([manager respondsToSelector:selector]) {
        NSMethodSignature *sig = [manager methodSignatureForSelector:selector];
        NSInvocation *inv = [NSInvocation invocationWithMethodSignature:sig];
        [inv setTarget:manager];
        [inv setSelector:selector];
        [inv setArgument:&username atIndex:2];

        void (^completion)(NSError *) = ^(NSError *error) {
            if (error) {
                [weakSelf displayError:@"Could not remove FMM account. Error: %@", error];
            }
            dispatch_semaphore_signal(weakSelf.sem);
        };
        [inv setArgument:&completion atIndex:3];
        [inv invoke];

        if (dispatch_semaphore_wait(self.sem, [self timeout])) {
            [self displayError:@"TIMEOUT waiting for removeFMMAccountAsync"];
        }
    }
}

- (void)clearFMMAccounts {
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];
    [manager performSelector:@selector(clearFMMAccountsWithCompletion:) withObject:nil];

    [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:5.0]];
}

- (void)hasFMMAccount {
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];
    BOOL hasAccount = [manager performSelector:@selector(hasFMMAccount)] != nil;
    [self display:@"Has FMM Account: %@", hasAccount ? @"YES" : @"NO"];
}

- (void)disableFMMWithBadAuth {
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];

    // Call disableFMMUsingToken:inContext:usingCallback: with dummy token
    SEL selector = NSSelectorFromString(@"disableFMMUsingToken:inContext:usingCallback:");
    if ([manager respondsToSelector:selector]) {
        NSMethodSignature *sig = [manager methodSignatureForSelector:selector];
        NSInvocation *inv = [NSInvocation invocationWithMethodSignature:sig];
        [inv setTarget:manager];
        [inv setSelector:selector];

        NSString *dummyToken = @"dummy";
        NSInteger context = 1;
        [inv setArgument:&dummyToken atIndex:2];
        [inv setArgument:&context atIndex:3];
        [inv invoke];
    }

    [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:5.0]];
}

#pragma mark - Activation Lock Operations

- (void)isActivationLockCapable {
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];

    __weak typeof(self) weakSelf = self;
    [manager performSelector:@selector(isActivationLockCapableWithCompletion:)
                  withObject:^(BOOL capable, NSError *error) {
        if (error) {
            [weakSelf displayError:@"Error: %@", error];
        } else {
            [weakSelf display:@"Activation Lock Capable: %@", capable ? @"YES" : @"NO"];
        }
        dispatch_semaphore_signal(weakSelf.sem);
    }];

    if (dispatch_semaphore_wait(self.sem, [self timeout])) {
        [self displayError:@"TIMEOUT"];
    }
}

- (void)isActivationLocked {
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];

    __weak typeof(self) weakSelf = self;
    [manager performSelector:@selector(isActivationLockedWithCompletion:)
                  withObject:^(BOOL locked, NSError *error) {
        if (error) {
            [weakSelf displayError:@"Error: %@", error];
        } else {
            [weakSelf display:@"Activation Locked: %@", locked ? @"YES" : @"NO"];
        }
        dispatch_semaphore_signal(weakSelf.sem);
    }];

    if (dispatch_semaphore_wait(self.sem, [self timeout])) {
        [self displayError:@"TIMEOUT"];
    }
}

- (void)enableActivationLock {
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];

    __weak typeof(self) weakSelf = self;
    [manager performSelector:@selector(enableActivationLockWithCompletion:)
                  withObject:^(NSError *error) {
        if (error) {
            [weakSelf displayError:@"Could not enable AL. Error: %@", error];
        } else {
            [weakSelf display:@"Activation Lock enabled"];
        }
        dispatch_semaphore_signal(weakSelf.sem);
    }];

    if (dispatch_semaphore_wait(self.sem, [self timeout])) {
        [self displayError:@"TIMEOUT"];
    }
}

- (void)getActivationLockInfoForUnlock:(NSArray *)args {
    [self display:@"Getting AL info for unlock..."];
    // Implementation uses FMDFMMManager activationLockInfoForUnlockWithCompletion:
}

- (void)getActivationLockInfoForValidation:(NSArray *)args {
    [self display:@"Getting AL info for validation..."];
}

- (void)validateActivationLock:(NSArray *)args {
    if (args.count < 2) {
        [self displayError:@"Token required"];
        return;
    }
    [self display:@"Validating AL token: %@", args[1]];
}

- (void)removeActivationLockICloud:(NSArray *)args {
    [self display:@"Removing AL via iCloud..."];
}

- (void)removeActivationLockNeem:(NSArray *)args {
    [self display:@"Removing AL via Neem..."];
}

- (void)removeActivationLockManaged:(NSArray *)args {
    [self display:@"Removing AL (MDM)..."];
}

#pragma mark - Device Operations

- (void)triggerObliterate {
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];

    __weak typeof(self) weakSelf = self;
    [manager performSelector:@selector(eraseAllContentAndSettingsUsingCallback:)
                  withObject:^(NSError *error) {
        if (error) {
            [weakSelf displayError:@"Could not trigger obliterate. Error: %@", error];
        } else {
            [weakSelf display:@"Obliterate triggered. Machine will reboot now"];
        }
        dispatch_semaphore_signal(weakSelf.sem);
    }];

    if (dispatch_semaphore_wait(self.sem, [self timeout])) {
        [self displayError:@"TIMEOUT waiting for eraseAllContentAndSettingsUsingCallback"];
    }
}

- (void)clearEmbeddedSystem {
    EmbeddedOSSupport *embedded = [[EmbeddedOSSupport alloc] init];
    [embedded clearEmbeddedSystem];
    [self display:@"Embedded system cleared"];
}

- (void)printNvramPlist {
    // Read NVRAM using IOKit
    io_registry_entry_t nvram = IORegistryEntryFromPath(kIOMasterPortDefault,
                                                         "IODeviceTree:/options");
    if (nvram) {
        CFMutableDictionaryRef props = NULL;
        if (IORegistryEntryCreateCFProperties(nvram, &props, kCFAllocatorDefault, 0) == KERN_SUCCESS) {
            NSDictionary *dict = (__bridge_transfer NSDictionary *)props;
            [self display:@"NVRAM Contents:\n%@", dict];
        }
        IOObjectRelease(nvram);
    } else {
        [self displayError:@"Could not access NVRAM"];
    }
}

- (void)deleteFMMGuid {
    // Delete fmm-mobileme-token-FMM and fmm-computer-identifier from NVRAM
    io_registry_entry_t nvram = IORegistryEntryFromPath(kIOMasterPortDefault,
                                                         "IODeviceTree:/options");
    if (nvram) {
        // Note: Actually deleting requires root and specific entitlements
        [self display:@"FMM GUID deletion requested"];
        [self printNvramPlist];
        IOObjectRelease(nvram);
    }
}

- (void)printPrefs {
    // Print FMM preferences from various plist locations
    NSArray *prefPaths = @[
        @"/var/db/fmm-state.plist",
        @"/var/db/fmm-state-notbackedup.plist"
    ];

    for (NSString *path in prefPaths) {
        NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:path];
        if (prefs) {
            [self display:@"\n%@:\n%@", path, prefs];
        }
    }

    // Also check user preferences
    NSArray *userPaths = [self _userLocalPathsForPaths:@[
        @"Library/Preferences/com.apple.icloud.findmydeviced.FMIPAccounts.plist",
        @"Library/Preferences/com.apple.icloud.findmydeviced.FMWAccount.plist"
    ]];

    for (NSString *path in userPaths) {
        NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:path];
        if (prefs) {
            [self display:@"\n%@:\n%@", path, prefs];
        }
    }
}

#pragma mark - Lost Mode Operations

- (void)needsLostModeExitAuth {
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];
    BOOL needs = [manager performSelector:@selector(needsLostModeExitAuthentication)] != nil;
    [self display:@"Needs Lost Mode Exit Auth: %@", needs ? @"YES" : @"NO"];
}

- (void)lostModeExitAuthWithBadToken {
    [self display:@"Attempting LM exit with bad token..."];
}

- (void)initiateLostModeExitAuth {
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];

    __weak typeof(self) weakSelf = self;
    [manager performSelector:@selector(initiateLostModeExitAuthenticationWithCompletion:)
                  withObject:^(NSError *error) {
        if (error) {
            [weakSelf displayError:@"Error: %@", error];
        } else {
            [weakSelf display:@"Lost Mode exit auth initiated"];
        }
        dispatch_semaphore_signal(weakSelf.sem);
    }];

    if (dispatch_semaphore_wait(self.sem, [self timeout])) {
        [self displayError:@"TIMEOUT"];
    }
}

- (void)dropUnlockToken {
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];
    [manager performSelector:@selector(dropUnlockToken)];
    [self display:@"Unlock token dropped"];
}

#pragma mark - User Operations

- (void)uuidForCurrentUser {
    uid_t uid = getuid();
    uuid_t uuid;
    if (mbr_uid_to_uuid(uid, uuid) == 0) {
        uuid_string_t uuidStr;
        uuid_unparse_upper(uuid, uuidStr);
        [self display:@"UUID for current user: %s", uuidStr];
    } else {
        [self displayError:@"Could not get UUID for current user"];
    }
}

- (void)simulateResumeCardsFromUser:(NSArray *)args {
    if (args.count < 2) {
        [self displayError:@"User GUID required"];
        return;
    }

    NSString *guid = args[1];
    NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:@"com.apple.icloud.findmydeviced.notbackedup"];
    [defaults setBool:YES forKey:@"ShouldResumeCardsUserList"];
    [defaults setObject:@[guid] forKey:@"SimulatedResumeCardsUserList"];
    [defaults synchronize];

    [self display:@"Resume cards simulation set for user: %@", guid];
}

- (void)resetResumeCardsSimulation {
    NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:@"com.apple.icloud.findmydeviced.notbackedup"];
    [defaults removeObjectForKey:@"ShouldResumeCardsUserList"];
    [defaults removeObjectForKey:@"SimulatedResumeCardsUserList"];
    [defaults synchronize];

    [self display:@"Resume cards simulation reset"];
}

- (void)shouldResumeCardsForCurrentUser {
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];

    __weak typeof(self) weakSelf = self;
    [manager performSelector:@selector(shouldResumeCardsForCurrentUserWithCompletion:)
                  withObject:^(BOOL should, NSError *error) {
        if (error) {
            [weakSelf displayError:@"Error: %@", error];
        } else {
            [weakSelf display:@"Should Resume Cards: %@", should ? @"YES" : @"NO"];
        }
        dispatch_semaphore_signal(weakSelf.sem);
    }];

    if (dispatch_semaphore_wait(self.sem, [self timeout])) {
        [self displayError:@"TIMEOUT"];
    }
}

#pragma mark - Credential Operations

- (void)shouldPromptForCredentialsForDeviceActivation {
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];

    __weak typeof(self) weakSelf = self;
    [manager performSelector:@selector(shouldPromptForCredentialsForDeviceActivationWithCompletion:)
                  withObject:^(BOOL should, NSError *error) {
        [weakSelf display:@"Should Prompt for Credentials: %@", should ? @"YES" : @"NO"];
        dispatch_semaphore_signal(weakSelf.sem);
    }];

    if (dispatch_semaphore_wait(self.sem, [self timeout])) {
        [self displayError:@"TIMEOUT"];
    }
}

- (void)hasValidDeviceOwnerCredentials {
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];

    __weak typeof(self) weakSelf = self;
    [manager performSelector:@selector(hasValidDeviceOwnerCredentialsWithCompletion:)
                  withObject:^(id result, NSError *error) {
        [weakSelf display:@"Valid Device Owner Credentials: %@", result];
        dispatch_semaphore_signal(weakSelf.sem);
    }];

    if (dispatch_semaphore_wait(self.sem, [self timeout])) {
        [self displayError:@"TIMEOUT"];
    }
}

- (void)updateDeviceOwnerCredentials {
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];

    __weak typeof(self) weakSelf = self;
    [manager performSelector:@selector(updateDeviceOwnerCredentialsWithCompletion:)
                  withObject:^(NSError *error) {
        if (error) {
            [weakSelf displayError:@"Error: %@", error];
        } else {
            [weakSelf display:@"Device owner credentials updated"];
        }
        dispatch_semaphore_signal(weakSelf.sem);
    }];

    if (dispatch_semaphore_wait(self.sem, [self timeout])) {
        [self displayError:@"TIMEOUT"];
    }
}

#pragma mark - Utility

- (void)dummyFMiPAppSigningData {
    Class FMDFMMManagerClass = NSClassFromString(@"FMDFMMManager");
    id manager = [FMDFMMManagerClass performSelector:@selector(sharedInstance)];

    NSData *dummyData = [@"dummy" dataUsingEncoding:NSUTF8StringEncoding];

    __weak typeof(self) weakSelf = self;
    SEL selector = NSSelectorFromString(@"signatureHeadersWithData:completion:");
    if ([manager respondsToSelector:selector]) {
        NSMethodSignature *sig = [manager methodSignatureForSelector:selector];
        NSInvocation *inv = [NSInvocation invocationWithMethodSignature:sig];
        [inv setTarget:manager];
        [inv setSelector:selector];
        [inv setArgument:&dummyData atIndex:2];

        void (^completion)(id, NSError *) = ^(id result, NSError *error) {
            if (error) {
                [weakSelf displayError:@"Could not sign the data. Error: %@", error];
            } else {
                [weakSelf display:@"Got signed data - %@", result];
            }
            dispatch_semaphore_signal(weakSelf.sem);
        };
        [inv setArgument:&completion atIndex:3];
        [inv invoke];

        if (dispatch_semaphore_wait(self.sem, [self timeout])) {
            [self displayError:@"TIMEOUT waiting for dummyFMiPAppSigningData"];
        }
    }
}

- (BOOL)isRootUser {
    return geteuid() == 0;
}

- (NSArray *)_userLocalPathsForPaths:(NSArray *)paths {
    NSMutableArray *result = [NSMutableArray array];
    NSArray *homeDirs = NSSearchPathForDirectoriesInDomains(NSLibraryDirectory, NSUserDomainMask, YES);

    if (homeDirs.count > 0) {
        NSString *homeDir = [homeDirs[0] stringByDeletingLastPathComponent];
        for (NSString *path in paths) {
            [result addObject:[homeDir stringByAppendingPathComponent:path]];
        }
    }

    return result;
}

@end
