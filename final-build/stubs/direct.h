#pragma once
#include <sys/stat.h>
#include <sys/types.h>
#ifndef _mkdir
#define _mkdir(p) mkdir((p), 0755)
#endif
