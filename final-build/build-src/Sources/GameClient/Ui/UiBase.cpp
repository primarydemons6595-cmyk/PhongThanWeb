/*****************************************************************************************
//	ϵͳģ
//	Copyright : Kingsoft 2002
//	Author	:   Wooy(Wu yue)
//	CreateTime:	2002-7-17
*****************************************************************************************/
#include "KWin32.h"
#include "PhongThanCompose.h"
#include "KProtocol.h"
#include "KWin32Wnd.h"
#include "KIniFile.h"
#include "UiBase.h"
#include "KFilePath.h"
#include "KIme.h"
#include "../../core/src/coreshell.h"
#include "../../core/src/GameDataDef.h"
#include "../../Engine/src/KDebug.h"
#include "Elem/MouseHover.h"
#include "Elem/SpaceOver.h"
#include "Elem/WndShowAnimate.h"
#include "Elem/WndObjContainer.h"
#include "UiCase/UiInformation.h"
#include "UiCase/UiInformation1.h"
#include "UiCase/UiInformation2.h"
#include "UiCase/UiSelColor.h"
#include "UiCase/UiPlayerBar.h"
#include "UiCase/UiStatus.h"
#include "UiCase/UiMiniMap.h"
#include "UiCase/UiMsgCentrePad.h"
//#include "UiCase/UiManage.h"
#include "UiCase/UiOptions.h"
#include "UiCase/UiItem.h"
#include "UiCase/UiExpandItem.h"
#include "UiCase/UiSkills.h"
#include "UiCase/UiStoreBox.h"
#include "UiCase/UiChatCentre.h"
#include "UiCase/UiChannelSubscibe.h"
#include "UiCase/UiTeamManage.h"
#include "Uicase/UiShop.h"
#include "UiCase/UiHeaderControlBar.h"
#include "UiCase/UiSysMsgCentre.h"
#include "UiCase/UiMsgSel.h"
#include "UiCase/UiSelPlayerNearby.h"
#include "UiCase/UiSkillTree.h"
#include "UiCase/UiHelper2.h"
#include "UiCase/UiAutoPlay.h"
#include "UiCase/UiPlayerLock.h"
#include "UiChatPhrase.h"
#include "ShortcutKey.h"
#include "Elem/Wnds.h"
#include "Elem/PopupMenu.h"
#include "../../Represent/iRepresent/iRepresentShell.h"

extern iRepresentShell *g_pRepresentShell;
extern iCoreShell *g_pCoreShell;


#define    UI_INFO_FILE_PATH            "\\Ui"                //ϢļŵĸĿ¼
#define    UI_COMMON_CONFIG_FILE        "\\Ui\\Setting.ini"
#define    UI_PUBLIC_SETTING            "UiPubLicSetting.ini"            //ĳ淽趨ļ

#define    UI_USER_DATA_FOLDER            "\\UserData"        //ݵĴĿ¼λ
#define    UI_USER_DATA_TEMP_FOLDER    "\\UserData\\Temp"    //ݵʱĿ¼λ
#define    UI_COMMON_SETTING_FILE        "\\UserData\\UiCommon.ini"//湫õļ
#define UI_PRIVATE_SETTING_FILE        "UiConfig.ini"        //ݵĴ洢ļ
#define UI_AUTO_SETTING_FILE        "UiAutoConfig.ini"
#define    THEME_SECTION            "Theme"
#define    FONT_SECTION            "FontList"
#define    AVT_FILENAME            "Avt.spr"

const char *$Main = "Main";

KUiBase g_UiBase;

//--------------------------------------------------------------------------
//	ܣ캯
//--------------------------------------------------------------------------
KUiBase::KUiBase() {
    m_CurScheme[0] = 0;
    m_CurSchemePath[0] = 0;
    m_UserAccountId[0] = 0;
    m_pUiCommSettingFile = NULL;    //湫õļ
    m_pUiPrivateSettingFile = NULL;    //ǰ˺ŵļ
    m_Status = UIS_S_IDLE;
    m_PrevStatus = UIS_S_IDLE;
}

//--------------------------------------------------------------------------
//	ܣ
//--------------------------------------------------------------------------
KUiBase::~KUiBase() {
}

//--------------------------------------------------------------------------
//	ܣ˳
//--------------------------------------------------------------------------
void KUiBase::Exit() {
    m_UserAccountId[0] = 0;
    CloseCommSettingFile(false);
    ClosePrivateSettingFile(false);
    CloseCommConfigFile();
}

#ifdef _DEBUG
extern int WND_SHOW_MOUSE_OVER_WND;
#endif

//ݵʱĿ¼λ
const char *KUiBase::GetUserTempDataFolder() {
    return UI_USER_DATA_TEMP_FOLDER;
}

//ݵʱĿ¼ڵȫļ
void KUiBase::CleanTempDataFolder() {
    ClearFolder(UI_USER_DATA_TEMP_FOLDER, false);
}

//ǰ˽ݵĴ洢Ŀ¼
void KUiBase::ClearFolder(const char *pszFolder, bool bDeleteFolder) {
    char szPathFile[MAX_PATH];
    WIN32_FIND_DATA FileData;
    HANDLE hFind;

    if (pszFolder && pszFolder[0]) {
        g_GetFullPath(szPathFile, (char *) pszFolder);
        int nLen = strlen(szPathFile) + 1;
        strcat(szPathFile, "\\*.*");
        hFind = FindFirstFile(szPathFile, &FileData);
        if (hFind != INVALID_HANDLE_VALUE) {
            do {
                strcpy(szPathFile + nLen, FileData.cFileName);
                SetFileAttributes(szPathFile, FILE_ATTRIBUTE_NORMAL);
                DeleteFile(szPathFile);
            } while (FindNextFile(hFind, &FileData));
            FindClose(hFind);
        }
        if (bDeleteFolder) {
            szPathFile[nLen - 1] = 0;
            RemoveDirectory(szPathFile);
        }
    }
}

//--------------------------------------------------------------------------
//	ܣʼ
//--------------------------------------------------------------------------
int KUiBase::Init() {
    if (g_pIme) {
        g_pIme->DisableLanguageChange();
        g_pIme->CloseIME();
        g_pIme->TurnOn();
    }

    KIniFile * pSetting = GetCommSettingFile();
    char SchemeName[32] = "";
    int nInterval = 20;
    if (pSetting) {
        pSetting->GetString("Main", "LastUsedScheme", "", SchemeName, 32);
        pSetting->GetInteger("Main", "WndMoveInterval", 20, &nInterval);
#ifdef _DEBUG
        int	nValue;
        pSetting->GetInteger("Main", "ShowDebugFrameText", 0, &nValue);
        WND_SHOW_DEBUG_FRAME_TEXT = nValue;
        pSetting->GetInteger("Main", "ShowMouseOverWnd", 0, &nValue);
        WND_SHOW_MOUSE_OVER_WND = nValue;
#endif
        CloseCommSettingFile(false);
    }
    g_CreatePath(UI_USER_DATA_FOLDER);
    g_CreatePath(UI_USER_DATA_TEMP_FOLDER);
    KWndShowAnimate::SetInterval(nInterval);
    LoadScheme(SchemeName);
    return true;
}

//--------------------------------------------------------------------------
//	ܣû˺
//--------------------------------------------------------------------------
void KUiBase::SetUserAccount(char *pszId, char *pszRole) {
    if (pszId == NULL || pszId[0] == 0 || pszRole == NULL || pszRole[0] == 0)
        return;

    //()idöӦַid
    {
        m_UserAccountId[0] = 0;
        unsigned int uID1 = g_FileName2Id(pszId);
        unsigned int uID2 = ~g_FileName2Id(pszRole);
        int nLen1 = strlen(pszId);
        int nLen2 = strlen(pszRole);
        sprintf(m_UserAccountId, "%x%xl%x%x", uID1, nLen1, nLen2, uID2);
    }
}

//ǰ˽ݵĴ洢Ŀ¼
void KUiBase::CleanPrivateDataFolder() {
    char szBuffer[MAX_PATH];
    sprintf(szBuffer, "%s\\%s", UI_USER_DATA_FOLDER, m_UserAccountId);
    ClearFolder(szBuffer, true);
}

//ǰ˽ݵĳļ
void KUiBase::DeletePrivateDataFile(const char *pszFileName) {
    char szBuffer[MAX_PATH], szPathFile[MAX_PATH];

    if (pszFileName && pszFileName[0]) {
        sprintf(szBuffer, "%s\\%s\\%s", UI_USER_DATA_FOLDER, m_UserAccountId, pszFileName);
        g_GetFullPath(szPathFile, (char *) szBuffer);
        SetFileAttributes(szPathFile, FILE_ATTRIBUTE_NORMAL);
        DeleteFile(szPathFile);
    }
}

//--------------------------------------------------------------------------
//	ܣü¼綨ƵĴλ
//--------------------------------------------------------------------------
void CreateBlackListUnit();

void KUiBase::LoadPrivateConfig() {
    CreateBlackListUnit();

    KIniFile * pConfigFile = GetPrivateSettingFile();

    if (pConfigFile) {
        //----ȡڷ趨----
        char SchemeName[32];
        pConfigFile->GetString("Main", "Scheme", "Mc nh", SchemeName, 32);
        if (SchemeName[0] && LoadScheme(SchemeName)) {
            //----趨----
            KUiPlayerBar::LoadPrivateSetting(pConfigFile);
            KUiSkillTree::LoadConfig(pConfigFile);
            KShortcutKeyCentre::LoadPrivateSetting(pConfigFile);
            KUiChatCentre::LoadPrivateSetting(pConfigFile);    //KShortcutKeyCentre֮,ΪнűUnit
            KUiAutoPlay::LoadPrivateSetting();
            //----趨----
        }
        ClosePrivateSettingFile(false);
    }
}

//--------------------------------------------------------------------------
//	ܣ洢ü¼
//--------------------------------------------------------------------------
#include "../Login/Login.h"

int KUiBase::SavePrivateConfig() {
    if (m_UserAccountId[0] == 0)
        return true;

    KIniFile * pConfigFile = GetPrivateSettingFile();
    if (pConfigFile) {
        pConfigFile->Clear();

        pConfigFile->WriteInteger("Main", "Version", KPROTOCOL_VERSION);
        pConfigFile->WriteString("Main", "Scheme", m_CurScheme);
        //----ڱ趨----
        KUiSkillTree::SaveConfig(pConfigFile);
        KUiPlayerBar::SavePrivateSetting(pConfigFile);
        KUiChatCentre::SavePrivateSetting(pConfigFile);
        KShortcutKeyCentre::SavePrivateSetting(pConfigFile);
        KUiAutoPlay::SavePrivateSetting();
        //----ڱ趨----
        ClosePrivateSettingFile(true);
        return true;
    }
    return false;
}

//--------------------------------------------------------------------------
//	ܣõǰ˺ڽϵͳеid
//--------------------------------------------------------------------------
int KUiBase::GetUserPrivateDataFolder(char *pszFilePath, int nSize) {
    char szFilePath[MAX_PATH];
    sprintf(szFilePath, "%s\\%s\\", UI_USER_DATA_FOLDER, m_UserAccountId);
    g_CreatePath(szFilePath);
    if (pszFilePath && nSize > (int) (strlen(szFilePath))) {
        strcpy(pszFilePath, szFilePath);
        return true;
    }
    return false;
}


int g_nWindowNTFlag = false;

static int _KSG_GetWindowVersion() {
    g_nWindowNTFlag = (GetVersion() < 0x80000000);

    return true;
}

//--------------------------------------------------------------------------
//	ܣĳַ(Skin)
//--------------------------------------------------------------------------
int KUiBase::LoadScheme(const char *pScheme) {
    _KSG_GetWindowVersion();

    if (pScheme == NULL)
        return false;

    if (m_CurScheme[0] != 0 && strcmp(pScheme, m_CurScheme) == 0)
        return true;

    char Buffer[MAX_PATH];
    char OldSchemePath[MAX_PATH];
    OldSchemePath[0] = 0;
    if (m_CurSchemePath[0])
        strcpy(OldSchemePath, m_CurSchemePath);

    if (GetSchemePath(pScheme)) {
        int nCount, nId, i;
        KIniFile Ini;

        char Section[8];
        //----ж----
        if (g_pRepresentShell && OldSchemePath[0])
            sprintf(Buffer, "%s\\"UI_PUBLIC_SETTING, OldSchemePath);
        if (g_pRepresentShell && OldSchemePath[0] && Ini.Load(Buffer) &&
            Ini.GetInteger(FONT_SECTION, "Count", 0, &nCount)) {
            for (i = 0; i < nCount; i++) {
                itoa(i, Section, 10);
                if (Ini.GetInteger(FONT_SECTION, Section, 0, &nId))
                    g_pRepresentShell->ReleaseAFont(nId);
            }
        }

        // Load the selected skin settings first; older runtimes kept this file directly under Ui.
        sprintf(Buffer, "%s\\"UI_PUBLIC_SETTING, m_CurSchemePath);
        BOOL bPublicSettingLoaded = Ini.Load(Buffer);
        if (!bPublicSettingLoaded) {
            sprintf(Buffer, "%s\\"UI_PUBLIC_SETTING, UI_INFO_FILE_PATH);
            bPublicSettingLoaded = Ini.Load(Buffer);
        }
        if (!bPublicSettingLoaded) {
            FILE* pFontLoadLog = fopen("ui_font_load.log", "a");
            if (pFontLoadLog) {
                fprintf(pFontLoadLog, "failed scheme=%s path=%s fallback=%s\\n",
                    m_CurScheme, m_CurSchemePath,
                    UI_INFO_FILE_PATH "\\" UI_PUBLIC_SETTING);
                fclose(pFontLoadLog);
            }
            m_CurScheme[0] = 0;
            m_CurSchemePath[0] = 0;
            return false;
        }

        //--------
        if (g_pRepresentShell && Ini.GetInteger(FONT_SECTION, "Count", 0, &nCount)) {
            for (i = 0; i < nCount; i++) {
                itoa(i, Section, 10);
				if (Ini.GetInteger(FONT_SECTION, Section, 0, &nId)) {
					strcat(Section, "_File");
					if (Ini.GetString(FONT_SECTION, Section, "", Buffer, sizeof(Buffer)) &&
						Buffer[0]) {
						char RequestedFont[MAX_PATH];
						strncpy(RequestedFont, Buffer, sizeof(RequestedFont) - 1);
						RequestedFont[sizeof(RequestedFont) - 1] = 0;
						BOOL bFontCreated = g_pRepresentShell->CreateAFont(
							RequestedFont, CHARACTER_CODE_SET_GBK, nId);
						const char *pLoadedFont = RequestedFont;
						if (!bFontCreated) {
							// Fall back only to the original VNG fonts shipped in this runtime.
							const char *pVngFont = "\\Font\\14.fnt";
							if (nId >= 18)
								pVngFont = "\\Font\\18.fnt";
							else if (nId >= 16)
								pVngFont = "\\Font\\16.fnt";
							pLoadedFont = pVngFont;
							bFontCreated = g_pRepresentShell->CreateAFont(
								pVngFont, CHARACTER_CODE_SET_GBK, nId);
						}
						FILE* pFontLoadLog = fopen("ui_font_load.log", "a");
						if (pFontLoadLog) {
							fprintf(pFontLoadLog,
								"font index=%d id=%d requested=%s loaded=%s result=%d\n",
								i, nId, RequestedFont, pLoadedFont,
								bFontCreated ? 1 : 0);
							fclose(pFontLoadLog);
						}
					}
                }
            }
        }
        //--------
        WndObjContainerInit(&Ini);

        for (i = CURSOR_NORMAL; i < CURSOR_INDEX_COUNT; i++) {
            itoa(i, Section, 10);
            if (g_nWindowNTFlag)
                Ini.GetString("CursorList", Section, "", Buffer, sizeof(Buffer));
            else    // Win9x
                Ini.GetString("CursorList98", Section, "", Buffer, sizeof(Buffer));

            Wnd_LoadCursor(i, Buffer);//ָԴ
        }

        LoadSchemeForEachWnd();

        return true;
    }
    return false;
}

void KUiBase::LoadSchemeForEachWnd() {
    //----ڽ淽----
    KUiPlayerBar::LoadScheme(m_CurSchemePath);
    KUiMsgCentrePad::LoadScheme(m_CurSchemePath);
    KUiOptions::LoadScheme(m_CurSchemePath);
    KUiItem::LoadScheme(m_CurSchemePath);
    KUiExpandItem::LoadScheme(m_CurSchemePath);
    KUiSkills::LoadScheme(m_CurSchemePath);
    KUiStoreBox::LoadScheme(m_CurSchemePath);
    KUiMsgSel::LoadScheme(m_CurSchemePath);
    KUiSelPlayerNearby::LoadScheme(m_CurSchemePath);
    KUiChatCentre::LoadScheme(m_CurSchemePath);
    KUiTeamManage::LoadScheme(m_CurSchemePath);
    KUiHeaderControlBar::LoadScheme(m_CurSchemePath);
    KUiShop::LoadScheme(m_CurSchemePath);
    KUiSysMsgCentre::LoadScheme(m_CurSchemePath);
    KUiMiniMap::LoadScheme(m_CurSchemePath);
    g_MouseOver.LoadScheme(m_CurSchemePath);
    g_SpaceOver.LoadScheme(m_CurSchemePath);
    g_UiInformation.LoadScheme(m_CurSchemePath);
    g_UiInformation1.LoadScheme(m_CurSchemePath);
    g_UiInformation2.LoadScheme(m_CurSchemePath);
    KPopupMenu::LoadTheme(m_CurSchemePath);
    KUiSelColor::LoadScheme(m_CurSchemePath);
    //----ڽ淽----
}

//--------------------------------------------------------------------------
//	ܣõǰָ淽Ŀ¼δҵָķȡһ
//		ĬϷΪǰ
//	pScheme --> ָ淽
//--------------------------------------------------------------------------
int KUiBase::GetSchemePath(const char *pScheme) {
    KIniFile * pIni = NULL;
    int nCount;
    char Buff[32], Key[32];

    if (pScheme == NULL ||
        (pIni = GetCommConfigFile()) == NULL)
        return false;

    pIni->GetInteger(THEME_SECTION, "Count", 0, &nCount);
    for (int i = 0; i < nCount; i++) {
        itoa(i, Key, 10);
        if (pIni->GetString(THEME_SECTION, Key, "", Buff, 32)) {
            if (strcmp(Buff, pScheme) == 0) {
                strcpy(m_CurScheme, pScheme);
                strcat(Key, "_Path");
                if (pIni->GetString(THEME_SECTION, Key, "", Buff, 32) && Buff[0]) {
                    sprintf(m_CurSchemePath, "%s\\%s", UI_INFO_FILE_PATH, Buff);
                    CloseCommConfigFile();
                    return true;
                }
            }
        }
    }
    if (pIni->GetString(THEME_SECTION, "0", "", m_CurScheme, 32) &&
        pIni->GetString(THEME_SECTION, "0_Path", "", Buff, 32) && Buff[0]) {
        sprintf(m_CurSchemePath, "%s\\%s", UI_INFO_FILE_PATH, Buff);
        CloseCommConfigFile();
        return true;
    }
    CloseCommConfigFile();
    return false;
}

//--------------------------------------------------------------------------
//	ܣý淽Ŀ
//--------------------------------------------------------------------------
int KUiBase::SchemeCount() {
    int nCount = 0;
    KIniFile * pIni = GetCommConfigFile();
    if (pIni) {
        pIni->GetInteger(THEME_SECTION, "Count", 0, &nCount);
        if (nCount < 0)
            nCount = 0;
        CloseCommConfigFile();
    }
    return nCount;
}

//--------------------------------------------------------------------------
//	ܣĳ淽·
//	pName --> ڻȡƣΪָһȲСڵ32Ļָ룬߿ָ롣
//		  pPath --> ڻȡ·ΪָһȲСڵ32Ļָ룬߿ָ롣
//--------------------------------------------------------------------------
int KUiBase::GetScheme(int nIndex, char *pName, char *pPath) {
    KIniFile Ini;
    int nCount = 0;
    KIniFile * pIni = GetCommConfigFile();
    if (pIni) {
        Ini.GetInteger(THEME_SECTION, "Count", 0, &nCount);
        if (nIndex >= 0 && nIndex < nCount) {
            char Num[8] = "";
            itoa(nIndex, Num, 10);
            if (pName)
                Ini.GetString(THEME_SECTION, Num, "", pName, 32);
            if (pPath)
                Ini.GetString(THEME_SECTION, Num, "", pPath, 32);
            return true;
        }
        CloseCommConfigFile();
    }
    return false;
}

//--------------------------------------------------------------------------
//	ܣõǰ淽·
//--------------------------------------------------------------------------
int KUiBase::GetCurSchemePath(char *pBuffer, int nSize) {
    if (pBuffer && nSize >= (int) strlen(m_CurSchemePath) + 1) {
        strcpy(pBuffer, m_CurSchemePath);
        return true;
    }
    return false;
}

//--------------------------------------------------------------------------
//	ܣ򿪱湫õļ
//--------------------------------------------------------------------------
KIniFile *KUiBase::GetCommSettingFile() {
    if (m_pUiCommSettingFile == NULL) {
        m_pUiCommSettingFile = new KIniFile;
        if (m_pUiCommSettingFile)
            m_pUiCommSettingFile->Load((char *) UI_COMMON_SETTING_FILE);
    }
    return m_pUiCommSettingFile;
}

//--------------------------------------------------------------------------
//	ܣرձ湫õļ
//--------------------------------------------------------------------------
void KUiBase::CloseCommSettingFile(bool bSave) {
    if (m_pUiCommSettingFile) {
        if (bSave)
            m_pUiCommSettingFile->Save((char *) UI_COMMON_SETTING_FILE);
        delete (m_pUiCommSettingFile);
        m_pUiCommSettingFile = NULL;
    }
}

KIniFile *KUiBase::GetCommConfigFile() {
    if (m_pUiCommConfigFile == NULL) {
        m_pUiCommConfigFile = new KIniFile;
        if (m_pUiCommConfigFile &&
            !m_pUiCommConfigFile->Load((char *) UI_COMMON_CONFIG_FILE)) {
            delete m_pUiCommConfigFile;
            m_pUiCommConfigFile = NULL;
        }
    }
    return m_pUiCommConfigFile;
}

void KUiBase::CloseCommConfigFile() {
    if (m_pUiCommConfigFile) {
        delete (m_pUiCommConfigFile);
        m_pUiCommConfigFile = NULL;
    }
}

//--------------------------------------------------------------------------
//	ܣ򿪴򿪵ǰ˺ŵļ
//--------------------------------------------------------------------------
KIniFile *KUiBase::GetPrivateSettingFile() {
    if (m_pUiPrivateSettingFile == NULL && m_UserAccountId[0]) {
        m_pUiPrivateSettingFile = new KIniFile;
        if (m_pUiPrivateSettingFile) {
            char szFile[MAX_PATH];
            sprintf(szFile, "%s\\%s\\%s", UI_USER_DATA_FOLDER, m_UserAccountId, UI_PRIVATE_SETTING_FILE);
            m_pUiPrivateSettingFile->Load(szFile);
        }
    }
    return m_pUiPrivateSettingFile;
}

//--------------------------------------------------------------------------
//	ܣرմ򿪵ǰ˺ŵļ
//--------------------------------------------------------------------------
void KUiBase::ClosePrivateSettingFile(bool bSave) {
    if (m_pUiPrivateSettingFile) {
        if (bSave && m_UserAccountId[0]) {
            char szFileName[MAX_PATH];
            sprintf(szFileName, "%s\\%s", UI_USER_DATA_FOLDER, m_UserAccountId);
            g_CreatePath(szFileName);
            strcat(szFileName, "\\");
            strcat(szFileName, UI_PRIVATE_SETTING_FILE);
            m_pUiPrivateSettingFile->Save(szFileName);
        }
        delete (m_pUiPrivateSettingFile);
        m_pUiPrivateSettingFile = NULL;
    }
}

//--------------------------------------------------------------------------
//	ܣ򿪴򿪵ǰ˺ŵļ
//--------------------------------------------------------------------------
KIniFile *KUiBase::GetAutoSettingFile() {
    if (m_pUiAutoSettingFile == NULL && m_UserAccountId[0]) {
        m_pUiAutoSettingFile = new KIniFile;
        if (m_pUiAutoSettingFile) {
            char FileName[128];
            sprintf(FileName, "%s\\%s\\%s", UI_USER_DATA_FOLDER, m_UserAccountId, UI_AUTO_SETTING_FILE);
            m_pUiAutoSettingFile->Load(FileName);
        }
    }
    return m_pUiAutoSettingFile;
}

void KUiBase::CloseAutoSettingFile(bool bSave) {
    if (m_pUiAutoSettingFile) {
        if (bSave && m_UserAccountId[0]) {
            char FileName[128];
            sprintf(FileName, "%s\\%s", UI_USER_DATA_FOLDER, m_UserAccountId);
            g_CreatePath(FileName);
            strcat(FileName, "\\");
            strcat(FileName, UI_AUTO_SETTING_FILE);
            m_pUiAutoSettingFile->Save(FileName);
        }
        delete (m_pUiAutoSettingFile);
        m_pUiAutoSettingFile = NULL;
    }
}

void KUiBase::SetStatus(UISYS_STATUS eStatus) {
    if(eStatus!=UIS_S_TRADE_REPAIR&&g_pCoreShell)g_pCoreShell->OperationRequest(PHONGTHAN_SMITH_CORE_STATE,0,-1);
    if (m_Status == eStatus)
        return;
    m_PrevStatus = m_Status;
    m_Status = eStatus;
    Wnd_GameSpaceHandleInput(m_Status == UIS_S_IDLE);
    SetCurrentCursor();
}

void KUiBase::RestoreStatus() {
    if (m_Status == m_PrevStatus)
        return;
    m_PrevStatus = m_Status;
    m_Status = m_PrevStatus;
    Wnd_GameSpaceHandleInput(m_Status == UIS_S_IDLE);
    SetCurrentCursor();
}

//ݵǰ״ָ̬ͼ
void KUiBase::SetCurrentCursor() {
    int nCursorIndex;
    switch (m_Status) {
        case UIS_S_TRADE_PLAYER:    //Player
        case UIS_S_TRADE_NPC:        //npc
            nCursorIndex = CURSOR_NORMAL;
            break;
        case UIS_S_TRADE_SALE:        //npc 
            nCursorIndex = CURSOR_SELL;
            break;
        case UIS_S_TRADE_BUY:        //npc 
            nCursorIndex = CURSOR_BUY;
            break;
        case UIS_S_TRADE_REPAIR:    //npc 
            nCursorIndex = CURSOR_REPAIR;
            break;
        case UIS_S_LOCK_ITEM:
            nCursorIndex = CURSOR_LOCK;
            break;
        case UIS_S_UNLOCK_ITEM:
            nCursorIndex = CURSOR_UNLOCK;
            break;
        case UIS_S_TRADE_SETPRICE:
            nCursorIndex = CURSOR_SELL;
            break;
        default:
            nCursorIndex = CURSOR_NORMAL;
            break;
    }
    Wnd_SwitchCursor(nCursorIndex);
}


int KUiBase::IsOperationEnable(UISYS_OPERATION uOper) {
    int bEnable = false;
    switch (uOper) {
        case UIS_O_MOVE_ITEM:
        case UIS_O_USE_ITEM:
            bEnable = (m_Status == UIS_S_IDLE);
            break;
        case UIS_O_LOCK_ITEM:
            bEnable = (m_Status == UIS_S_LOCK_ITEM);
            break;
        case UIS_O_UNLOCK_ITEM:
            bEnable = (m_Status == UIS_S_UNLOCK_ITEM);
            break;
        case UIS_O_TRADE_ITEM:
            bEnable = (m_Status == UIS_S_TRADE_PLAYER || m_Status == UIS_S_TRADE_NPC ||
                       m_Status == UIS_S_TRADE_SALE || m_Status == UIS_S_TRADE_BUY);
            break;
    }
    return bEnable;
}

void KUiBase::RegisterEvent(const char *szName, HANDLE hWnd) {
    if (hWnd == 0)
        return;

    EVENTWNDLIST::iterator i = m_EventWndList.find(szName);
    if (i == m_EventWndList.end()) {
        m_EventWndList[szName] = hWnd;
    }
}

void KUiBase::UnregisterEvent(const char *szName, HANDLE hWnd) {
    if (hWnd == 0)
        return;

    EVENTWNDLIST::iterator i = m_EventWndList.find(szName);
    if (i != m_EventWndList.end() && i->second == hWnd) {
        m_EventWndList.erase(i);
    }
}

int
KUiBase::NotifyOneEvent(const char *szName, const char *szEvent)        //0ΪѾ, Ҫٴ, 0Ϊδ
{
    if (szEvent == NULL || szEvent[0] == 0)
        return -1;

    EVENTWNDLIST::iterator i = m_EventWndList.find(szName);
    if (i == m_EventWndList.end())
        return -1;

    int nLen = strlen(szEvent) + 1;

    int nRet = -1;
    if (i->second) {
        COPYDATASTRUCT cp;
        cp.dwData = 0;
        cp.cbData = nLen;
        cp.lpData = (void *) szEvent;
        nRet = ::SendMessage((HWND)
        i->second, WM_COPYDATA, (WPARAM) g_GetMainHWnd(), (LPARAM) & cp);
    }

    return nRet;
}

int KUiBase::NotifyEvent(const char *szEvent)        //0ΪѾ, Ҫٴ, 0Ϊδ
{
    if (szEvent == NULL || szEvent[0] == 0)
        return -1;

    int nLen = strlen(szEvent) + 1;

    int nRet = -1;
    EVENTWNDLIST::iterator i = m_EventWndList.begin();
    while (i != m_EventWndList.end()) {
        if (i->second) {
            COPYDATASTRUCT cp;
            cp.dwData = 0;
            cp.cbData = nLen;
            cp.lpData = (void *) szEvent;
            nRet = ::SendMessage((HWND)
            i->second, WM_COPYDATA, (WPARAM) g_GetMainHWnd(), (LPARAM) & cp);
            if (!nRet)
                return nRet;
        }
        i++;
    }

    return nRet;
}

///////////////////////////////////////////////////////////////////////////////

int AddinNotify::CreateUnit(const char *Unit) {
    if (Unit && Unit[0]) {
        char szEvent[256];
        sprintf(szEvent, APP_CREATEUNIT, Unit);
        return g_UiBase.NotifyEvent(szEvent);
    }

    return 1;
}

int AddinNotify::DeleteUnit(const char *Unit) {
    if (Unit && Unit[0]) {
        char szEvent[256];
        sprintf(szEvent, APP_DELETEUNIT, Unit);
        return g_UiBase.NotifyEvent(szEvent);
    }

    return 1;
}

int AddinNotify::CreateUnitGroup(const char *Unit, const char *Name) {
    if (Unit && Unit[0] && Name) {
        char szEvent[256];
        sprintf(szEvent, APP_CREATEUNITGROUP, Unit, Name);
        return g_UiBase.NotifyEvent(szEvent);
    }

    return 1;
}

int AddinNotify::RenameUnitGroup(const char *Unit, const char *Name, const char *NewName, const STRINGLIST &friends) {
    if (Unit && Unit[0] && Name && NewName) {
        char szEvent[MAX_MESSAGE_LENGTH];
        int nLen = sprintf(szEvent, APP_RENAMEUNITROUP, Unit, Name, NewName);
        return g_UiBase.NotifyEvent(szEvent);
    }

    return 1;
}

int AddinNotify::DeleteUnitGroup(const char *Unit, const char *Name, const STRINGLIST &friends) {
    if (Unit && Unit[0] && Name) {
        char szEvent[MAX_MESSAGE_LENGTH];
        int nLen = sprintf(szEvent, APP_DELETEUNITROUP, Unit, Name);
        return g_UiBase.NotifyEvent(szEvent);
    }

    return 1;
}

int AddinNotify::MoveUnitGroup(const char *Unit, const char *Name, const char *Name2, const STRINGLIST &friends) {
    if (Unit && Unit[0] && Name && Name2) {
        char szEvent[MAX_MESSAGE_LENGTH];
        int nLen = sprintf(szEvent, APP_MOVEUNITROUP, Unit, Name, Name2);
        return g_UiBase.NotifyEvent(szEvent);
    }

    return 1;
}

int AddinNotify::CreateUnitMember(const char *Unit, const char *Name, const char *Group) {
    if (Unit && Unit[0] && Name && Group) {
        char szEvent[256];
        sprintf(szEvent, APP_CREATEUNITMEMBER, Unit, Name, Group);
        return g_UiBase.NotifyEvent(szEvent);
    }

    return 1;
}

int AddinNotify::DeleteUnitMember(const char *Unit, const char *Name) {
    if (Unit && Unit[0] && Name) {
        char szEvent[256];
        sprintf(szEvent, APP_DELETEUNITMEMBER, Unit, Name);
        return g_UiBase.NotifyEvent(szEvent);
    }

    return 1;
}

int AddinNotify::MoveUnitMember(const char *Unit, const char *Name, const char *Group) {
    if (Unit && Unit[0] && Name && Group) {
        char szEvent[256];
        sprintf(szEvent, APP_MOVEUNITMEMBER, Unit, Name, Group);
        return g_UiBase.NotifyEvent(szEvent);
    }

    return 1;
}

int AddinNotify::SetUnitMemberStatus(const char *Unit, const char *Name, const char *status) {
    if (Unit && Unit[0] && Name && status) {
        char szEvent[256];
        sprintf(szEvent, APP_SETUNITMEMBERSTATUS, Unit, Name, status);
        return g_UiBase.NotifyEvent(szEvent);
    }

    return 1;
}

AddinNotify s_ANotify;

void CreateAddinUnit(const char *UnitName) {
    KUiChatCentre::AddAddinUnit(UnitName, &s_ANotify);
}

void DeleteAddinUnit(const char *UnitName) {
    KUiChatCentre::RemoveAddinUnit(UnitName);
}
