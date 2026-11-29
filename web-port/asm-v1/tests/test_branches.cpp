#include <cstdio>
#include <cstring>
#include <cstdint>
#include <cstdlib>

typedef unsigned int DWORD; typedef unsigned short WORD; typedef unsigned char BYTE; typedef int BOOL; typedef void* PVOID; typedef char* LPSTR; typedef const char* LPCSTR;
#define TRUE 1
#define FALSE 0

static int g_fail=0,g_pass=0;
#define CHECK(c,m) do{ if(c) g_pass++; else { g_fail++; printf("FAIL: %s (line %d)\n", m, __LINE__);} }while(0)

static long g_Mask16;

static BYTE t_Red(WORD wColor){ BYTE Red; 	Red = (BYTE)(wColor & 0x0031); // asm literally masks with 0x0031 (kept as-is)
 return Red; }

static BYTE t_Green(WORD wColor){ long Mask16 = g_Mask16; BYTE Green; 	{ WORD w = (WORD)(wColor >> 5); if (Mask16 != 0xffff) w = (WORD)(w & 0x0031); Green = (BYTE)(w & 0x0071); } // asm order: optional 0x0031 mask (skipped when Mask16==0xffff), then 0x0071
 return Green; }

static BYTE t_Blue(WORD wColor){ long Mask16 = g_Mask16; BYTE Blue; 	{ WORD w = (WORD)(wColor >> 10); if (Mask16 == 0xffff) w = (WORD)(w >> 1); Blue = (BYTE)(w & 0x0031); } return Blue; }

static WORD t_RGB555(int nRed,int nGreen,int nBlue){ WORD wColor; 	wColor = (WORD)((((nRed & 0xff) >> 3) << 10) | (((nGreen & 0xff) >> 3) << 5) | ((nBlue & 0xff) >> 3)); return wColor; }

static WORD t_RGB565(int nRed,int nGreen,int nBlue){ WORD wColor; 	wColor = (WORD)((((nRed & 0xff) >> 3) << 11) | (((nGreen & 0xff) >> 2) << 5) | ((nBlue & 0xff) >> 3)); return wColor; }

static void t_555To565(int nWidth,int nHeight,void* lpBitmap){ 	{ WORD* p = (WORD*)lpBitmap; long i, n = (long)nWidth * nHeight; for (i = 0; i < n; i++) { WORD v = p[i]; p[i] = (WORD)(((v >> 5) << 6) | (v & 0x001f)); } } }

static void t_565To555(int nWidth,int nHeight,void* lpBitmap){ 	{ WORD* p = (WORD*)lpBitmap; long i, n = (long)nWidth * nHeight; for (i = 0; i < n; i++) { WORD v = p[i]; p[i] = (WORD)(((v >> 6) << 5) | (v & 0x001f)); } } }

static void t_MemCopy(PVOID lpDest,PVOID lpSrc,DWORD dwLen){ 	memcpy(lpDest, lpSrc, dwLen); }

static BOOL t_MemComp(PVOID lpDest,PVOID lpSrc,DWORD dwLen){ 	return (0 == memcmp(lpDest, lpSrc, dwLen)); }

static void t_MemFillB(PVOID lpDest,DWORD dwLen,BYTE byFill){ 	memset(lpDest, byFill, dwLen); }

static void t_MemFillW(PVOID lpDest,DWORD dwLen,WORD wFill){ 	{ DWORD i; for (i = 0; i < dwLen; i++) ((WORD*)lpDest)[i] = wFill; } // asm: dwLen counts WORDs (rep stosd/stosw); the old #else memset is NOT equivalent, do not reuse it
 }

static void t_MemFillD(PVOID lpDest,DWORD dwLen,DWORD dwFill){ 	{ DWORD i; for (i = 0; i < dwLen; i++) ((DWORD*)lpDest)[i] = dwFill; } // asm: dwLen counts DWORDs (rep stosd); the old #else memset is NOT equivalent
 }

static void t_MemXore(PVOID lpDest,DWORD dwLen,DWORD dwXor){ 	{ DWORD i, nCount = dwLen >> 2; for (i = 0; i < nCount; i++) ((DWORD*)lpDest)[i] ^= dwXor; } // asm xors full dwords only
 }

static int t_StrLen(LPCSTR lpStr){ 	return (int)strlen(lpStr); }

static void t_StrCpyLen(LPSTR lpDest,LPCSTR lpSrc,int nMaxLen){ 	if (nMaxLen > 0) { int nLen = (int)strlen(lpSrc); if (nLen > nMaxLen - 1) nLen = nMaxLen - 1; memcpy(lpDest, lpSrc, nLen); lpDest[nLen] = 0; } // asm: nMaxLen<=0 writes nothing, nMaxLen==1 writes only the NUL
 }

static void t_StrUpper(LPSTR lpDest){ 	{ char* p = lpDest; while (*p) { if (*p >= 'a' && *p <= 'z') *p = (char)(*p - 0x20); p++; } } }

struct KClipper { long x,y,width,height,left,top,right; };

static void t_DrawFade(void* lpBuffer,int nPitch,KClipper Clipper,long nAlpha,DWORD dwRGBMask1,DWORD dwRGBMask2){ 	{
		char* pDst = (char*)lpBuffer + Clipper.y * nPitch + Clipper.x * 2;
		long r, c, nPairs = Clipper.width >> 1; // asm processes DWORDs (2 pixels); an odd last pixel is untouched, as in asm
		for (r = 0; r < Clipper.height; r++)
		{
			DWORD* pD = (DWORD*)pDst;
			for (c = 0; c < nPairs; c++)
			{
				DWORD v = pD[c];
				DWORD a = ((v & dwRGBMask1) * (DWORD)nAlpha) >> 5; a &= dwRGBMask1; // asm: imul first, then shr 5
				DWORD b = ((v & dwRGBMask2) >> 5) * (DWORD)nAlpha; b &= dwRGBMask2; // asm: shr 5 first, then imul (overflow guard)
				pD[c] = a | b;
			}
			pDst += nPitch;
		}
	} }

int KSG_DecodeEncode(size_t uSize, unsigned char *pbyBuf, unsigned *puKey)
{
    unsigned *puBuf = (unsigned *)pbyBuf;
    unsigned uKey = *puKey;
    unsigned uRemainSize = uSize % 4;
    uSize /= 4;

    while (uSize-- > 0)
        *puBuf++ ^= uKey;

    pbyBuf = (unsigned char *)puBuf;
    
    while (uRemainSize-- > 0)
    {
        *pbyBuf++ ^= (unsigned char)(uKey & 0xff);
        uKey >>= 8;
    }

    *puKey = (*puKey * 31) + 134775813L;

    return true;
}

static int KSG_AsmTranscribed(size_t uSize, unsigned char *pbyBuf, unsigned *puKey){
    // transcribed directly from the x86 asm in KSG_DecodeEncode_ASM
    unsigned *puBuf=(unsigned*)pbyBuf; unsigned uKey=*puKey; size_t n=uSize>>2; size_t rem=uSize&3; size_t k;
    for(k=0;k<n;k++) puBuf[k]^=uKey;
    unsigned char* p=(unsigned char*)(puBuf+n); unsigned key=uKey;
    for(k=0;k<rem;k++){ p[k]^=(unsigned char)(key&0xff); key>>=8; }
    *puKey = uKey*31u + 134775813u;
    return 1;
}


int main(){
    // KColors: replicate asm by hand for a few values
    CHECK(t_Red(0xffff) == (0xffff & 0x0031), "g_Red mask 0x0031");
    CHECK(t_RGB565(255,255,255) == 0xffff, "RGB565 white");
    CHECK(t_RGB565(255,0,0) == 0xf800, "RGB565 red");
    CHECK(t_RGB555(255,0,0) == 0x7c00, "RGB555 red");
    g_Mask16 = 0x07e0; // not 0xffff path
    CHECK(t_Green(0xffff) == ((WORD)((0xffff>>5) & 0x0031) & 0x0071), "g_Green non-ffff mask path");
    g_Mask16 = 0xffff;
    CHECK(t_Green(0xffff) == ((WORD)(0xffff>>5) & 0x0071), "g_Green ffff path skips 0x0031");
    CHECK(t_Blue(0xffff) == ((WORD)((0xffff>>10)>>1) & 0x0031), "g_Blue ffff path shifts");
    { WORD px[2]={0x7fff,0x03e0}; t_555To565(2,1,px); CHECK(px[0]==(WORD)(((0x7fff>>5)<<6)|(0x7fff&0x1f)), "555to565 a"); CHECK(px[1]==(WORD)(((0x03e0>>5)<<6)|(0x03e0&0x1f)), "555to565 b"); }
    { WORD px[1]={0xffff}; t_565To555(1,1,px); CHECK(px[0]==(WORD)(((0xffff>>6)<<5)|(0xffff&0x1f)), "565to555"); }

    // KMemBase
    { char a[8]="abcdefg", b[8]={0}; t_MemCopy(b,a,5); CHECK(memcmp(b,"abcde",5)==0, "MemCopy"); CHECK(t_MemComp(a,b,5)==TRUE && t_MemComp(a,b,6)==FALSE, "MemComp"); }
    { WORD w[4]={0,0,0,0}; t_MemFillW(w,3,0xABCD); CHECK(w[0]==0xABCD&&w[1]==0xABCD&&w[2]==0xABCD&&w[3]==0, "MemFill WORD: dwLen counts WORDs"); }
    { DWORD d[3]={0,0,0}; t_MemFillD(d,2,0x11223344); CHECK(d[0]==0x11223344&&d[1]==0x11223344&&d[2]==0, "MemFill DWORD: dwLen counts DWORDs"); }
    { unsigned char m[10]; memset(m,0xFF,10); t_MemXore(m,10,0x0F0F0F0F); CHECK(m[0]==0xF0&&m[7]==0xF0&&m[8]==0xFF&&m[9]==0xFF, "MemXore: full dwords only"); }

    // KStrBase
    CHECK(t_StrLen("hello")==5, "StrLen");
    { char d[16]; memset(d,'X',16); t_StrCpyLen(d,"abcdefgh",0); CHECK(d[0]=='X', "StrCpyLen 0: nothing written"); }
    { char d[16]; memset(d,'X',16); t_StrCpyLen(d,"abcdefgh",1); CHECK(d[0]==0 && d[1]=='X', "StrCpyLen 1: only NUL"); }
    { char d[16]; memset(d,'X',16); t_StrCpyLen(d,"abcdefgh",5); CHECK(strcmp(d,"abcd")==0, "StrCpyLen 5: abcd+NUL"); }
    { char d[16]; memset(d,'X',16); t_StrCpyLen(d,"ab",5); CHECK(strcmp(d,"ab")==0, "StrCpyLen short src"); }
    { char d[]="aBc9z"; t_StrUpper(d); CHECK(strcmp(d,"ABC9Z")==0, "StrUpper"); }

    // KDrawFade: width 3 (odd) -> only first 2 pixels (1 dword) processed
    { DWORD row[2]; WORD* wp=(WORD*)row; wp[0]=0xffff; wp[1]=0xffff; wp[2]=0x1234; wp[3]=0x5678;
      KClipper clip={0,0,3,1,0,0,0};
      t_DrawFade(row, 8, clip, 16, 0x07e0f81f, 0xf81f07e0);
      DWORD v=0xffffffff; DWORD a=((v&0x07e0f81f)*16)>>5; a&=0x07e0f81f; DWORD b=((v&0xf81f07e0)>>5)*16; b&=0xf81f07e0;
      CHECK(row[0]==(a|b), "Fade dword formula");
      CHECK(wp[2]==0x1234, "Fade: odd last pixel untouched"); }

    // KSG equivalence: C twin vs transcribed asm on random data
    for (int t=0;t<200;t++){
        unsigned char b1[37], b2[37]; for(int i=0;i<37;i++) b1[i]=b2[i]=(unsigned char)rand();
        unsigned k1=0x12345678u+t, k2=k1; size_t n=rand()%38;
        KSG_DecodeEncode(n,b1,&k1); KSG_AsmTranscribed(n,b2,&k2);
        if (memcmp(b1,b2,37)!=0 || k1!=k2){ CHECK(0,"KSG mismatch"); break; }
        if (t==199) CHECK(1,"KSG: 200 random cases identical");
    }

    printf("branches test: %d passed, %d failed\n", g_pass, g_fail);
    return g_fail?1:0;
}
