// TroMouse Probe: ghi lai loai su kien HID ma SpringBoard nhan duoc
#import <UIKit/UIKit.h>
#include <dlfcn.h>
#include <stdio.h>

typedef void *(*CreateFn)(CFAllocatorRef);
typedef void (*ScheduleFn)(void *, CFRunLoopRef, CFStringRef);
typedef void (*Callback)(void *, void *, void *, void *);
typedef void (*RegisterFn)(void *, Callback, void *, void *);
typedef uint32_t (*TypeFn)(void *);

static TypeFn getType;
static int count = 0;

static void writeLog(const char *msg, unsigned value) {
    FILE *f = fopen("/var/mobile/tromouse.log", "a");
    if (!f) return;
    fprintf(f, "%s %u\n", msg, value);
    fclose(f);
}

static void onEvent(void *target, void *refcon, void *sender, void *event) {
    if (count >= 2000) return;   // gioi han kich thuoc log
    count++;
    writeLog("event type", getType(event));
}

%hook SpringBoard
- (void)applicationDidFinishLaunching:(id)app {
    %orig;
    void *io = dlopen("/System/Library/Frameworks/IOKit.framework/IOKit", RTLD_NOW);
    if (!io) { writeLog("khong mo duoc IOKit", 0); return; }
    CreateFn create = (CreateFn)dlsym(io, "IOHIDEventSystemClientCreate");
    ScheduleFn schedule = (ScheduleFn)dlsym(io, "IOHIDEventSystemClientScheduleWithRunLoop");
    RegisterFn reg = (RegisterFn)dlsym(io, "IOHIDEventSystemClientRegisterEventCallback");
    getType = (TypeFn)dlsym(io, "IOHIDEventGetType");
    if (!create || !schedule || !reg || !getType) { writeLog("thieu API HID", 0); return; }
    void *client = create(kCFAllocatorDefault);
    if (!client) { writeLog("khong tao duoc client", 0); return; }
    schedule(client, CFRunLoopGetMain(), kCFRunLoopDefaultMode);
    reg(client, onEvent, NULL, NULL);
    writeLog("TroMouse Probe da chay", 1);
}
%end
