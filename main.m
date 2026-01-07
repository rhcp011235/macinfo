/**
 * macinfo - Find My Mac Command Line Tool
 *
 * Reconstructed from decompiled binary for analysis purposes.
 * This tool interacts with Apple's Find My Mac (FMM) infrastructure
 * using private frameworks.
 *
 * Required Frameworks:
 * - Foundation
 * - IOKit
 * - LocalAuthentication
 * - BiometricKit (Private)
 * - FMCore (Private)
 * - FMCoreLite (Private)
 * - FindMyDevice (Private)
 * - FindMyMac (Private)
 * - NearField (Private)
 * - RemoteServiceDiscovery (Private)
 * - RemoteXPC (Private)
 */

#import <Foundation/Foundation.h>
#import "FMMClient.h"

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        FMMClient *client = [[FMMClient alloc] init];
        [client run];
    }
    return 0;
}
