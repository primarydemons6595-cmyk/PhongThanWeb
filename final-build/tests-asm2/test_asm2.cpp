
#include <cstdio>
#include <cstdlib>
#include <cstring>
typedef unsigned char BYTE;
typedef unsigned short WORD;
typedef struct { BYTE Red; BYTE Green; BYTE Blue; } KPAL24;
typedef WORD KPAL16;

static int g_fail = 0, g_pass = 0;
#define CHECK(cond) do { if (cond) g_pass++; else { g_fail++; printf("FAIL line %d: %s\n", __LINE__, #cond); } } while (0)

// ---- extracted C: KSprite::GetPixelAlpha branch ----
static int GetPixelAlpha_C(void* pSprite, int nNumPixels, int x, int y)
{
    int nAlpha = 0;
    y++;
// RLE sprite walk, translated from the asm below: each block is
// (run-length byte, alpha byte); alpha != 0 -> run data bytes follow.
// Loops are do-while like the asm (sub/jg): a block is always
// processed at least once before the remaining count is tested.
{
	const BYTE* pData = (const BYTE*)pSprite;
	int nBlockAlpha = 0;
	int nRemain;
	for (;;)
	{
		if (--y == 0)
			break;
		nRemain = nNumPixels;
		do
		{
			int nRun = *pData++;
			nBlockAlpha = *pData++;
			if (nBlockAlpha)
				pData += nRun;
			nRemain -= nRun;
		} while (nRemain > 0);
	}
	nRemain = x;
	do
	{
		int nRun = *pData++;
		nBlockAlpha = *pData++;
		if (nBlockAlpha)
			pData += nRun;
		nRemain -= nRun;
	} while (nRemain > 0);
	nAlpha = nBlockAlpha;
}
    return nAlpha;
}

// ---- register-level simulation of the original asm ----
static int GetPixelAlpha_ASM(const BYTE* pSprite, int nNumPixels, int x, int y)
{
    const BYTE* esi = pSprite;
    int ebx = 0, eax = 0, edx = 0;
    y++;
dec_line:
    if (--y == 0) goto last_line;
    edx = nNumPixels;
skip_line:
    eax = *esi++;
    ebx = *esi++;
    if (ebx != 0) esi += eax;
    edx -= eax;
    if (edx > 0) goto skip_line;
    goto dec_line;
last_line:
    edx = x;
last_block:
    eax = *esi++;
    ebx = *esi++;
    if (ebx != 0) esi += eax;
    edx -= eax;
    if (edx > 0) goto last_block;
    return ebx;
}

// ---- extracted C: KPalette branches ----
static void Pal24To16_565_C(KPAL24* pPal24, KPAL16* pPal16, int nColors)
{
// asm: pal16 = ((R>>3)<<11) | ((G>>2)<<5) | (B>>3), loop runs nColors times
for (int i = 0; i < nColors; i++)
{
	pPal16[i] = (KPAL16)(((pPal24[i].Red >> 3) << 11) |
		((pPal24[i].Green >> 2) << 5) | (pPal24[i].Blue >> 3));
}
}
static void Pal24To16_555_C(KPAL24* pPal24, KPAL16* pPal16, int nColors)
{
// asm: pal16 = ((R>>3)<<10) | ((G>>3)<<5) | (B>>3), loop runs nColors times
for (int i = 0; i < nColors; i++)
{
	pPal16[i] = (KPAL16)(((pPal24[i].Red >> 3) << 10) |
		((pPal24[i].Green >> 3) << 5) | (pPal24[i].Blue >> 3));
}
}
static void Pal16To24_565_C(KPAL16* pPal16, KPAL24* pPal24, int nColors)
{
// asm: mask 0xF81F splits R/B, remainder is G; R=(R5<<3), G=(G6<<2), B=(B5<<3)
for (int i = 0; i < nColors; i++)
{
	unsigned int nColor = pPal16[i];
	pPal24[i].Red   = (BYTE)(((nColor >> 11) & 0x1F) << 3);
	pPal24[i].Green = (BYTE)(((nColor >> 5) & 0x3F) << 2);
	pPal24[i].Blue  = (BYTE)((nColor & 0x1F) << 3);
}
}
static void Pal16To24_555_C(KPAL16* pPal16, KPAL24* pPal24, int nColors)
{
// asm quirk kept as-is: the split mask is 0x7C14 (not 0x7C1F), so blue is
// rebuilt only from its bits 2 and 4, and green picks up one bit from blue
// bit 3 (via sub/shr on the remainder). R=(R5<<3), G=(G5<<3)|((B&8)>>2),
// B=(B&0x14)<<3.
for (int i = 0; i < nColors; i++)
{
	unsigned int nColor = pPal16[i];
	unsigned int nR = (nColor >> 10) & 0x1F;
	unsigned int nG = (nColor >> 5) & 0x1F;
	unsigned int nB = nColor & 0x1F;
	pPal24[i].Red   = (BYTE)(nR << 3);
	pPal24[i].Green = (BYTE)((nG << 3) | ((nB & 0x08) >> 2));
	pPal24[i].Blue  = (BYTE)((nB & 0x14) << 3);
}
}

// ---- instruction-level simulations of the KPalette asm ----
// 24->16 565: dx=GB word, al=R, bl=G>>2<<5, ax=(R>>3)<<11 + G-part + (B>>3)
static WORD Sim24To16_565(BYTE R, BYTE G, BYTE B)
{
    unsigned int eax = R, ebx = 0;
    unsigned int dx = G | (B << 8);
    ebx = (dx & 0xFF);            // bl = dl = G
    eax >>= 3; ebx >>= 2; eax <<= 11; ebx <<= 5;
    unsigned int res = eax + ebx;
    ebx = 0; ebx = (dx >> 8) & 0xFF;  // bl = dh = B
    ebx >>= 3;
    res += ebx;
    return (WORD)(res & 0xFFFF);
}
static WORD Sim24To16_555(BYTE R, BYTE G, BYTE B)
{
    unsigned int eax = R, ebx = 0;
    unsigned int dx = G | (B << 8);
    ebx = (dx & 0xFF);
    eax >>= 3; ebx >>= 3; eax <<= 10; ebx <<= 5;
    unsigned int res = eax + ebx;
    ebx = 0; ebx = (dx >> 8) & 0xFF;
    ebx >>= 3;
    res += ebx;
    return (WORD)(res & 0xFFFF);
}
// 16->24 565: ax &= 0xF81F; bx = color-ax; dl=al<<3 -> [2]; bx>>=3 -> bl -> [1]; ah -> [0]
static void Sim16To24_565(WORD c, BYTE out[3])
{
    unsigned int ax = c & 0xF81F;
    unsigned int bx = (c - ax) & 0xFFFF;
    unsigned int dl = (ax & 0xFF);
    dl = (dl << 3) & 0xFF;
    bx >>= 3;
    out[2] = (BYTE)dl;
    out[1] = (BYTE)(bx & 0xFF);
    out[0] = (BYTE)((ax >> 8) & 0xFF);
}
// 16->24 555: ax &= 0x7C14; bx = color-ax; dl=al; dx<<=11; bx>>=2; ax+=ax; dl=bl; [0]=ah; [1..2]=dx
static void Sim16To24_555(WORD c, BYTE out[3])
{
    unsigned int ax = c & 0x7C14;
    unsigned int bx = (c - ax) & 0xFFFF;
    unsigned int dx = (ax & 0xFF);        // mov dl, al (dh assumed 0 after shl analysis: dh is shifted out)
    dx = (dx << 11) & 0xFFFF;             // shl dx, 11
    bx >>= 2;                             // shr bx, 2
    ax = (ax + ax) & 0xFFFF;              // add ax, ax
    dx = (dx & 0xFF00) | (bx & 0xFF);     // mov dl, bl
    out[0] = (BYTE)((ax >> 8) & 0xFF);    // [edi-3] = ah
    out[1] = (BYTE)(dx & 0xFF);           // [edi-2] = dx (low byte)
    out[2] = (BYTE)((dx >> 8) & 0xFF);    // [edi-1] = dh
}

int main()
{
    // ---------- GetPixelAlpha: hand cases ----------
    // width=4, height=3
    // line0: (2,0) transparent, (2,100)+2 data
    // line1: (4,0) transparent
    // line2: (1,30)+1 data, (3,200)+3 data
    BYTE spr[] = {
        2,0, 2,100, 0xAA,0xBB,
        4,0,
        1,30, 0xCC, 3,200, 0xDD,0xEE,0xFF
    };
    CHECK(GetPixelAlpha_C(spr, 4, 0, 0) == 0);    // transparent block, no data bytes
    CHECK(GetPixelAlpha_C(spr, 4, 1, 0) == 0);
    CHECK(GetPixelAlpha_C(spr, 4, 2, 0) == 0);    // asm quirk: x exactly on a run boundary -> previous block's alpha (edx=x, sub, jg stops at 0)
    CHECK(GetPixelAlpha_C(spr, 4, 3, 0) == 100);
    CHECK(GetPixelAlpha_C(spr, 4, 0, 1) == 0);    // whole line transparent
    CHECK(GetPixelAlpha_C(spr, 4, 3, 1) == 0);
    CHECK(GetPixelAlpha_C(spr, 4, 0, 2) == 30);   // last line, first block
    CHECK(GetPixelAlpha_C(spr, 4, 1, 2) == 30);   // same boundary quirk: x=1 is the first pixel of block 2, asm returns block 1
    CHECK(GetPixelAlpha_C(spr, 4, 3, 2) == 200);

    // random valid sprites: C vs asm simulation
    srand(12345);
    for (int trial = 0; trial < 3000; trial++)
    {
        int W = 1 + rand() % 16, H = 1 + rand() % 8;
        BYTE buf[8192]; int pos = 0;
        for (int line = 0; line < H; line++)
        {
            int remain = W;
            while (remain > 0)
            {
                int run = 1 + rand() % remain;
                int alpha = (rand() % 3 == 0) ? 0 : (1 + rand() % 255);
                buf[pos++] = (BYTE)run; buf[pos++] = (BYTE)alpha;
                if (alpha) { for (int k = 0; k < run; k++) buf[pos++] = (BYTE)rand(); }
                remain -= run;
            }
        }
        for (int q = 0; q < 20; q++)
        {
            int x = rand() % W, y = rand() % H;
            int a = GetPixelAlpha_C(buf, W, x, y);
            int b = GetPixelAlpha_ASM(buf, W, x, y);
            if (a != b) { g_fail++; printf("FAIL GPA trial=%d x=%d y=%d C=%d ASM=%d\n", trial, x, y, a, b); }
            else g_pass++;
        }
    }

    // ---------- KPalette: random colors, C vs asm simulation ----------
    for (int trial = 0; trial < 20000; trial++)
    {
        KPAL24 in24; in24.Red = (BYTE)rand(); in24.Green = (BYTE)rand(); in24.Blue = (BYTE)rand();
        KPAL16 o16;
        Pal24To16_565_C(&in24, &o16, 1);
        CHECK(o16 == Sim24To16_565(in24.Red, in24.Green, in24.Blue));
        Pal24To16_555_C(&in24, &o16, 1);
        CHECK(o16 == Sim24To16_555(in24.Red, in24.Green, in24.Blue));
        WORD c = (WORD)rand();
        KPAL24 o24; BYTE sim[3];
        Pal16To24_565_C(&c, &o24, 1);
        Sim16To24_565(c, sim);
        CHECK(o24.Red == sim[0] && o24.Green == sim[1] && o24.Blue == sim[2]);
        Pal16To24_555_C(&c, &o24, 1);
        Sim16To24_555(c, sim);
        CHECK(o24.Red == sim[0] && o24.Green == sim[1] && o24.Blue == sim[2]);
    }
    // multi-color counts (loop trip count)
    {
        KPAL24 in24[7]; KPAL16 out16[7];
        for (int i = 0; i < 7; i++) { in24[i].Red = (BYTE)(i * 37); in24[i].Green = (BYTE)(i * 91); in24[i].Blue = (BYTE)(i * 53); }
        Pal24To16_565_C(in24, out16, 7);
        for (int i = 0; i < 7; i++) CHECK(out16[i] == Sim24To16_565(in24[i].Red, in24[i].Green, in24[i].Blue));
    }

    printf("PASS=%d FAIL=%d\n", g_pass, g_fail);
    return g_fail ? 1 : 0;
}
