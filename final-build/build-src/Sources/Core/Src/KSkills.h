// KSkills.h: interface for the KSkills class.
//
//////////////////////////////////////////////////////////////////////
#ifndef KSkillsH
#define KSkillsH

#include "KMissle.h"
#include "KWorldMsg.h"
#include "KNpc.h"
#include "KNode.h"
#include "KMissleMagicAttribsData.h"
#include "Skill.h"
#define MAX_MISSLE_DAMAGEATTRIB 17
typedef  KSkill KFightSkill;
class KMissle;
class KSkill;
//Skill[0]ãÿskill[0]!!ע⣡
enum
{
	Missle_StartEvent = 1,
	Missle_FlyEvent,
	Missle_CollideEvent,
	Missle_VanishEvent,
};

#ifdef TOOLVERSION
class CORE_API KSkill  :public ISkill
#else
class KSkill :public ISkill
#endif
{
private:
	
public:
	unsigned long		m_ulLevel;

#ifdef _SERVER
	DWORD				m_dwSkillLevelUpScriptID;	//ҵܵȼʱĽűID
	DWORD				m_dwSkillLevelDataScriptId; //üı䶯ݶӦűID
#endif

#ifndef _SERVER
	char				m_szSkillIcon[80];
	char				m_szPreCastEffectFile[100];
	char				m_szManPreCastSoundFile[100];
	char				m_szFMPreCastSoundFile[100];
	eSkillLRInfo		m_eLRSkillInfo;			//0 ʾҼԿɣ1ʾֻҼܣ2ʾҼ
#endif
	unsigned short		m_usReqLevel;//		ҪСȼ
private:
	int					m_nCharClass;			//	ĸϵ
	eSKillStyle			m_eSkillStyle;			//  ǰļ
	int					m_nSkillTime;			//	üܵʱ
	BOOL				m_bClientSend;			//  üǷԷ˵Ч
	BOOL				m_bHaveLoad;			//	ʶüǷѾأû
	int					m_nInteruptTypeWhenMove;//ӵļǷܷߵƶֹ
	BOOL				m_bHeelAtParent;	//	ӵʵʼʱλøݸǰλöȷ,ɲǿparentλþ

	//
	CLIENTACTION		m_nCharActionId;		//	ʱʲô
	int					m_nWaitTime;			//	üʱ
	BOOL				m_bIsAura;				//	ǷΪ⻷
	BOOL				m_bIsPassivity;			//	ǷΪ
	BOOL				m_bIsMelee;				//	ǷΪʱ
	DWORD 				nId;
	BOOL				m_bUseAttackRate;		//	Ƿ
	BOOL				m_bTargetOnly;			//	ֻѡĿʱܷ
	BOOL				m_bTargetEnemy;			//	ܵĿǷΪ
	BOOL				m_bTargetAlly;			//	ܵĿǷΪͬ
	BOOL				m_bTargetObj;			//	ܵĿǷΪ
	BOOL				m_bTargetNoNpc;
	BOOL				m_bTargetSelf;			//	ܵĿǷΪ
	int					m_eRelation;
	char				m_szName[64];			//	
	int					m_nAttrib;
	DWORD				m_nId;					//	Id
	BOOL				m_bBaseSkill;			//	ǷΪ
	BOOL				m_bByMissle;			//	ɸܲʱǷǸΪ㻹ԵǰӵΪ
	BOOL				m_bIsPhysical;			//	ǷΪ
	int					m_nCost;				//	ʹʱҪѵǮ
	NPCATTRIB			m_nSkillCostType;		//	üȵ
	int					m_nMinTimePerCast;		//	üܵСʱ
	int					m_nMinTimePerCastOnHorse;
	int					m_nChildSkillNum;		//	ͬʱӼܵ	
	eMisslesForm		m_eMisslesForm;			//	ӵʼʽ
	int					m_nValue1;				//	1
	int					m_nValue2;				//	2
	int					m_nEventSkillLevel;
	KMagicAttrib		m_MissleAttribs[MAXSKILLLEVELSETTINGNUM];//ӵݡͬȼļܣӵԿԱ仯
	int					m_nMissleAttribsNum;
	KMagicAttrib		m_DamageAttribs[MAX_MISSLE_DAMAGEATTRIB];	//Ӧõ״̬ص
	int					m_nDamageAttribsNum;
	KMagicAttrib		m_ImmediateAttribs[MAXSKILLLEVELSETTINGNUM];//״̬,˺ܷӵжԷЧ˺,漼ܵȼ仯ı.
	int					m_nImmediateAttribsNum;
	KMagicAttrib		m_StateAttribs[MAXSKILLLEVELSETTINGNUM];     //Ӧõ״̬ص
	int					m_nStateAttribsNum;		//10
	eMissleFollowKind   m_eMissleFollowKind;	
	int					m_nFollowKindIndex;		
	DWORD				m_dwFollowKindID;
	int					m_nChildSkillId;		//	ӼId;	//üΪʱ
	int					m_nChildSkillLevel;
	BOOL				m_bFlyingEvent;			//	ǷҪڷйϢǣػص
	BOOL				m_bStartEvent;			//	ǷҪڼܵһActiveʱػص
	BOOL				m_bCollideEvent;		//	ǷҪӼħײʱػص
	BOOL				m_bVanishedEvent;		//	ǷҪӼʱصĻص
	int					m_nFlySkillId;			//	 еؼ
	int					m_nFlyEventTime;		//	ÿ֡صFlyEvent;
	int					m_nStartSkillId;		//	ܸողŷʱ¼ʱҪؼid
	int					m_nVanishedSkillId;		//	ܷӵʱļId;
	int					m_nCollideSkillId;		//	ܷӵײļId;
	BOOL				m_bMustBeHit;			//	ǷΪмܣ䴦򵥻Ա㽵ͷ
	eMisslesGenerateStyle m_eMisslesGenerateStyle;//ͬʱɵĶӵDoWaitʱ˳	
	int					m_nMisslesGenerateData;	//
	int					m_nMaxShadowNum;		//	ĲӰ
	BOOL				m_bNeedShadow;
	int					m_nAttackRadius;		// 
	int					m_nStateSpecialId;		//״̬ħ⻷id
	int					m_nMaxTimes;			//ĳЩħͬʱֶٸ
	int					m_nShowEvent;
	
	int					m_nEquiptLimited;		//ʱԵǰװ
	
	int					m_nHorseLimited;		// 0ʾûκ
												//		   1ʾ
												//		   2ʾ
	int					m_nAppendSkillNum;
	int					m_nAppendSkillId[MAX_APPENDSKILL];
	BOOL				m_bSkillReduceResist;
	BOOL				m_bSkillLifeReplenish;
	int					m_nDoHurtP;
	int					m_nSeries;
	int					m_nIsExpSkill;
	int					m_nShowAddition;
	KMagicAttrib        m_AddSkillDamage[MAX_ADDSKILLDAMAGE];
	int					m_nAddSkillDamageNum;
	char				m_szMagicSkillDesc[512];
public:
	KSkill();
	BOOL LoadPhongThanSummon(int id, int level);
	virtual ~KSkill();
	//g_OrdinSkillsSettingк
	//BOOL				
	BOOL				OnMissleEvent(unsigned short usEvent, KMissle * pMissle) const;
	BOOL				IsTargetOnly() const {return m_bTargetOnly;};
	BOOL				IsTargetEnemy() const {return m_bTargetEnemy;};
	BOOL				IsTargetAlly() const {return m_bTargetAlly;};
	BOOL				IsTargetObj() const {return m_bTargetObj;};
	BOOL				IsTargetNoNpc() const {return m_bTargetNoNpc;};
	BOOL				IsNeedShadow() const {return m_bNeedShadow;};
	BOOL				IsSkillReduceResist() const {return m_bSkillReduceResist;};
	BOOL				IsSkillLifeReplenish() const {return m_bSkillLifeReplenish;};
	int					GetMaxTimes() const {return m_nMaxTimes;};
	static	int			GetSkillIdFromName(char * szSkillName);
	unsigned short		GetSkillReqLevel() const {return m_usReqLevel;};
	BOOL				IsTargetSelf() const {return m_bTargetSelf;};
	int					GetParam1()const{	return m_nValue1;};

#ifdef _SERVER
	unsigned long		GetSkillLevelUpScriptId()const{return m_dwSkillLevelUpScriptID;};
	KMissleMagicAttribsData* CreateMissleMagicAttribsData(int nLauncher)const;
#endif

#ifndef _SERVER
	eSkillLRInfo		GetSkillLRInfo() const{ return m_eLRSkillInfo;	};
	const char *		GetPreCastEffectFile() const{	 return m_szPreCastEffectFile;};
	const char *		GetPreCastSoundFile(BOOL bIsFeMale) const{ return bIsFeMale? m_szFMPreCastSoundFile: m_szManPreCastSoundFile;};
#endif

	const char * GetSkillName(){return m_szName;};
	int					GetSkillStyle(){ return m_eSkillStyle;};
	BOOL				GetInfoFromTabFile(int nCol);
	BOOL				GetInfoFromTabFile(KITabFile *pSkillsSettingFile, int nRow);
	BOOL				Load(int nCol);
	BOOL				Cast(int nLauncher,   int nParam1, int nParam2, int nWaitTime = 0, eSkillLauncherType eLauncherType = SKILL_SLT_Npc) const;	//ʱ
	int					GetChildSkillNum(int nLevel)const;
	int					GetAttackRadius() const{	return m_nId==62?512:m_nAttackRadius;};
	void				LoadSkillLevelData(unsigned long  ulLevel , int nParam); //ӼļлnLevelȼԱ䶯
	friend	class		KMissle;
	int					GetSkillCost(void *)const{return m_nCost;};
	NPCATTRIB			GetSkillCostType()const{return m_nSkillCostType;};
	BOOL				GetItemLimit(int)const;
	CLIENTACTION		GetActionType()const{return m_nCharActionId;};
	int GetDelayPerCast(BOOL bRideHorse) const;
	unsigned int		GetMissleGenerateTime(int nNo) const ;		
	int					GetChildSkillNum() const {return m_nChildSkillNum;};
	int					GetChildSkillId() const {return m_nChildSkillId;};
	int					GetChildSkillLevel() const {return m_nChildSkillLevel;};
	int					GetAttribType() const {return m_nAttrib;};
	int					GetSkillId() {return m_nId;};
    int GetSkillId() const {return m_nId;}
    unsigned long GetRuntimeSkillLevel() const {return m_ulLevel;}
	void				SetSkillId(int nId) {m_nId = nId;};		
	void				SetSkillLevel(unsigned long ulLevel){m_ulLevel = ulLevel;};
	int					GetSkillLevel(){ return m_ulLevel;};

	BOOL				IsAura() const { return m_bIsAura;};
	BOOL				IsPhysical() const {return m_bIsPhysical;};
	BOOL				IsBase(){return m_nAttrib <= 1;};
	int					IsExp() {return m_nIsExpSkill;};
	int					GetMeleeType() const { return m_eMisslesForm;};
	int					GetEquipLimit() const { return m_nEquiptLimited;};
	int					GetHorseLimit() const { return m_nHorseLimited;};
	int					GetStateSpecailId() const {return m_nStateSpecialId;		};
	int					CanCastSkill  (int nLauncher, int &nParam1, int &nParam2)  const ;
	void				PlayPreCastSound  (BOOL bIsFeMale , int nX, int nY) const ;
	void                ComposeDamageAttribs(int nLauncher, KMagicAttrib* output) const;
	KMagicAttrib*		GetDamageAttribs()  { return m_DamageAttribs;};	
	KMagicAttrib*		GetStateAttribs()  { return m_StateAttribs;};
    const KMagicAttrib* GetStateAttribs() const {return m_StateAttribs;}
    bool ReadRuntimeAttribute(int type,KMagicAttrib& value) const {
        for(int i=0;i<m_nStateAttribsNum;++i)if(m_StateAttribs[i].nAttribType==type){value=m_StateAttribs[i];return true;}
        int i; /* ptweb hoist: VC6 for-scope */
        for (i =0;i<m_nImmediateAttribsNum;++i)if(m_ImmediateAttribs[i].nAttribType==type){value=m_ImmediateAttribs[i];return true;}
        return false;
    }
	// Number of attributes loaded from LvlSetting/LvlData.
	int					GetStateAttribsNum() const { return m_nStateAttribsNum; };
	
	BOOL				IsUseAR() const { return m_bUseAttackRate;};
	BOOL				CastStateSkill(int nLauncher, int nParam1, int nParam2, int nWaitTime, BOOL bOverLook = FALSE) const ;
	
	int					GetAppendSkillNum() {return m_nAppendSkillNum;};
	int					GetAppendSkillId(int nIdx) {
		if(nIdx >= 0 && nIdx < MAX_APPENDSKILL)
			return m_nAppendSkillId[nIdx];
		return 0;
	};
	int					GetShowAddition() {return m_nShowAddition;};
	KMagicAttrib*       GetAddSkillDamage()  { return m_AddSkillDamage;};    //get	
	int					GetSkillSeries() const {return m_nSeries;};
private:
	void				Vanish(KMissle *) const;
	void				FlyEvent(KMissle *)  const ;
	void				Collidsion(KMissle *) const ;
	BOOL				CastMissles(int nLauncher,	int nParam1, int nParam2, int nWaitTime = 0 , eSkillLauncherType eLauncherType = SKILL_SLT_Npc) const ;
	BOOL				CastInitiativeSkill(int nLauncher, int nParam1, int nParam2, int nWaitTime) const ;
	BOOL				CastPassivitySkill(int nLauncher, int nParam1, int nParam2, int nWaitTime) const ;
	
	int					CastWall					(TOrdinSkillParam * pSkillParam, int nDir, int nRefPX, int nRefPY) const ;
	int					CastLine					(TOrdinSkillParam * pSkillParam, int nDir, int nRefPX, int nRefPY) const ;
	int					CastSpread					(TOrdinSkillParam * pSkillParam, int nDir, int nRefPX, int nRefPY) const ;
	int					CastCircle					(TOrdinSkillParam * pSkillParam, int nDir, int nRefPX, int nRefPY) const ;
	int					CastZone					(TOrdinSkillParam * pSkillParam, int nDir, int nRefPX, int nRefPY) const ;
	int					CastExtractiveLineMissle	(TOrdinSkillParam * pSkillParam, int nDir, int nSrcX,  int nSrcY, int nXOffset, int nYOffset, int nDesX, int nDesY) const ;
	int					Param2PCoordinate			(int nLauncher, int nParam1, int nParam2 , int *npPX, int *npPY, eSkillLauncherType eLauncherType = SKILL_SLT_Npc) const ;

	
	void				CreateMissle(int nLauncher, int ChildSkillId,  int nMissleIndex) const ;
	
	BOOL				ParseString2MagicAttrib(unsigned long ulLevel, char * szMagicAttribName, char * szValue) ;
	inline const char *		MagicAttrib2String(int MagicAttrib) const ;

#ifndef _SERVER
public:
	void				DrawSkillIcon(int x, int y, int Width, int Height);
	KRUImage			m_RUIconImage;
	char				m_szSkillDesc[2048];//ܵ
	static void			GetDesc(unsigned long ulSkillId, unsigned long ulCurLevel, char * pszMsg, int nOwnerIndex,  bool bNextLevelDesc);
	void				GetDescAboutLevel(unsigned long ulSkillId, char * pszMsg,  BOOL bNextLevel = FALSE, BOOL bAddSkillDamage = FALSE, BOOL bEventSkill = FALSE);
    void DescribeState(char* text,int capacity) const;
	int					GetHorseLimited(){return m_nHorseLimited;};
#endif
public:
};

#define MAX_MELEEWEAPON_PARTICULARTYPE_NUM 100
#define MAX_RANGEWEAPON_PARTICULARTYPE_NUM 100
extern int		g_nMeleeWeaponSkill[MAX_MELEEWEAPON_PARTICULARTYPE_NUM];
extern int		g_nRangeWeaponSkill[MAX_RANGEWEAPON_PARTICULARTYPE_NUM];	
extern int		g_nHandSkill;

#endif
