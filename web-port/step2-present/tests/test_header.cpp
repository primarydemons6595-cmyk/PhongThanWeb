// PtWebPresent.h must compile standalone in both modes.
#include "PtWebPresent.h"
#if defined(__EMSCRIPTEN__)
// signature sanity: assign to function pointers of the contracted types
extern "C" void (*pt_import)(const void*, int, int, int, int) = &ptw_js_present;
void (*pt_hook)(const void*, int, int, int, int) = &PtWebPresent;
#endif
int main() { return 0; }
