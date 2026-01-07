/**
 * CLTool.m
 * Base class for command-line tools
 */

#import "CLTool.h"

// ANSI color codes
static NSString * const kColorReset   = @"\x1B[0m";
static NSString * const kColorBlack   = @"\x1B[30m";
static NSString * const kColorRed     = @"\x1B[31m";
static NSString * const kColorGreen   = @"\x1B[32m";
static NSString * const kColorYellow  = @"\x1B[33m";
static NSString * const kColorBlue    = @"\x1B[34m";
static NSString * const kColorMagenta = @"\x1B[35m";
static NSString * const kColorCyan    = @"\x1B[36m";
static NSString * const kColorWhite   = @"\x1B[37m";

@implementation CLTool

- (instancetype)init {
    self = [super init];
    if (self) {
        // Get command line arguments (excluding program name for sanitized)
        NSArray *args = [[NSProcessInfo processInfo] arguments];
        if (args.count > 1) {
            self.sanitizedArguments = [args subarrayWithRange:NSMakeRange(1, args.count - 1)];
        } else {
            self.sanitizedArguments = @[];
        }
    }
    return self;
}

- (id)commandMap {
    // Subclasses override this
    return @[];
}

- (NSString *)_binaryName {
    NSArray *args = [[NSProcessInfo processInfo] arguments];
    if (args.count > 0) {
        return [[args[0] lastPathComponent] stringByDeletingPathExtension];
    }
    return @"tool";
}

- (NSDictionary *)_executableCommands {
    NSMutableDictionary *commands = [NSMutableDictionary dictionary];
    id commandMap = [self commandMap];

    // commandMap is an array of arrays: @[@[@"command", @"selectorName:", @"description"], ...]
    // or dictionary sections with headers
    for (id item in commandMap) {
        if ([item isKindOfClass:[NSArray class]]) {
            NSArray *entry = (NSArray *)item;
            if (entry.count >= 2) {
                NSString *commandName = entry[0];
                NSString *selectorName = entry[1];
                commands[[commandName lowercaseString]] = selectorName;
            }
        }
    }

    return commands;
}

- (void)run {
    NSArray *args = self.sanitizedArguments;

    if (args.count == 0) {
        [self printUsage];
        return;
    }

    NSString *command = [args[0] lowercaseString];
    NSDictionary *commands = [self _executableCommands];
    NSString *selectorName = commands[command];

    if (selectorName) {
        SEL selector = NSSelectorFromString(selectorName);

        if (![self respondsToSelector:selector]) {
            [self displayError:@"%@ does not implement selector %@", [self class], selectorName];
            exit(1);
        }

        // Invoke the selector with arguments
        #pragma clang diagnostic push
        #pragma clang diagnostic ignored "-Warc-performSelector-leaks"
        [self performSelector:selector withObject:args];
        #pragma clang diagnostic pop
    } else {
        [self displayError:@"Unknown command: [%@]", command];
        [self printUsage];
    }
}

- (void)printUsage {
    [self displayError:@"Usage: %@ <command> <param> ...\nAvailable options:", [self _binaryName]];

    id commandMap = [self commandMap];

    // Find max command length for alignment
    NSUInteger maxLen = 0;
    for (id item in commandMap) {
        if ([item isKindOfClass:[NSArray class]]) {
            NSArray *entry = (NSArray *)item;
            if (entry.count >= 1 && [entry[0] isKindOfClass:[NSString class]]) {
                maxLen = MAX(maxLen, [entry[0] length]);
            }
        }
    }

    NSString *formatString = [NSString stringWithFormat:@"  %%%lds %%@", (long)(maxLen + 1)];

    for (id item in commandMap) {
        if ([item isKindOfClass:[NSString class]]) {
            // Section header
            NSString *header = (NSString *)item;
            NSString *coloredHeader = [self colorize:header withColors:@[kColorBlue] bold:YES];
            [self displayError:@"\n%@ \n", coloredHeader];
        } else if ([item isKindOfClass:[NSArray class]]) {
            NSArray *entry = (NSArray *)item;
            if (entry.count >= 3) {
                NSString *commandName = entry[0];
                NSString *description = entry[2];
                NSString *coloredName = [self colorize:commandName withColors:@[] bold:YES];
                [self displayError:formatString, [coloredName UTF8String], description];
            }
        }
    }
}

- (void)display:(NSString *)format, ... {
    va_list args;
    va_start(args, format);
    NSString *message = [[NSString alloc] initWithFormat:format arguments:args];
    va_end(args);

    // Add green color for success messages
    NSString *colored = [NSString stringWithFormat:@"%@%@%@", kColorGreen, message, kColorReset];
    puts([colored UTF8String]);
}

- (void)displayError:(NSString *)format, ... {
    va_list args;
    va_start(args, format);
    NSString *message = [[NSString alloc] initWithFormat:format arguments:args];
    va_end(args);

    fprintf(stderr, "%s\n", [message UTF8String]);
}

- (NSString *)colorize:(NSString *)string withColors:(NSArray *)colors bold:(BOOL)bold {
    NSMutableString *result = [NSMutableString string];

    if (bold) {
        [result appendString:@"\x1B[1m"];
    }

    for (NSString *color in colors) {
        [result appendString:color];
    }

    [result appendString:string];
    [result appendString:kColorReset];

    return result;
}

@end
