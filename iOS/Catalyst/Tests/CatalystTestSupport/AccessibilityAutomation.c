//
//  AccessibilityAutomation.c
//  CatalystTestSupport
//

#include "CatalystTestSupport.h"

#include <dlfcn.h>
#include <stddef.h>

// These are private system functions without a public header, so the compiler can't check the
// signatures below. This is test-only code and never part of the Catalyst library.

static void *findFunction(const char *name) {
    void *library = dlopen("/usr/lib/libAccessibility.dylib", RTLD_NOW);
    return library == NULL ? NULL : dlsym(library, name);
}

bool CatAccessibilityAutomationGet(int *value) {
    int (*isEnabled)(void) = findFunction("_AXSAutomationEnabled");
    if (isEnabled == NULL) {
        return false;
    }
    *value = isEnabled();
    return true;
}

bool CatAccessibilityAutomationSet(int value) {
    void (*setEnabled)(int) = findFunction("_AXSSetAutomationEnabled");
    if (setEnabled == NULL) {
        return false;
    }
    setEnabled(value);
    return true;
}
