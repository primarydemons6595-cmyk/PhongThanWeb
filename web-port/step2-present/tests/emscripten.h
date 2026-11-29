// Minimal emscripten.h stub for host-side syntax/behaviour tests ONLY.
// Records the registered main-loop callback instead of running it, so the
// test can drive ticks manually exactly like the browser would.
#ifndef PT_TEST_EMSCRIPTEN_STUB_H
#define PT_TEST_EMSCRIPTEN_STUB_H

typedef void (*em_callback_func)(void);

extern em_callback_func g_ptTestMainLoopCallback;
extern int g_ptTestMainLoopFps;
extern int g_ptTestMainLoopSimulateInfinite;
extern int g_ptTestCancelCount;

static inline void emscripten_set_main_loop(em_callback_func func, int fps, int simulate_infinite_loop)
{
	g_ptTestMainLoopCallback = func;
	g_ptTestMainLoopFps = fps;
	g_ptTestMainLoopSimulateInfinite = simulate_infinite_loop;
}

static inline void emscripten_cancel_main_loop(void)
{
	g_ptTestCancelCount++;
	g_ptTestMainLoopCallback = 0;
}

#endif
