//---------------------------------------------------------------------------
// Sword3 Engine (c) 1999-2000 by Kingsoft
//
// File:	KDrawDotFont.cpp
// Date:	2002.07.19
// Code:	QIUXIN
// Desc:	Dot Font Drawing Functions
//---------------------------------------------------------------------------
#include "KWin32.h"
#include "KCanvas.h"
#include "KDrawDotFont.h"
#if defined(__EMSCRIPTEN__)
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
#endif // __EMSCRIPTEN__

//---------------------------------------------------------------------------
// 函数:	DrawDotFont
// 功能:	绘制点阵的字体
// 参数:	KDrawNode*, KCanvas* 
// 返回:	void
//---------------------------------------------------------------------------
void g_DrawDotFont(void* node, void* canvas)
{
	KDrawNode* pNode = (KDrawNode *)node;
	KCanvas* pCanvas = (KCanvas *)canvas;
	
	long nX = pNode->m_nX;// x coord
	long nY = pNode->m_nY;// y coord
	long nWidth = pNode->m_nWidth;// width of font
	long nHeight = pNode->m_nHeight;// height of font
	long nColor = pNode->m_nColor;// color of font
	long nAlpha = 32-(pNode->m_nAlpha&0x001f);// nAlpha值1
	long nTmpAlpha = 0;// nAlpha值2
	void* lpFont = pNode->m_pBitmap;// font pointer
	void* lpBuffer = pCanvas->m_pCanvas;// canvas buffer
	long nPitch = pCanvas->m_nPitch;// canvas pitch
	long nMask32 = pCanvas->m_nMask32;// RGB mask 32bit

	
	// 对绘制区域进行裁剪
	KClipper Clipper;
	if (!pCanvas->MakeClip(nX, nY, nWidth, nHeight, &Clipper))
		return;
	
	// 计算屏幕下一行的偏移
	long nNextLine = nPitch - Clipper.width * 2;
	
#if defined(__EMSCRIPTEN__)
	PtFontDrawC((const unsigned char*)lpFont, (char*)lpBuffer + Clipper.y * nPitch + Clipper.x * 2, nPitch,
		nWidth, &Clipper, PT_FONT_BLEND_PER_RUN, nColor, nAlpha, 0, (DWORD)nMask32); // nAlpha local is already 32-(node alpha) here, as in the asm
#else
	__asm
	{
//---------------------------------------------------------------------------
// 计算 EDI 指向屏幕起点的偏移量 (以字节计)
// edi = nPitch * Clipper.y + nX * 2 + lpBuffer
//---------------------------------------------------------------------------
		mov		eax, nPitch
		mov		ebx, Clipper.y
		mul		ebx
		mov     ebx, Clipper.x
		add		ebx, ebx
		add     eax, ebx
		mov 	edi, lpBuffer
		add		edi, eax
//---------------------------------------------------------------------------
// 初始化 ESI 指向图块数据起点 (跳过 Clipper.top 行图形数据)
//---------------------------------------------------------------------------
		mov		esi, lpFont
		mov		ecx, Clipper.top
		or		ecx, ecx
		jz		loc_DrawDotFont_0011
		xor		eax, eax

loc_DrawDotFont_0008:

		mov		edx, nWidth

loc_DrawDotFont_0009:

		mov     al, [esi]
		inc     esi
		and		al, 0x1f
		sub		edx, eax
		jg		loc_DrawDotFont_0009
		dec     ecx
		jg  	loc_DrawDotFont_0008
//---------------------------------------------------------------------------
// jump acorrd Clipper.left, Clipper.right
//---------------------------------------------------------------------------
loc_DrawDotFont_0011:

		mov		eax, Clipper.left
		or		eax, eax
		jz		loc_DrawDotFont_0012
		jmp		loc_DrawDotFont_exit

loc_DrawDotFont_0012:

		mov		eax, Clipper.right
		or		eax, eax
		jz		loc_DrawDotFont_0100
		jmp		loc_DrawDotFont_exit
//---------------------------------------------------------------------------
// Clipper.left  == 0
// Clipper.right == 0
//---------------------------------------------------------------------------
loc_DrawDotFont_0100:

		mov		edx, Clipper.width

loc_DrawDotFont_0101:

		xor		eax, eax
		mov     al, [esi]
		inc     esi
		mov		ebx, eax
		shr		ebx, 5
		or		ebx, ebx
		jnz		loc_DrawDotFont_0102

		add		edi, eax
		add		edi, eax
		sub		edx, eax
		jg		loc_DrawDotFont_0101
		add		edi, nNextLine
		dec		Clipper.height
		jg		loc_DrawDotFont_0100
		jmp		loc_DrawDotFont_exit

loc_DrawDotFont_0102:

        shl     ebx, 2    //Alpha1 
		
		push    eax
		push    edx 
		mov     eax,nAlpha
		mul     ebx
        shr     eax,5 
        mov		nTmpAlpha, eax
		pop     edx  
		pop     eax 
   
		and		eax, 0x1f
		mov     ecx, eax
		push	eax
		push    edx

loc_DrawDotFont_Loop1:

		push	ecx
		mov     ecx, nColor				// ecx = ...rgb
		mov		ax, cx					// eax = ...rgb
		sal		eax, 16					// eax = rgb...
		mov		ax, cx					// eax = rgbrgb
		and		eax, nMask32			// eax = .g.r.b

		mov		cx, [edi]				// ecx = ...rgb
		mov		bx, cx					// ebx = ...rgb
		sal		ebx, 16					// ebx = rgb...
		mov		bx, cx					// ebx = rgbrgb
		and		ebx, nMask32			// ebx = .g.r.b

		mov		ecx, nTmpAlpha 			// ecx = nAlpha
		mul		ecx						// eax = eax*ecx
		neg		ecx						// ecx = -nAlpha
		add		ecx, 0x20				// ecx = 32-nAlpha
		xchg	eax, ebx				// exchange eax,ebx
		mul		ecx						// eax = eax*ecx
		add		eax, ebx				// eax = eax + ebx
		sar		eax, 5					// eax = eax/32
		and     eax, nMask32			// eax = .g.r.b

		mov     cx, ax					// ecx = ...r.b
		sar     eax, 16					// eax = ....g.
		or      ax, cx					// eax = ...rgb
        stosw                       

		pop		ecx
        loop    loc_DrawDotFont_Loop1

        pop     edx
        pop     eax

		sub		edx, eax
		jg		loc_DrawDotFont_0101
		add		edi, nNextLine
		dec		Clipper.height
		jg		loc_DrawDotFont_0100
		jmp		loc_DrawDotFont_exit

loc_DrawDotFont_exit:
	}
#endif // __EMSCRIPTEN__ (g_DrawDotFont)
}
