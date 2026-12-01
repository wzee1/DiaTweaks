#import "CompactSidebar.h"

// DiaTweaks' Compact Sidebar Header trims the sidebar's header and moves the window buttons into the corner as the
// header lays out. Where the strip shows, the strip places them itself, over the toolbar, so in those windows that tweak
// sits out: it's switched off just while its hooks run there, and stays on for every other window. Its hooks check its
// switch each time, and this tweak installs last, so its hooks wrap that tweak's.
static char DPRowKey;

void DPWithoutHeaderTweak(NSWindow *window, void (^call)(void)) {
    DPPatch *header = DPPatchNamed(@"compactSidebarHeader");
    BOOL aside = header && header->on && window && DPStripPresent(window);
    if (aside) header->on = NO;
    call();
    if (aside) header->on = YES;
}

static void DPHeader_setFrame(NSView *self, SEL _cmd, NSRect frame) {
    DPWithoutHeaderTweak(self.window, ^{ DPCallOriginal(DPHeader_setFrame, self, frame); });
}

// The row of window buttons, which that tweak hooks by its class the first time the header lays out.
static void DPRow_setFrame(NSView *self, SEL _cmd, NSRect frame) {
    if (![DPGet(self, &DPRowKey) boolValue]) return DPCallOriginal(DPRow_setFrame, self, frame);
    DPWithoutHeaderTweak(self.window, ^{ DPCallOriginal(DPRow_setFrame, self, frame); });
}

void DPNoteButtonsRow(NSView *header) {
    NSView *lights = DPFindView(header, ^BOOL(NSView *v) { return DPIsKind(v, DPDiaTrafficLights); }), *row = lights.superview;
    if (!row || row == header || [DPGet(row, &DPRowKey) boolValue]) return;
    DPSet(row, &DPRowKey, @YES);
    DPHookClass(row.class, @selector(setFrame:), (IMP)DPRow_setFrame);  // After that tweak's, so around it.
}

void DPInstallCompactHeaderClash(void) {
    DPHook(DPDiaSidebarHeader, @selector(setFrame:), (IMP)DPHeader_setFrame);
}
