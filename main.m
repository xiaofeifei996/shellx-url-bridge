// ShellXURL — shellx:// → SHELLX Darwin notification bridge
// iOS 15+ jailbreak helper app. No UI.

#import <UIKit/UIKit.h>
#import <CoreFoundation/CoreFoundation.h>
#import <stdlib.h>

static BOOL SHELLXFired = NO;

@interface ShellXAppDelegate : UIResponder <UIApplicationDelegate>
@end

@implementation ShellXAppDelegate

- (BOOL)application:(UIApplication *)application
        didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    [self handleURL:launchOptions[UIApplicationLaunchOptionsURLKey]];
    return YES;
}

- (BOOL)application:(UIApplication *)app
            openURL:(NSURL *)url
            options:(NSDictionary<UIApplicationOpenURLOptionsKey, id> *)options {
    [self handleURL:url];
    return YES;
}

- (void)handleURL:(NSURL *)url {
    if (SHELLXFired || ![url isKindOfClass:[NSURL class]]) {
        [self finish];
        return;
    }
    SHELLXFired = YES;

    NSString *key = url.host.length ? url.host : url.path;
    key = key.lowercaseString;
    if (key.length > 1 && [key hasSuffix:@"/"]) {
        key = [key substringToIndex:key.length - 1];
    }

    NSDictionary<NSString *, NSString *> *map = @{
        @"open":      @"com.iosdump.screenshotshell.open",
        @"full":      @"com.iosdump.screenshotshell.open",
        @"freeze":    @"com.iosdump.screenshotshell.open.freeze",
        @"instant":   @"com.iosdump.screenshotshell.open.instant",
        @"last":      @"com.iosdump.screenshotshell.openlast",
        @"openlast":  @"com.iosdump.screenshotshell.openlast",
        @"history":   @"com.iosdump.screenshotshell.history",
        @"close":     @"com.iosdump.screenshotshell.close",
        @"fav":       @"com.iosdump.screenshotshell.fav",
        @"media":     @"com.iosdump.screenshotshell.media",
        @"clip":      @"com.iosdump.screenshotshell.clipimg",
        @"clipimg":   @"com.iosdump.screenshotshell.clipimg",
        @"save":      @"com.iosdump.screenshotshell.savealbum",
        @"text":      @"com.iosdump.screenshotshell.texthist",
        @"watermark": @"com.iosdump.screenshotshell.watermarks",
        @"snapper":   @"com.iosdump.screenshotshell.snapper3.fullscreen",

        // Snapper3-compatible names SHELLX also listens for
        @"force":          @"com.jontelang.snapper3.force.open",
        @"forcefreeze":    @"com.jontelang.snapper3.forcefreeze.open",
        @"forceinstant":   @"com.jontelang.snapper3.forceinstant.open",
        @"snapperhistory": @"com.jontelang.snapper3.history",
        @"snapperlast":    @"com.jontelang.snapper3.openlast",
        @"closecrop":      @"com.jontelang.snapper3.closecrop",
        @"closeall":       @"com.jontelang.snapper3.close.all",
    };

    NSString *note = map[key];
    if (note) {
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                            (__bridge CFStringRef)note, NULL, NULL, true);
    }
    [self finish];
}

- (void)finish {
    // Give the notification a moment to land before the process exits.
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        exit(0);
    });
}

@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([ShellXAppDelegate class]));
    }
}