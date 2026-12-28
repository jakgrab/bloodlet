// Times every frame another program presents, without changing that program.
// tools/measure.sh builds and injects it. It logs one CSV row per frame: GPU start and end, and
// the time the frame reached the screen, all in seconds on one clock.
//
// PROBE_OUT     the CSV to write
// PROBE_SCRIPT  steps such as "2.5 move 306 196; 3 mark hover; 6 mark -; 7 quit": seconds, then
//               move/click at a point of the 1280x800 layout, mark (names the frames that follow),
//               key CODE (a virtual key code: 48 is Tab, 53 is Escape), shot PATH (a PNG of the window), still (the app
//               sees Reduce Motion on from here), hide, mini, show or quit
#import <AppKit/AppKit.h>
#import <Metal/Metal.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#include <dlfcn.h>
#include <stdatomic.h>

static FILE *out;
static double t0;
static atomic_uint serial;
static void (*commit_was)(id, SEL);
static void (*present_was)(id, SEL, id);
static char DRAWN;

static void present_now(id cb, SEL sel, id<CAMetalDrawable> d) {
    objc_setAssociatedObject(cb, &DRAWN, d, OBJC_ASSOCIATION_RETAIN);
    present_was(cb, sel, d);
}

static void commit_now(id<MTLCommandBuffer> cb, SEL sel) {
    id<CAMetalDrawable> d = objc_getAssociatedObject(cb, &DRAWN);
    if (d) {
        unsigned n = atomic_fetch_add(&serial, 1);
        [cb addCompletedHandler:^(id<MTLCommandBuffer> b) {
            fprintf(out, "gpu,%u,%.6f,%.6f,%ld\n", n, b.GPUStartTime - t0, b.GPUEndTime - t0, (long)b.status);
        }];
        [d addPresentedHandler:^(id<MTLDrawable> p) {
            fprintf(out, "shown,%u,%.6f,,\n", n, p.presentedTime > 0 ? p.presentedTime - t0 : -1.0);
        }];
    }
    commit_was(cb, sel);
}

static NSWindow *window(void) {
    for (NSWindow *w in NSApp.windows) if (w.isVisible && w.contentView) return w;
    return nil;
}

// A process may capture its own window without the Screen Recording permission.
static void shot(NSString *path) {
    CGImageRef (*grab)(CGRect, uint32_t, uint32_t, uint32_t) = dlsym(RTLD_DEFAULT, "CGWindowListCreateImage");
    CGImageRef img = grab ? grab(CGRectNull, 1u << 3, (uint32_t)window().windowNumber, 1u) : NULL;
    if (!img) { fprintf(stderr, "frame_probe: no window image for %s\n", path.UTF8String); return; }
    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithCGImage:img];
    [[rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:path atomically:YES];
    CGImageRelease(img);
}

static void mouse(NSEventType type, double x, double y) {
    NSWindow *w = window();
    NSSize s = w.contentView.bounds.size;
    double k = MIN(s.width / 1280, s.height / 800);
    NSPoint p = { (s.width - 1280 * k) / 2 + x * k, s.height - ((s.height - 800 * k) / 2 + y * k) };
    [NSApp postEvent:[NSEvent mouseEventWithType:type location:p modifierFlags:0 timestamp:CACurrentMediaTime()
        windowNumber:w.windowNumber context:nil eventNumber:0 clickCount:type == NSEventTypeMouseMoved ? 0 : 1 pressure:0] atStart:NO];
}

static BOOL yes(id self, SEL sel) { return YES; }

static void act(NSString *verb, NSString *rest) {
    double now = CACurrentMediaTime() - t0;
    if ([verb isEqual:@"mark"]) { fprintf(out, "mark,,%.6f,%s,\n", now, rest.UTF8String); return; }
    if ([verb isEqual:@"shot"]) { shot(rest); return; }
    if ([verb isEqual:@"still"]) {
        Method m = class_getInstanceMethod(NSWorkspace.class, @selector(accessibilityDisplayShouldReduceMotion));
        class_replaceMethod(NSWorkspace.class, @selector(accessibilityDisplayShouldReduceMotion), (IMP)yes, method_getTypeEncoding(m));
        return;
    }
    if ([verb isEqual:@"key"]) {
        for (int up = 0; up < 2; up++) {
            NSString *c = rest.intValue == 48 ? @"\t" : rest.intValue == 53 ? @"\x1b" : @"\r";
            [NSApp postEvent:[NSEvent keyEventWithType:up ? NSEventTypeKeyUp : NSEventTypeKeyDown location:NSZeroPoint modifierFlags:0
                timestamp:CACurrentMediaTime() windowNumber:window().windowNumber context:nil characters:c charactersIgnoringModifiers:c isARepeat:NO keyCode:rest.intValue] atStart:NO];
        }
        return;
    }
    double x = 0, y = 0;
    sscanf(rest.UTF8String, "%lf %lf", &x, &y);
    if ([verb isEqual:@"quit"]) { fflush(out); _exit(0); }
    if ([verb isEqual:@"hide"]) { [NSApp hide:nil]; return; }
    if ([verb isEqual:@"mini"]) { [window() miniaturize:nil]; return; }
    if ([verb isEqual:@"show"]) { [NSApp unhide:nil]; [NSApp activateIgnoringOtherApps:YES]; for (NSWindow *w in NSApp.windows) if (w.isMiniaturized) [w deminiaturize:nil]; return; }
    mouse(NSEventTypeMouseMoved, x, y);
    if ([verb isEqual:@"click"]) { mouse(NSEventTypeLeftMouseDown, x, y); mouse(NSEventTypeLeftMouseUp, x, y); }
}

__attribute__((constructor)) static void start(void) {
    const char *path = getenv("PROBE_OUT");
    if (!path) return;
    unsetenv("DYLD_INSERT_LIBRARIES");
    out = fopen(path, "w");
    t0 = CACurrentMediaTime();
    id<MTLDevice> dev = MTLCreateSystemDefaultDevice();
    Class c = object_getClass([[dev newCommandQueue] commandBuffer]);
    Method m = class_getInstanceMethod(c, @selector(commit));
    commit_was = (void *)method_getImplementation(m);
    class_replaceMethod(c, @selector(commit), (IMP)commit_now, method_getTypeEncoding(m));
    m = class_getInstanceMethod(c, @selector(presentDrawable:));
    present_was = (void *)method_getImplementation(m);
    class_replaceMethod(c, @selector(presentDrawable:), (IMP)present_now, method_getTypeEncoding(m));
    fprintf(out, "kind,frame,start,end,status\n");
    // Kept in front, so another window can't cover it and stop it drawing halfway through a run.
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 2), dispatch_get_main_queue(), ^{ window().level = NSFloatingWindowLevel; });
    [NSNotificationCenter.defaultCenter addObserverForName:NSWindowDidChangeOcclusionStateNotification object:nil queue:nil usingBlock:^(NSNotification *n) {
        fprintf(out, "sight,,%.6f,%d,\n", CACurrentMediaTime() - t0, (int)(((NSWindow *)n.object).occlusionState & NSWindowOcclusionStateVisible) != 0);
    }];
    const char *script = getenv("PROBE_SCRIPT");
    for (NSString *line in [@(script ? script : "20 quit") componentsSeparatedByString:@";"]) {
        NSArray<NSString *> *w = [[line stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet] componentsSeparatedByString:@" "];
        if (w.count < 2) continue;
        NSString *rest = [[w subarrayWithRange:NSMakeRange(2, w.count - 2)] componentsJoinedByString:@" "];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(w[0].doubleValue * 1e9)), dispatch_get_main_queue(), ^{ act(w[1], rest); });
    }
}
