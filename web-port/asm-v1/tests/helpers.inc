#include <cstdio>
#include <cstring>
#include <cstdint>

typedef unsigned int DWORD; typedef unsigned short WORD; typedef unsigned char BYTE;

struct KClipper { long x,y,width,height,left,top,right; };

struct KRClipperInfo { int x,y,width,height,left,top,right; };

static unsigned int l_uRGBBitMask32 = 0x07e0f81f;

// ===== helper extracted from Sources/Engine/Src/KDrawSprite.cpp =====

//---------------------------------------------------------------------------
// Web port (asm-v1): pure-C reimplementation of the RLE sprite blitters in
// this file. The sprite stream is per-line RLE: each line is a sequence of
// (runLength, alphaFlag) byte pairs; a nonzero alphaFlag means runLength
// palette-index bytes follow, a zero flag means a transparent run. The runs
// of one line sum to the sprite width. This is exactly what the asm state
// machines below consume (including partial runs straddling the clip edges,
// which fall out of the per-line intersection logic naturally).
//---------------------------------------------------------------------------
static DWORD PtDupMaskC(unsigned short w, DWORD dwMask)
{
	DWORD d = (DWORD)w;
	return (d | (d << 16)) & dwMask;
}
static unsigned short PtPackMaskedC(DWORD v, DWORD dwMask)
{
	v &= dwMask;
	return (unsigned short)(v | (v >> 16));
}
#define PT_SPR_COPY       0
#define PT_SPR_MIXCOLOR   1
#define PT_SPR_WITHCOLOR  2
static void PtSpriteRleDrawC(const unsigned char* pSpr, const unsigned short* pPalette,
		char* pDstStart, long nPitch, long nSrcWidth, const KClipper* pClip,
		int nOp, long nColor, long nAlpha, DWORD dwMask32)
{
	const unsigned char* p = pSpr;
	long line, row;
	for (line = 0; line < pClip->top; line++)
	{
		long x = 0;
		while (x < nSrcWidth)
		{
			int nLen = p[0]; int nFlag = p[1]; p += 2;
			if (nFlag) p += nLen;
			x += nLen;
		}
	}
	for (row = 0; row < pClip->height; row++)
	{
		char* pDstRow = pDstStart + row * nPitch;
		long x = 0;
		while (x < nSrcWidth)
		{
			int nLen = p[0]; int nFlag = p[1]; p += 2;
			const unsigned char* pPix = p;
			if (nFlag) p += nLen;
			if (nFlag)
			{
				long nVisS = x < pClip->left ? pClip->left : x;
				long nVisE = (x + nLen) > (pClip->left + pClip->width) ? (pClip->left + pClip->width) : (x + nLen);
				long i;
				for (i = nVisS; i < nVisE; i++)
				{
					unsigned short* pDst = (unsigned short*)(pDstRow + (i - pClip->left) * 2);
					unsigned short wSrc = pPalette[pPix[i - x]];
					if (nOp == PT_SPR_COPY)
					{
						*pDst = wSrc;
					}
					else if (nOp == PT_SPR_MIXCOLOR)
					{
						DWORD dwV = PtDupMaskC(wSrc, dwMask32) * (DWORD)nAlpha
							+ PtDupMaskC((unsigned short)nColor, dwMask32) * (DWORD)(32 - nAlpha);
						*pDst = PtPackMaskedC((DWORD)((int)dwV >> 5), dwMask32); // asm uses sar
					}
					else // PT_SPR_WITHCOLOR: the palette read is commented out in the asm (xor edx,edx), so the source term is 0
					{
						DWORD dwV = PtDupMaskC((unsigned short)nColor, dwMask32) * (DWORD)(32 - nAlpha);
						*pDst = PtPackMaskedC((DWORD)((int)dwV >> 5), dwMask32); // asm uses sar
					}
				}
			}
			x += nLen;
		}
	}
}



// ===== helper extracted from Sources/Engine/Src/KDrawSpriteAlpha.cpp =====

//---------------------------------------------------------------------------
// Web port (asm-v1): pure-C reimplementation of the alpha RLE sprite
// blitters in this file. Same per-line RLE stream as KDrawSprite.cpp, except
// the second header byte is a real alpha value (0 = transparent run).
//---------------------------------------------------------------------------
static DWORD PtDupMaskA(unsigned short w, DWORD dwMask)
{
	DWORD d = (DWORD)w;
	return (d | (d << 16)) & dwMask;
}
static unsigned short PtPackMaskedA(DWORD v, DWORD dwMask)
{
	v &= dwMask;
	return (unsigned short)(v | (v >> 16));
}
#define PT_SPA_ALPHA    0
#define PT_SPA_ALPHAEX  1
#define PT_SPA_3LEVEL   2
static void PtSpriteAlphaRleDrawC(const unsigned char* pSpr, const unsigned short* pPalette,
		char* pDstStart, long nPitch, long nSrcWidth, const KClipper* pClip,
		int nOp, int nExAlpha, DWORD dwMask32)
{
	const unsigned char* p = pSpr;
	long line, row;
	for (line = 0; line < pClip->top; line++)
	{
		long x = 0;
		while (x < nSrcWidth)
		{
			int nLen = p[0]; int nAlpha = p[1]; p += 2;
			if (nAlpha) p += nLen;
			x += nLen;
		}
	}
	for (row = 0; row < pClip->height; row++)
	{
		char* pDstRow = pDstStart + row * nPitch;
		long x = 0;
		while (x < nSrcWidth)
		{
			int nLen = p[0]; int nRunAlpha = p[1]; p += 2;
			const unsigned char* pPix = p;
			if (nRunAlpha) p += nLen;
			if (nRunAlpha)
			{
				long nVisS = x < pClip->left ? pClip->left : x;
				long nVisE = (x + nLen) > (pClip->left + pClip->width) ? (pClip->left + pClip->width) : (x + nLen);
				long i;
				for (i = nVisS; i < nVisE; i++)
				{
					unsigned short* pDst = (unsigned short*)(pDstRow + (i - pClip->left) * 2);
					unsigned short wSrc = pPalette[pPix[i - x]];
					if (nOp == PT_SPA_ALPHA)
					{
						if (nRunAlpha >= 255)
						{
							*pDst = wSrc;
						}
						else
						{
							// mix_2_pixel_color_alpha_use_eabdx: ((src-dst)*a >> 5) + dst, logical shr, a = alpha>>3
							DWORD dwSrcM = PtDupMaskA(wSrc, dwMask32);
							DWORD dwDstM = PtDupMaskA(*pDst, dwMask32);
							DWORD dwV = (DWORD)((int)(dwSrcM - dwDstM) * (nRunAlpha >> 3));
							dwV = (dwV >> 5) + dwDstM;
							*pDst = PtPackMaskedA(dwV, dwMask32);
						}
					}
					else if (nOp == PT_SPA_ALPHAEX)
					{
						// The asm sections disagree and that is preserved here:
						// only the unclipped section (left==0 && right==0) scales
						// the run alpha by nExAlpha ((nExAlpha*alpha)>>5); the
						// clipped sections use the raw run alpha.
						int nEff = (pClip->left == 0 && pClip->right == 0)
							? ((nExAlpha * nRunAlpha) >> 5) : nRunAlpha;
						if (nEff >= 255)
						{
							*pDst = wSrc;
						}
						else if (nEff > 0)
						{
							int a = nEff >> 3;
							DWORD dwV = PtDupMaskA(wSrc, dwMask32) * (DWORD)a
								+ PtDupMaskA(*pDst, dwMask32) * (DWORD)(32 - a);
							*pDst = PtPackMaskedA(dwV >> 5, dwMask32); // asm uses shr (logical)
						}
						// nEff == 0: asm blends with a=0, i.e. writes the destination back unchanged
					}
					else // PT_SPA_3LEVEL
					{
						if (nRunAlpha >= 200)
						{
							*pDst = wSrc;
						}
						else
						{
							// mix_2_pixel_color_use_eabdx: (src + 3*dst) / 4
							DWORD dwV = PtDupMaskA(wSrc, dwMask32) + PtDupMaskA(*pDst, dwMask32) * 3;
							*pDst = PtPackMaskedA(dwV >> 2, dwMask32);
						}
					}
				}
			}
			x += nLen;
		}
	}
}



// ===== helper extracted from Sources/Engine/Src/KDrawFont.cpp =====

//---------------------------------------------------------------------------
// Web port (asm-v1): pure-C reimplementation of the font blitters in this
// file. Font stream is per-line: each byte packs a run - low 5 bits are the
// run length, high 3 bits are the alpha level (0 = transparent run). Like
// the asm, nothing is drawn when the glyph is clipped on the left or right
// (Clipper.left / Clipper.right nonzero exits the asm immediately).
//---------------------------------------------------------------------------
static DWORD PtDupMaskF(unsigned short w, DWORD dwMask)
{
	DWORD d = (DWORD)w;
	return (d | (d << 16)) & dwMask;
}
static unsigned short PtPackMaskedF(DWORD v, DWORD dwMask)
{
	v &= dwMask;
	return (unsigned short)(v | (v >> 16));
}
#define PT_FONT_BLEND_PER_RUN  0
#define PT_FONT_BORDER         1
#define PT_FONT_SOLID          2
static void PtFontDrawC(const unsigned char* pFont, char* pDstStart, long nPitch,
		long nSrcWidth, const KClipper* pClip, int nMode,
		long nColor, long nAlpha, long nBorderColor, DWORD dwMask32)
{
	const unsigned char* p = pFont;
	long line, row;
	if (pClip->left != 0 || pClip->right != 0)
		return; // asm exits without drawing in this case
	for (line = 0; line < pClip->top; line++)
	{
		long nRemain = nSrcWidth;
		while (nRemain > 0)
		{
			int nByte = *p++;
			nRemain -= (nByte & 0x1f);
		}
	}
	for (row = 0; row < pClip->height; row++)
	{
		char* pDstRow = pDstStart + row * nPitch;
		long nRemain = pClip->width;
		long nPos = 0;
		while (nRemain > 0)
		{
			int nByte = *p++;
			int nLen = nByte & 0x1f;
			int nLevel = nByte >> 5;
			if (nLevel != 0)
			{
				int i;
				for (i = 0; i < nLen; i++)
				{
					unsigned short* pDst = (unsigned short*)(pDstRow + (nPos + i) * 2);
					if (nMode == PT_FONT_BORDER)
					{
						*pDst = (unsigned short)(nLevel == 7 ? nColor : nBorderColor); // asm: level 7 = glyph color, levels 1..6 = border color
					}
					else
					{
						long nTa = (nMode == PT_FONT_SOLID)
							? nAlpha
							: ((nAlpha * (nLevel << 2)) >> 5); // asm: (nAlpha * (level*4)) sar 5... values are small and positive
						DWORD dwV = PtDupMaskF((unsigned short)nColor, dwMask32) * (DWORD)nTa
							+ PtDupMaskF(*pDst, dwMask32) * (DWORD)(32 - nTa);
						*pDst = PtPackMaskedF((DWORD)((int)dwV >> 5), dwMask32); // asm uses sar
					}
				}
			}
			nPos += nLen;
			nRemain -= nLen;
		}
	}
}



// ===== helper extracted from Sources/Represent/iRepresent/Image/ImageOperation.cpp =====

//---------------------------------------------------------------------------
// Web port (asm-v1): pure-C reimplementation of the RLE sprite copies in
// this file. Same per-line RLE stream as the Engine blitters: (runLength,
// alpha) byte pairs, alpha == 0 is a transparent run, otherwise runLength
// palette-index bytes follow.
//---------------------------------------------------------------------------
static DWORD PtDupMaskR(unsigned short w, DWORD dwMask)
{
	DWORD d = (DWORD)w;
	return (d | (d << 16)) & dwMask;
}
static unsigned short PtPackMaskedR(DWORD v, DWORD dwMask)
{
	v &= dwMask;
	return (unsigned short)(v | (v >> 16));
}
#define PT_RIO_COPY    0
#define PT_RIO_ALPHA   1
#define PT_RIO_3LEVEL  2
static void PtRioRleDrawC(const unsigned char* pSpr, const unsigned short* pPalette,
		char* pDstStart, long nPitch, long nSrcWidth, const KRClipperInfo* pClip, int nOp)
{
	const DWORD dwMask32 = (DWORD)l_uRGBBitMask32;
	const unsigned char* p = pSpr;
	long line, row;
	for (line = 0; line < pClip->top; line++)
	{
		long x = 0;
		while (x < nSrcWidth)
		{
			int nLen = p[0]; int nAlpha = p[1]; p += 2;
			if (nAlpha) p += nLen;
			x += nLen;
		}
	}
	for (row = 0; row < pClip->height; row++)
	{
		char* pDstRow = pDstStart + row * nPitch;
		long x = 0;
		while (x < nSrcWidth)
		{
			int nLen = p[0]; int nRunAlpha = p[1]; p += 2;
			const unsigned char* pPix = p;
			if (nRunAlpha) p += nLen;
			if (nRunAlpha)
			{
				long nVisS = x < pClip->left ? pClip->left : x;
				long nVisE = (x + nLen) > (pClip->left + pClip->width) ? (pClip->left + pClip->width) : (x + nLen);
				long i;
				for (i = nVisS; i < nVisE; i++)
				{
					unsigned short* pDst = (unsigned short*)(pDstRow + (i - pClip->left) * 2);
					unsigned short wSrc = pPalette[pPix[i - x]];
					if (nOp == PT_RIO_COPY || (nOp == PT_RIO_ALPHA && nRunAlpha >= 255) || (nOp == PT_RIO_3LEVEL && nRunAlpha >= 200))
					{
						*pDst = wSrc;
					}
					else if (nOp == PT_RIO_ALPHA)
					{
						// this file's mix macro: (src*a + dst*(32-a)) >> 5, logical shr, a = alpha>>3
						DWORD dwV = PtDupMaskR(wSrc, dwMask32) * (DWORD)(nRunAlpha >> 3)
							+ PtDupMaskR(*pDst, dwMask32) * (DWORD)(32 - (nRunAlpha >> 3));
						*pDst = PtPackMaskedR(dwV >> 5, dwMask32);
					}
					else // PT_RIO_3LEVEL: (src + 3*dst) / 4
					{
						DWORD dwV = PtDupMaskR(wSrc, dwMask32) + PtDupMaskR(*pDst, dwMask32) * 3;
						*pDst = PtPackMaskedR(dwV >> 2, dwMask32);
					}
				}
			}
			x += nLen;
		}
	}
}


