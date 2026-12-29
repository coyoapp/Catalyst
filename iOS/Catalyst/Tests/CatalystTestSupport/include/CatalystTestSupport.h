//
//  CatalystTestSupport.h
//  CatalystTestSupport
//

#ifndef CatalystTestSupport_h
#define CatalystTestSupport_h

#include <stdbool.h>

/// Reads whether the simulator's accessibility automation is on.
/// Returns `false` and leaves `value` unchanged when the system function does not exist.
bool CatAccessibilityAutomationGet(int *value);

/// Switches the simulator's accessibility automation on (1) or off (0).
/// Returns `false` when the system function does not exist.
bool CatAccessibilityAutomationSet(int value);

#endif
