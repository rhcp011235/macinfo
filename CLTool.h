/**
 * CLTool.h
 * Base class for command-line tools
 *
 * Provides argument parsing, command dispatching, and output formatting.
 */

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface CLTool : NSObject

@property (nonatomic, strong) NSArray *sanitizedArguments;

/**
 * Returns a dictionary/array mapping command names to selector strings.
 * Subclasses should override this to provide their command map.
 */
- (id)commandMap;

/**
 * Main entry point - parses arguments and dispatches to appropriate command.
 */
- (void)run;

/**
 * Display a formatted message to stdout.
 */
- (void)display:(NSString *)format, ... NS_FORMAT_FUNCTION(1, 2);

/**
 * Display a formatted error message to stderr.
 */
- (void)displayError:(NSString *)format, ... NS_FORMAT_FUNCTION(1, 2);

/**
 * Colorize a string with ANSI color codes.
 * @param string The string to colorize
 * @param colors Array of ANSI color codes (e.g., @"\x1B[34m" for blue)
 * @param bold Whether to make the text bold
 */
- (NSString *)colorize:(NSString *)string withColors:(NSArray *)colors bold:(BOOL)bold;

/**
 * Returns the binary name from argv[0].
 */
- (NSString *)_binaryName;

/**
 * Returns executable commands dictionary built from commandMap.
 */
- (NSDictionary *)_executableCommands;

@end

NS_ASSUME_NONNULL_END
