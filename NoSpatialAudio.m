// NoSpatialAudio.dylib — force opt-out of system spatial audio in the host app.
// Hooks AVPlayerItem / AVPlayer / AVAudioSession so AirPods output stays plain stereo.
#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <objc/runtime.h>

static void swizzle(Class cls, SEL orig, SEL repl) {
    Method o = class_getInstanceMethod(cls, orig);
    Method r = class_getInstanceMethod(cls, repl);
    if (o && r) method_exchangeImplementations(o, r);
}

@interface AVPlayerItem (NoSpatial)
@end
@implementation AVPlayerItem (NoSpatial)
- (void)ns_setAllowedAudioSpatializationFormats:(AVAudioSpatializationFormats)f {
    [self ns_setAllowedAudioSpatializationFormats:0]; // none
}
- (void)ns_setAudioSpatializationAllowed:(BOOL)allowed {
    [self ns_setAudioSpatializationAllowed:NO];
}
@end

@interface AVPlayer (NoSpatial)
@end
@implementation AVPlayer (NoSpatial)
- (void)ns_setIntendedSpatialAudioExperience:(AVAudioSessionSpatialAudioExperience)e {
    [self ns_setIntendedSpatialAudioExperience:AVAudioSessionSpatialAudioExperienceBypassed];
}
@end

@interface AVAudioSession (NoSpatial)
@end
@implementation AVAudioSession (NoSpatial)
- (BOOL)ns_setIntendedSpatialAudioExperience:(AVAudioSessionSpatialAudioExperience)e error:(NSError **)err {
    return [self ns_setIntendedSpatialAudioExperience:AVAudioSessionSpatialAudioExperienceBypassed error:err];
}
@end

__attribute__((constructor))
static void NoSpatialInit(void) {
    @autoreleasepool {
        swizzle([AVPlayerItem class],
                @selector(setAllowedAudioSpatializationFormats:),
                @selector(ns_setAllowedAudioSpatializationFormats:));
        swizzle([AVPlayerItem class],
                @selector(setAudioSpatializationAllowed:),
                @selector(ns_setAudioSpatializationAllowed:));
        if ([AVPlayer instancesRespondToSelector:@selector(setIntendedSpatialAudioExperience:)]) {
            swizzle([AVPlayer class],
                    @selector(setIntendedSpatialAudioExperience:),
                    @selector(ns_setIntendedSpatialAudioExperience:));
        }
        if ([AVAudioSession instancesRespondToSelector:@selector(setIntendedSpatialAudioExperience:error:)]) {
            swizzle([AVAudioSession class],
                    @selector(setIntendedSpatialAudioExperience:error:),
                    @selector(ns_setIntendedSpatialAudioExperience:error:));
        }
        // Apply to the shared session right away.
        NSError *err = nil;
        [[AVAudioSession sharedInstance]
            setIntendedSpatialAudioExperience:AVAudioSessionSpatialAudioExperienceBypassed
                                        error:&err];
        NSLog(@"[NoSpatialAudio] loaded, spatial audio bypassed");
    }
}
