/*******************************************************************************
// FileName			:	KMRU.cpp
// FileAuthor		:	Wooy
// FileCreateDate	:	2001-9-12 17:43:32
// FileDescription	:	ʹñ
// Revision Count	:
*******************************************************************************/
#include "KMRU.h"
#include "memory.h"
#include "malloc.h"

/*!**************************************************************************
// Purpose		: 캯
*****************************************************************************/
KMRU::KMRU()
{
	m_nCountInTurn = 0;
	m_nItemCount = 0;
	m_nMaxItemNum = 0;
	m_pItemTable = 0;
}

/*!**************************************************************************
// Purpose		: 
*****************************************************************************/
KMRU::~KMRU()
{
	Terminate();
}

/*!**************************************************************************
// Function		: KMRU::Init
// Purpose		: ʼ
// Return		: bool ɹ
// Argumant		: int nMaxItemNum ɵĿ
*****************************************************************************/
bool KMRU::Init(int nMaxItemNum)
{
	Terminate();
	if ((m_nMaxItemNum = nMaxItemNum) <= 0)
		return false;
	m_pItemTable = (KMruItem*)malloc(sizeof(KMruItem) *m_nMaxItemNum);
	memset(m_pItemTable, 0, sizeof(KMruItem) * m_nMaxItemNum);
	for( int i = 0; i < m_nMaxItemNum; i++)
	{
		m_pItemTable[i].Data = i;
	}
	return true;
}

/*!**************************************************************************
// Function		: KMRU::Terminate
// Purpose		: 
*****************************************************************************/
void KMRU::Terminate()
{
	m_nCountInTurn = 0;
	m_nItemCount = 0;
	m_nMaxItemNum = 0;
	if (m_pItemTable)
	{
		free(m_pItemTable);
		m_pItemTable = 0;
	}
}

/*!**************************************************************************
// Function		: KMRU::GetItemData
// Purpose		: ñָ
// Return		: unsigned short ָݣָڷ0
// Argumant		: int nIndex 	 ָ
*****************************************************************************/
unsigned short KMRU::GetItemData(int nIndex)
{
	if (nIndex >= m_nItemCount || nIndex < 0)
		return 0;
	return m_pItemTable[nIndex].Data;
}

/*!***************************************************************************
// Function		: KMRU::Update
// Purpose		: ִһֽʱMRUϢ¡
*****************************************************************************/
void KMRU::Update()
{
	int		i;
	for (i = 0; i < m_nItemCount; i++)
	{
		if (m_pItemTable[i].MRURecord != 0xff)
			m_pItemTable[i].MRURecord ++;
	}
}

/*!***************************************************************************
// Function		: KMRU::CommitText
// Purpose		: ύַõȫַͼеλ
// Argumant		: unsigned char  *pszString  ύַ
// Argumant		: int nCount	             ύַĸ
// Argumant		: unsigned short *pPositions ָڴ洢ַͼеλõĻ
// Argumant		: unsigned short *pNewItems  ָڴ洢½еĻ
// Argumant		: int& nNumNewItem			 ½еĿ
*****************************************************************************/
void KMRU::Commit(unsigned short *pString, int nCount, unsigned short *pPositions,
					  unsigned short *pNewItems, int& nNumNewItem)
{
	if (pString == 0 || pPositions == 0 || pNewItems == 0 || nCount <= 0)
		return;

	unsigned short	nCode, i;
	unsigned int	nInsertSpace, nDueSpace;

	nNumNewItem = 0;

	//Ƿʼµһ֣
	if (m_nCountInTurn + nCount > m_nMaxItemNum)
	{
		m_nCountInTurn = 0;
		Update();
//		if (nCount > m_nMaxItemNum)
//			nCount = m_nMaxItemNum;
	}
	m_nCountInTurn += nCount;

	//еַ
	for (i = 0; i < nCount; i++)
	{
		//ȡַı
		nCode = *pString++;
		if (!GetCharPos(nCode, 0, m_nItemCount, nDueSpace))
		{	//ַûڱ
			if (m_nItemCount < m_nMaxItemNum)	//Ƿпյ
				nInsertSpace = m_nItemCount++;
			else
				nInsertSpace = GetMostLongestUnusedItem();

			pNewItems[nNumNewItem * 2] = pPositions[i] = m_pItemTable[nInsertSpace].Data;
			pNewItems[nNumNewItem * 2 + 1] = m_pItemTable[nInsertSpace].Id = nCode;
			m_pItemTable[nInsertSpace].MRURecord = 0;

			//¼ڱеλ
			if (nInsertSpace != nDueSpace)
				AdjustCharPos(nInsertSpace, nDueSpace);
			
			nNumNewItem ++;
		}
		else
		{
			pPositions[i] = m_pItemTable[nDueSpace].Data;
			m_pItemTable[nDueSpace].MRURecord = 0;
		}
	}	
}


/*!**************************************************************************
// Function		: KMRU::AdjustCharPos
// Purpose		: ¼ڱеλãʹеId
// Argumant		: unsigned int nIndex    Ҫĵǰλ
// Argumant		: unsigned int nDueIndex ҪĿλ
*****************************************************************************/
void KMRU::AdjustCharPos(unsigned int nIndex, unsigned int nDueIndex)
{
	KMruItem		Temp;

	Temp = m_pItemTable[nIndex];
	if (nDueIndex < nIndex)
	{	//Ӧðǰ
		while(nIndex > nDueIndex)
		{
			m_pItemTable[nIndex] = m_pItemTable[nIndex - 1];
			nIndex --;
		}
		m_pItemTable[nDueIndex] = Temp;
	}
	else if (nDueIndex > nIndex + 1)
	{	//Ӧð
		nDueIndex --;
		while (nIndex  < nDueIndex)
		{
			m_pItemTable[nIndex] = m_pItemTable[nIndex + 1];
			nIndex ++;
		}
		m_pItemTable[nDueIndex] = Temp;
	}
}

/*!**************************************************************************
// Function		: KMRU::GetCharPos
// Purpose		: ڸΧڶλһַûҵӦõλã
// Return		: bool Ƿҵ
// Argumant		: unsigned short Id	       ҪҵId(ַı)
// Argumant		: int nFrom	               Χ
// Argumant		: int nTo		           뷶Χ
// Argumant		: unsigned int& nPosition  λ
*****************************************************************************/
bool KMRU::GetCharPos(unsigned short Id, int nFrom, int nCount, unsigned int& nPosition)
{
	unsigned int	nMiddle;
	int		nTo = nFrom + nCount - 1;
	//ҪnFromһҪСڵnToҶСm_nItemCount
	//Ϊ˺ǽӿڵڲʡȥԷǷж
	
	if (!nCount)
	{
		nPosition = nFrom;
		return false;
	}
	//Զַ
	while(nFrom < nTo)
	{
		nMiddle = (nFrom + nTo) >> 1;   // div 2
		if (Id < m_pItemTable[nMiddle].Id)
		{
			nTo = nMiddle - 1;
			continue;
		}
		if (Id > m_pItemTable[nMiddle].Id)
		{
			nFrom = nMiddle + 1;
			continue;
		}
		nPosition = nMiddle;
		return true;
	};
	if (Id == m_pItemTable[nFrom].Id)
	{
		nPosition = nFrom;
		return true;
	}
	if (Id < m_pItemTable[nFrom].Id)
		nPosition = nFrom;
	else
		nPosition = nTo + 1;
	return false;
}

/*!*****************************************************************************
// Function		: KMRU::GetMostEarlyUsedItem
// Purpose		: ڱûбʹ
// Return		: unsigned int ҵ
*****************************************************************************/
unsigned int KMRU::GetMostLongestUnusedItem()
{
	int	i, nMEU;
	nMEU = 0;
	for (i = 1; i < m_nItemCount; i++)
	{
		if (m_pItemTable[i].MRURecord > m_pItemTable[nMEU].MRURecord)
			nMEU = i;
	}
	return nMEU;
}
