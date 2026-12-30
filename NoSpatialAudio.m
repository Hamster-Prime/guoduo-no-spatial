// NoSpatialAudio.dylib — force opt-out of system spatial audio in the host app.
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
    [self ns_setAllowedAudioSpatializationFormats:0];
}
- (void)ns_setAudioSpatializationAllowed:(BOOL)allowed {
    [self ns_setAudioSpatializationAllowed:NO];
}
@end

@interface AVSampleBufferAudioRenderer (NoSpatial)
@end
@implementation AVSampleBufferAudioRenderer (NoSpatial)
- (void)ns_setAllowedAudioSpatializationFormats:(AVAudioSpatializationFormats)f {
    [self ns_setAllowedAudioSpatializationFormats:0];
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
        swizzle([AVSampleBufferAudioRenderer class],
                @selector(setAllowedAudioSpatializationFormats:),
                @selector(ns_setAllowedAudioSpatializationFormats:));
        NSLog(@"[NoSpatialAudio] loaded, spatialization formats forced to none");
    }
}
