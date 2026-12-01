#ifndef T1_R2_DISPLAY_H
#define T1_R2_DISPLAY_H

#include "console.h"

#ifdef T1_USE_TFT
void t1_display_init(void);
void t1_display_step(T1Status status);
#else
static inline void t1_display_init(void) {}
static inline void t1_display_step(T1Status status) { (void)status; }
#endif

#endif
