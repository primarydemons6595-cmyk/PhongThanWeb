// Standalone semantic tests for the C branches inserted in asm-v1.
// The helper code under test is extracted VERBATIM from the modified sources
// (helpers.inc). Expected values are computed here with independent scalar
// per-channel math derived from the asm descriptions.
#include "helpers.inc"

static int g_fail = 0, g_pass = 0;
#define CHECK(cond, msg) do { if (cond) { g_pass++; } else { g_fail++; printf("FAIL: %s (line %d)\n", msg, __LINE__); } } while (0)

// scalar 565 channel helpers for independent expectations
static void ch565(WORD v, int& r, int& g, int& b) { r = (v >> 11) & 31; g = (v >> 5) & 63; b = v & 31; }
static WORD mk565(int r, int g, int b) { return (WORD)((r << 11) | (g << 5) | b); }

int main()
{
	const DWORD MASK32_565 = 0x07e0f81f;
	WORD pal[256];
	for (int i = 0; i < 256; i++) pal[i] = mk565(i & 31, (i * 2) & 63, (i * 7) & 31);

	// ---------- 1. Sprite COPY, no clip ----------
	{
		// sprite 6x2:
		// line0: transp x2, opaque [10,20,30], transp x1
		// line1: opaque [1,2,3,4,5,6]
		unsigned char spr[] = {
			2,0, 3,1, 10,20,30, 1,0,
			6,1, 1,2,3,4,5,6
		};
		WORD buf[6 * 2];
		for (int i = 0; i < 12; i++) buf[i] = 0xDEAD;
		KClipper clip = {0, 0, 6, 2, 0, 0, 0};
		PtSpriteRleDrawC(spr, pal, (char*)buf, 12, 6, &clip, PT_SPR_COPY, 0, 0, MASK32_565);
		CHECK(buf[0] == 0xDEAD && buf[1] == 0xDEAD, "copy: transparent run skipped");
		CHECK(buf[2] == pal[10] && buf[3] == pal[20] && buf[4] == pal[30], "copy: opaque run via palette");
		CHECK(buf[5] == 0xDEAD, "copy: trailing transparent");
		CHECK(buf[6] == pal[1] && buf[11] == pal[6], "copy: full second line");
	}

	// ---------- 2. Sprite COPY, clipped (top=1, left=1, right=1) ----------
	{
		unsigned char spr[] = {
			6,1, 9,9,9,9,9,9,          // line0 skipped by top=1
			1,1, 7, 5,0,                 // line1: opaque[7], transp x5
			6,1, 1,2,3,4,5,6             // line2: full opaque
		};
		// canvas 8 wide, pitch 16 bytes; visible: x=3..6 (width 4), y=2..3
		WORD buf[8 * 5];
		for (int i = 0; i < 40; i++) buf[i] = 0xBEEF;
		KClipper clip = {3, 2, 4, 2, 1, 1, 1}; // x,y,width,height,left,top,right
		PtSpriteRleDrawC(spr, pal, (char*)buf + 2 * 16 + 3 * 2, 16, 6, &clip, PT_SPR_COPY, 0, 0, MASK32_565);
		// sprite line1 visible cols 1..4 are all transparent -> unchanged
		CHECK(buf[2 * 8 + 3] == 0xBEEF && buf[2 * 8 + 6] == 0xBEEF, "clip copy: transparent visible part");
		// sprite line2 visible cols 1..4 = indices 2,3,4,5
		CHECK(buf[3 * 8 + 3] == pal[2] && buf[3 * 8 + 4] == pal[3] && buf[3 * 8 + 5] == pal[4] && buf[3 * 8 + 6] == pal[5], "clip copy: straddling run cut correctly");
		CHECK(buf[3 * 8 + 2] == 0xBEEF && buf[3 * 8 + 7] == 0xBEEF, "clip copy: outside untouched");
	}

	// ---------- 3. Sprite ALPHA blend (diff trick), alpha=128 -> a=16 ----------
	{
		unsigned char spr[] = { 1,128, 5 }; // 1x1, index 5
		WORD dst = mk565(4, 8, 2);
		WORD buf[1] = { dst };
		KClipper clip = {0, 0, 1, 1, 0, 0, 0};
		PtSpriteAlphaRleDrawC(spr, pal, (char*)buf, 2, 1, &clip, PT_SPA_ALPHA, 0, MASK32_565);
		int sr, sg, sb, dr, dg, db;
		ch565(pal[5], sr, sg, sb); ch565(dst, dr, dg, db);
		// green is 6-bit in 565: the packed trick scales g by a/32 in its own field; scalar equivalent uses same /32
		WORD expect = mk565((int)(((sr - dr) * 16) >> 5) + dr, (int)(((sg - dg) * 16) >> 5) + dg, (int)(((sb - db) * 16) >> 5) + db);
		CHECK(buf[0] == expect, "alpha: blend matches scalar ((src-dst)*a>>5)+dst");
	}

	// ---------- 4. Sprite ALPHA direct copy at alpha=255, skip at 0 ----------
	{
		unsigned char spr[] = { 2,255, 3,4, 1,0, 1,200, 8 };
		WORD buf[4] = { 0x1111, 0x2222, 0x3333, 0x4444 };
		KClipper clip = {0, 0, 4, 1, 0, 0, 0};
		PtSpriteAlphaRleDrawC(spr, pal, (char*)buf, 8, 4, &clip, PT_SPA_ALPHA, 0, MASK32_565);
		CHECK(buf[0] == pal[3] && buf[1] == pal[4], "alpha255: direct copy");
		CHECK(buf[2] == 0x3333, "alpha0: transparent");
	}

	// ---------- 5. 3LEVEL: alpha=100 -> (src + 3*dst)/4 ----------
	{
		unsigned char spr[] = { 1,100, 6 };
		WORD dst = mk565(8, 16, 4);
		WORD buf[1] = { dst };
		KClipper clip = {0, 0, 1, 1, 0, 0, 0};
		PtSpriteAlphaRleDrawC(spr, pal, (char*)buf, 2, 1, &clip, PT_SPA_3LEVEL, 0, MASK32_565);
		int sr, sg, sb, dr, dg, db;
		ch565(pal[6], sr, sg, sb); ch565(dst, dr, dg, db);
		WORD expect = mk565((sr + 3 * dr) / 4, (sg + 3 * dg) / 4, (sb + 3 * db) / 4);
		CHECK(buf[0] == expect, "3level: (src+3dst)/4");
	}

	// ---------- 6. ALPHAEX unclipped: nExAlpha=16, runAlpha=128 -> A=64, a=8 ----------
	{
		unsigned char spr[] = { 1,128, 6 };
		WORD dst = mk565(8, 16, 4);
		WORD buf[1] = { dst };
		KClipper clip = {0, 0, 1, 1, 0, 0, 0};
		PtSpriteAlphaRleDrawC(spr, pal, (char*)buf, 2, 1, &clip, PT_SPA_ALPHAEX, 16, MASK32_565);
		int sr, sg, sb, dr, dg, db;
		ch565(pal[6], sr, sg, sb); ch565(dst, dr, dg, db);
		WORD expect = mk565((sr * 8 + dr * 24) >> 5, (sg * 8 + dg * 24) >> 5, (sb * 8 + db * 24) >> 5);
		CHECK(buf[0] == expect, "alphaex unclipped: scaled alpha blend");
	}

	// ---------- 7. ALPHAEX clipped (left=1): raw alpha 128 -> a=16 (asm inconsistency, preserved) ----------
	{
		unsigned char spr[] = { 2,128, 6,7 }; // sprite width 2, visible col 1 only
		WORD dst = mk565(8, 16, 4);
		WORD buf[1] = { dst };
		KClipper clip = {0, 0, 1, 1, 1, 0, 0};
		PtSpriteAlphaRleDrawC(spr, pal, (char*)buf, 2, 2, &clip, PT_SPA_ALPHAEX, 16, MASK32_565);
		int sr, sg, sb, dr, dg, db;
		ch565(pal[7], sr, sg, sb); ch565(dst, dr, dg, db);
		WORD expect = mk565((sr * 16 + dr * 16) >> 5, (sg * 16 + dg * 16) >> 5, (sb * 16 + db * 16) >> 5);
		CHECK(buf[0] == expect, "alphaex clipped: RAW alpha used (no nExAlpha scaling)");
	}

	// ---------- 8. MIXCOLOR: (src*alpha + color*(32-alpha))>>5 ----------
	{
		unsigned char spr[] = { 1,1, 6 };
		WORD buf[1] = { 0x9999 };
		KClipper clip = {0, 0, 1, 1, 0, 0, 0};
		WORD nodeColor = mk565(20, 40, 10);
		PtSpriteRleDrawC(spr, pal, (char*)buf, 2, 1, &clip, PT_SPR_MIXCOLOR, nodeColor, 8, MASK32_565);
		int sr, sg, sb, cr, cg, cb;
		ch565(pal[6], sr, sg, sb); ch565(nodeColor, cr, cg, cb);
		WORD expect = mk565((sr * 8 + cr * 24) >> 5, (sg * 8 + cg * 24) >> 5, (sb * 8 + cb * 24) >> 5);
		CHECK(buf[0] == expect, "mixcolor: src*alpha + color*(32-alpha)");
	}

	// ---------- 9. WITHCOLOR: palette ignored in asm, out = color*(32-alpha)>>5 ----------
	{
		unsigned char spr[] = { 1,1, 6 };
		WORD buf[1] = { 0x9999 };
		KClipper clip = {0, 0, 1, 1, 0, 0, 0};
		WORD nodeColor = mk565(20, 40, 10);
		PtSpriteRleDrawC(spr, pal, (char*)buf, 2, 1, &clip, PT_SPR_WITHCOLOR, nodeColor, 8, MASK32_565);
		int cr, cg, cb;
		ch565(nodeColor, cr, cg, cb);
		WORD expect = mk565((cr * 24) >> 5, (cg * 24) >> 5, (cb * 24) >> 5);
		CHECK(buf[0] == expect, "withcolor: color*(32-alpha) only");
	}

	// ---------- 10. Font blend per-run: level 3, nAlpha=31 -> ta=(31*12)>>5=11 ----------
	{
		unsigned char font[] = { 2, (BYTE)((3 << 5) | 2) }; // transp x2, level3 x2 ; width 4
		WORD dst = mk565(2, 4, 1);
		WORD buf[4] = { dst, dst, dst, dst };
		KClipper clip = {0, 0, 4, 1, 0, 0, 0};
		WORD color = mk565(30, 60, 30);
		PtFontDrawC(font, (char*)buf, 8, 4, &clip, PT_FONT_BLEND_PER_RUN, color, 31, 0, MASK32_565);
		CHECK(buf[0] == dst && buf[1] == dst, "font: transparent run skipped");
		int cr, cg, cb, dr, dg, db;
		ch565(color, cr, cg, cb); ch565(dst, dr, dg, db);
		WORD expect = mk565((cr * 11 + dr * 21) >> 5, (cg * 11 + dg * 21) >> 5, (cb * 11 + db * 21) >> 5);
		CHECK(buf[2] == expect && buf[3] == expect, "font: per-run alpha blend");
	}

	// ---------- 11. Font border: level 7 = color, level 2 = border ----------
	{
		unsigned char font[] = { (BYTE)((7 << 5) | 1), (BYTE)((2 << 5) | 1) }; // width 2
		WORD buf[2] = { 0, 0 };
		KClipper clip = {0, 0, 2, 1, 0, 0, 0};
		PtFontDrawC(font, (char*)buf, 4, 2, &clip, PT_FONT_BORDER, 0xAAAA, 0, 0xBBBB, MASK32_565);
		CHECK(buf[0] == 0xAAAA && buf[1] == 0xBBBB, "font border: level7 color, level2 border");
	}

	// ---------- 12. Font clipped left -> draws nothing (asm exits) ----------
	{
		unsigned char font[] = { (BYTE)((7 << 5) | 2) };
		WORD buf[2] = { 0x5555, 0x5555 };
		KClipper clip = {0, 0, 2, 1, 1, 0, 0};
		PtFontDrawC(font, (char*)buf, 4, 2, &clip, PT_FONT_BORDER, 0xAAAA, 0, 0xBBBB, MASK32_565);
		CHECK(buf[0] == 0x5555 && buf[1] == 0x5555, "font: left-clipped draws nothing");
	}

	// ---------- 13. RIO alpha: (src*a + dst*(32-a))>>5, a=alpha>>3 ----------
	{
		unsigned char spr[] = { 1,128, 6 };
		WORD dst = mk565(8, 16, 4);
		WORD buf[1] = { dst };
		KRClipperInfo clip = {0, 0, 1, 1, 0, 0, 0};
		PtRioRleDrawC(spr, pal, (char*)buf, 2, 1, &clip, PT_RIO_ALPHA);
		int sr, sg, sb, dr, dg, db;
		ch565(pal[6], sr, sg, sb); ch565(dst, dr, dg, db);
		WORD expect = mk565((sr * 16 + dr * 16) >> 5, (sg * 16 + dg * 16) >> 5, (sb * 16 + db * 16) >> 5);
		CHECK(buf[0] == expect, "rio alpha blend");
	}

	printf("helpers test: %d passed, %d failed\n", g_pass, g_fail);
	return g_fail ? 1 : 0;
}
